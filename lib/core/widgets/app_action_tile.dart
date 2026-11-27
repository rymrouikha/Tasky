import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_card.dart';

/// Tappable card row: 32px accent-50 icon circle, label-m title, optional
/// body subtitle, trailing chevron.
///
/// T1b "5 candidatures reçues ›", P1 "Faire vérifier mon profil ›".
class AppActionTile extends StatelessWidget {
  const AppActionTile({
    super.key,
    required this.title,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.titleColor = AppColors.ink,
  });

  final String title;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? subtitle;

  /// P1 uses primary-700 for the "Faire vérifier mon profil" link.
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingL,
        vertical: AppDimensions.spacingM,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.accent50,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: AppColors.accent700),
            ),
            const SizedBox(width: AppDimensions.spacingM),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTextStyles.label.copyWith(
                    height: 20 / 14,
                    color: titleColor,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.ink600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingS),
          const Icon(
            Icons.chevron_right_rounded,
            size: AppDimensions.iconM,
            color: AppColors.ink,
          ),
        ],
      ),
    );
  }
}
