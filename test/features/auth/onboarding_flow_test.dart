import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/presentation/screens/code_screen.dart';
import 'package:tasky/features/auth/presentation/screens/details_screen.dart';
import 'package:tasky/features/auth/presentation/screens/mode_screen.dart';
import 'package:tasky/features/auth/presentation/screens/phone_screen.dart';
import 'package:tasky/features/auth/presentation/screens/skills_screen.dart';
import 'package:tasky/features/auth/presentation/screens/welcome_screen.dart';

/// A1 -> A6 end to end on the in-memory data, signed out at start.
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(latency: Duration.zero);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TaskyApp(repositories: repos));
    await tester.pumpAndSettle();
  }

  /// A1 (French) -> A2 -> A3 with [phone] and [code].
  Future<void> signIn(WidgetTester tester, String phone, String code) async {
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(find.byType(PhoneScreen), findsOneWidget);
    expect(repos.settings.current.languageCode, 'fr');

    await tester.enterText(find.byType(TextField), phone);
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.byType(CodeScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), code);
    await tester.pumpAndSettle();
  }

  testWidgets('new user goes through A1 to A6 and lands home', (tester) async {
    await pumpApp(tester);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await signIn(tester, '0770 11 22 33', '123456');
    expect(find.byType(DetailsScreen), findsOneWidget);

    // A4: nothing filled -> errors, no account.
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez une ville.'), findsOneWidget);
    expect(repos.auth.currentUser, isNull);

    await tester.enterText(find.byType(TextField).first, 'Amina Belkacem');
    await tester.tap(find.byType(TextField).at(1)); // city picker
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oran'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    final me = repos.auth.currentUser!;
    expect(me.name, 'Amina Belkacem');
    expect(me.city, 'Oran');
    expect(me.phone, '770112233');

    // A5: provider -> A6.
    expect(find.byType(ModeScreen), findsOneWidget);
    await tester.tap(find.text('Je propose mes compétences'));
    await tester.pumpAndSettle();
    expect(repos.settings.current.mode, AppMode.provider);
    expect(find.byType(SkillsScreen), findsOneWidget);

    await tester.tap(find.text('Design'));
    await tester.tap(find.text('Tutorat'));
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(repos.auth.currentUser!.skills, {
      TaskCategory.design,
      TaskCategory.tutoring,
    });
    expect(find.byType(AppStartScreen), findsOneWidget);
    expect(find.byType(SkillsScreen), findsNothing);
  });

  testWidgets('existing number goes straight home', (tester) async {
    await pumpApp(tester);
    await signIn(tester, '555 12 34 56', '654321');

    expect(repos.auth.currentUser?.id, SeedData.meId);
    expect(find.byType(AppStartScreen), findsOneWidget);
    expect(find.byType(DetailsScreen), findsNothing);
  });

  testWidgets('wrong code shows an error and stays on A3', (tester) async {
    await pumpApp(tester);
    await signIn(tester, '0770112233', '000000');

    expect(find.byType(CodeScreen), findsOneWidget);
    expect(
      find.text('Code incorrect. Vérifiez-le et réessayez.'),
      findsOneWidget,
    );
    expect(repos.auth.currentUser, isNull);

    // The field keeps its focus, so the keyboard stays open for a retry.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isTrue);

    // Dispose A3 so its resend countdown timer is cancelled.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a short number is refused on A2', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '5551234');
    await tester.pump();
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.byType(CodeScreen), findsNothing);
  });

  testWidgets('choosing Arabic switches the app to RTL', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('مرحبًا بك في Tasky'), findsOneWidget);
    final context = tester.element(find.byType(PhoneScreen));
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('a double tap on A5 opens A6 only once', (tester) async {
    await pumpApp(tester);
    await signIn(tester, '0770112233', '123456');
    await tester.enterText(find.byType(TextField).first, 'Lina');
    await tester.tap(find.byType(TextField).at(1)); // city picker
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oran'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Je propose mes compétences'));
    // The second tap may land while A6 is already opening.
    await tester.tap(
      find.text('Je propose mes compétences'),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    expect(find.byType(SkillsScreen), findsOneWidget);
    // Back on A5 the choice works again.
    Navigator.of(tester.element(find.byType(SkillsScreen))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Je propose mes compétences'));
    await tester.pumpAndSettle();
    expect(find.byType(SkillsScreen), findsOneWidget);
  });

  testWidgets('A2 groups the number and A3 shows it with a countdown', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '0770112233');
    await tester.pump();
    // Leading 0 dropped (the +213 prefix is shown), grouped 3-3-3.
    expect(find.text('770 112 233'), findsOneWidget);

    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('+213 770 112 233'), findsOneWidget);
    expect(find.text('Renvoyer le code dans 00:30'), findsOneWidget);

    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Renvoyer le code'), findsOneWidget);

    // Dispose A3 so its resend countdown timer is cancelled.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('"Se connecter" on A4 goes back to A2', (tester) async {
    await pumpApp(tester);
    await signIn(tester, '0770112233', '123456');
    expect(find.byType(DetailsScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Se connecter'));
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.byType(PhoneScreen), findsOneWidget);
    expect(find.byType(CodeScreen), findsNothing);
    expect(find.byType(DetailsScreen), findsNothing);
  });

  testWidgets('client mode skips A6', (tester) async {
    await pumpApp(tester);
    await signIn(tester, '0770112233', '123456');
    await tester.enterText(find.byType(TextField).first, 'Yacine');
    await tester.tap(find.byType(TextField).at(1)); // city picker
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alger'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    await tester.tap(find.text("J'ai besoin d'aide"));
    await tester.pumpAndSettle();
    expect(repos.settings.current.mode, AppMode.client);
    expect(find.byType(SkillsScreen), findsNothing);
    expect(find.byType(AppStartScreen), findsOneWidget);
  });
}
