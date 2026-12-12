import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/applications/presentation/screens/applications_screen.dart';
import 'package:tasky/features/home/presentation/screens/client_home_screen.dart';
import 'package:tasky/features/home/presentation/screens/home_shell.dart';
import 'package:tasky/features/home/presentation/screens/provider_home_screen.dart';
import 'package:tasky/features/messages/presentation/screens/messages_screen.dart';
import 'package:tasky/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:tasky/features/profile/presentation/screens/my_profile_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/browse_tasks_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/my_tasks_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/post_task_screen.dart';

/// Shell, H1 and H2 on the seed data, signed in as Yacine Benali.
/// As a client he has 3 open and 2 assigned tasks; as a provider he has one
/// task in progress and one direct request from Karim Hadj.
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

  testWidgets('client mode shows H1 with my active tasks', (tester) async {
    await pumpShell(tester);

    expect(find.byType(ClientHomeScreen), findsOneWidget);
    expect(
      find.text("Que souhaitez-vous déléguer aujourd'hui ?"),
      findsOneWidget,
    );
    // 3 open + 2 assigned tasks; the home shows the 3 newest.
    expect(find.text('Voir tout (5)'), findsOneWidget);
    expect(
      find.text('Consulter').evaluate().length +
          find.text('Suivre').evaluate().length,
      3,
    );
  });

  testWidgets('the switch moves to H2 and remembers the mode', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Prestataire'));
    await tester.pumpAndSettle();

    expect(find.byType(ProviderHomeScreen), findsOneWidget);
    expect(repos.settings.current.mode, AppMode.provider);
    expect(
      find.text('Trouvez des missions adaptées à vos compétences'),
      findsOneWidget,
    );
    // Karim's direct request.
    expect(find.text("Refonte visuelle d'un diaporama PDF"), findsOneWidget);
    // The seed profile has no portfolio yet: 75 % complete.
    expect(find.text('Complétez votre profil'), findsOneWidget);
    expect(find.text('75 %'), findsOneWidget);
  });

  testWidgets('ignoring a direct request declines it', (tester) async {
    await repos.settings.save(
      repos.settings.current.copyWith(mode: AppMode.provider),
    );
    await pumpShell(tester);

    await tapVisible(tester, find.text('Ignorer'));
    expect(find.text('Ignorer cette demande ?'), findsOneWidget);
    await tester.tap(find.text('Ignorer').last); // the dialog button
    await tester.pumpAndSettle();

    expect(find.text('Demande ignorée.'), findsOneWidget);
    expect(find.text("Refonte visuelle d'un diaporama PDF"), findsNothing);
  });

  testWidgets('a category opens Post a task with it preselected', (
    tester,
  ) async {
    await pumpShell(tester);

    await tapVisible(tester, find.widgetWithText(AppCategoryTile, 'Tutorat'));
    expect(find.byType(PostTaskScreen), findsOneWidget);
    expect(find.textContaining('1 sur 3'), findsOneWidget);
    expect(find.byType(AppCategoryTile), findsWidgets);
  });

  testWidgets('tabs: Profil is P1, Mes Missions is T6, Messages is M1', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.byType(MyProfileScreen), findsOneWidget);

    await tester.tap(find.text('Mes Missions'));
    await tester.pumpAndSettle();
    expect(find.byType(MyTasksScreen), findsOneWidget);

    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    expect(find.byType(MessagesScreen), findsOneWidget);
  });

  testWidgets('the bell opens H5 notifications', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Notifications'), findsWidgets);
  });

  testWidgets('H2 browse opens H3', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Prestataire'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.textContaining('Parcourir les missions'));

    expect(find.byType(BrowseTasksScreen), findsOneWidget);
    expect(find.text('Parcourir les tâches'), findsWidgets);
  });

  testWidgets('H2 category chip opens H3 already filtered', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Prestataire'));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.widgetWithText(AppChoiceChip, 'Design'));

    expect(find.byType(BrowseTasksScreen), findsOneWidget);
    expect(find.text('Filtres · 1'), findsOneWidget);
    expect(find.text('Bannière pour un événement étudiant'), findsOneWidget);
  });

  testWidgets('H2 search opens H3 with the query', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Prestataire'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'contrat');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.byType(BrowseTasksScreen), findsOneWidget);
    expect(find.text('Traduire un contrat de location'), findsOneWidget);
  });

  testWidgets('H1 task details has its applications action wired', (
    tester,
  ) async {
    await pumpShell(tester);

    await tapVisible(tester, find.text('Consulter').first);
    expect(find.text('Détails de la mission'), findsOneWidget);

    await tapVisible(tester, find.textContaining('Voir les candidatures'));
    expect(find.byType(ApplicationsScreen), findsOneWidget);
  });
}
