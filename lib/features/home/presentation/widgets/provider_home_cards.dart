import 'package:flutter/material.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/logic/provider_home_cubit.dart';
import 'package:tasky/features/home/presentation/widgets/home_widgets.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Figma H2 "DEMANDE DIRECTE REÇUE": a client sent this task to me only.
class DirectRequestCard extends StatelessWidget {
  const DirectRequestCard({
    super.key,
    required this.task,
    required this.owner,
    required this.onIgnore,
    required this.onView,
  });

  final Task task;
  final AppUser? owner;
  final VoidCallback onIgnore;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final verified = owner != null && owner!.badges.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.cardPadding),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB), // yellow-50
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.yellow.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.homeDirectRequestLabel.toUpperCase(),
                  style: AppTextStyles.labelS.copyWith(
                    color: AppColors.primary700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Text(fmt.timeAgo(task.createdAt), style: AppTextStyles.captionM),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(initials: owner?.initials ?? '?'),
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            owner?.name ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label,
                          ),
                        ),
                        if (verified) ...[
                          const SizedBox(width: 4),
                          const AppVerifiedTick(size: 14),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(task.title, style: AppTextStyles.bodyM),
                    const SizedBox(height: 2),
                    Text(
                      '${fmt.dzd(task.budget)} • ${taskPlace(l10n, task)}',
                      style: AppTextStyles.labelS,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Row(
            children: [
              Expanded(
                child: Center(
                  child: AppTextButton(
                    label: l10n.homeDirectIgnore,
                    color: AppColors.ink600,
                    onPressed: onIgnore,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: AppButton(
                  label: l10n.homeDirectView,
                  height: 44,
                  onPressed: onView,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma H2 "Complétez votre profil 70 %": progress bar, the first missing
/// item, and a button that opens the right screen.
class ProfileCompletionCard extends StatelessWidget {
  const ProfileCompletionCard({
    super.key,
    required this.data,
    required this.onComplete,
  });

  final ProviderHomeData data;

  /// Called with the first missing item.
  final ValueChanged<ProfileGap> onComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gap = data.profileGaps.first;
    final percent = data.profilePercent;
    final missingPortfolio =
        (ProviderHomeData.wantedPortfolio - data.me.portfolio.length).clamp(
          1,
          ProviderHomeData.wantedPortfolio,
        );

    final (String message, String action, IconData icon) = switch (gap) {
      ProfileGap.skills => (
        l10n.homeCompleteSkills,
        l10n.homeCompleteProfileButton,
        Icons.category_outlined,
      ),
      ProfileGap.bio => (
        l10n.homeCompleteBio,
        l10n.homeCompleteProfileButton,
        Icons.edit_outlined,
      ),
      ProfileGap.portfolio => (
        l10n.homeCompletePortfolio(missingPortfolio),
        l10n.homeCompletePortfolioButton,
        Icons.photo_library_outlined,
      ),
      ProfileGap.badge => (
        l10n.homeCompleteBadge,
        l10n.homeCompleteVerifyButton,
        Icons.verified_user_outlined,
      ),
    };

    return AppCard(
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_circle_outlined,
                color: AppColors.accent700,
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: Text(l10n.homeCompleteTitle, style: AppTextStyles.label),
              ),
              Text(
                l10n.homeCompletePercent(percent),
                style: AppTextStyles.label.copyWith(
                  color: AppColors.primary700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingM),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 8,
              color: AppColors.primary,
              backgroundColor: AppColors.line,
              semanticsLabel: l10n.homeCompleteTitle,
              semanticsValue: l10n.homeCompletePercent(percent),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Text(
            message,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
          ),
          const SizedBox(height: AppDimensions.spacingM),
          AppButton(
            label: action,
            icon: icon,
            variant: AppButtonVariant.secondary,
            height: 44,
            onPressed: () => onComplete(gap),
          ),
        ],
      ),
    );
  }
}

/// Figma H2 "1 mission en cours · 3 candidatures — Gérer".
class ActiveWorkStrip extends StatelessWidget {
  const ActiveWorkStrip({
    super.key,
    required this.data,
    required this.onManage,
  });

  final ProviderHomeData data;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final next = data.activeTasks.isEmpty ? null : data.activeTasks.first;
    final summary = [
      if (data.activeTasks.isNotEmpty)
        l10n.homeTasksInProgress(data.activeTasks.length),
      if (data.pendingApplications > 0)
        l10n.homeApplicationsSent(data.pendingApplications),
    ].join(' · ');

    return AppCard(
      radius: AppDimensions.radiusL,
      onTap: onManage,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.success50,
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            ),
            child: const Icon(
              Icons.assignment_turned_in_outlined,
              color: AppColors.success,
              size: AppDimensions.iconM,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(summary, style: AppTextStyles.labelS),
                if (next != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeNextStep(fmt.shortDate(next.deadline)),
                    style: AppTextStyles.captionM,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingS),
          Text(
            l10n.homeManage,
            style: AppTextStyles.label.copyWith(color: AppColors.primary700),
          ),
        ],
      ),
    );
  }
}

/// Figma H2 recommended task: client, status, title, description, place ·
/// deadline · offers, proposed budget and "Consulter".
class RecommendedTaskCard extends StatelessWidget {
  const RecommendedTaskCard({
    super.key,
    required this.task,
    required this.owner,
    required this.offers,
    required this.onOpen,
  });

  final Task task;
  final AppUser? owner;
  final int offers;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final verified = owner != null && owner!.badges.isNotEmpty;
    final meta = [
      taskPlace(l10n, task),
      l10n.homeDue(fmt.shortDate(task.deadline)),
      l10n.homeOffers(offers),
    ].join(' • ');

    return AppCard(
      radius: AppDimensions.radiusL,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(initials: owner?.initials ?? '?', size: 28),
              const SizedBox(width: AppDimensions.spacingS),
              Flexible(
                child: Text(
                  owner?.name ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelS,
                ),
              ),
              if (verified) ...[
                const SizedBox(width: 4),
                const AppVerifiedTick(size: 14),
              ],
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '• ${l10n.homePostedAgo(fmt.timeAgo(task.createdAt))}',
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.captionM,
                ),
              ),
              AppStatusChip(
                status: task.status.toApp(),
                label: task.status.label(l10n),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Text(task.title, style: AppTextStyles.label),
          const SizedBox(height: AppDimensions.spacingXS),
          Text(
            task.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.captionM.copyWith(color: AppColors.ink600),
          ),
          const SizedBox(height: AppDimensions.spacingS),
          Text(meta, style: AppTextStyles.captionM),
          const SizedBox(height: AppDimensions.spacingM),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeBudgetLabel.toUpperCase(),
                      style: AppTextStyles.micro.copyWith(
                        color: AppColors.ink500,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      fmt.dzd(task.budget),
                      style: AppTextStyles.titleM.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              AppButton(
                label: l10n.homeOpenTask,
                variant: AppButtonVariant.secondary,
                expanded: false,
                height: 40,
                onPressed: onOpen,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
