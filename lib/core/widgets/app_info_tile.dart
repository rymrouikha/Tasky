import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_card.dart';

/// Label + value tile.
///
/// - [Axis.vertical] (T1b Budget / Échéance / Lieu, P1 Note / Tâches / Avis):
///   optional 32px accent-50 icon circle on top, caption label, 14px
///   SemiBold value, optional caption sub-line. Padding 12.
/// - [Axis.horizontal] (H1 "Missions actives 2", "Candidatures 5"):
///   40px background-coloured icon box on the start side, caption label,
///   18px SemiBold value, optional [valueTrailing] (e.g. a "Nouvelles" pill).
///
/// Lay several out with `Expanded` inside a `Row` and `IntrinsicHeight` to
/// get equal heights.
class AppInfoTile extends StatelessWidget {
  const AppInfoTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconBackground,
    this.subtitle,
    this.valueTrailing,
    this.axis = Axis.vertical,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;

  /// Defaults to accent-50 (vertical) or background (horizontal).
  final Color? iconBackground;
  final String? subtitle;
  final Widget? valueTrailing;
  final Axis axis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final vertical = axis == Axis.vertical;

    final iconBox = icon == null
        ? null
        : Container(
            width: vertical ? 32 : 40,
            height: vertical ? 32 : 40,
            decoration: BoxDecoration(
              color:
                  iconBackground ??
                  (vertical ? AppColors.accent50 : AppColors.background),
              borderRadius: vertical
                  ? BorderRadius.circular(AppDimensions.radiusFull)
                  : BorderRadius.circular(AppDimensions.radiusS),
            ),
            child: Icon(
              icon,
              size: 18,
              color: vertical ? AppColors.accent700 : AppColors.ink,
            ),
          );

    final valueStyle = vertical
        ? AppTextStyles.label.copyWith(height: 20 / 14)
        : AppTextStyles.titleM;

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.captionM),
        const SizedBox(height: 2),
        // Wrap: on a narrow tile the trailing pill goes under the value
        // instead of overflowing.
        Wrap(
          spacing: 6,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(value, style: valueStyle),
            ?valueTrailing,
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: AppTextStyles.captionM),
        ],
      ],
    );

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(vertical ? AppDimensions.spacingM : 13),
      child: vertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (iconBox != null) ...[
                  iconBox,
                  const SizedBox(height: AppDimensions.spacingS),
                ],
                texts,
              ],
            )
          : Row(
              children: [
                if (iconBox != null) ...[iconBox, const SizedBox(width: 10)],
                Expanded(child: texts),
              ],
            ),
    );
  }
}
