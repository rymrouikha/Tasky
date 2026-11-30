import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_avatar.dart';
import 'package:tasky/core/widgets/app_card.dart';
import 'package:tasky/core/widgets/app_rating.dart';

/// One received review (P1, P2 and anywhere else reviews are listed).
///
/// ```
/// (AB)  Amina B.                     il y a 3 j
///       Affiche pour le club
/// ★★★★★
/// Très sérieuse, travail rendu en avance.
/// ```
///
/// Every text is passed in already formatted and translated: [dateLabel]
/// comes from `AppFormat.timeAgo`, [subtitle] is usually `Review.taskTitle`.
/// An empty [comment] hides the comment line (comments are optional).
class AppReviewCard extends StatelessWidget {
  const AppReviewCard({
    super.key,
    required this.authorName,
    required this.authorAvatar,
    required this.rating,
    this.subtitle,
    this.dateLabel,
    this.comment = '',
    this.onAuthorTap,
  });

  final String authorName;

  /// Usually `AppAvatar(initials: user.initials, size: 40)`.
  final AppAvatar authorAvatar;

  /// Whole stars, 1 to 5.
  final int rating;

  /// Task title snapshot, e.g. "Affiche pour le club".
  final String? subtitle;

  /// Relative or absolute date, shown at the end of the header row.
  final String? dateLabel;

  final String comment;

  /// Opens the author's public profile (P2), when given.
  final VoidCallback? onAuthorTap;

  @override
  Widget build(BuildContext context) {
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        authorAvatar,
        const SizedBox(width: AppDimensions.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                authorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.label,
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionM,
                ),
              ],
            ],
          ),
        ),
        if (dateLabel != null) ...[
          const SizedBox(width: AppDimensions.spacingS),
          Text(dateLabel!, style: AppTextStyles.captionM),
        ],
      ],
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onAuthorTap != null)
            InkWell(
              onTap: onAuthorTap,
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              child: header,
            )
          else
            header,
          const SizedBox(height: AppDimensions.spacingM),
          AppStarRating(rating: rating.toDouble()),
          if (comment.trim().isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingS),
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
