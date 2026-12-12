import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/logic/client_home_cubit.dart';
import 'package:tasky/features/home/presentation/screens/find_provider_screen.dart';
import 'package:tasky/features/home/presentation/widgets/home_widgets.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/post_task_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_launcher.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// H1 "Accueil, client": post a task, see my active tasks and their
/// applications, find a provider.
///
/// The bell (H5) and the "Mes Missions" tab (T6) are passed in by
/// [HomeShell]; when this screen is used alone (tests, dev gallery) they
/// fall back to "Bientôt disponible.".
class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({
    super.key,
    required this.onOpenMyTasks,
    required this.onOpenProfile,
    this.onPostTask,
    this.onOpenTask,
    this.onOpenNotifications,
  });

  /// "Voir tout (n)" on the active tasks: the "Mes Missions" tab.
  final VoidCallback onOpenMyTasks;

  /// The avatar in the header: the "Profil" tab.
  final VoidCallback onOpenProfile;

  final VoidCallback? onPostTask;
  final ValueChanged<Task>? onOpenTask;
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          ClientHomeCubit(repos, userId: repos.auth.currentUser!.id)..load(),
      child: _ClientHomeView(screen: this),
    );
  }
}

class _ClientHomeView extends StatelessWidget {
  const _ClientHomeView({required this.screen});

  final ClientHomeScreen screen;

  void _openFindProvider(BuildContext context, {TaskCategory? category}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FindProviderScreen(initialCategory: category),
      ),
    );
  }

  void _openProvider(BuildContext context, AppUser user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublicProfileScreen(userId: user.id),
      ),
    );
  }

  /// T3, with the category of a tile already chosen; reloads when coming back.
  Future<void> _postTask(BuildContext context, {TaskCategory? category}) async {
    final cubit = context.read<ClientHomeCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PostTaskScreen(initialCategory: category),
      ),
    );
    await cubit.load();
  }

  /// T1 by default; reloads when coming back (the task may have changed).
  Future<void> _openTask(BuildContext context, Task task) async {
    final open = screen.onOpenTask;
    if (open != null) {
      open(task);
      return;
    }
    final cubit = context.read<ClientHomeCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => buildTaskDetailsScreen(task.id)),
    );
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = getIt<AppRepositories>().auth.currentUser;

    return BlocBuilder<ClientHomeCubit, ClientHomeState>(
      builder: (context, state) {
        final cubit = context.read<ClientHomeCubit>();
        final data = state.data;
        return Column(
          children: [
            HomeHeader(
              me: me,
              unreadNotifications: data?.unreadNotifications ?? 0,
              onNotifications:
                  screen.onOpenNotifications ?? () => showComingSoon(context),
              onProfile: screen.onOpenProfile,
            ),
            Expanded(
              child: switch (data) {
                null when state.status == ClientHomeStatus.failed =>
                  AppErrorState(
                    title: l10n.commonErrorTitle,
                    message: l10n.commonErrorMessage,
                    retryLabel: l10n.commonRetry,
                    onRetry: cubit.load,
                  ),
                null => const AppSkeletonList(),
                _ => RefreshIndicator(
                  onRefresh: cubit.load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HomeHeroCard(
                          badge: l10n.homeClientBadge,
                          title: l10n.homeClientTitle,
                          message: l10n.homeClientSubtitle,
                          actionLabel: l10n.homePostTask,
                          actionIcon: Icons.add_rounded,
                          onAction:
                              screen.onPostTask ?? () => _postTask(context),
                        ),
                        const SizedBox(height: AppDimensions.spacingM),
                        _StatTiles(data: data, onTap: screen.onOpenMyTasks),
                        const SizedBox(height: AppDimensions.spacingXL),
                        AppSectionHeader(
                          title: l10n.homeCategoriesTitle,
                          actionLabel: l10n.homeCategoriesAll,
                          onAction: () => _openFindProvider(context),
                        ),
                        const SizedBox(height: AppDimensions.spacingM),
                        _CategoryGrid(
                          onTap: (c) => _postTask(context, category: c),
                        ),
                        const SizedBox(height: AppDimensions.spacingXL),
                        AppSectionHeader(
                          title: l10n.homeProvidersTitle,
                          subtitle: l10n.homeProvidersSubtitle,
                          actionLabel: l10n.homeSeeAll,
                          onAction: () => _openFindProvider(context),
                        ),
                        const SizedBox(height: AppDimensions.spacingM),
                        _ProviderCarousel(
                          data: data,
                          onOpen: (u) => _openProvider(context, u),
                        ),
                        const SizedBox(height: AppDimensions.spacingXL),
                        AppSectionHeader(
                          title: l10n.homeActiveTitle,
                          showStatusDot: data.activeCount > 0,
                          actionLabel: data.activeCount > 0
                              ? l10n.homeSeeAllCount(data.activeCount)
                              : null,
                          onAction: data.activeCount > 0
                              ? screen.onOpenMyTasks
                              : null,
                        ),
                        const SizedBox(height: AppDimensions.spacingM),
                        if (data.activeTasks.isEmpty)
                          AppEmptyState(
                            icon: Icons.assignment_outlined,
                            title: l10n.homeNoActiveTitle,
                            message: l10n.homeNoActiveMessage,
                          )
                        else
                          for (final task in data.activeTasks) ...[
                            _ActiveTaskCard(
                              task: task,
                              applications:
                                  data.applicationCounts[task.id] ?? 0,
                              provider: data
                                  .assignedProviders[task.assignedProviderId],
                              onOpen: () => _openTask(context, task),
                            ),
                            const SizedBox(height: AppDimensions.spacingM),
                          ],
                      ],
                    ),
                  ),
                ),
              },
            ),
          ],
        );
      },
    );
  }
}

/// "Missions actives 2" and "Candidatures 5 · Nouvelles".
class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.data, required this.onTap});

  final ClientHomeData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AppInfoTile(
              axis: Axis.horizontal,
              icon: Icons.assignment_outlined,
              label: l10n.homeStatActiveTasks,
              value: fmt.number(data.activeCount),
              onTap: onTap,
            ),
          ),
          const SizedBox(width: AppDimensions.spacingM),
          Expanded(
            child: AppInfoTile(
              axis: Axis.horizontal,
              icon: Icons.group_outlined,
              iconBackground: AppColors.accent50,
              label: l10n.homeStatApplications,
              value: fmt.number(data.pendingApplications),
              valueTrailing: data.pendingApplications > 0
                  ? _Pill(label: l10n.homeStatNew)
                  : null,
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accent50,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Text(
        label,
        style: AppTextStyles.micro.copyWith(color: AppColors.accent700),
      ),
    );
  }
}

/// The 8 categories, 4 per row; a tile opens "Trouver un prestataire" in
/// that category.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.onTap});

  final ValueChanged<TaskCategory> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GridView.count(
      crossAxisCount: 4,
      mainAxisSpacing: AppDimensions.spacingS,
      crossAxisSpacing: AppDimensions.spacingS,
      mainAxisExtent: 84,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final c in TaskCategory.values)
          AppCategoryTile(
            icon: c.icon,
            label: c.label(l10n),
            onTap: () => onTap(c),
          ),
      ],
    );
  }
}

/// Horizontal list of the best rated providers.
class _ProviderCarousel extends StatelessWidget {
  const _ProviderCarousel({required this.data, required this.onOpen});

  final ClientHomeData data;
  final ValueChanged<AppUser> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    if (data.providers.isEmpty) {
      return Text(l10n.homeNoProviders, style: AppTextStyles.captionM);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final user in data.providers) ...[
              _providerCard(l10n, fmt, user),
              const SizedBox(width: AppDimensions.spacingM),
            ],
          ],
        ),
      ),
    );
  }

  Widget _providerCard(AppLocalizations l10n, AppFormat fmt, AppUser user) {
    final rating =
        (data.providerStats[user.id] ?? UserStats.empty).providerRating;
    final skills = [
      for (final c in TaskCategory.values)
        if (user.skills.contains(c)) c.label(l10n),
      ...user.customTags,
    ];
    return ProviderCard.compact(
      name: user.name,
      avatar: AppAvatar(
        initials: user.initials,
        image: avatarImage(user.avatarAsset),
        bordered: true,
      ),
      subtitle: skills.take(2).join(' · '),
      ratingValue: rating.hasReviews
          ? fmt.rating(rating.average)
          : l10n.providerSearchNew,
      ratingCount: rating.hasReviews ? '(${fmt.number(rating.count)})' : null,
      badges: [
        for (final b in BadgeType.values)
          if (user.badges.contains(b))
            AppVerificationBadge(
              type: b.toApp(),
              label: b.label(l10n),
              compact: true,
            ),
      ],
      skills: skills.take(2).toList(),
      viewProfileLabel: l10n.homeViewProfile,
      onViewProfile: () => onOpen(user),
      onTap: () => onOpen(user),
    );
  }
}

/// One of my open or assigned tasks (Figma H1 "Missions actives").
class _ActiveTaskCard extends StatelessWidget {
  const _ActiveTaskCard({
    required this.task,
    required this.applications,
    required this.provider,
    required this.onOpen,
  });

  final Task task;
  final int applications;
  final AppUser? provider;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final assigned = task.status == TaskStatus.assigned;
    final daysLeft = task.daysLeft(DateTime.now());

    final Widget footerLeading;
    if (assigned && provider != null) {
      footerLeading = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppAvatar(initials: provider!.initials, size: 20),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l10n.homeTaskProvider(_shortName(provider!.name)),
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.captionM.copyWith(color: AppColors.ink),
            ),
          ),
        ],
      );
    } else {
      footerLeading = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.group_outlined,
            size: AppDimensions.iconS,
            color: AppColors.accent700,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l10n.homeApplicationsReceived(applications),
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelS.copyWith(color: AppColors.accent700),
            ),
          ),
        ],
      );
    }

    return TaskCard.active(
      title: task.title,
      categoryIcon: task.category.icon,
      postedAgo: l10n.homePostedAgo(fmt.timeAgo(task.createdAt)),
      statusChip: AppStatusChip(
        status: task.status.toApp(),
        label: task.status.label(l10n),
      ),
      budget: fmt.dzd(task.budget),
      location: taskPlace(l10n, task),
      deadline: l10n.homeDeadline(
        fmt.shortDate(task.deadline),
        fmt.daysLeft(daysLeft),
      ),
      footerLeading: footerLeading,
      footerActionLabel: assigned ? l10n.homeFollowTask : l10n.homeOpenTask,
      onFooterAction: onOpen,
      onTap: onOpen,
    );
  }

  /// "Yacine Merabet" -> "Yacine M."
  static String _shortName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length < 2 ? name : '${parts.first} ${parts.last[0]}.';
  }
}
