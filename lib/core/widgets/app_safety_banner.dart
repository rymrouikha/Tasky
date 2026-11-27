import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Cyan information banner with a shield icon (T1b and M2 "Conseil de
/// sécurité", A1 "Simple et sécurisé", T7 review notice).
///
/// accent-50 fill, 1px accent-700 @ 20% border, radius 16, padding 12,
/// optional title in label-m accent-700, body-m ink-600 message.
class AppSafetyBanner extends StatelessWidget {
  const AppSafetyBanner({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.shield_outlined,
  });

  final String message;
  final String? title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      decoration: BoxDecoration(
        color: AppColors.accent50,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.accent700.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(
            dimension: 24,
            child: Icon(
              icon,
              size: AppDimensions.iconM,
              color: AppColors.accent700,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.accent700,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
