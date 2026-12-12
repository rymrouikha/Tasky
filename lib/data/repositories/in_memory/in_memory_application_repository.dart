import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemoryApplicationRepository implements ApplicationRepository {
  InMemoryApplicationRepository(this._db);

  final InMemoryDatabase _db;

  @override
  Future<List<TaskApplication>> forTask({
    required String taskId,
    required String actorId,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    if (task.ownerId != actorId) {
      throw RepositoryException.notAllowed(
        'Only the owner can read the applications.',
      );
    }
    return _db.applications.where((a) => a.taskId == taskId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<int> countForTask(String taskId) async {
    await _db.simulateLatency();
    return _db.applications.where((a) => a.taskId == taskId).length;
  }

  @override
  Future<Map<String, int>> countsForTasks(Iterable<String> taskIds) async {
    await _db.simulateLatency();
    final counts = <String, int>{for (final id in taskIds) id: 0};
    for (final application in _db.applications) {
      final current = counts[application.taskId];
      if (current != null) counts[application.taskId] = current + 1;
    }
    return counts;
  }

  @override
  Future<int> pendingCountForOwner(String ownerId) async {
    await _db.simulateLatency();
    final openTaskIds = {
      for (final task in _db.tasks)
        if (task.ownerId == ownerId && task.status == TaskStatus.open) task.id,
    };
    return _db.applications
        .where(
          (a) =>
              a.status == ApplicationStatus.pending &&
              openTaskIds.contains(a.taskId),
        )
        .length;
  }

  @override
  Future<TaskApplication?> myApplication({
    required String taskId,
    required String applicantId,
  }) async {
    await _db.simulateLatency();
    for (final application in _db.applications) {
      if (application.taskId == taskId &&
          application.applicantId == applicantId) {
        return application;
      }
    }
    return null;
  }

  @override
  Future<List<TaskApplication>> byApplicant(String applicantId) async {
    await _db.simulateLatency();
    return _db.applications.where((a) => a.applicantId == applicantId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<TaskApplication> apply({
    required String taskId,
    required String applicantId,
    required String message,
  }) async {
    await _db.simulateLatency();
    final applicant = _db.userById(applicantId);
    final task = _db.taskById(taskId);
    final cleanMessage = message.trim();

    if (cleanMessage.length < 10 || cleanMessage.length > 300) {
      throw RepositoryException.invalidInput(
        'The message must have 10 to 300 characters.',
      );
    }
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('This task is no longer open.');
    }
    if (task.isDirectRequest) {
      throw RepositoryException.invalidState(
        'A direct request cannot receive applications.',
      );
    }
    if (task.ownerId == applicantId) {
      throw RepositoryException.notAllowed(
        'You cannot apply to your own task.',
      );
    }
    if (_db.isBlockedBetween(applicantId, task.ownerId)) {
      throw RepositoryException.notAllowed('This user is blocked.');
    }
    final alreadyApplied = _db.applications.any(
      (a) => a.taskId == taskId && a.applicantId == applicantId,
    );
    if (alreadyApplied) {
      throw RepositoryException.invalidState(
        'You already applied to this task.',
      );
    }

    final application = TaskApplication(
      id: _db.newId('a'),
      taskId: taskId,
      applicantId: applicantId,
      message: cleanMessage,
      createdAt: _db.clock(),
    );
    _db.saveApplication(application);
    _db.notify(
      userId: task.ownerId,
      type: NotificationType.newApplication,
      taskId: task.id,
      taskTitle: task.title,
      actorName: applicant.name,
    );
    return application;
  }

  @override
  Future<Task> accept({
    required String applicationId,
    required String clientId,
  }) async {
    await _db.simulateLatency();
    final application = _db.applicationById(applicationId);
    final task = _db.taskById(application.taskId);

    if (task.ownerId != clientId) {
      throw RepositoryException.notAllowed('Only the owner can accept.');
    }
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('This task is no longer open.');
    }
    if (application.status != ApplicationStatus.pending) {
      throw RepositoryException.invalidState(
        'This application was already handled.',
      );
    }

    // ONE logical operation, three effects. A real backend would run them in
    // a single transaction so they cannot be applied halfway.
    // 1. Assign the task.
    final assigned = task.copyWith(
      status: TaskStatus.assigned,
      assignedProviderId: application.applicantId,
    );
    _db.saveTask(assigned);

    // 2. Mark the chosen application and the others.
    for (final other
        in _db.applications.where((a) => a.taskId == task.id).toList()) {
      final isChosen = other.id == application.id;
      _db.saveApplication(
        other.copyWith(
          status: isChosen
              ? ApplicationStatus.accepted
              : ApplicationStatus.notSelected,
        ),
      );
      // 3. Tell each applicant the outcome.
      _db.notify(
        userId: other.applicantId,
        type: isChosen
            ? NotificationType.applicationAccepted
            : NotificationType.applicationNotSelected,
        taskId: task.id,
        taskTitle: task.title,
        actorName: _db.userById(clientId).name,
      );
    }
    return assigned;
  }
    @override
  Future<void> withdraw({
    required String taskId,
    required String applicantId,
  }) async {
    await _db.simulateLatency();
    final mine = _db.applications
        .where((a) => a.taskId == taskId && a.applicantId == applicantId)
        .firstOrNull;
    if (mine == null) throw RepositoryException.notFound('Application');
    if (mine.status != ApplicationStatus.pending ||
        _db.taskById(taskId).status != TaskStatus.open) {
      throw RepositoryException.invalidState(
        'This application can no longer be withdrawn.',
      );
    }
    _db.applications.removeWhere((a) => a.id == mine.id);
  }
}
