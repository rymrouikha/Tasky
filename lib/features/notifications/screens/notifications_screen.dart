import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/applications/screens/applications_screen.dart';
import 'package:tasky/features/messages/screens/chat_screen.dart';
import 'package:tasky/features/notifications/bloc/notifications_cubit.dart';
import 'package:tasky/features/notifications/widgets/notification_tile.dart';
import 'package:tasky/features/tasks/screens/rate_screen.dart';
import 'package:tasky/features/tasks/screens/task_details_launcher.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// H5 "Notifications": today and earlier, unread first-class.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = context.read<AppRepositories>();
    return BlocProvider(
      create: (_) => NotificationsCubit(
        repos.notifications,
        userId: repos.auth.currentUser!.id,
      )..load(),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  bool _isToday(DateTime date, DateTime now) =>
      date.year == now.year && date.month == now.month && date.day == now.day;

  Future<void> _open(BuildContext context, AppNotification notification) async {
    final cubit = context.read<NotificationsCubit>();
    await cubit.markRead(notification);
    if (!context.mounted) return;

    final taskId = notification.taskId;
    if (taskId == null) return;

    final Widget screen = switch (notification.type) {
      NotificationType.newApplication ||
      NotificationType.unansweredApplications => ApplicationsScreen(
        taskId: taskId,
      ),
      NotificationType.applicationAccepted ||
      NotificationType.directRequestAccepted => ChatScreen(taskId: taskId),
      NotificationType.reviewReminder => RateScreen(taskId: taskId),
      _ => buildTaskDetailsScreen(taskId),
    };
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<NotificationsCubit, NotificationsState>(
      listenWhen: (previous, current) =>
          current.failureCount > previous.failureCount,
      listener: (context, state) {
        if (state.failureCount > 0) {
          AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<NotificationsCubit>();
        final now = DateTime.now();
        final today = state.notifications
            .where((n) => _isToday(n.createdAt, now))
            .toList();
        final earlier = state.notifications
            .where((n) => !_isToday(n.createdAt, now))
            .toList();

        return Scaffold(
          appBar: AppAppBar(title: l10n.notificationsTitle),
          body: switch (state.status) {
            NotificationsStatus.failed => AppErrorState(
              title: l10n.commonErrorTitle,
              message: l10n.commonErrorMessage,
              retryLabel: l10n.commonRetry,
              onRetry: cubit.load,
            ),
            NotificationsStatus.loading => const AppSkeletonList(count: 4),
            NotificationsStatus.loaded when state.notifications.isEmpty =>
              AppEmptyState(
                icon: Icons.notifications_none_rounded,
                title: l10n.notificationsEmptyTitle,
                message: l10n.notificationsEmptyMessage,
              ),
            NotificationsStatus.loaded => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                padding: const EdgeInsets.all(AppDimensions.screenPadding),
                children: [
                  if (state.unreadCount > 0) ...[
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppTextButton(
                        label: l10n.notificationsMarkAllRead,
                        onPressed: cubit.markAllRead,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingS),
                  ],
                  if (today.isNotEmpty) ...[
                    _SectionLabel(l10n.notificationsToday),
                    const SizedBox(height: AppDimensions.spacingS),
                    for (final notification in today) ...[
                      NotificationTile(
                        notification: notification,
                        onTap: () => _open(context, notification),
                      ),
                      const SizedBox(height: AppDimensions.spacingM),
                    ],
                  ],
                  if (earlier.isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spacingS),
                    _SectionLabel(l10n.notificationsEarlier),
                    const SizedBox(height: AppDimensions.spacingS),
                    for (final notification in earlier) ...[
                      NotificationTile(
                        notification: notification,
                        onTap: () => _open(context, notification),
                      ),
                      const SizedBox(height: AppDimensions.spacingM),
                    ],
                  ],
                ],
              ),
            ),
          },
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.labelS.copyWith(
        color: AppColors.ink500,
        letterSpacing: 0.5,
      ),
    );
  }
}
