import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_avatar.dart';
import 'package:tasky/core/widgets/app_card.dart';
import 'package:tasky/core/widgets/app_rating.dart';

/// One received review (Figma P1 / P2 "Avis").
///
/// ```
/// Elena R.                       12 octobre 2024
/// ★★★★★
/// Optimisation de la vitesse Shopify
/// « Travail exceptionnel ! Le temps de chargement… »
/// ```
///
/// Every text is passed in already formatted and translated: [dateLabel]
/// comes from `AppFormat.longDate`, [subtitle] is usually `Review.taskTitle`,
/// and [comment] is already quoted if the screen wants quotes. An empty
/// [comment] hides the comment. [authorAvatar] is optional (not drawn in
/// Figma).
class AppReviewCard extends StatelessWidget {
  const AppReviewCard({
    super.key,
    required this.authorName,
    required this.rating,
    this.authorAvatar,
    this.subtitle,
    this.dateLabel,
    this.comment = '',
    this.onAuthorTap,
  });

  final String authorName;

  /// Whole stars, 1 to 5.
  final int rating;

  final AppAvatar? authorAvatar;

  /// Task title snapshot, e.g. "Optimisation de la vitesse Shopify".
  final String? subtitle;

  /// Shown at the end of the header row, e.g. "12 octobre 2024".
  final String? dateLabel;

  final String comment;

  /// Opens the author's public profile (P2), when given.
  final VoidCallback? onAuthorTap;

  @override
  Widget build(BuildContext context) {
    Widget name = Text(
      authorName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.label,
    );
    if (onAuthorTap != null) {
      name = InkWell(
        onTap: onAuthorTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusXS),
        child: name,
      );
    }

    return AppCard(
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (authorAvatar != null) ...[
                authorAvatar!,
                const SizedBox(width: AppDimensions.spacingS),
              ],
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: name,
                ),
              ),
              if (dateLabel != null) ...[
                const SizedBox(width: AppDimensions.spacingS),
                Text(
                  dateLabel!,
                  style: AppTextStyles.captionM.copyWith(
                    color: AppColors.ink600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppDimensions.spacingS),
          AppStarRating(rating: rating.toDouble()),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingS),
            Text(subtitle!, style: AppTextStyles.labelS),
          ],
          if (comment.trim().isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Text(
              comment.trim(),
              style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
            ),
          ],
        ],
      ),
    );
  }
}
