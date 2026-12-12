import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:tasky/features/profile/presentation/screens/my_profile_screen.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:tasky/features/profile/presentation/screens/verification_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/post_task_screen.dart';

/// P1 to P4 on the seed data, signed in as "Yacine Benali" (SeedData.meId):
/// student badge verified, ID badge rejected (unreadable photo), two reviews
/// as provider (Sarah, Nadia) and one as client (Lina).
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(signedIn: true, latency: Duration.zero);
  });

  Future<void> pumpScreen(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(repositories: repos, locale: const Locale('fr'), home: home),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  group('P1 my profile', () {
    testWidgets('follows the Figma layout', (tester) async {
      await pumpScreen(tester, const MyProfileScreen());

      expect(find.text('Yacine Benali'), findsOneWidget);
      // Headline built from the first two skills, city with the country.
      expect(find.text('Design · Traduction'), findsOneWidget);
      expect(find.text('Alger, Algérie'), findsOneWidget);
      expect(find.text('Étudiant vérifié'), findsOneWidget);
      expect(find.text('Tâches réalisées'), findsOneWidget);
      expect(find.text('Faites vérifier votre profil'), findsOneWidget);
      // Reviews: short author name, long date, quoted comment.
      expect(find.text('Sarah H.'), findsOneWidget);
      expect(
        find.text('« Traduction rapide et très bien faite. »'),
        findsOneWidget,
      );
      expect(find.text('2 avis · 4,5 / 5'), findsOneWidget);
    });

    testWidgets('the role switch shows the reviews as client', (tester) async {
      await pumpScreen(tester, const MyProfileScreen());

      await tapText(tester, 'En tant que client');
      expect(find.text('Lina B.'), findsOneWidget);
      expect(find.text('Sarah H.'), findsNothing);
    });

    testWidgets('a reviewer opens their public profile (P2)', (tester) async {
      await pumpScreen(tester, const MyProfileScreen());

      await tapText(tester, 'Sarah H.');
      expect(find.byType(PublicProfileScreen), findsOneWidget);
      expect(find.text('Sarah Hadj'), findsOneWidget);
      expect(find.text('Engager'), findsOneWidget);
      // No phone on someone else's page.
      expect(find.textContaining('+213'), findsNothing);
    });
  });

  group('P2 public profile', () {
    testWidgets('report opens S1, Engager opens T3', (tester) async {
      await pumpScreen(
        tester,
        const PublicProfileScreen(userId: SeedData.aminaId),
      );

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Bloquer'), findsOneWidget);
      await tester.tap(find.text('Signaler'));
      await tester.pumpAndSettle();
      expect(find.text('Signaler Amina Belkacem'), findsOneWidget);

      // Close the sheet by tapping outside it.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Engager'));
      await tester.pumpAndSettle();
      expect(find.byType(PostTaskScreen), findsOneWidget);
      expect(find.text('Prestataire sélectionné'), findsOneWidget);
    });

    testWidgets('wired actions receive the user', (tester) async {
      AppUser? hired;
      await pumpScreen(
        tester,
        PublicProfileScreen(
          userId: SeedData.aminaId,
          onHire: (user) => hired = user,
        ),
      );

      await tester.tap(find.text('Engager'));
      expect(hired?.id, SeedData.aminaId);
    });

    testWidgets('no actions on your own page', (tester) async {
      await pumpScreen(
        tester,
        const PublicProfileScreen(userId: SeedData.meId),
      );

      expect(find.textContaining('Engager'), findsNothing);
      expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    });
  });

  group('P3 edit profile', () {
    testWidgets('saves bio, tag and portfolio, then P1 shows them', (
      tester,
    ) async {
      await pumpScreen(tester, const MyProfileScreen());
      await tapText(tester, 'Modifier le profil');
      expect(find.byType(EditProfileScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(
          TextField,
          'Étudiant en informatique. Je propose '
          'du design et des traductions entre deux cours.',
        ),
        'Nouvelle bio.',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Ajouter un mot-clé'),
        'Figma',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      await tapText(tester, 'Ajouter'); // portfolio "+" tile
      await tester.enterText(
        find.widgetWithText(TextField, 'ex. Affiche pour le club photo'),
        'Logo du club',
      );
      await tester.pump();
      await tester.tap(find.widgetWithText(TextButton, 'Ajouter').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      final me = repos.auth.currentUser!;
      expect(me.bio, 'Nouvelle bio.');
      expect(me.customTags, ['Figma']);
      expect(me.portfolio.single.title, 'Logo du club');
      // Back on P1, reloaded.
      expect(find.byType(EditProfileScreen), findsNothing);
      expect(find.text('Nouvelle bio.'), findsOneWidget);
      expect(find.text('Logo du club'), findsOneWidget);
    });

    testWidgets('an invalid Telegram blocks the save', (tester) async {
      final me = repos.auth.currentUser!;
      await pumpScreen(tester, EditProfileScreen(user: me));

      await tester.enterText(
        find.widgetWithText(TextField, 'nom_utilisateur'),
        'abc',
      );
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(find.text('5 à 32 lettres, chiffres ou « _ ».'), findsOneWidget);
      expect(repos.auth.currentUser!.telegram, isNull);
    });

    testWidgets('leaving with changes asks first', (tester) async {
      await pumpScreen(tester, const MyProfileScreen());
      await tapText(tester, 'Modifier le profil');

      await tester.enterText(
        find.widgetWithText(TextField, 'Yacine Benali'),
        'Autre nom',
      );
      await tester.pump();
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.maybePop();
      await tester.pumpAndSettle();

      expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
      await tester.tap(find.text('Quitter'));
      await tester.pumpAndSettle();

      expect(find.byType(EditProfileScreen), findsNothing);
      expect(repos.auth.currentUser!.name, 'Yacine Benali');
    });
  });

  group('P4 verification', () {
    testWidgets('shows the rejection reason and sends the ID again', (
      tester,
    ) async {
      await pumpScreen(tester, const VerificationScreen());

      expect(find.text('Vérifié'), findsOneWidget); // student badge
      expect(find.textContaining('la photo était illisible.'), findsOneWidget);

      await tapText(tester, 'Choisir une photo');
      expect(
        repos.auth.currentUser!.verificationOf(BadgeType.id),
        VerificationStatus.inReview,
      );
      expect(find.text('En cours'), findsOneWidget);
    });

    testWidgets('a bad university e-mail is refused', (tester) async {
      // A new user with no badge. runAsync: the repository waits on a real
      // timer, which the test's fake clock would never fire.
      await tester.runAsync(
        () => repos.auth.completeRegistration(
          phone: '770112233',
          name: 'Nour Saadi',
          city: 'Oran',
        ),
      );
      await pumpScreen(tester, const VerificationScreen());

      // The e-mail field appears once that method is chosen.
      expect(
        find.widgetWithText(TextField, 'prenom.nom@univ.dz'),
        findsNothing,
      );
      await tapText(tester, 'E-mail universitaire');
      final email = find.widgetWithText(TextField, 'prenom.nom@univ.dz');
      await tester.enterText(email, 'pas-un-email');
      await tapText(tester, 'Envoyer le lien de vérification');
      expect(find.text('Entrez une adresse e-mail valide.'), findsOneWidget);

      await tester.enterText(email, 'nour.saadi@univ-oran.dz');
      await tapText(tester, 'Envoyer le lien de vérification');
      expect(
        repos.auth.currentUser!.verificationOf(BadgeType.student),
        VerificationStatus.inReview,
      );
    });
  });
}
