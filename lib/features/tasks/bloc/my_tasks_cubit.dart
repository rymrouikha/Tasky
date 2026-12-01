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
    this.users = const {},
  });

  final MyTasksStatus status;
  final String viewerId;
  final List<Task> clientTasks;
  final List<Task> providerTasks;
  final Map<String, int> applicationCounts;
  final Map<String, TaskApplication> myApplications;

  /// The other person of each task, for the context line.
  final Map<String, AppUser> users;

  /// Tasks of the current tab, in client or provider mode.
  List<Task> tasksFor(AppMode mode, MyTasksTab tab) {
    if (mode == AppMode.client) {
      return _withStatus(clientTasks, _statusOf(tab));
    }
    return switch (tab) {
      // "Candidatures": direct requests first, then applications still open,
      // then tasks where someone else was chosen ("Not selected").
      MyTasksTab.open => _providerApplied(),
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

  AppUser? otherParty(Task task) =>
      users[viewerId == task.ownerId
          ? (task.assignedProviderId ?? '')
          : task.ownerId];

  List<Task> _providerApplied() {
    final tasks =
        providerTasks.where((task) {
          if (task.status == TaskStatus.cancelled) return false;
          if (task.assignedProviderId == viewerId) return false;
          return task.status == TaskStatus.open ||
              task.assignedProviderId != null;
        }).toList()..sort((a, b) {
          final aDirect = a.isDirectRequest && a.status == TaskStatus.open;
          final bDirect = b.isDirectRequest && b.status == TaskStatus.open;
          if (aDirect != bDirect) return aDirect ? -1 : 1;
          return b.createdAt.compareTo(a.createdAt);
        });
    return tasks;
  }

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

      final otherIds = <String>{
        for (final task in owned)
          if (task.assignedProviderId != null) task.assignedProviderId!,
        for (final task in involving) task.ownerId,
      };
      final users = otherIds.isEmpty
          ? const <String, AppUser>{}
          : await _repos.users.getByIds(otherIds);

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
          users: users,
        ),
      );
    } on RepositoryException {
      emit(const MyTasksState(status: MyTasksStatus.failed));
    }
  }
}
