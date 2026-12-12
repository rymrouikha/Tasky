import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/presentation/screens/browse_tasks_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/my_tasks_screen.dart';

/// H3 and T6 on the seed data, signed in as Yacine Benali.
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

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('H3 lists the open tasks of other people, newest first', (
    tester,
  ) async {
    await pumpScreen(tester, const BrowseTasksScreen());

    expect(find.text('Parcourir les tâches'), findsOneWidget);
    expect(find.text('Résultats'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Retoucher 20 photos de mariage'), findsOneWidget);
    expect(find.text('Créer une affiche pour un club'), findsNothing);
    expect(find.text('Refonte visuelle d’un diaporama PDF'), findsNothing);
  });

  testWidgets('H3 searches titles and descriptions', (tester) async {
    await pumpScreen(tester, const BrowseTasksScreen());

    await tester.enterText(find.byType(TextField).first, 'photos');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);
    expect(find.text('Retoucher 20 photos de mariage'), findsOneWidget);
    expect(find.text('Photographier un événement associatif'), findsOneWidget);
  });

  testWidgets('H3 category and city filters', (tester) async {
    await pumpScreen(tester, const BrowseTasksScreen());

    await tapVisible(tester, find.widgetWithText(AppChoiceChip, 'Traduction'));
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Traduire un menu de restaurant'), findsOneWidget);
    expect(find.text('Traduire un contrat de location'), findsOneWidget);

    await tapVisible(tester, find.widgetWithText(AppChoiceChip, 'Toutes'));
    await tester.tap(find.text('Filtres · 0'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sur place'));
    await tester.tap(find.text('Sur place'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Oran'));
    await tester.tap(find.text('Oran'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Afficher 1 mission'));
    await tester.tap(find.text('Afficher 1 mission'));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('Photographier un événement associatif'), findsOneWidget);
    expect(find.text('Retoucher 20 photos de mariage'), findsNothing);
  });

  testWidgets('T6 client tabs follow the task status', (tester) async {
    await pumpScreen(tester, const Scaffold(body: MyTasksScreen()));

    expect(find.text('Mes Missions'), findsOneWidget);
    expect(find.text('Créer une affiche pour un club'), findsOneWidget);
    expect(find.text('Traduire un document en français'), findsOneWidget);
    expect(find.text('Soutien en mathématiques'), findsOneWidget);

    await tapVisible(tester, find.text('Attribuées'));
    expect(find.text('Présentation pour le club'), findsOneWidget);
    expect(
      find.text('Flyers pour une journée portes ouvertes'),
      findsOneWidget,
    );

    await tapVisible(tester, find.text('Terminées'));
    expect(find.text('Logo pour une association'), findsOneWidget);

    await tapVisible(tester, find.text('Annulées'));
    expect(find.text('Retoucher cinq portraits'), findsOneWidget);
  });

  testWidgets('T6 provider mode shows applied and assigned missions', (
    tester,
  ) async {
    await pumpScreen(tester, const Scaffold(body: MyTasksScreen()));

    final context = tester.element(find.byType(MyTasksScreen));
    await context.read<SettingsCubit>().setMode(AppMode.provider);
    await tester.pumpAndSettle();

    expect(find.text('Candidatures'), findsOneWidget);
    expect(find.text('Traduire un menu de restaurant'), findsOneWidget);
    expect(find.text("Refonte visuelle d'un diaporama PDF"), findsOneWidget);
    expect(find.text('Demande'), findsOneWidget);
    expect(find.text('Non retenue'), findsWidgets);

    await tapVisible(tester, find.text('Attribuées'));
    expect(find.text('Traduire une notice technique'), findsOneWidget);
    expect(find.text('Traduire un résumé en anglais'), findsOneWidget);
    expect(find.text('Traduire un menu de restaurant'), findsNothing);
  });
}
