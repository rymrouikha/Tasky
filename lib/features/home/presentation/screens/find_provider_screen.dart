import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/logic/find_provider_cubit.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// H4 "Trouver un prestataire": search providers by name or skill, filter
/// by category, city, badge and rating, and open a profile (P2).
///
/// [initialCategory] pre-selects a category (H1 category tiles).
class FindProviderScreen extends StatelessWidget {
  const FindProviderScreen({super.key, this.initialCategory});

  final TaskCategory? initialCategory;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) {
        final cubit = FindProviderCubit(
          repos.users,
          viewerId: repos.auth.currentUser?.id ?? '',
        );
        if (initialCategory != null) {
          cubit.setCategory(initialCategory);
        } else {
          cubit.load();
        }
        return cubit;
      },
      child: const _FindProviderView(),
    );
  }
}

class _FindProviderView extends StatefulWidget {
  const _FindProviderView();

  @override
  State<_FindProviderView> createState() => _FindProviderViewState();
}

class _FindProviderViewState extends State<_FindProviderView> {
  final _search = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// Searches 300 ms after the last key, not on every letter.
  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => context.read<FindProviderCubit>().search(value),
    );
  }

  void _reset() {
    _debounce?.cancel();
    _search.clear();
    context.read<FindProviderCubit>().resetFilters();
  }

  // The sheets return a 1-field record so "all" (null inside) can be told
  // apart from closing the sheet (null record).

  Future<void> _pickCategory(TaskCategory? current) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FindProviderCubit>();
    final picked = await AppBottomSheet.pickOne<(TaskCategory?,)>(
      context,
      title: l10n.providerSearchCategory,
      options: [(null,), for (final c in TaskCategory.values) (c,)],
      labelOf: (o) => o.$1?.label(l10n) ?? l10n.providerSearchAllCategories,
      selected: (current,),
    );
    if (picked != null) cubit.setCategory(picked.$1);
  }

  Future<void> _pickCity(String? current) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FindProviderCubit>();
    final picked = await AppBottomSheet.pickOne<(String?,)>(
      context,
      title: l10n.providerSearchCity,
      options: [(null,), for (final c in kLaunchCities) (c,)],
      labelOf: (o) => o.$1 ?? l10n.providerSearchAllCities,
      selected: (current,),
      icon: Icons.location_on_outlined,
    );
    if (picked != null) cubit.setCity(picked.$1);
  }

  Future<void> _pickBadge(BadgeType? current) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FindProviderCubit>();
    final picked = await AppBottomSheet.pickOne<(BadgeType?,)>(
      context,
      title: l10n.providerSearchBadge,
      options: [(null,), for (final b in BadgeType.values) (b,)],
      labelOf: (o) => o.$1?.label(l10n) ?? l10n.providerSearchAnyBadge,
      selected: (current,),
      icon: Icons.verified_outlined,
    );
    if (picked != null) cubit.setBadge(picked.$1);
  }

  void _openProfile(AppUser user) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PublicProfileScreen(userId: user.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppAppBar(title: l10n.providerSearchTitle),
      body: BlocBuilder<FindProviderCubit, FindProviderState>(
        builder: (context, state) {
          final cubit = context.read<FindProviderCubit>();
          final filter = state.filter;
          // At most 5 cards per page: a plain scrolling column is enough.
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSearchBar(
                  hint: l10n.providerSearchHint,
                  controller: _search,
                  onChanged: _onQueryChanged,
                  onSubmitted: cubit.search,
                ),
                const SizedBox(height: AppDimensions.spacingM),
                _FilterChips(
                  filter: filter,
                  onCategory: () => _pickCategory(filter.category),
                  onCity: () => _pickCity(filter.city),
                  onBadge: () => _pickBadge(filter.badge),
                  onRating: cubit.toggleMinRating,
                ),
                const SizedBox(height: AppDimensions.spacingL),
                ..._results(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _results(BuildContext context, FindProviderState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<FindProviderCubit>();

    if (state.status == FindProviderStatus.failed) {
      return [
        AppErrorState(
          title: l10n.commonErrorTitle,
          message: l10n.commonErrorMessage,
          retryLabel: l10n.commonRetry,
          onRetry: cubit.load,
        ),
      ];
    }
    if (state.status == FindProviderStatus.loading) {
      return const [AppSkeletonList(count: 3, padding: EdgeInsets.zero)];
    }
    if (state.results.isEmpty) {
      return [
        AppEmptyState(
          icon: Icons.person_search_outlined,
          title: l10n.providerSearchEmptyTitle,
          message: l10n.providerSearchEmptyMessage,
          actionLabel: state.isFiltered ? l10n.providerSearchReset : null,
          onAction: state.isFiltered ? _reset : null,
        ),
      ];
    }

    return [
      AppSectionHeader(
        title: l10n.providerSearchResults,
        trailingText: AppFormat.of(context).number(state.results.length),
      ),
      const SizedBox(height: AppDimensions.spacingM),
      for (final user in state.pageResults) ...[
        _ProviderResult(
          user: user,
          stats: state.stats[user.id] ?? UserStats.empty,
          onTap: () => _openProfile(user),
        ),
        const SizedBox(height: AppDimensions.spacingM),
      ],
      if (state.pageCount > 1)
        _Pagination(
          page: state.page,
          pageCount: state.pageCount,
          onPrevious: state.hasPrevious ? cubit.previousPage : null,
          onNext: state.hasNext ? cubit.nextPage : null,
        ),
    ];
  }
}

/// Catégorie ˅, Ville ˅, Badge ˅ and Note 4+. A set filter shows its value
/// and is highlighted.
class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.filter,
    required this.onCategory,
    required this.onCity,
    required this.onBadge,
    required this.onRating,
  });

  final ProviderFilter filter;
  final VoidCallback onCategory;
  final VoidCallback onCity;
  final VoidCallback onBadge;
  final VoidCallback onRating;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chips = [
      AppChoiceChip(
        label: filter.category?.label(l10n) ?? l10n.providerSearchCategory,
        selected: filter.category != null,
        showDropdown: true,
        onSelected: (_) => onCategory(),
      ),
      AppChoiceChip(
        label: filter.city ?? l10n.providerSearchCity,
        selected: filter.city != null,
        showDropdown: true,
        onSelected: (_) => onCity(),
      ),
      AppChoiceChip(
        label: filter.badge?.label(l10n) ?? l10n.providerSearchBadge,
        selected: filter.badge != null,
        showDropdown: true,
        onSelected: (_) => onBadge(),
      ),
      AppChoiceChip(
        label: l10n.providerSearchRating4,
        selected: filter.minRating != null,
        onSelected: (_) => onRating(),
      ),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: AppDimensions.spacingS),
            chips[i],
          ],
        ],
      ),
    );
  }
}

class _ProviderResult extends StatelessWidget {
  const _ProviderResult({
    required this.user,
    required this.stats,
    required this.onTap,
  });

  final AppUser user;
  final UserStats stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = AppFormat.of(context);
    final rating = stats.providerRating;
    final skills = [
      for (final c in TaskCategory.values)
        if (user.skills.contains(c)) c.label(l10n),
      ...user.customTags,
    ];

    return ProviderCard.list(
      name: user.name,
      avatar: AppAvatar(
        initials: user.initials,
        image: avatarImage(user.avatarAsset),
        size: 56,
      ),
      subtitle: user.city,
      ratingValue: rating.hasReviews
          ? fmt.rating(rating.average)
          : l10n.providerSearchNew,
      badges: [
        for (final b in BadgeType.values)
          if (user.badges.contains(b))
            AppVerificationBadge(type: b.toApp(), label: b.label(l10n)),
      ],
      skills: skills.take(3).toList(),
      tasksDone: l10n.providerSearchTasksDone(stats.tasksCompletedAsProvider),
      onTap: onTap,
    );
  }
}

/// ‹  Page 1 sur 2  ›
class _Pagination extends StatelessWidget {
  const _Pagination({
    required this.page,
    required this.pageCount,
    required this.onPrevious,
    required this.onNext,
  });

  final int page;
  final int pageCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        AppIconButton(
          icon: Icons.chevron_left_rounded,
          tooltip: l10n.providerSearchPrevious,
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(
            l10n.providerSearchPage(page + 1, pageCount),
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
          ),
        ),
        AppIconButton(
          icon: Icons.chevron_right_rounded,
          tooltip: l10n.providerSearchNext,
          onPressed: onNext,
        ),
      ],
    );
  }
}
