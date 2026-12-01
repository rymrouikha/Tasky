import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

enum MyTasksStatus { loading, loaded, failed }

enum MyTasksTab { open, assigned, completed, cancelled }

class MyTasksState {
  const MyTasksState({
    this.status = MyTasksStatus.loading,
    this.viewerId = '',
    this.clientTasks = const [],
    this.providerTasks = const [],
    this.applicationCounts = const {},
    this.myApplications = const {},
  });

  final MyTasksStatus status;
  final String viewerId;
  final List<Task> clientTasks;
  final List<Task> providerTasks;
  final Map<String, int> applicationCounts;
  final Map<String, TaskApplication> myApplications;

  /// Tasks of the current tab, in client or provider mode.
  List<Task> tasksFor(AppMode mode, MyTasksTab tab) {
    if (mode == AppMode.client) {
      return _withStatus(clientTasks, _statusOf(tab));
    }
    return switch (tab) {
      MyTasksTab.open => _withStatus(providerTasks, TaskStatus.open),
      MyTasksTab.assigned =>
        providerTasks
            .where(
              (t) =>
                  t.status == TaskStatus.assigned &&
                  t.assignedProviderId == viewerId,
            )
            .toList(),
      MyTasksTab.completed =>
        providerTasks
            .where(
              (t) =>
                  t.status == TaskStatus.completed &&
                  t.assignedProviderId == viewerId,
            )
            .toList(),
      MyTasksTab.cancelled =>
        providerTasks.where((t) => t.status == TaskStatus.cancelled).toList(),
    };
  }

  TaskApplication? applicationFor(String taskId) => myApplications[taskId];

  static TaskStatus _statusOf(MyTasksTab tab) => switch (tab) {
    MyTasksTab.open => TaskStatus.open,
    MyTasksTab.assigned => TaskStatus.assigned,
    MyTasksTab.completed => TaskStatus.completed,
    MyTasksTab.cancelled => TaskStatus.cancelled,
  };

  static List<Task> _withStatus(List<Task> tasks, TaskStatus status) =>
      tasks.where((t) => t.status == status).toList();
}

/// T6 "Mes Missions": the client's posted tasks and the provider's missions,
/// split in four status tabs. The mode comes from [SettingsCubit].
class MyTasksCubit extends Cubit<MyTasksState> {
  MyTasksCubit(this._repos, {required this.userId})
    : super(const MyTasksState());

  final AppRepositories _repos;
  final String userId;

  Future<void> load() async {
    emit(const MyTasksState(status: MyTasksStatus.loading));
    try {
      final owned = await _repos.tasks.tasksOwnedBy(userId);
      final results = await Future.wait<Object>([
        _repos.tasks.tasksInvolving(userId),
        _repos.applications.byApplicant(userId),
        _repos.applications.countsForTasks(owned.map((t) => t.id)),
      ]);
      final involving = results[0] as List<Task>;
      final applications = results[1] as List<TaskApplication>;
      final counts = results[2] as Map<String, int>;

      emit(
        MyTasksState(
          status: MyTasksStatus.loaded,
          viewerId: userId,
          clientTasks: owned,
          providerTasks: involving,
          applicationCounts: counts,
          myApplications: {
            for (final application in applications)
              application.taskId: application,
          },
        ),
      );
    } on RepositoryException {
      emit(const MyTasksState(status: MyTasksStatus.failed));
    }
  }
}
