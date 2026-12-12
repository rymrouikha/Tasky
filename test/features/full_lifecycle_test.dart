import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/presentation/screens/home_shell.dart';
import 'package:tasky/features/messages/presentation/screens/chat_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/rate_screen.dart';

/// One complete mission through the real app shell:
/// H1 -> T1 -> T4 accept -> M3 contact -> M2 chat -> provider marks done
/// -> client confirms -> T7 rating.
///
/// The other side (Amina) acts through the repositories, the same way a
/// second phone would write to the shared backend.
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(signedIn: true, latency: Duration.zero);
  });

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(
        repositories: repos,
        locale: const Locale('fr'),
        home: const HomeShell(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).last);
    await tester.pumpAndSettle();
  }

  Future<Task> task(WidgetTester tester) async => (await tester.runAsync(
    () => repos.tasks.getById(SeedData.taskPosterId),
  ))!;

  testWidgets('a mission goes from application to review end to end', (
    tester,
  ) async {
    await pumpShell(tester);

    // H1 -> T1 (the poster task is the newest active one).
    await tapVisible(tester, find.text('Consulter').first);
    expect(find.text('Créer une affiche pour un club'), findsOneWidget);

    // T1 -> T4 -> accept Amina.
    await tapVisible(tester, find.textContaining('Voir les candidatures'));
    expect(find.text('2 candidatures'), findsOneWidget);
    await tapVisible(tester, find.text('Accepter').first);
    expect(find.text('Accepter Amina Belkacem ?'), findsOneWidget);
    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();

    final assigned = await task(tester);
    expect(assigned.status, TaskStatus.assigned);
    expect(assigned.assignedProviderId, SeedData.aminaId);

    // T1 is refreshed: contact links (M3) then chat (M2).
    await tapVisible(tester, find.text('Coordonnées'));
    expect(find.text('Contacter Amina Belkacem'), findsOneWidget);
    expect(find.text('Appeler'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.text('Ouvrir le chat'));
    expect(find.byType(ChatScreen), findsOneWidget);
    // Let the "application accepted" snackbar disappear before using the
    // bottom input (it would overlap the send button).
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Écrire un message…'),
      'Bonjour Amina, quand pouvez-vous commencer ?',
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(
      find.text('Bonjour Amina, quand pouvez-vous commencer ?'),
      findsOneWidget,
    );

    // Back to T1 then H1 before Amina marks the work done.
    await goBack(tester);
    await goBack(tester);

    await tester.runAsync(
      () => repos.tasks.markCompleted(
        taskId: SeedData.taskPosterId,
        providerId: SeedData.aminaId,
      ),
    );
    expect((await task(tester)).providerMarkedDone, isTrue);

    // H1 -> T1 now offers to confirm the completion (the card says "Suivre").
    await tapVisible(tester, find.text('Suivre').first);
    await tapVisible(tester, find.text('Confirmer la fin'));
    expect(find.text('Confirmer la fin ?'), findsOneWidget);
    await tester.tap(find.text('Confirmer la fin').last);
    await tester.pumpAndSettle();

    final completed = await task(tester);
    expect(completed.status, TaskStatus.completed);

    // T1 -> T7 rate Amina.
    await tapVisible(tester, find.text('Noter Amina'));
    expect(find.byType(RateScreen), findsOneWidget);
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(4));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Travail rapide et soigné.');
    await tapVisible(tester, find.text('Envoyer mon avis'));

    expect(find.text('Merci pour votre avis !'), findsOneWidget);
    final reviewed = (await tester.runAsync(
      () => repos.reviews.hasReviewed(
        taskId: SeedData.taskPosterId,
        authorId: SeedData.meId,
      ),
    ))!;
    expect(reviewed, isTrue);
  });
}
