import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Sentence and icon of an H5 notification, built from its type.
extension NotificationTypeUi on NotificationType {
  String message(AppNotification notification, AppLocalizations l10n) {
    final actor = notification.actorName ?? l10n.notificationsSomeone;
    final task = notification.taskTitle ?? l10n.notificationsUnknownTask;
    return switch (this) {
      NotificationType.newApplication => l10n.notificationsNewApplication(
        actor,
        task,
      ),
      NotificationType.applicationAccepted =>
        l10n.notificationsApplicationAccepted(task),
      NotificationType.applicationNotSelected =>
        l10n.notificationsApplicationNotSelected(task),
      NotificationType.directRequest => l10n.notificationsDirectRequest(
        actor,
        task,
      ),
      NotificationType.directRequestAccepted =>
        l10n.notificationsDirectRequestAccepted(actor, task),
      NotificationType.taskMarkedDone => l10n.notificationsTaskMarkedDone(
        actor,
        task,
      ),
      NotificationType.taskCancelled => l10n.notificationsTaskCancelled(task),
      NotificationType.reviewReminder => l10n.notificationsReviewReminder(
        actor,
        task,
      ),
      NotificationType.deadlineReminder => l10n.notificationsDeadlineReminder(
        task,
      ),
      NotificationType.unansweredApplications =>
        l10n.notificationsUnansweredApplications(task),
    };
  }

  IconData get icon => switch (this) {
    NotificationType.newApplication => Icons.group_add_outlined,
    NotificationType.applicationAccepted => Icons.check_circle_outline_rounded,
    NotificationType.applicationNotSelected => Icons.cancel_outlined,
    NotificationType.directRequest => Icons.mark_email_unread_outlined,
    NotificationType.directRequestAccepted => Icons.handshake_outlined,
    NotificationType.taskMarkedDone => Icons.task_alt_rounded,
    NotificationType.taskCancelled => Icons.event_busy_outlined,
    NotificationType.reviewReminder => Icons.star_outline_rounded,
    NotificationType.deadlineReminder => Icons.schedule_rounded,
    NotificationType.unansweredApplications => Icons.pending_actions_outlined,
  };

  Color get iconColor => switch (this) {
    NotificationType.applicationAccepted ||
    NotificationType.directRequestAccepted ||
    NotificationType.taskMarkedDone => AppColors.success,
    NotificationType.reviewReminder => AppColors.yellow,
    NotificationType.applicationNotSelected ||
    NotificationType.taskCancelled => AppColors.ink500,
    _ => AppColors.primary700,
  };

  Color get iconBackground => switch (this) {
    NotificationType.applicationAccepted ||
    NotificationType.directRequestAccepted ||
    NotificationType.taskMarkedDone => AppColors.success50,
    NotificationType.reviewReminder => AppColors.yellow.withValues(alpha: 0.15),
    NotificationType.applicationNotSelected ||
    NotificationType.taskCancelled => AppColors.surfaceMuted,
    _ => AppColors.accent50,
  };
}
