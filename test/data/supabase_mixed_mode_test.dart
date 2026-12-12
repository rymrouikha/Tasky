import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/widgets/app_states.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_settings_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_auth_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';
import 'package:tasky/features/auth/presentation/screens/phone_screen.dart';
import 'package:tasky/features/home/presentation/screens/home_shell.dart';

import 'supabase_fake.dart';

const _me = '0b6f6f9e-1111-4c3b-9a4e-000000000001';

const _meUser = AppUser(
  id: _me,
  phone: '555000111',
  name: 'Feriel Test',
  city: 'Alger',
  skills: {TaskCategory.design},
);

/// BACKEND=supabase while only auth and users are on Supabase: the signed-in
/// user has a UUID id, the other repositories are still in memory on the
/// seed data (whose users `supabase/seed.sql` also loads).
void main() {
  late FakeSupabase fake;

  setUp(() async {
    fake = FakeSupabase();
    final seed = InMemoryDatabase(latency: Duration.zero, clock: DateTime.now);
    SeedData.populate(seed);
    fake.tables['users'] = [toRow(_me, _meUser.toMap())];
    fake.tables['public_profiles'] = [
      for (final u in [...seed.users, _meUser])
        toRow(u.id, u.toMap())
          ..['phone'] = ''
          ..remove('telegram'),
    ];
    fake.tables['blocks'] = [];
    fake.rpcs['user_stats'] = (params) => [
      for (final id in (params['ids'] as List).cast<String>())
        {
          'user_id': id,
          'provider_average': 0,
          'provider_count': 0,
          'client_average': 0,
          'client_count': 0,
          'tasks_completed_as_provider': 0,
          'tasks_completed_as_client': 0,
        },
    ];
  });

  Future<AppRepositories> signedInRepos() async {
    await fake.signIn(_me);
    final auth = await SupabaseAuthRepository.load(fake.client);
    return AppRepositories.supabase(client: fake.client, auth: auth);
  }

  Future<void> pumpApp(WidgetTester tester, AppRepositories repos) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(locale: const Locale('fr'), repositories: repos),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a restored Supabase session opens the home', (tester) async {
    final repos = (await tester.runAsync(signedInRepos))!;
    expect(repos.auth.currentUser?.id, _me);

    await pumpApp(tester, repos);

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // The client home loaded without an error state, and its provider
    // carousel came from Supabase (public_profiles + user_stats).
    expect(fake.to('user_stats'), isNotEmpty);
    expect(find.byType(AppErrorState), findsNothing);
  });

  testWidgets('without a session the app asks for the phone number', (
    tester,
  ) async {
    final repos = (await tester.runAsync(() async {
      final auth = await SupabaseAuthRepository.load(fake.client);
      return AppRepositories.supabase(
        client: fake.client,
        auth: auth,
        settings: InMemorySettingsRepository(
          initial: const AppSettings(languageCode: 'fr'),
        ),
      );
    }))!;

    await pumpApp(tester, repos);

    expect(find.byType(PhoneScreen), findsOneWidget);
  });

  test('in-memory repositories work for the UUID user', () async {
    final repos = await signedInRepos();

    final task = await repos.tasks.createTask(
      ownerId: _me,
      title: 'Affiche',
      description: 'Une affiche A3',
      category: TaskCategory.design,
      budget: 2000,
      deadline: DateTime.now().add(const Duration(days: 7)),
      mode: WorkMode.remote,
    );
    expect(task.ownerId, _me);
    expect(await repos.tasks.tasksOwnedBy(_me), [task]);

    // A profile edit on Supabase reaches currentUser and the in-memory copy.
    await repos.users.updateProfile(_meUser.copyWith(name: 'Feriel M'));
    expect(repos.auth.currentUser?.name, 'Feriel M');
    final details = await repos.tasks.details(taskId: task.id, viewerId: _me);
    expect(details.owner.name, 'Feriel M');
  });
}
