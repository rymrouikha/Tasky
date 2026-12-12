import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:tasky/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:tasky/features/safety/presentation/screens/blocked_users_screen.dart';
import 'package:tasky/features/safety/presentation/widgets/block_dialog.dart';
import 'package:tasky/features/safety/presentation/widgets/report_sheet.dart';

/// H5, S1, S2 and P6 on the seed data, signed in as Yacine Benali.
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

  testWidgets('H5 groups notifications and marks them all read', (
    tester,
  ) async {
    await pumpScreen(tester, const NotificationsScreen());

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text("AUJOURD'HUI"), findsOneWidget);
    expect(find.text('PLUS TÔT'), findsOneWidget);
    expect(find.byType(NotificationTile), findsWidgets);
    final all = await tester.runAsync(
      () => repos.notifications.forUser(SeedData.meId),
    );
    expect(all, hasLength(7));

    await tester.tap(find.byTooltip('Tout marquer comme lu'));
    await tester.pumpAndSettle();

    final unread = await tester.runAsync(
      () => repos.notifications.unreadCount(SeedData.meId),
    );
    expect(unread, 0);
  });

  testWidgets('H5 opens the applications of a new-application notification', (
    tester,
  ) async {
    await pumpScreen(tester, const NotificationsScreen());

    await tester.tap(find.textContaining('a postulé'));
    await tester.pumpAndSettle();

    expect(find.text('Créer une affiche pour un club'), findsWidgets);
    expect(find.text('Amina Belkacem'), findsOneWidget);
  });

  testWidgets('S1 sends a report with a reason', (tester) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: AppButton(
              label: 'Ouvrir',
              onPressed: () => showReportSheet(
                context,
                targetType: ReportTarget.user,
                targetId: SeedData.aminaId,
                targetName: 'Amina Belkacem',
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    expect(find.text('Signaler Amina Belkacem'), findsOneWidget);

    await tester.tap(find.text('Arnaque ou fraude'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Envoyer le signalement'));
    await tester.pumpAndSettle();

    expect(find.text('Signalement envoyé. Merci.'), findsOneWidget);
  });

  testWidgets('S2 blocks a user, and P6 unblocks them', (tester) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: AppButton(
              label: 'Bloquer',
              onPressed: () async {
                final user = await repos.users.getById(SeedData.aminaId);
                if (!context.mounted) return;
                await showBlockDialog(context, user: user);
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Bloquer').first);
    await tester.pumpAndSettle();
    expect(find.text('Bloquer Amina Belkacem ?'), findsOneWidget);
    await tester.tap(find.text('Bloquer').last);
    await tester.pumpAndSettle();

    expect(find.text('Amina Belkacem est bloqué.'), findsOneWidget);
    final blocked = await tester.runAsync(
      () => repos.safety.blockedUsers(SeedData.meId),
    );
    expect(blocked!.map((u) => u.id), contains(SeedData.aminaId));

    await pumpScreen(tester, const BlockedUsersScreen());
    expect(find.text('Amina Belkacem'), findsOneWidget);
    await tester.tap(find.text('Débloquer'));
    await tester.pumpAndSettle();

    expect(find.text('Aucun utilisateur bloqué'), findsOneWidget);
    final after = await tester.runAsync(
      () => repos.safety.blockedUsers(SeedData.meId),
    );
    expect(after, isEmpty);
  });
}
