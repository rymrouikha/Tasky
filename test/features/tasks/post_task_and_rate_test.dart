import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/presentation/screens/post_task_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/rate_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_screen.dart';

/// T3 and T7 on the seed data, signed in as Yacine Benali.
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(signedIn: true, latency: Duration.zero);
  });

  Future<void> pumpHome(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(repositories: repos, locale: const Locale('fr'), home: home),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();
  }

  /// Step 3: the 2 000 chip, then today + 3 days from the date picker.
  Future<void> fillBudgetAndDeadline(WidgetTester tester) async {
    await tester.tap(find.byType(AppChoiceChip).at(1));
    await tester.pump();
    await tapVisible(
      tester,
      find.widgetWithText(TextField, 'Choisissez une date'),
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  group('T3 post a task', () {
    testWidgets('three steps publish an in-person task and open it', (
      tester,
    ) async {
      await pumpHome(tester, const PostTaskScreen());
      expect(find.text('Étape 1 sur 3'), findsOneWidget);

      // Step 1: nothing chosen -> errors, still step 1.
      await next(tester);
      expect(find.text('Choisissez une catégorie.'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppCategoryTile, 'Tutorat'));
      await tester.enterText(
        find.widgetWithText(TextField, 'ex. Cours de maths à Alger'),
        'Cours de maths',
      );
      await next(tester);
      expect(find.text('Étape 2 sur 3'), findsOneWidget);

      // Step 2: description, in person, city.
      await tester.enterText(
        find.byType(TextField).first,
        'Deux heures de soutien en probabilités.',
      );
      await tester.tap(find.text('Sur place'));
      await tester.pumpAndSettle();
      await tapVisible(
        tester,
        find.widgetWithText(TextField, 'Choisissez la ville'),
      );
      await tester.tap(find.text('Oran'));
      await tester.pumpAndSettle();
      await next(tester);
      expect(find.text('Étape 3 sur 3'), findsOneWidget);

      // Step 3: budget, deadline, summary, publish.
      await fillBudgetAndDeadline(tester);
      expect(find.text('Récapitulatif'), findsOneWidget);
      await tapVisible(tester, find.text('Publier la tâche'));

      expect(find.byType(TaskDetailsScreen), findsOneWidget);
      final mine = (await tester.runAsync(
        () => repos.tasks.tasksOwnedBy(SeedData.meId),
      ))!;
      final created = mine.firstWhere((t) => t.title == 'Cours de maths');
      expect(created.category, TaskCategory.tutoring);
      expect(created.mode, WorkMode.inPerson);
      expect(created.city, 'Oran');
      expect(created.budget, 2000);
    });

    testWidgets('a direct request goes to the hired provider only', (
      tester,
    ) async {
      final amina = (await tester.runAsync(
        () => repos.users.getById(SeedData.aminaId),
      ))!;
      await pumpHome(tester, PostTaskScreen(hire: amina));

      expect(find.text('Prestataire sélectionné'), findsOneWidget);
      expect(find.text('Demande directe · Étape 1 sur 3'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppCategoryTile, 'Design'));
      await tester.enterText(
        find.widgetWithText(TextField, 'ex. Cours de maths à Alger'),
        'Affiche du gala',
      );
      await next(tester);
      await tester.enterText(find.byType(TextField).first, 'Format A3.');
      await next(tester);
      await fillBudgetAndDeadline(tester);
      await tapVisible(tester, find.text('Envoyer la demande'));

      final mine = (await tester.runAsync(
        () => repos.tasks.tasksOwnedBy(SeedData.meId),
      ))!;
      final sent = mine.firstWhere((t) => t.title == 'Affiche du gala');
      expect(sent.directRequestToId, SeedData.aminaId);
    });

    testWidgets('editing saves the open task', (tester) async {
      final task = (await tester.runAsync(
        () => repos.tasks.getById(SeedData.taskPosterId),
      ))!;
      await pumpHome(tester, PostTaskScreen(editing: task));

      expect(find.text('Modifier la tâche'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, task.title),
        'Affiche pour le club photo',
      );
      await next(tester);
      await next(tester);
      await tapVisible(tester, find.text('Enregistrer'));

      final saved = (await tester.runAsync(
        () => repos.tasks.getById(SeedData.taskPosterId),
      ))!;
      expect(saved.title, 'Affiche pour le club photo');
    });

    testWidgets('leaving with a draft asks first', (tester) async {
      await pumpHome(tester, const PostTaskScreen());

      await tester.tap(find.widgetWithText(AppCategoryTile, 'Design'));
      await tester.pump();
      tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pumpAndSettle();

      expect(find.text('Abandonner le brouillon ?'), findsOneWidget);
    });
  });

  group('T7 rate', () {
    testWidgets('stars, comment, thank you', (tester) async {
      await pumpHome(tester, const RateScreen(taskId: SeedData.taskLogoId));

      expect(find.text('Comment était la tâche avec Amina ?'), findsOneWidget);
      expect(find.text('Choisissez une note de 1 à 5'), findsOneWidget);
      // Nothing chosen yet: the send button is disabled.
      final send = tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Envoyer mon avis'),
      );
      expect(send.onPressed, isNull);

      await tester.tap(find.byIcon(Icons.star_outline_rounded).at(4));
      await tester.pump();
      expect(find.text('5 / 5 · Excellent'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Très belle affiche.');
      await tapVisible(tester, find.text('Envoyer mon avis'));

      expect(find.text('Merci pour votre avis !'), findsOneWidget);
      // Amina had already reviewed: both reviews are now visible.
      expect(
        find.text(
          'Vous avez tous les deux donné une note : '
          'vos avis sont maintenant visibles.',
        ),
        findsOneWidget,
      );
      final reviewed = (await tester.runAsync(
        () => repos.reviews.hasReviewed(
          taskId: SeedData.taskLogoId,
          authorId: SeedData.meId,
        ),
      ))!;
      expect(reviewed, isTrue);
    });

    testWidgets('Later leaves a review reminder in H5', (tester) async {
      await pumpHome(tester, const RateScreen(taskId: SeedData.taskLogoId));

      await tester.tap(find.text('Plus tard'));
      await tester.pumpAndSettle();

      final notifications = (await tester.runAsync(
        () => repos.notifications.forUser(SeedData.meId),
      ))!;
      expect(notifications.first.type, NotificationType.reviewReminder);
      expect(notifications.first.taskId, SeedData.taskLogoId);
    });
  });
}
