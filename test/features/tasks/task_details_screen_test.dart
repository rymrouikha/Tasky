import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_screen.dart';

/// T1 on the seed data, viewed by Yacine Benali (SeedData.meId).
void main() {
  late AppRepositories repos;

  setUp(() {
    repos = AppRepositories.inMemory(signedIn: true, latency: Duration.zero);
  });

  Future<void> pumpTask(WidgetTester tester, String taskId) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(
        repositories: repos,
        locale: const Locale('fr'),
        home: TaskDetailsScreen(taskId: taskId),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<Task> taskById(WidgetTester tester, String id) async =>
      (await tester.runAsync(() => repos.tasks.getById(id)))!;

  testWidgets('owner, open: applications, and closing the task', (
    tester,
  ) async {
    await pumpTask(tester, SeedData.taskPosterId);

    expect(find.text('Détails de la mission'), findsOneWidget);
    expect(find.text('Créer une affiche pour un club'), findsOneWidget);
    expect(find.textContaining('Voir les candidatures'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fermer la mission'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fermer la mission').last); // dialog
    await tester.pumpAndSettle();

    expect(find.text('Mission fermée.'), findsOneWidget);
    expect(find.text('Mission plus disponible'), findsOneWidget);
    expect(
      (await taskById(tester, SeedData.taskPosterId)).status,
      TaskStatus.cancelled,
    );
  });

  testWidgets('owner, assigned: provider card and chat', (tester) async {
    await pumpTask(tester, SeedData.taskSlidesId);

    expect(find.text('Prestataire assigné'), findsOneWidget);
    expect(find.text('Yacine Merabet'), findsOneWidget);
    expect(find.text('Ouvrir le chat'), findsOneWidget);

    await tester.tap(find.text('Ouvrir le chat'));
    await tester.pump();
    expect(find.text('Bientôt disponible.'), findsOneWidget);
  });

  testWidgets('provider, assigned: mark as completed', (tester) async {
    await pumpTask(tester, SeedData.taskNoticeId);

    expect(find.text('Client'), findsOneWidget);
    await tester.tap(find.text('Marquer comme terminée'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marquer comme terminée').last); // dialog
    await tester.pumpAndSettle();

    expect(find.text('Mission marquée comme terminée.'), findsOneWidget);
    expect(find.text('En attente de confirmation'), findsOneWidget);
  });

  testWidgets('provider, direct request: accept', (tester) async {
    await pumpTask(tester, SeedData.taskDirectId);

    await tester.tap(find.text('Accepter'));
    await tester.pumpAndSettle();

    expect(
      find.text('Demande acceptée. La mission vous est attribuée.'),
      findsOneWidget,
    );
    expect(find.text('Marquer comme terminée'), findsOneWidget);
    final task = await taskById(tester, SeedData.taskDirectId);
    expect(task.assignedProviderId, SeedData.meId);
  });

  testWidgets('provider, open task of someone else: apply', (tester) async {
    await pumpTask(tester, SeedData.taskPhotosId);

    expect(find.text('Postuler'), findsOneWidget);
    await tester.tap(find.text('Postuler'));
    await tester.pump();
    expect(find.text('Bientôt disponible.'), findsOneWidget);
  });

  testWidgets('a cancelled task is no longer available', (tester) async {
    await pumpTask(tester, SeedData.taskCancelledId);

    expect(find.text('Mission plus disponible'), findsOneWidget);
  });
}
