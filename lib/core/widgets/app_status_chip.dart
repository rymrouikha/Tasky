import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Lifecycle status of a task, as shown in the T6 tabs.
enum AppTaskStatus {
  /// "Ouverte" — accent-50 / accent-700 (Figma).
  open,

  /// "Attribuée" / "Assignée" — primary-50 / primary-700 (Figma).
  assigned,

  /// "Terminée" — success-50 / success. Not drawn in Figma; agreed default.
  completed,

  /// "Annulée" — surface-muted / ink-500. Not drawn in Figma; agreed default.
  cancelled,
}

/// Status pill (H1, T1b, T4, T6, M2): padding 10×4, 12px SemiBold,
/// fully rounded. The label is passed in so it can be localized.
class AppStatusChip extends StatelessWidget {
  const AppStatusChip({super.key, required this.status, required this.label});

  final AppTaskStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      AppTaskStatus.open => (AppColors.accent50, AppColors.accent700),
      AppTaskStatus.assigned => (AppColors.primary50, AppColors.primary700),
      AppTaskStatus.completed => (AppColors.success50, AppColors.success),
      AppTaskStatus.cancelled => (AppColors.surfaceMuted, AppColors.ink500),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: AppTextStyles.labelS.copyWith(color: fg)),
    );
  }
}
