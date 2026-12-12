import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum ApplicationsStatus { loading, loaded, failed }

enum ApplicationsSort { newest, bestRated }

class ApplicationsState {
  const ApplicationsState({
    this.status = ApplicationsStatus.loading,
    this.task,
    this.applications = const [],
    this.users = const {},
    this.stats = const {},
    this.sort = ApplicationsSort.newest,
    this.acceptingId,
    this.acceptedCount = 0,
    this.failureCount = 0,
  });

  final ApplicationsStatus status;
  final Task? task;
  final List<TaskApplication> applications;
  final Map<String, AppUser> users;
  final Map<String, UserStats> stats;
  final ApplicationsSort sort;

  /// Application id whose accept call is running.
  final String? acceptingId;
  final int acceptedCount;
  final int failureCount;

  bool get canAccept => task?.status == TaskStatus.open;

  /// Newest first (repository order) or best rated first.
  List<TaskApplication> get visibleApplications {
    final list = [...applications];
    if (sort == ApplicationsSort.bestRated) {
      list.sort((a, b) {
        final ra = (stats[a.applicantId] ?? UserStats.empty).providerRating;
        final rb = (stats[b.applicantId] ?? UserStats.empty).providerRating;
        final byAverage = rb.average.compareTo(ra.average);
        if (byAverage != 0) return byAverage;
        return rb.count.compareTo(ra.count);
      });
    }
    return list;
  }

  ApplicationsState copyWith({
    ApplicationsStatus? status,
    Task? task,
    List<TaskApplication>? applications,
    Map<String, AppUser>? users,
    Map<String, UserStats>? stats,
    ApplicationsSort? sort,
    String? acceptingId,
    bool clearAccepting = false,
    int? acceptedCount,
    int? failureCount,
  }) {
    return ApplicationsState(
      status: status ?? this.status,
      task: task ?? this.task,
      applications: applications ?? this.applications,
      users: users ?? this.users,
      stats: stats ?? this.stats,
      sort: sort ?? this.sort,
      acceptingId: clearAccepting ? null : (acceptingId ?? this.acceptingId),
      acceptedCount: acceptedCount ?? this.acceptedCount,
      failureCount: failureCount ?? this.failureCount,
    );
  }
}

/// T4 "Candidatures": applications received on one task, sorted and accepted.
class ApplicationsCubit extends Cubit<ApplicationsState> {
  ApplicationsCubit(this._repos, {required this.taskId, required this.actorId})
    : super(const ApplicationsState());

  final AppRepositories _repos;
  final String taskId;
  final String actorId;

  Future<void> load() async {
    emit(state.copyWith(status: ApplicationsStatus.loading));
    try {
      final results = await Future.wait<Object>([
        _repos.applications.forTask(taskId: taskId, actorId: actorId),
        _repos.tasks.getById(taskId),
      ]);
      final applications = results[0] as List<TaskApplication>;
      final task = results[1] as Task;

      final users = applications.isEmpty
          ? const <String, AppUser>{}
          : await _repos.users.getByIds(applications.map((a) => a.applicantId));
      final stats = applications.isEmpty
          ? const <String, UserStats>{}
          : await _repos.users.statsForMany(
              applications.map((a) => a.applicantId),
            );

      emit(
        state.copyWith(
          status: ApplicationsStatus.loaded,
          task: task,
          applications: applications,
          users: users,
          stats: stats,
          clearAccepting: true,
        ),
      );
    } on RepositoryException {
      emit(state.copyWith(status: ApplicationsStatus.failed));
    }
  }

  void setSort(ApplicationsSort sort) => emit(state.copyWith(sort: sort));

  /// Succeeds when the task was assigned to this applicant.
  Future<ReturnResult> accept(String applicationId) async {
    if (state.acceptingId != null) {
      return const ReturnResult.failure('Already accepting.');
    }
    emit(state.copyWith(acceptingId: applicationId));
    try {
      await _repos.applications.accept(
        applicationId: applicationId,
        clientId: actorId,
      );
      emit(
        state.copyWith(
          acceptedCount: state.acceptedCount + 1,
          clearAccepting: true,
        ),
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(
        state.copyWith(
          failureCount: state.failureCount + 1,
          clearAccepting: true,
        ),
      );
      return ReturnResult.failure(e.message);
    }
  }
}
