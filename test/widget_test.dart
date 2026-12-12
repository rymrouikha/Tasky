import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/features/home/presentation/screens/home_shell.dart';

/// Root smoke tests for [TaskyApp]: signed in by default, it opens the home
/// shell, in French or English (LTR) and Arabic (RTL).
void main() {
  Future<void> pumpApp(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TaskyApp(locale: locale));
    await tester.pumpAndSettle();
  }

  testWidgets('TaskyApp opens the home in French (LTR)', (tester) async {
    await pumpApp(tester, const Locale('fr'));

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    final context = tester.element(find.byType(HomeShell));
    expect(Directionality.of(context), TextDirection.ltr);
  });

  testWidgets('TaskyApp opens the home in English (LTR)', (tester) async {
    await pumpApp(tester, const Locale('en'));

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    final context = tester.element(find.byType(HomeShell));
    expect(Directionality.of(context), TextDirection.ltr);
  });

  testWidgets('TaskyApp opens the home in Arabic (RTL)', (tester) async {
    await pumpApp(tester, const Locale('ar'));

    expect(find.byType(HomeShell), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    final context = tester.element(find.byType(HomeShell));
    expect(Directionality.of(context), TextDirection.rtl);
  });
}
