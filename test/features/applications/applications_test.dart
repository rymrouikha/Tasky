import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/applications/presentation/screens/applications_screen.dart';
import 'package:tasky/features/home/presentation/screens/find_provider_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_launcher.dart';

/// T2 and T4 on the seed data, signed in as Yacine Benali.
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(signedIn: true, latency: Duration.zero);
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(repositories: repos, locale: const Locale('fr'), home: screen),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('T2 applies from T1 with a message of at least 10 characters', (
    tester,
  ) async {
    await pumpScreen(tester, buildTaskDetailsScreen(SeedData.taskPhotosId));

    await tester.tap(find.text('Postuler'));
    await tester.pumpAndSettle();
    expect(find.text('Postuler à cette mission'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Je peux retoucher ces photos en deux jours.',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Envoyer ma candidature'));
    await tester.pumpAndSettle();

    final application = await tester.runAsync(
      () => repos.applications.myApplication(
        taskId: SeedData.taskPhotosId,
        applicantId: SeedData.meId,
      ),
    );
    expect(application, isNotNull);
    expect(find.text('Candidature envoyée'), findsOneWidget);
  });

  testWidgets('T4 lists applicants and accepting one assigns the task', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ApplicationsScreen(taskId: SeedData.taskPosterId),
    );

    expect(find.text('Créer une affiche pour un club'), findsWidgets);
    expect(find.text('2 candidatures'), findsOneWidget);
    expect(find.text('Amina Belkacem'), findsOneWidget);
    expect(find.text('Yacine Merabet'), findsOneWidget);
    expect(find.text('Plus récentes'), findsOneWidget);
    expect(find.text('Mieux notées'), findsOneWidget);

    await tester.tap(find.text('Accepter').first);
    await tester.pumpAndSettle();
    expect(find.text('Accepter Amina Belkacem ?'), findsOneWidget);
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();

    final task = await tester.runAsync(
      () => repos.tasks.getById(SeedData.taskPosterId),
    );
    expect(task!.status, TaskStatus.assigned);
    expect(task.assignedProviderId, SeedData.aminaId);
  });

  testWidgets('T4 empty state opens Find a provider', (tester) async {
    final created = await tester.runAsync(
      () => repos.tasks.createTask(
        ownerId: SeedData.meId,
        title: 'Mission sans candidature',
        description: 'Une mission qui vient d’être publiée.',
        category: TaskCategory.design,
        budget: 2000,
        deadline: DateTime.now().add(const Duration(days: 5)),
        mode: WorkMode.remote,
      ),
    );

    await pumpScreen(tester, ApplicationsScreen(taskId: created!.id));

    expect(find.text('Aucune candidature'), findsWidgets);
    await tester.tap(find.text('Trouver un prestataire'));
    await tester.pumpAndSettle();
    expect(find.byType(FindProviderScreen), findsOneWidget);
  });
}
