import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/presentation/screens/phone_screen.dart';
import 'package:tasky/features/home/presentation/screens/home_shell.dart';
import 'package:tasky/features/profile/presentation/screens/settings_screen.dart';
import 'package:tasky/features/safety/presentation/screens/blocked_users_screen.dart';

/// P5 on the seed data, signed in as Yacine Benali. No forced locale: the
/// language comes from the settings (French), so the switch to Arabic shows.
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(signedIn: true, latency: Duration.zero);
  });

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TaskyApp(repositories: repos, home: home));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester, String row, String button) async {
    final rowFinder = find.text(row);
    if (rowFinder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        rowFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(rowFinder);
    await tester.pumpAndSettle();
    await tester.tap(rowFinder);
    await tester.pumpAndSettle();
    await tester.tap(find.text(button).last); // the dialog button
    await tester.pumpAndSettle();
  }

  testWidgets('the gear on P1 opens P5', (tester) async {
    await pumpApp(tester, const HomeShell());

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('choosing Arabic switches the whole app', (tester) async {
    await pumpApp(tester, const SettingsScreen());

    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(repos.settings.current.languageCode, 'ar');
    expect(find.text('الإعدادات'), findsOneWidget);
    final context = tester.element(find.byType(SettingsScreen));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('reminders switch is saved', (tester) async {
    await pumpApp(tester, const SettingsScreen());
    expect(repos.settings.current.remindersEnabled, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(repos.settings.current.remindersEnabled, isFalse);
  });

  testWidgets('blocked users opens P6', (tester) async {
    await pumpApp(tester, const SettingsScreen());

    await tester.tap(find.text('Utilisateurs bloqués'));
    await tester.pumpAndSettle();

    expect(find.byType(BlockedUsersScreen), findsOneWidget);
    expect(find.text('Aucun utilisateur bloqué'), findsOneWidget);
  });

  testWidgets('sign out goes back to the phone screen', (tester) async {
    await pumpApp(tester, const SettingsScreen());

    await confirm(tester, 'Se déconnecter', 'Se déconnecter');

    expect(repos.auth.currentUser, isNull);
    expect(find.byType(PhoneScreen), findsOneWidget);
  });

  testWidgets('delete account erases the profile and signs out', (
    tester,
  ) async {
    await pumpApp(tester, const SettingsScreen());

    await confirm(tester, 'Supprimer mon compte', 'Supprimer');

    expect(repos.auth.currentUser, isNull);
    expect(find.byType(PhoneScreen), findsOneWidget);
    final me = (await tester.runAsync(
      () => repos.users.getById(SeedData.meId),
    ))!;
    expect(me.isDeleted, isTrue);
  });
}
