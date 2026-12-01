import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_avatar.dart';
import 'package:tasky/core/widgets/app_button.dart';
import 'package:tasky/core/widgets/app_card.dart';
import 'package:tasky/core/widgets/app_rating.dart';
import 'package:tasky/core/widgets/app_tag.dart';

enum _ProviderCardLayout { compact, list, applicant }

/// Provider / applicant summary card.
///
/// - [ProviderCard.compact] — H1 "Trouver un prestataire" carousel
///   (240px wide): 40px avatar with online dot, verification badge on the
///   end side, name, subtitle, small skill tags, then rating and a
///   "Voir Profil ›" link under a divider.
/// - [ProviderCard.list] — H4 search results: 56px avatar, name (title-m),
///   city, rating, optional badges, large skill tags and a
///   "62 tâches réalisées" line.
/// - [ProviderCard.applicant] — T4 applications: 56px avatar, name and
///   "★ 4,9 · 38 tâches", badge + received time, cover message, and
///   "Voir profil" / "Accepter" buttons.
///
/// [avatar] is usually an [AppAvatar]; [badges] usually
/// [AppVerificationBadge]s. All text is passed in pre-formatted.
class ProviderCard extends StatelessWidget {
  /// H1 layout.
  const ProviderCard.compact({
    super.key,
    required this.name,
    required this.avatar,
    required this.subtitle,
    required String this.ratingValue,
    this.ratingCount,
    this.badges = const [],
    this.skills = const [],
    required String this.viewProfileLabel,
    this.onViewProfile,
    this.onTap,
    this.width = 240,
  }) : _layout = _ProviderCardLayout.compact,
       tasksDone = null,
       message = null,
       receivedAgo = null,
       acceptLabel = null,
       onAccept = null,
       acceptHighlighted = true;

  /// H4 layout.
  const ProviderCard.list({
    super.key,
    required this.name,
    required this.avatar,
    required this.subtitle,
    required String this.ratingValue,
    this.ratingCount,
    this.badges = const [],
    this.skills = const [],
    this.tasksDone,
    this.onTap,
  }) : _layout = _ProviderCardLayout.list,
       message = null,
       receivedAgo = null,
       viewProfileLabel = null,
       onViewProfile = null,
       acceptLabel = null,
       onAccept = null,
       acceptHighlighted = true,
       width = null;

  /// T4 layout. Renders "★ [ratingValue] · [subtitle]", e.g.
  /// ratingValue "4,9" and subtitle "38 tâches".
  const ProviderCard.applicant({
    super.key,
    required this.name,
    required this.avatar,
    required this.subtitle,
    required String this.ratingValue,
    this.badges = const [],
    this.receivedAgo,
    this.message,
    required String this.viewProfileLabel,
    required this.onViewProfile,
    required String this.acceptLabel,
    required this.onAccept,
    this.acceptHighlighted = true,
    this.onTap,
  }) : _layout = _ProviderCardLayout.applicant,
       ratingCount = null,
       skills = const [],
       tasksDone = null,
       width = null;

  final _ProviderCardLayout _layout;

  final String name;
  final Widget avatar;
  final String subtitle;
  final String? ratingValue;

  /// "(62)" on H1, omitted on H4.
  final String? ratingCount;
  final List<Widget> badges;
  final List<String> skills;

  /// "62 tâches réalisées".
  final String? tasksDone;
  final String? message;

  /// "il y a 15 min".
  final String? receivedAgo;
  final String? viewProfileLabel;
  final VoidCallback? onViewProfile;
  final String? acceptLabel;
  final VoidCallback? onAccept;

  /// On T4 the first applicant's "Accepter" is orange and the next ones are
  /// outlined. Set false for the outlined version.
  final bool acceptHighlighted;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    switch (_layout) {
      case _ProviderCardLayout.compact:
        return _buildCompact();
      case _ProviderCardLayout.list:
        return _buildList();
      case _ProviderCardLayout.applicant:
        return _buildApplicant();
    }
  }

  Widget _buildCompact() {
    return SizedBox(
      width: width,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                avatar,
                const SizedBox(width: AppDimensions.spacingS),
                // A long badge label shrinks instead of overflowing.
                if (badges.isNotEmpty)
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: badges.first,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionM,
            ),
            if (skills.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [for (final s in skills) AppTag(label: s)],
              ),
            ],
            const SizedBox(height: AppDimensions.spacingM),
            const Divider(height: 1, thickness: 1, color: AppColors.line),
            const SizedBox(height: AppDimensions.spacingM),
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AppRating(
                        value: ratingValue!,
                        countLabel: ratingCount,
                      ),
                    ),
                  ),
                ),
                AppTextButton(
                  label: viewProfileLabel!,
                  onPressed: onViewProfile,
                  color: AppColors.ink,
                  style: AppTextStyles.labelS,
                  showChevron: true,
                  dense: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return AppCard(
      onTap: onTap,
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              avatar,
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTextStyles.titleM),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodyM.copyWith(
                        color: AppColors.ink600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    AppRating(value: ratingValue!, countLabel: ratingCount),
                  ],
                ),
              ),
            ],
          ),
          if (badges.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Wrap(spacing: 8, runSpacing: 8, children: badges),
          ],
          if (skills.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in skills)
                  AppTag(label: s, style: AppTagStyle.skillLarge),
              ],
            ),
          ],
          if (tasksDone != null) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.ink600,
                ),
                const SizedBox(width: 6),
                // Flexible: long labels (Arabic, large fonts) wrap.
                Flexible(
                  child: Text(
                    tasksDone!,
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.ink600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildApplicant() {
    return AppCard(
      onTap: onTap,
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              avatar,
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTextStyles.body),
                    const SizedBox(height: AppDimensions.spacingXS),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppColors.ink600,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            '$ratingValue · $subtitle',
                            style: AppTextStyles.captionM.copyWith(
                              color: AppColors.ink600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (badges.isNotEmpty || receivedAgo != null) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...badges,
                if (receivedAgo != null)
                  Text(
                    receivedAgo!,
                    style: AppTextStyles.captionM.copyWith(
                      color: AppColors.ink600,
                    ),
                  ),
              ],
            ),
          ],
          if (message != null) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Text(
              message!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
            ),
          ],
          const SizedBox(height: AppDimensions.spacingM),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: viewProfileLabel!,
                  onPressed: onViewProfile,
                  variant: AppButtonVariant.secondary,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: AppButton(
                  label: acceptLabel!,
                  onPressed: onAccept,
                  variant: acceptHighlighted
                      ? AppButtonVariant.primary
                      : AppButtonVariant.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
