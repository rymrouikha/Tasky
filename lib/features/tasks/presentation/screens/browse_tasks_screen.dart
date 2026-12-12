import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/tasks/logic/browse_tasks_cubit.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_launcher.dart';
import 'package:tasky/features/tasks/presentation/widgets/task_filter_sheet.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// H3 "Parcourir les tâches": search, categories, filters and paging.
class BrowseTasksScreen extends StatelessWidget {
  const BrowseTasksScreen({
    super.key,
    this.initialCategory,
    this.initialQuery = '',
  });

  /// H2 category chip: opens H3 already filtered on that category.
  final TaskCategory? initialCategory;
  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) {
        final cubit = BrowseTasksCubit(
          repos,
          viewerId: repos.auth.currentUser!.id,
        );
        if (initialCategory != null || initialQuery.trim().isNotEmpty) {
          cubit.applyFilter(
            TaskFilter(
              query: initialQuery,
              categories: initialCategory == null
                  ? const {}
                  : {initialCategory!},
            ),
          );
        } else {
          cubit.load();
        }
        return cubit;
      },
      child: _BrowseTasksView(initialQuery: initialQuery),
    );
  }
}

class _BrowseTasksView extends StatefulWidget {
  const _BrowseTasksView({required this.initialQuery});

  final String initialQuery;

  @override
  State<_BrowseTasksView> createState() => _BrowseTasksViewState();
}

class _BrowseTasksViewState extends State<_BrowseTasksView> {
  late final _search = TextEditingController(text: widget.initialQuery);
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => context.read<BrowseTasksCubit>().search(value),
    );
  }

  Future<void> _openFilters() async {
    final cubit = context.read<BrowseTasksCubit>();
    final filter = await showTaskFilterSheet(
      context,
      initial: cubit.state.filter,
    );
    if (filter != null) cubit.applyFilter(filter);
  }

  void _reset() {
    _debounce?.cancel();
    _search.clear();
    context.read<BrowseTasksCubit>().resetFilters();
  }

  Future<void> _openTask(Task task) async {
    final cubit = context.read<BrowseTasksCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => buildTaskDetailsScreen(task.id)),
    );
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);

    return BlocConsumer<BrowseTasksCubit, BrowseTasksState>(
      listenWhen: (previous, current) =>
          current.failureCount > previous.failureCount,
      listener: (context, state) {
        if (state.failureCount > 0) {
          AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
        }
      },
      builder: (context, state) {
        final cubit = context.read<BrowseTasksCubit>();
        return Scaffold(
          appBar: AppAppBar(title: l10n.tasksBrowseTitle),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.screenPadding,
                  AppDimensions.spacingM,
                  AppDimensions.screenPadding,
                  0,
                ),
                child: AppSearchBar(
                  hint: l10n.tasksBrowseHint,
                  controller: _search,
                  onChanged: _onQueryChanged,
                  onSubmitted: cubit.search,
                  onFilterTap: _openFilters,
                  filterLabel: l10n.tasksBrowseFilters,
                  filterCount: state.filter.activeCount,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingS),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenPadding,
                ),
                child: Row(
                  children: [
                    AppChoiceChip(
                      label: l10n.tasksBrowseAllCategories,
                      selected: state.filter.categories.isEmpty,
                      onSelected: (_) => cubit.setCategory(null),
                    ),
                    for (final category in TaskCategory.values) ...[
                      const SizedBox(width: AppDimensions.spacingS),
                      AppChoiceChip(
                        label: category.label(l10n),
                        selected:
                            state.filter.categories.length == 1 &&
                            state.filter.categories.contains(category),
                        onSelected: (selected) =>
                            cubit.setCategory(selected ? category : null),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingS),
              Expanded(
                child: switch (state.status) {
                  BrowseTasksStatus.failed => AppErrorState(
                    title: l10n.commonErrorTitle,
                    message: l10n.commonErrorMessage,
                    retryLabel: l10n.commonRetry,
                    onRetry: cubit.load,
                  ),
                  BrowseTasksStatus.loading => const AppSkeletonList(),
                  BrowseTasksStatus.loaded when state.tasks.isEmpty =>
                    AppEmptyState(
                      icon: Icons.search_off_rounded,
                      title: l10n.tasksBrowseEmptyTitle,
                      message: l10n.tasksBrowseEmptyMessage,
                      actionLabel: state.isFiltered
                          ? l10n.tasksBrowseReset
                          : null,
                      onAction: state.isFiltered ? _reset : null,
                    ),
                  BrowseTasksStatus.loaded => RefreshIndicator(
                    onRefresh: cubit.load,
                    child: ListView(
                      padding: const EdgeInsets.all(
                        AppDimensions.screenPadding,
                      ),
                      children: [
                        AppSectionHeader(
                          title: l10n.tasksBrowseResults,
                          trailingText: fmt.number(state.tasks.length),
                        ),
                        const SizedBox(height: AppDimensions.spacingM),
                        for (final task in state.tasks) ...[
                          _BrowseCard(
                            task: task,
                            owner: state.owners[task.ownerId],
                            onTap: () => _openTask(task),
                          ),
                          const SizedBox(height: AppDimensions.spacingM),
                        ],
                        if (state.hasMore)
                          AppButton(
                            label: l10n.tasksBrowseShowMore,
                            variant: AppButtonVariant.outlinedAccent,
                            onPressed: state.loadingMore
                                ? null
                                : cubit.loadMore,
                          ),
                      ],
                    ),
                  ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BrowseCard extends StatelessWidget {
  const _BrowseCard({
    required this.task,
    required this.owner,
    required this.onTap,
  });

  final Task task;
  final AppUser? owner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final daysLeft = task.daysLeft(DateTime.now());
    final mode = task.isRemote
        ? l10n.homeRemote
        : [l10n.homeInPerson, ?task.city].join(' · ');

    return TaskCard.browse(
      title: task.title,
      categoryIcon: task.category.icon,
      categoryLabel: task.category.label(l10n),
      budget: fmt.dzd(task.budget),
      location: '$mode · ${fmt.daysLeft(daysLeft)}',
      locationIcon: task.isRemote
          ? Icons.desktop_windows_outlined
          : Icons.location_on_outlined,
      badges: [
        if (owner != null)
          for (final badge in BadgeType.values)
            if (owner!.badges.contains(badge))
              AppVerificationBadge(
                type: badge.toApp(),
                label: badge.label(l10n),
                compact: true,
              ),
      ],
      poster: owner?.name,
      postedAgo: l10n.homePostedAgo(fmt.timeAgo(task.createdAt)),
      onTap: onTap,
    );
  }
}
