import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum TaskDetailsStatus { loading, loaded, failed }

/// What T1 shows: the read model plus the person card's numbers.
class TaskDetailsData {
  const TaskDetailsData({
    required this.details,
    required this.personStats,
    required this.ownerTaskCount,
  });

  final TaskDetails details;

  /// Stats of the person in the card: the client for a provider, the
  /// assigned provider for the client.
  final UserStats personStats;

  /// Tasks posted by the client ("12 missions publiées").
  final int ownerTaskCount;

  Task get task => details.task;
  TaskViewerState get viewerState => details.viewerState;

  /// The person card: the client for providers, the assigned provider for
  /// the client (null while the owner's task is still open).
  AppUser? get person => viewerState.isOwner
      ? details.assignedProvider
      : (viewerState == TaskViewerState.unavailable ? null : details.owner);

  /// The other person of an assigned or finished task ("Noter Amina").
  AppUser? get otherParty =>
      viewerState.isOwner ? details.assignedProvider : details.owner;
}

/// What an action did, for the snackbar.
enum TaskAction {
  markedDone,
  confirmed,
  cancelled,
  closed,
  directAccepted,
  directDeclined,
  withdrawn,
}

class TaskDetailsState {
  const TaskDetailsState({
    this.status = TaskDetailsStatus.loading,
    this.data,
    this.busy = false,
    this.lastAction,
    this.actionCount = 0,
    this.failureCount = 0,
  });

  final TaskDetailsStatus status;
  final TaskDetailsData? data;

  /// An action is running: the bottom bar is disabled.
  final bool busy;

  final TaskAction? lastAction;

  /// Increase after each successful / failed action (snackbars).
  final int actionCount;
  final int failureCount;

  TaskDetailsState copyWith({
    TaskDetailsStatus? status,
    TaskDetailsData? data,
    bool? busy,
    TaskAction? lastAction,
    int? actionCount,
    int? failureCount,
  }) {
    return TaskDetailsState(
      status: status ?? this.status,
      data: data ?? this.data,
      busy: busy ?? this.busy,
      lastAction: lastAction ?? this.lastAction,
      actionCount: actionCount ?? this.actionCount,
      failureCount: failureCount ?? this.failureCount,
    );
  }
}

/// T1 "Détails de la mission": loads the task for this viewer and runs the
/// actions the bottom bar offers.
class TaskDetailsCubit extends Cubit<TaskDetailsState> {
  TaskDetailsCubit(this._repos, {required this.taskId, required this.viewerId})
    : super(const TaskDetailsState());

  final AppRepositories _repos;
  final String taskId;
  final String viewerId;

  Future<void> load() async {
    emit(state.copyWith(status: TaskDetailsStatus.loading));
    try {
      final details = await _repos.tasks.details(
        taskId: taskId,
        viewerId: viewerId,
      );
      final personId = details.viewerState.isOwner
          ? details.assignedProvider?.id
          : details.owner.id;
      final more = await Future.wait([
        personId == null
            ? Future.value(UserStats.empty)
            : _repos.users.statsFor(personId),
        _repos.tasks.tasksOwnedBy(details.owner.id),
      ]);
      emit(
        state.copyWith(
          status: TaskDetailsStatus.loaded,
          data: TaskDetailsData(
            details: details,
            personStats: more[0] as UserStats,
            ownerTaskCount: (more[1] as List<Task>).length,
          ),
        ),
      );
    } on RepositoryException {
      emit(state.copyWith(status: TaskDetailsStatus.failed));
    }
  }

  /// Provider: "Marquer comme terminée".
  Future<ReturnResult> markCompleted() => _run(
    TaskAction.markedDone,
    () => _repos.tasks.markCompleted(taskId: taskId, providerId: viewerId),
  );

  /// Client: "Confirmer la fin".
  Future<ReturnResult> confirmCompletion() => _run(
    TaskAction.confirmed,
    () => _repos.tasks.confirmCompletion(taskId: taskId, clientId: viewerId),
  );

  /// Cancels an assigned task ([reason] required) or closes an open one.
  Future<ReturnResult> cancel({String? reason}) {
    final open = state.data?.task.status == TaskStatus.open;
    return _run(
      open ? TaskAction.closed : TaskAction.cancelled,
      () => _repos.tasks.cancelTask(
        taskId: taskId,
        actorId: viewerId,
        reason: reason,
      ),
    );
  }

  /// Provider: answer a direct request.
  Future<ReturnResult> respondToDirectRequest({required bool accept}) => _run(
    accept ? TaskAction.directAccepted : TaskAction.directDeclined,
    () => _repos.tasks.respondToDirectRequest(
      taskId: taskId,
      providerId: viewerId,
      accept: accept,
    ),
  );

  /// Provider: take back my pending application.
  Future<ReturnResult> withdrawApplication() => _run(
    TaskAction.withdrawn,
    () => _repos.applications.withdraw(taskId: taskId, applicantId: viewerId),
  );

  Future<ReturnResult> _run(
    TaskAction action,
    Future<void> Function() call,
  ) async {
    if (state.busy) return const ReturnResult.failure('Already busy.');
    emit(state.copyWith(busy: true));
    try {
      await call();
      emit(
        state.copyWith(
          busy: false,
          lastAction: action,
          actionCount: state.actionCount + 1,
        ),
      );
      await load();
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(busy: false, failureCount: state.failureCount + 1));
      return ReturnResult.failure(e.message);
    }
  }
}
