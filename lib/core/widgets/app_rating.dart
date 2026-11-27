import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_text_styles.dart';

/// Compact rating: one yellow star, the value (12px SemiBold ink) and an
/// optional count label in ink-500 ("★ 4.88 (38 avis)").
///
/// Used on H1, H4, T1b and P1. The caller formats [value] and [countLabel]
/// so decimals and wording follow the locale ("4,95", "(62)", "(38 avis)").
class AppRating extends StatelessWidget {
  const AppRating({
    super.key,
    required this.value,
    this.countLabel,
    this.starSize = 14,
  });

  final String value;
  final String? countLabel;
  final double starSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: starSize, color: AppColors.yellow),
        const SizedBox(width: 4),
        Text(value, style: AppTextStyles.labelS),
        if (countLabel != null) ...[
          const SizedBox(width: 4),
          Text(countLabel!, style: AppTextStyles.captionM),
        ],
      ],
    );
  }
}

/// Row of five stars.
///
/// - Display (P1 review card): pass [rating] only; filled stars in yellow.
/// - Input (T7 "Comment était la tâche ?"): pass [onChanged]; outline stars
///   in ink-500 become filled yellow up to the tapped star.
class AppStarRating extends StatelessWidget {
  const AppStarRating({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 14,
    this.spacing = 2,
    this.semanticLabelBuilder,
  });

  /// Current rating, 0–5. Fractions are rounded for display.
  final double rating;

  /// Makes the stars tappable; called with 1–5.
  final ValueChanged<int>? onChanged;

  /// 14 for display rows, ~40 for the T7 input.
  final double size;
  final double spacing;

  /// Accessibility label per star, e.g. `(i) => '$i sur 5'`.
  final String Function(int star)? semanticLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final filledCount = rating.round();
    final interactive = onChanged != null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++) ...[
          if (i > 1) SizedBox(width: spacing),
          _star(i, i <= filledCount, interactive),
        ],
      ],
    );
  }

  Widget _star(int index, bool filled, bool interactive) {
    final icon = Icon(
      filled ? Icons.star_rounded : Icons.star_outline_rounded,
      size: size,
      color: filled ? AppColors.yellow : AppColors.ink500,
    );
    if (!interactive) return icon;
    return Semantics(
      button: true,
      selected: filled,
      label: semanticLabelBuilder?.call(index),
      child: InkResponse(
        onTap: () => onChanged!(index),
        radius: size * 0.7,
        child: icon,
      ),
    );
  }
}
