import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

enum FindProviderStatus { loading, loaded, failed }

class FindProviderState {
  const FindProviderState({
    this.status = FindProviderStatus.loading,
    this.filter = ProviderFilter.empty,
    this.results = const [],
    this.stats = const {},
    this.page = 0,
  });

  final FindProviderStatus status;
  final ProviderFilter filter;

  /// Every matching provider, best rated first.
  final List<AppUser> results;
  final Map<String, UserStats> stats;

  /// 0-based page shown.
  final int page;

  static const int pageSize = 5;

  int get pageCount => results.isEmpty ? 1 : (results.length / pageSize).ceil();

  List<AppUser> get pageResults =>
      results.skip(page * pageSize).take(pageSize).toList();

  bool get hasPrevious => page > 0;
  bool get hasNext => page < pageCount - 1;

  /// True when a filter or the search text narrows the list.
  bool get isFiltered =>
      filter.query.trim().isNotEmpty ||
      filter.category != null ||
      filter.city != null ||
      filter.badge != null ||
      filter.minRating != null;

  FindProviderState copyWith({
    FindProviderStatus? status,
    ProviderFilter? filter,
    List<AppUser>? results,
    Map<String, UserStats>? stats,
    int? page,
  }) {
    return FindProviderState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      results: results ?? this.results,
      stats: stats ?? this.stats,
      page: page ?? this.page,
    );
  }
}

/// H4 "Trouver un prestataire": search, filters and pages.
///
/// `UserRepository.searchProviders` returns one page but no total, and the
/// design shows the number of results and "Page 1 sur 2". So the screen
/// loads up to [maxResults] matches at once and pages through them locally,
/// which is fine for the launch cities. A count call in the data layer would
/// let it page on the server instead.
class FindProviderCubit extends Cubit<FindProviderState> {
  FindProviderCubit(this._users, {required this.viewerId})
    : super(const FindProviderState());

  final UserRepository _users;
  final String viewerId;

  static const int maxResults = 100;

  /// Ignores answers to older searches that arrive after a newer one.
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    final filter = state.filter;
    emit(state.copyWith(status: FindProviderStatus.loading));
    try {
      final results = await _users.searchProviders(
        viewerId: viewerId,
        filter: filter,
        limit: maxResults,
      );
      final stats = results.isEmpty
          ? const <String, UserStats>{}
          : await _users.statsForMany(results.map((u) => u.id));
      if (request != _request) return;
      emit(
        FindProviderState(
          status: FindProviderStatus.loaded,
          filter: filter,
          results: results,
          stats: stats,
        ),
      );
    } on RepositoryException {
      if (request != _request) return;
      emit(state.copyWith(status: FindProviderStatus.failed));
    }
  }

  void search(String query) => _apply(
    ProviderFilter(
      query: query,
      category: state.filter.category,
      city: state.filter.city,
      badge: state.filter.badge,
      minRating: state.filter.minRating,
    ),
  );

  void setCategory(TaskCategory? category) => _apply(
    ProviderFilter(
      query: state.filter.query,
      category: category,
      city: state.filter.city,
      badge: state.filter.badge,
      minRating: state.filter.minRating,
    ),
  );

  void setCity(String? city) => _apply(
    ProviderFilter(
      query: state.filter.query,
      category: state.filter.category,
      city: city,
      badge: state.filter.badge,
      minRating: state.filter.minRating,
    ),
  );

  void setBadge(BadgeType? badge) => _apply(
    ProviderFilter(
      query: state.filter.query,
      category: state.filter.category,
      city: state.filter.city,
      badge: badge,
      minRating: state.filter.minRating,
    ),
  );

  /// The "Note 4+" chip.
  void toggleMinRating() => _apply(
    ProviderFilter(
      query: state.filter.query,
      category: state.filter.category,
      city: state.filter.city,
      badge: state.filter.badge,
      minRating: state.filter.minRating == null ? 4.0 : null,
    ),
  );

  void resetFilters() => _apply(ProviderFilter.empty);

  void nextPage() {
    if (state.hasNext) emit(state.copyWith(page: state.page + 1));
  }

  void previousPage() {
    if (state.hasPrevious) emit(state.copyWith(page: state.page - 1));
  }

  void _apply(ProviderFilter filter) {
    emit(state.copyWith(filter: filter, page: 0));
    load();
  }
}
