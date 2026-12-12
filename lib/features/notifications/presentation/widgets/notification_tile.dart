import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/notifications/presentation/widgets/notification_text.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// One row of H5.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final type = notification.type;

    return AppCard(
      onTap: onTap,
      radius: AppDimensions.radiusL,
      color: notification.isRead ? AppColors.surface : AppColors.accent50,
      borderColor: notification.isRead
          ? AppColors.line
          : AppColors.accent.withValues(alpha: 0.35),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: type.iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(type.icon, size: 19, color: type.iconColor),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.message(notification, l10n),
                  style: AppTextStyles.bodyM.copyWith(
                    color: AppColors.ink,
                    fontWeight: notification.isRead
                        ? FontWeight.w400
                        : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fmt.timeAgo(notification.createdAt),
                  style: AppTextStyles.captionM,
                ),
              ],
            ),
          ),
          if (!notification.isRead) ...[
            const SizedBox(width: AppDimensions.spacingS),
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
