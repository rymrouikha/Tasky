import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Visual style of an [AppTag].
enum AppTagStyle {
  /// Small square skill tag: background fill, 1px line border, radius 4,
  /// 10px ink-600 text (H1 provider card).
  skill,

  /// Larger skill tag: surface-muted fill, radius 8, 12–14px ink-600 text
  /// (H4 results, P1 "Compétences").
  skillLarge,

  /// Info pill with optional leading icon: surface-muted fill, fully
  /// rounded, 12px SemiBold ink text (T1b "Photo & Vidéo", "Sur place").
  info,
}

/// Non-interactive label tag.
class AppTag extends StatelessWidget {
  const AppTag({
    super.key,
    required this.label,
    this.style = AppTagStyle.skill,
    this.icon,
  });

  final String label;
  final AppTagStyle style;

  /// Leading icon; used with [AppTagStyle.info].
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    switch (style) {
      case AppTagStyle.skill:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppDimensions.radiusXS),
            border: Border.all(color: AppColors.line),
          ),
          child: Text(
            label,
            style: AppTextStyles.micro.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.ink600,
            ),
          ),
        );
      case AppTagStyle.skillLarge:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelS.copyWith(color: AppColors.ink600),
          ),
        );
      case AppTagStyle.info:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: AppColors.ink),
                const SizedBox(width: 6),
              ],
              Text(label, style: AppTextStyles.labelS),
            ],
          ),
        );
    }
  }
}
