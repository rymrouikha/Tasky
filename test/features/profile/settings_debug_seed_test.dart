import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/features/profile/screens/settings_screen.dart';

import '../../data/test_support.dart';

/// The debug-only "seed Firestore" button at the bottom of P5. Hidden on the
/// in-memory backend (the test default); forced on here with a fake seed.
void main() {
  const label = 'Remplir Firestore avec les données de démo (debug)';

  Future<void> pumpSettings(WidgetTester tester, SettingsScreen screen) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TaskyApp(
        locale: const Locale('fr'),
        repositories: buildRepos(),
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSeed(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text(label),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('hidden unless the backend is Firebase in debug', (tester) async {
    await pumpSettings(tester, const SettingsScreen());
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pumpAndSettle();

    expect(find.text(label), findsNothing);
  });

  testWidgets('runs the seed and reports it', (tester) async {
    var calls = 0;
    await pumpSettings(
      tester,
      SettingsScreen(
        showDebugSeed: true,
        onDebugSeed: () async {
          calls++;
          return calls == 1;
        },
      ),
    );

    await tapSeed(tester);
    expect(calls, 1);
    expect(
      find.text('Données de démo envoyées vers Firestore.'),
      findsOneWidget,
    );

    // The floating snackbar covers the last row: dismiss it first.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();

    await tapSeed(tester);
    expect(calls, 2);
    expect(
      find.text('Firestore contient déjà les données de démo.'),
      findsOneWidget,
    );
  });
}
