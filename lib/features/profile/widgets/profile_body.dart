import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/bloc/edit_profile_cubit.dart';
import 'package:tasky/features/profile/bloc/profile_cubit.dart';
import 'package:tasky/features/profile/widgets/profile_labels.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// The content shared by P1 (my profile) and P2 (public profile), in the
/// Figma order: header, [headerAction], stats, "À propos", "Compétences",
/// portfolio, [afterPortfolio], reviews.
class ProfileBody extends StatelessWidget {
  const ProfileBody({
    super.key,
    required this.data,
    required this.role,
    required this.onRoleChanged,
    this.portfolioStyle = AppPortfolioGridStyle.thumbnails,
    this.headerAction,
    this.afterPortfolio,
    this.onReviewerTap,
  });

  final ProfileData data;
  final ReviewRole role;
  final ValueChanged<ReviewRole> onRoleChanged;

  /// P1: cards; P2: thumbnails.
  final AppPortfolioGridStyle portfolioStyle;

  /// P1: the "Modifier le profil" button.
  final Widget? headerAction;

  /// P1: the "Faites vérifier votre profil" card.
  final Widget? afterPortfolio;

  /// Opens a reviewer's public profile; null disables the tap.
  final ValueChanged<AppUser>? onReviewerTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = data.user;
    const gap = SizedBox(height: AppDimensions.spacingM);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(user: user, stats: data.stats),
        if (headerAction != null) ...[gap, headerAction!],
        gap,
        _StatsRow(stats: data.stats),
        if (user.bio.trim().isNotEmpty) ...[
          gap,
          _TitledCard(
            title: l10n.profileAboutTitle,
            child: Text(
              user.bio.trim(),
              style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
            ),
          ),
        ],
        gap,
        _TitledCard(
          title: l10n.profileSkillsTitle,
          child: _Skills(user: user),
        ),
        if (user.portfolio.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spacingXL),
          AppSectionHeader(
            title: l10n.profilePortfolioTitle,
            trailingText: l10n.profilePortfolioCount(
              user.portfolio.length,
              ProfileLimits.maxPortfolioItems,
            ),
          ),
          gap,
          AppPortfolioGrid(
            style: portfolioStyle,
            items: [
              for (final item in user.portfolio)
                AppPortfolioTile(
                  title: item.title,
                  image: item.imageAsset == null
                      ? null
                      : AssetImage(item.imageAsset!),
                ),
            ],
          ),
        ],
        if (afterPortfolio != null) ...[gap, afterPortfolio!],
        const SizedBox(height: AppDimensions.spacingXL),
        AppSectionHeader(title: l10n.profileReviewsTitle),
        gap,
        AppSegmentedControl(
          segments: [
            l10n.reviewRole(ReviewRole.asProvider),
            l10n.reviewRole(ReviewRole.asClient),
          ],
          selectedIndex: role == ReviewRole.asProvider ? 0 : 1,
          onChanged: (i) => onRoleChanged(
            i == 0 ? ReviewRole.asProvider : ReviewRole.asClient,
          ),
        ),
        gap,
        // Keyed by role so "Voir les N avis" collapses again on switch.
        _Reviews(
          key: ValueKey(role),
          data: data,
          role: role,
          onReviewerTap: onReviewerTap,
        ),
      ],
    );
  }
}

/// White card with a bold title ("À propos", "Compétences").
class _TitledCard extends StatelessWidget {
  const _TitledCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleM),
          const SizedBox(height: AppDimensions.spacingM),
          child,
        ],
      ),
    );
  }
}

/// Figma header: headline, then avatar + name, city, rating.
class _Header extends StatelessWidget {
  const _Header({required this.user, required this.stats});

  final AppUser user;
  final UserStats stats;

  /// The data has no free-text headline yet, so the first two skills are
  /// used ("Design · Traduction"). Hidden when there are none.
  String? _headline(AppLocalizations l10n) {
    final skills = [
      for (final c in TaskCategory.values)
        if (user.skills.contains(c)) c.label(l10n),
    ];
    return skills.isEmpty ? null : skills.take(2).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final headline = _headline(l10n);
    final overall = stats.overallRating;
    final badges = BadgeType.values.where(user.badges.contains).toList();

    return AppCard(
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (headline != null) ...[
            Text(
              headline,
              style: AppTextStyles.labelS.copyWith(color: AppColors.ink600),
            ),
            const SizedBox(height: AppDimensions.spacingM),
          ],
          Row(
            children: [
              AppAvatar(
                initials: user.initials,
                image: user.avatarAsset == null
                    ? null
                    : AssetImage(user.avatarAsset!),
                size: 56,
                bordered: true,
              ),
              const SizedBox(width: AppDimensions.spacingL),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.displayName(user),
                            style: AppTextStyles.titleM,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (badges.isNotEmpty) ...[
                          const SizedBox(width: AppDimensions.spacingXS),
                          const AppVerifiedTick(),
                        ],
                      ],
                    ),
                    if (!user.isDeleted)
                      Text(
                        l10n.profileCityCountry(user.city),
                        style: AppTextStyles.captionM.copyWith(
                          color: AppColors.ink600,
                        ),
                      ),
                    if (overall.hasReviews) ...[
                      const SizedBox(height: 2),
                      AppRating(
                        value: fmt.rating(overall.average),
                        countLabel: l10n.profileReviewsCount(overall.count),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (badges.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Wrap(
              spacing: AppDimensions.spacingS,
              runSpacing: AppDimensions.spacingS,
              children: [
                for (final badge in badges)
                  AppVerificationBadge(
                    type: badge.toApp(),
                    label: badge.label(l10n),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "Note 4,95 / 5", "Tâches réalisées 62", "Avis 48".
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final overall = stats.overallRating;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AppInfoTile(
              label: l10n.profileStatRating,
              value: overall.hasReviews
                  ? l10n.profileRatingOutOf5(fmt.rating(overall.average))
                  : l10n.profileNoRating,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: AppInfoTile(
              label: l10n.profileStatTasks,
              value: fmt.number(stats.tasksCompleted),
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: AppInfoTile(
              label: l10n.profileStatReviews,
              value: fmt.number(stats.reviewsCount),
            ),
          ),
        ],
      ),
    );
  }
}

class _Skills extends StatelessWidget {
  const _Skills({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Category order stays fixed (enum order), custom tags follow.
    final labels = [
      for (final c in TaskCategory.values)
        if (user.skills.contains(c)) c.label(l10n),
      ...user.customTags,
    ];
    if (labels.isEmpty) {
      return Text(l10n.profileNoSkills, style: AppTextStyles.captionM);
    }
    return Wrap(
      spacing: AppDimensions.spacingS,
      runSpacing: AppDimensions.spacingS,
      children: [
        for (final label in labels)
          AppTag(label: label, style: AppTagStyle.skillLarge),
      ],
    );
  }
}

/// Summary line, the first [collapsedCount] reviews, and "Voir les N avis"
/// to show the rest.
class _Reviews extends StatefulWidget {
  const _Reviews({
    super.key,
    required this.data,
    required this.role,
    required this.onReviewerTap,
  });

  final ProfileData data;
  final ReviewRole role;
  final ValueChanged<AppUser>? onReviewerTap;

  static const int collapsedCount = 3;

  @override
  State<_Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends State<_Reviews> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final summary = widget.data.stats.ratingFor(widget.role);
    final reviews = widget.data.reviewsAs(widget.role);

    if (reviews.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spacingL),
        child: Text(
          widget.role == ReviewRole.asProvider
              ? l10n.profileNoReviewsAsProvider
              : l10n.profileNoReviewsAsClient,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyM.copyWith(color: AppColors.ink500),
        ),
      );
    }

    final shown = _expanded
        ? reviews
        : reviews.take(_Reviews.collapsedCount).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary.hasReviews) ...[
          Text(
            l10n.profileReviewsSummary(
              summary.count,
              fmt.rating(summary.average),
            ),
            style: AppTextStyles.label,
          ),
          const SizedBox(height: AppDimensions.spacingM),
        ],
        for (final review in shown) ...[
          _reviewCard(context, review),
          const SizedBox(height: AppDimensions.spacingM),
        ],
        if (!_expanded && reviews.length > shown.length)
          Center(
            child: AppTextButton(
              label: l10n.profileSeeAllReviews(reviews.length),
              onPressed: () => setState(() => _expanded = true),
            ),
          ),
      ],
    );
  }

  Widget _reviewCard(BuildContext context, Review review) {
    final l10n = AppLocalizations.of(context);
    final author = widget.data.reviewers[review.authorId];
    final canOpen =
        author != null && !author.isDeleted && widget.onReviewerTap != null;
    final comment = review.comment.trim();
    return AppReviewCard(
      authorName: author == null ? '' : l10n.shortName(author),
      rating: review.rating,
      subtitle: review.taskTitle,
      dateLabel: AppFormat.of(context).longDate(review.createdAt),
      comment: comment.isEmpty ? '' : l10n.profileReviewQuote(comment),
      onAuthorTap: canOpen ? () => widget.onReviewerTap!(author) : null,
    );
  }
}
