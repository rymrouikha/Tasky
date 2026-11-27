import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_button.dart';

/// Section title row (H1 "Catégories", "Trouver un prestataire",
/// "Missions actives"; P1 "Portfolio", "Avis"; H4 "Résultats").
///
/// Title is title-m. Optional caption subtitle, optional green status dot,
/// and a trailing slot that is either an action link ("Voir tout ›") or a
/// plain [trailingText] ("3", "2 / 6", "Toutes les spécialités").
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.trailingText,
    this.showStatusDot = false,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? trailingText;

  /// Small green dot after the title ("Missions actives ●").
  final bool showStatusDot;

  @override
  Widget build(BuildContext context) {
    Widget? trailing;
    if (actionLabel != null) {
      trailing = AppTextButton(
        label: actionLabel!,
        onPressed: onAction,
        color: AppColors.ink600,
        style: AppTextStyles.labelS,
        showChevron: true,
      );
    } else if (trailingText != null) {
      trailing = Text(
        trailingText!,
        style: AppTextStyles.captionM.copyWith(color: AppColors.ink600),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(child: Text(title, style: AppTextStyles.titleM)),
                  if (showStatusDot) ...[
                    const SizedBox(width: AppDimensions.spacingS),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
              if (subtitle != null)
                Text(subtitle!, style: AppTextStyles.captionM),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppDimensions.spacingS),
          trailing,
        ],
      ],
    );
  }
}
