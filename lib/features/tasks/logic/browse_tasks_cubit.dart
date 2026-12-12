import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

enum BrowseTasksStatus { loading, loaded, failed }

class BrowseTasksState {
  const BrowseTasksState({
    this.status = BrowseTasksStatus.loading,
    this.filter = TaskFilter.empty,
    this.tasks = const [],
    this.owners = const {},
    this.hasMore = false,
    this.loadingMore = false,
    this.failureCount = 0,
  });

  final BrowseTasksStatus status;
  final TaskFilter filter;
  final List<Task> tasks;
  final Map<String, AppUser> owners;
  final bool hasMore;
  final bool loadingMore;
  final int failureCount;

  bool get isFiltered =>
      filter.query.trim().isNotEmpty || filter.activeCount > 0;

  BrowseTasksState copyWith({
    BrowseTasksStatus? status,
    TaskFilter? filter,
    List<Task>? tasks,
    Map<String, AppUser>? owners,
    bool? hasMore,
    bool? loadingMore,
    int? failureCount,
  }) {
    return BrowseTasksState(
      status: status ?? this.status,
      filter: filter ?? this.filter,
      tasks: tasks ?? this.tasks,
      owners: owners ?? this.owners,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      failureCount: failureCount ?? this.failureCount,
    );
  }
}

/// H3 "Parcourir les tâches": search, category chips, filters and paging.
class BrowseTasksCubit extends Cubit<BrowseTasksState> {
  BrowseTasksCubit(this._repos, {required this.viewerId})
    : super(const BrowseTasksState());

  final AppRepositories _repos;
  final String viewerId;

  static const int pageSize = 20;

  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    final filter = state.filter;
    emit(
      state.copyWith(
        status: BrowseTasksStatus.loading,
        filter: filter,
        tasks: const [],
        owners: const {},
        hasMore: false,
      ),
    );
    try {
      final tasks = await _repos.tasks.browse(
        viewerId: viewerId,
        filter: filter,
        // Explicit on purpose: hasMore compares with pageSize.
        // ignore: avoid_redundant_argument_values
        limit: pageSize,
      );
      final owners = await _ownersOf(tasks);
      if (request != _request) return;
      emit(
        state.copyWith(
          status: BrowseTasksStatus.loaded,
          tasks: tasks,
          owners: owners,
          hasMore: tasks.length == pageSize,
          loadingMore: false,
        ),
      );
    } on RepositoryException {
      if (request != _request) return;
      emit(state.copyWith(status: BrowseTasksStatus.failed));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.loadingMore) return;
    final request = _request;
    emit(state.copyWith(loadingMore: true));
    try {
      final more = await _repos.tasks.browse(
        viewerId: viewerId,
        filter: state.filter,
        offset: state.tasks.length,
        // Explicit on purpose: hasMore compares with pageSize.
        // ignore: avoid_redundant_argument_values
        limit: pageSize,
      );
      final owners = await _ownersOf(more);
      if (request != _request) return;
      emit(
        state.copyWith(
          tasks: [...state.tasks, ...more],
          owners: {...state.owners, ...owners},
          hasMore: more.length == pageSize,
          loadingMore: false,
        ),
      );
    } on RepositoryException {
      if (request != _request) return;
      emit(
        state.copyWith(
          loadingMore: false,
          failureCount: state.failureCount + 1,
        ),
      );
    }
  }

  void search(String query) {
    _setFilter(
      TaskFilter(
        query: query,
        categories: state.filter.categories,
        minBudget: state.filter.minBudget,
        maxBudget: state.filter.maxBudget,
        city: state.filter.city,
        mode: state.filter.mode,
        deadline: state.filter.deadline,
      ),
    );
  }

  void setCategory(TaskCategory? category) {
    _setFilter(
      TaskFilter(
        query: state.filter.query,
        categories: category == null ? const {} : {category},
        minBudget: state.filter.minBudget,
        maxBudget: state.filter.maxBudget,
        city: state.filter.city,
        mode: state.filter.mode,
        deadline: state.filter.deadline,
      ),
    );
  }

  void applyFilter(TaskFilter filter) => _setFilter(filter);

  void resetFilters() => _setFilter(TaskFilter.empty);

  void _setFilter(TaskFilter filter) {
    emit(state.copyWith(filter: filter));
    load();
  }

  Future<Map<String, AppUser>> _ownersOf(List<Task> tasks) {
    if (tasks.isEmpty) return Future.value(const {});
    return _repos.users.getByIds(tasks.map((t) => t.ownerId).toSet());
  }
}
