import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/messages/presentation/screens/chat_screen.dart';
import 'package:tasky/features/messages/presentation/screens/messages_screen.dart';

/// M1 and M2 on the seed data, signed in as Yacine Benali.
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

  testWidgets('M1 lists the conversations and opens M2', (tester) async {
    await pumpScreen(tester, const Scaffold(body: MessagesScreen()));

    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Yacine Merabet'), findsOneWidget);
    expect(find.text('Présentation pour le club'), findsOneWidget);

    await tester.tap(find.text('Présentation pour le club'));
    await tester.pumpAndSettle();

    expect(find.text('Yacine Merabet'), findsOneWidget);
    expect(
      find.text('Bonjour ! Pouvez-vous commencer par le plan ?'),
      findsOneWidget,
    );
    expect(find.text('Voir la mission'), findsOneWidget);
  });

  testWidgets('M2 sends a message into the live thread', (tester) async {
    await pumpScreen(tester, const ChatScreen(taskId: SeedData.taskSlidesId));

    await tester.enterText(
      find.byType(TextField),
      'Merci, je vous envoie la version finale demain.',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(
      find.text('Merci, je vous envoie la version finale demain.'),
      findsOneWidget,
    );

    final messages = await tester.runAsync(
      () => repos.messages.watchMessages(SeedData.taskSlidesId).first,
    );
    expect(messages!.any((m) => m.text.contains('version finale')), isTrue);
  });

  testWidgets('M2 closes the input when the task is completed', (tester) async {
    await pumpScreen(tester, const ChatScreen(taskId: SeedData.taskLogoId));

    expect(
      find.text(
        'Cette conversation est fermée : la mission est terminée ou annulée.',
      ),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
  });
}
