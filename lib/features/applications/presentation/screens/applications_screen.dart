import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/applications/logic/applications_cubit.dart';
import 'package:tasky/features/applications/presentation/widgets/accept_dialog.dart';
import 'package:tasky/features/home/presentation/screens/find_provider_screen.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:tasky/features/safety/presentation/widgets/block_dialog.dart';
import 'package:tasky/features/safety/presentation/widgets/report_sheet.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/config/service_locator.dart';

/// T4 "Candidatures": the people who applied to one of my tasks.
class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) => ApplicationsCubit(
        repos,
        taskId: taskId,
        actorId: repos.auth.currentUser!.id,
      )..load(),
      child: const _ApplicationsView(),
    );
  }
}

class _ApplicationsView extends StatelessWidget {
  const _ApplicationsView();

  Future<void> _accept(
    BuildContext context,
    ApplicationsState state,
    TaskApplication application,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ApplicationsCubit>();
    final user = state.users[application.applicantId];
    final task = state.task;
    if (user == null || task == null) return;

    final confirmed = await showAcceptDialog(
      context,
      applicantName: user.name,
      task: task,
    );
    if (!confirmed || !context.mounted) return;

    final accepted = (await cubit.accept(application.id)).state;
    if (!context.mounted) return;
    if (accepted) {
      AppSnackBar.show(context, l10n.applicationsAccepted);
      Navigator.of(context).pop(true);
    } else {
      AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
    }
  }

  Future<void> _openProfile(
    BuildContext context,
    AppUser user,
    ApplicationsCubit cubit,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (profileContext) => PublicProfileScreen(
          userId: user.id,
          onReport: (target) => showReportSheet(
            profileContext,
            targetType: ReportTarget.user,
            targetId: target.id,
            targetName: target.name,
          ),
          onBlock: (target) => showBlockDialog(profileContext, user: target),
        ),
      ),
    );
    if (context.mounted) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ApplicationsCubit, ApplicationsState>(
      builder: (context, state) {
        final cubit = context.read<ApplicationsCubit>();
        final task = state.task;
        return Scaffold(
          appBar: AppAppBar(
            title: task?.title ?? l10n.applicationsTitle,
            subtitle: l10n.applicationsCount(state.applications.length),
          ),
          body: switch (state.status) {
            ApplicationsStatus.failed => AppErrorState(
              title: l10n.commonErrorTitle,
              message: l10n.commonErrorMessage,
              retryLabel: l10n.commonRetry,
              onRetry: cubit.load,
            ),
            ApplicationsStatus.loading => const AppSkeletonList(count: 3),
            ApplicationsStatus.loaded => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                padding: const EdgeInsets.all(AppDimensions.screenPadding),
                children: [
                  if (task != null) _TaskHeader(task: task),
                  if (!state.canAccept) ...[
                    const SizedBox(height: AppDimensions.spacingM),
                    AppSafetyBanner(
                      icon: Icons.info_outline_rounded,
                      message: l10n.applicationsAssigned,
                    ),
                  ],
                  const SizedBox(height: AppDimensions.spacingL),
                  _SortRow(sort: state.sort, onChanged: cubit.setSort),
                  const SizedBox(height: AppDimensions.spacingL),
                  if (state.applications.isEmpty)
                    AppEmptyState(
                      icon: Icons.group_outlined,
                      title: l10n.applicationsEmptyTitle,
                      message: l10n.applicationsEmptyMessage,
                      actionLabel: l10n.homeProvidersTitle,
                      onAction: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FindProviderScreen(),
                        ),
                      ),
                    )
                  else
                    for (final (index, application)
                        in state.visibleApplications.indexed) ...[
                      _ApplicantCard(
                        application: application,
                        user: state.users[application.applicantId],
                        stats:
                            state.stats[application.applicantId] ??
                            UserStats.empty,
                        highlighted: index == 0,
                        canAccept: state.canAccept,
                        busy: state.acceptingId == application.id,
                        onViewProfile: () => _openProfile(
                          context,
                          state.users[application.applicantId]!,
                          cubit,
                        ),
                        onAccept: () => _accept(context, state, application),
                      ),
                      const SizedBox(height: AppDimensions.spacingM),
                    ],
                ],
              ),
            ),
          },
        );
      },
    );
  }
}

class _TaskHeader extends StatelessWidget {
  const _TaskHeader({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    return AppCard(
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(task.title, style: AppTextStyles.titleM)),
              const SizedBox(width: AppDimensions.spacingS),
              AppStatusChip(
                status: task.status.toApp(),
                label: task.status.label(l10n),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingS),
          Text(
            '${task.category.label(l10n)} · ${fmt.dzd(task.budget)}',
            style: AppTextStyles.captionM,
          ),
        ],
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  const _SortRow({required this.sort, required this.onChanged});

  final ApplicationsSort sort;
  final ValueChanged<ApplicationsSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: AppChoiceChip(
            label: l10n.applicationsSortNewest,
            selected: sort == ApplicationsSort.newest,
            expanded: true,
            onSelected: (_) => onChanged(ApplicationsSort.newest),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingS),
        Expanded(
          child: AppChoiceChip(
            label: l10n.applicationsSortBest,
            selected: sort == ApplicationsSort.bestRated,
            expanded: true,
            onSelected: (_) => onChanged(ApplicationsSort.bestRated),
          ),
        ),
      ],
    );
  }
}

class _ApplicantCard extends StatelessWidget {
  const _ApplicantCard({
    required this.application,
    required this.user,
    required this.stats,
    required this.highlighted,
    required this.canAccept,
    required this.busy,
    required this.onViewProfile,
    required this.onAccept,
  });

  final TaskApplication application;
  final AppUser? user;
  final UserStats stats;
  final bool highlighted;
  final bool canAccept;
  final bool busy;
  final VoidCallback onViewProfile;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final applicant = user;
    if (applicant == null) return const SizedBox.shrink();

    final rating = stats.providerRating;
    return ProviderCard.applicant(
      name: applicant.name,
      avatar: AppAvatar(
        initials: applicant.initials,
        image: avatarImage(applicant.avatarAsset),
        size: 56,
      ),
      subtitle: l10n.providerSearchTasksDone(stats.tasksCompletedAsProvider),
      ratingValue: rating.hasReviews
          ? fmt.rating(rating.average)
          : l10n.providerSearchNew,
      badges: [
        for (final badge in BadgeType.values)
          if (applicant.badges.contains(badge))
            AppVerificationBadge(type: badge.toApp(), label: badge.label(l10n)),
      ],
      receivedAgo: fmt.timeAgo(application.createdAt),
      message: application.message,
      viewProfileLabel: l10n.homeViewProfile,
      onViewProfile: onViewProfile,
      acceptLabel: l10n.applicationsAccept,
      onAccept: canAccept && !busy ? onAccept : null,
      acceptHighlighted: highlighted,
      onTap: onViewProfile,
    );
  }
}
