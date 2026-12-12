import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/logic/provider_home_cubit.dart';
import 'package:tasky/features/home/presentation/widgets/home_widgets.dart';
import 'package:tasky/features/home/presentation/widgets/provider_home_cards.dart';
import 'package:tasky/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:tasky/features/profile/presentation/screens/verification_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/browse_tasks_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_launcher.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/config/service_locator.dart';

/// H2 "Accueil, prestataire": tasks matching my skills, direct requests,
/// my work in progress and what my profile still misses.
///
/// H3 (browse), H5 (notifications) and T6 (my tasks) are passed in by
/// [HomeShell]; when this screen is used alone (tests, dev gallery) the
/// browse and bell actions fall back to "Bientôt disponible.".
class ProviderHomeScreen extends StatelessWidget {
  const ProviderHomeScreen({
    super.key,
    required this.onOpenMyTasks,
    required this.onOpenProfile,
    this.onBrowseTasks,
    this.onOpenTask,
    this.onOpenNotifications,
  });

  /// "Gérer": the "Mes Missions" tab.
  final VoidCallback onOpenMyTasks;

  /// The avatar in the header: the "Profil" tab.
  final VoidCallback onOpenProfile;

  final VoidCallback? onBrowseTasks;
  final ValueChanged<Task>? onOpenTask;
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          ProviderHomeCubit(repos, userId: repos.auth.currentUser!.id)..load(),
      child: _ProviderHomeView(screen: this),
    );
  }
}

class _ProviderHomeView extends StatelessWidget {
  const _ProviderHomeView({required this.screen});

  final ProviderHomeScreen screen;

  /// T1 by default; reloads when coming back (the task may have changed).
  Future<void> _openTask(BuildContext context, Task task) async {
    final open = screen.onOpenTask;
    if (open != null) {
      open(task);
      return;
    }
    final cubit = context.read<ProviderHomeCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => buildTaskDetailsScreen(task.id)),
    );
    await cubit.load();
  }

  void _browse(
    BuildContext context, {
    TaskCategory? category,
    String query = '',
  }) {
    final browse = screen.onBrowseTasks;
    if (category != null || query.trim().isNotEmpty) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              BrowseTasksScreen(initialCategory: category, initialQuery: query),
        ),
      );
      return;
    }
    if (browse == null) {
      showComingSoon(context);
    } else {
      browse();
    }
  }

  /// Opens the screen that fills the missing item, then reloads.
  Future<void> _completeProfile(
    BuildContext context,
    ProviderHomeData data,
    ProfileGap gap,
  ) async {
    final cubit = context.read<ProviderHomeCubit>();
    final Widget screen = gap == ProfileGap.badge
        ? const VerificationScreen()
        : EditProfileScreen(user: data.me);
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await cubit.load();
  }

  Future<void> _ignore(BuildContext context, Task task, AppUser? owner) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<ProviderHomeCubit>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.homeDirectDeclineTitle,
      message: l10n.homeDirectDeclineMessage(owner?.name ?? ''),
      confirmLabel: l10n.homeDirectIgnore,
      cancelLabel: l10n.homeDirectDeclineCancel,
    );
    if (!(confirmed ?? false)) return;
    final done = (await cubit.declineDirectRequest(task)).state;
    if (!context.mounted) return;
    AppSnackBar.show(
      context,
      done ? l10n.homeDirectDeclined : l10n.commonErrorMessage,
      isError: !done,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<ProviderHomeCubit, ProviderHomeState>(
      builder: (context, state) {
        final cubit = context.read<ProviderHomeCubit>();
        final data = state.data;
        return Column(
          children: [
            HomeHeader(
              me: data?.me ?? getIt<AppRepositories>().auth.currentUser,
              unreadNotifications: data?.unreadNotifications ?? 0,
              onNotifications:
                  screen.onOpenNotifications ?? () => showComingSoon(context),
              onProfile: screen.onOpenProfile,
            ),
            Expanded(
              child: switch (data) {
                null when state.status == ProviderHomeStatus.failed =>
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
                      children: _content(context, state, data),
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

  List<Widget> _content(
    BuildContext context,
    ProviderHomeState state,
    ProviderHomeData data,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    const gap = SizedBox(height: AppDimensions.spacingM);
    final skills = [
      for (final c in TaskCategory.values)
        if (data.me.skills.contains(c)) c,
    ];
    final visible = state.visibleRecommended.take(5).toList();

    return [
      HomeHeroCard(
        badge: l10n.homeProviderBadge,
        title: l10n.homeProviderTitle,
        message: l10n.homeProviderSubtitle,
        actionLabel: l10n.homeBrowseTasks,
        actionTrailingArrow: true,
        onAction: () => _browse(context),
      ),
      gap,
      AppSearchBar(
        hint: l10n.homeSearchTasksHint,
        onSubmitted: (query) => _browse(context, query: query),
      ),
      gap,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            AppChoiceChip(
              label: l10n.homeAllCount(fmt.number(data.recommended.length)),
              selected: state.category == null,
              onSelected: (_) => _browse(context),
            ),
            for (final c in skills) ...[
              const SizedBox(width: AppDimensions.spacingS),
              AppChoiceChip(
                label: c.label(l10n),
                selected: state.category == c,
                onSelected: (_) => _browse(context, category: c),
              ),
            ],
          ],
        ),
      ),
      for (final task in data.directRequests.take(1)) ...[
        gap,
        DirectRequestCard(
          task: task,
          owner: data.owners[task.ownerId],
          onIgnore: () => _ignore(context, task, data.owners[task.ownerId]),
          onView: () => _openTask(context, task),
        ),
      ],
      if (data.profileGaps.isNotEmpty) ...[
        gap,
        ProfileCompletionCard(
          data: data,
          onComplete: (g) => _completeProfile(context, data, g),
        ),
      ],
      if (data.activeTasks.isNotEmpty || data.pendingApplications > 0) ...[
        gap,
        ActiveWorkStrip(data: data, onManage: screen.onOpenMyTasks),
      ],
      const SizedBox(height: AppDimensions.spacingXL),
      AppSectionHeader(
        title: l10n.homeRecommendedTitle,
        subtitle: skills.isEmpty
            ? l10n.homeRecommendedLatest
            : l10n.homeRecommendedSubtitle(
                skills.map((c) => c.label(l10n)).join(', '),
              ),
        actionLabel: l10n.homeSeeAll,
        onAction: () => _browse(context),
      ),
      gap,
      if (visible.isEmpty)
        AppEmptyState(
          icon: Icons.search_off_rounded,
          title: l10n.homeNoTasksTitle,
          message: l10n.homeNoTasksMessage,
        )
      else
        for (final task in visible) ...[
          RecommendedTaskCard(
            task: task,
            owner: data.owners[task.ownerId],
            offers: data.offerCounts[task.id] ?? 0,
            onOpen: () => _openTask(context, task),
          ),
          gap,
        ],
    ];
  }
}
