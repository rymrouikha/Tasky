import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/applications/screens/applications_screen.dart';
import 'package:tasky/features/applications/widgets/apply_sheet.dart';
import 'package:tasky/features/home/screens/home_shell.dart';
import 'package:tasky/features/messages/screens/chat_screen.dart';
import 'package:tasky/features/messages/screens/messages_screen.dart';
import 'package:tasky/features/messages/widgets/contact_links_sheet.dart';
import 'package:tasky/features/notifications/screens/notifications_screen.dart';
import 'package:tasky/features/safety/screens/blocked_users_screen.dart';
import 'package:tasky/features/safety/widgets/block_dialog.dart';
import 'package:tasky/features/safety/widgets/report_sheet.dart';
import 'package:tasky/features/tasks/screens/browse_tasks_screen.dart';
import 'package:tasky/features/tasks/screens/my_tasks_screen.dart';
import 'package:tasky/features/tasks/screens/task_details_launcher.dart';

/// Dev gallery for Maissa's screens (H3, H5, T2, T4, T6, M1, M2, M3, S1, S2,
/// P6). It leaves the finished H1/H2 screens untouched.
///
///   flutter run -t lib/dev/maissa_main.dart
///
/// Every screen is reachable from here, using the seed user Yacine Benali.
void main() {
  runApp(const TaskyApp(home: MaissaGalleryScreen()));
}

class MaissaGalleryScreen extends StatelessWidget {
  const MaissaGalleryScreen({super.key});

  Future<void> _apply(BuildContext context) async {
    final repos = context.read<AppRepositories>();
    final task = await repos.tasks.getById(SeedData.taskPhotosId);
    if (!context.mounted) return;
    await showApplySheet(context, task: task);
  }

  Future<void> _reportTask(BuildContext context) {
    return showReportSheet(
      context,
      targetType: ReportTarget.task,
      targetId: SeedData.taskPhotosId,
      targetName: 'Retoucher 20 photos de mariage',
    );
  }

  Future<void> _reportUser(BuildContext context) {
    return showReportSheet(
      context,
      targetType: ReportTarget.user,
      targetId: SeedData.aminaId,
      targetName: 'Amina Belkacem',
    );
  }

  Future<void> _blockUser(BuildContext context) async {
    final user = await context.read<AppRepositories>().users.getById(
      SeedData.aminaId,
    );
    if (!context.mounted) return;
    await showBlockDialog(context, user: user);
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppDimensions.spacingS);

    return Scaffold(
      appBar: AppAppBar(
        title: 'Tasky · Maissa',
        subtitle: 'H3 · H5 · T2 · T4 · T6 · M1 · M2 · M3 · S1 · S2 · P6',
        showBack: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenPadding),
        children: [
          AppActionTile(
            icon: Icons.search_rounded,
            title: 'H3 · Parcourir les tâches',
            onTap: () => _push(context, const BrowseTasksScreen()),
          ),
          gap,
          AppActionTile(
            icon: Icons.notifications_none_rounded,
            title: 'H5 · Notifications',
            onTap: () => _push(context, const NotificationsScreen()),
          ),
          gap,
          AppActionTile(
            icon: Icons.assignment_outlined,
            title: 'T6 · Mes Missions',
            onTap: () => _push(context, const Scaffold(body: MyTasksScreen())),
          ),
          gap,
          AppActionTile(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'M1 · Messages',
            onTap: () => _push(context, const Scaffold(body: MessagesScreen())),
          ),
          gap,
          AppActionTile(
            icon: Icons.group_outlined,
            title: 'T4 · Candidatures (mission « affiche »)',
            onTap: () => _push(
              context,
              const ApplicationsScreen(taskId: SeedData.taskPosterId),
            ),
          ),
          gap,
          AppActionTile(
            icon: Icons.chat_outlined,
            title: 'M2 · Chat (mission « présentation »)',
            onTap: () =>
                _push(context, const ChatScreen(taskId: SeedData.taskSlidesId)),
          ),
          gap,
          AppActionTile(
            icon: Icons.contact_phone_outlined,
            title: 'M3 · Coordonnées (mission « présentation »)',
            onTap: () => showContactLinksSheet(
              context,
              taskId: SeedData.taskSlidesId,
              name: 'Yacine Merabet',
            ),
          ),
          gap,
          AppActionTile(
            icon: Icons.send_outlined,
            title: 'T2 · Postuler (mission « retouche photos »)',
            onTap: () => _apply(context),
          ),
          gap,
          AppActionTile(
            icon: Icons.flag_outlined,
            title: 'S1 · Signaler une mission',
            onTap: () => _reportTask(context),
          ),
          gap,
          AppActionTile(
            icon: Icons.person_off_outlined,
            title: 'S1 · Signaler Amina',
            onTap: () => _reportUser(context),
          ),
          gap,
          AppActionTile(
            icon: Icons.block_rounded,
            title: 'S2 · Bloquer Amina',
            onTap: () => _blockUser(context),
          ),
          gap,
          AppActionTile(
            icon: Icons.block_rounded,
            title: 'P6 · Utilisateurs bloqués',
            onTap: () => _push(context, const BlockedUsersScreen()),
          ),
          gap,
          AppActionTile(
            icon: Icons.assignment_turned_in_outlined,
            title: 'T1 · Détails (mission « affiche »)',
            onTap: () =>
                _push(context, buildTaskDetailsScreen(SeedData.taskPosterId)),
          ),
          gap,
          AppActionTile(
            icon: Icons.dashboard_outlined,
            title: 'Shell · Mes Missions + Messages dans les onglets',
            onTap: () => _push(
              context,
              const HomeShell(
                myTasksTab: MyTasksScreen(),
                messagesTab: MessagesScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
