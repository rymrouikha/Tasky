import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';

/// Root smoke tests for [TaskyApp].
///
/// Feature-specific unit tests (starting with the T1 task action-bar logic
/// under `test/features/tasks/`) should be added alongside each feature.
void main() {
  testWidgets('TaskyApp renders French (LTR) localization', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskyApp(locale: Locale('fr')));
    await tester.pumpAndSettle();

    expect(find.text('Tasky'), findsOneWidget);
    expect(find.text("L'aide locale, à une tâche près"), findsOneWidget);

    final BuildContext context = tester.element(find.byType(Scaffold));
    expect(Directionality.of(context), TextDirection.ltr);
  });

  testWidgets('TaskyApp renders Arabic (RTL) localization', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TaskyApp(locale: Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text('Tasky'), findsOneWidget);
    expect(find.text('مساعدة محلية، على بُعد مهمة واحدة'), findsOneWidget);

    final BuildContext context = tester.element(find.byType(Scaffold));
    expect(Directionality.of(context), TextDirection.rtl);
  });
}
