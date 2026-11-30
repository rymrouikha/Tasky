import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository(this._db);

  final InMemoryDatabase _db;

  // ---- Reading ------------------------------------------------------------

  @override
  Future<List<Task>> browse({
    required String viewerId,
    TaskFilter filter = TaskFilter.empty,
    int offset = 0,
    int limit = 20,
  }) async {
    await _db.simulateLatency();
    final now = _db.clock();
    final matches =
        _db.tasks
            .where((task) => _isVisibleInBrowse(task, viewerId, filter, now))
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return pageOf(matches, offset, limit);
  }

  @override
  Future<Task> getById(String id) async {
    await _db.simulateLatency();
    return _db.taskById(id);
  }

  @override
  Future<TaskDetails> details({
    required String taskId,
    required String viewerId,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);

    var applicationCount = 0;
    TaskApplication? mine;
    for (final application in _db.applications) {
      if (application.taskId != taskId) continue;
      applicationCount++;
      if (application.applicantId == viewerId) mine = application;
    }

    final providerId = task.assignedProviderId;
    return TaskDetails(
      task: task,
      owner: _db.userById(task.ownerId),
      assignedProvider: providerId == null ? null : _db.userById(providerId),
      applicationCount: applicationCount,
      myApplication: mine,
      hasReviewed: _db.reviews.any(
        (r) => r.taskId == taskId && r.authorId == viewerId,
      ),
      viewerState: TaskDetails.resolveViewerState(
        task: task,
        viewerId: viewerId,
        myApplication: mine,
      ),
    );
  }

  @override
  Future<List<Task>> tasksOwnedBy(String userId) async {
    await _db.simulateLatency();
    return _db.tasks.where((t) => t.ownerId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<Task>> tasksInvolving(String providerId) async {
    await _db.simulateLatency();
    final appliedTaskIds = _db.applications
        .where((a) => a.applicantId == providerId)
        .map((a) => a.taskId)
        .toSet();
    return _db.tasks
        .where(
          (t) =>
              t.ownerId != providerId &&
              (appliedTaskIds.contains(t.id) ||
                  t.assignedProviderId == providerId ||
                  t.directRequestToId == providerId),
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// All the rules of the public task list in one place.
  bool _isVisibleInBrowse(
    Task task,
    String viewerId,
    TaskFilter filter,
    DateTime now,
  ) {
    if (task.status != TaskStatus.open) return false;
    if (task.ownerId == viewerId) return false;
    if (task.isDirectRequest) return false; // Private: sent to one provider.
    if (_db.isBlockedBetween(viewerId, task.ownerId)) return false;

    final query = filter.query.trim().toLowerCase();
    if (query.isNotEmpty &&
        !task.title.toLowerCase().contains(query) &&
        !task.description.toLowerCase().contains(query)) {
      return false;
    }
    if (filter.categories.isNotEmpty &&
        !filter.categories.contains(task.category)) {
      return false;
    }
    final minBudget = filter.minBudget;
    if (minBudget != null && task.budget < minBudget) return false;
    final maxBudget = filter.maxBudget;
    if (maxBudget != null && task.budget > maxBudget) return false;
    if (filter.mode != null && task.mode != filter.mode) return false;
    // Remote tasks can be done from anywhere, so only in-person tasks are
    // restricted by city.
    if (filter.city != null &&
        task.mode == WorkMode.inPerson &&
        task.city != filter.city) {
      return false;
    }
    final daysLeft = task.daysLeft(now);
    switch (filter.deadline) {
      case DeadlineFilter.any:
        break;
      case DeadlineFilter.thisWeek:
        if (daysLeft > 7) return false;
      case DeadlineFilter.thisMonth:
        if (daysLeft > 30) return false;
    }
    return true;
  }

  // ---- Writing ------------------------------------------------------------

  @override
  Future<Task> createTask({
    required String ownerId,
    required String title,
    required String description,
    required TaskCategory category,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    String? city,
    String? directRequestToId,
  }) async {
    await _db.simulateLatency();
    final owner = _db.userById(ownerId);
    _validateContent(
      title: title,
      description: description,
      budget: budget,
      deadline: deadline,
      mode: mode,
      city: city,
    );

    if (directRequestToId != null) {
      if (directRequestToId == ownerId) {
        throw RepositoryException.invalidInput('You cannot hire yourself.');
      }
      final provider = _db.userById(directRequestToId);
      if (!provider.canBeHired) {
        throw RepositoryException.invalidState('This user offers no skills.');
      }
      if (_db.isBlockedBetween(ownerId, directRequestToId)) {
        throw RepositoryException.notAllowed('This user is blocked.');
      }
    }

    final task = Task(
      id: _db.newId('t'),
      ownerId: ownerId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      budget: budget,
      deadline: _dateOnly(deadline),
      mode: mode,
      city: _cleanCity(city),
      createdAt: _db.clock(),
      directRequestToId: directRequestToId,
    );
    _db.saveTask(task);

    if (directRequestToId != null) {
      _db.notify(
        userId: directRequestToId,
        type: NotificationType.directRequest,
        taskId: task.id,
        taskTitle: task.title,
        actorName: owner.name,
      );
    }
    return task;
  }

  @override
  Future<Task> updateTask({
    required String taskId,
    required String actorId,
    required String title,
    required String description,
    required TaskCategory category,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    String? city,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    if (task.ownerId != actorId) {
      throw RepositoryException.notAllowed('Only the owner can edit a task.');
    }
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('Only open tasks can be edited.');
    }
    _validateContent(
      title: title,
      description: description,
      budget: budget,
      deadline: deadline,
      mode: mode,
      city: city,
    );
    final saved = task.copyWith(
      title: title.trim(),
      description: description.trim(),
      category: category,
      budget: budget,
      deadline: _dateOnly(deadline),
      mode: mode,
      city: _cleanCity(city),
    );
    _db.saveTask(saved);
    return saved;
  }

  @override
  Future<Task> cancelTask({
    required String taskId,
    required String actorId,
    String? reason,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    final isOwner = actorId == task.ownerId;
    final isAssignedProvider = actorId == task.assignedProviderId;
    if (!isOwner && !isAssignedProvider) {
      throw RepositoryException.notAllowed('You are not part of this task.');
    }

    final cleanReason = reason?.trim();
    switch (task.status) {
      case TaskStatus.open:
        if (!isOwner) {
          throw RepositoryException.notAllowed(
            'Only the owner can close an open task.',
          );
        }
      case TaskStatus.assigned:
        // Cancelling work that already started needs a short explanation
        // (open decision no. 4 in the screen plan).
        if (cleanReason == null || cleanReason.length < 3) {
          throw RepositoryException.invalidInput('A reason is required.');
        }
      case TaskStatus.completed:
      case TaskStatus.cancelled:
        throw RepositoryException.invalidState(
          'A completed or cancelled task cannot be cancelled.',
        );
    }

    final saved = task.copyWith(
      status: TaskStatus.cancelled,
      cancelReason: cleanReason,
    );
    _db.saveTask(saved);

    // Tell the other side.
    final actor = _db.userById(actorId);
    final String? recipient = task.status == TaskStatus.assigned
        ? (isOwner ? task.assignedProviderId : task.ownerId)
        : task.directRequestToId; // Open direct request: tell the provider.
    if (recipient != null) {
      _db.notify(
        userId: recipient,
        type: NotificationType.taskCancelled,
        taskId: task.id,
        taskTitle: task.title,
        actorName: actor.name,
      );
    }
    return saved;
  }

  @override
  Future<Task> markCompleted({
    required String taskId,
    required String providerId,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    if (task.assignedProviderId != providerId) {
      throw RepositoryException.notAllowed(
        'Only the assigned provider can do this.',
      );
    }
    if (task.status != TaskStatus.assigned) {
      throw RepositoryException.invalidState('The task is not in progress.');
    }
    if (task.providerMarkedDone) {
      throw RepositoryException.invalidState('Already marked as completed.');
    }
    final saved = task.copyWith(providerMarkedDone: true);
    _db.saveTask(saved);
    _db.notify(
      userId: task.ownerId,
      type: NotificationType.taskMarkedDone,
      taskId: task.id,
      taskTitle: task.title,
      actorName: _db.userById(providerId).name,
    );
    return saved;
  }

  @override
  Future<Task> confirmCompletion({
    required String taskId,
    required String clientId,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    if (task.ownerId != clientId) {
      throw RepositoryException.notAllowed('Only the owner can confirm.');
    }
    if (task.status != TaskStatus.assigned || !task.providerMarkedDone) {
      throw RepositoryException.invalidState(
        'The provider has not marked this task as done.',
      );
    }
    final providerId = task.assignedProviderId!;
    final saved = task.copyWith(status: TaskStatus.completed);
    _db.saveTask(saved);

    // Invite both people to leave their review.
    _db.notify(
      userId: clientId,
      type: NotificationType.reviewReminder,
      taskId: task.id,
      taskTitle: task.title,
      actorName: _db.userById(providerId).name,
    );
    _db.notify(
      userId: providerId,
      type: NotificationType.reviewReminder,
      taskId: task.id,
      taskTitle: task.title,
      actorName: _db.userById(clientId).name,
    );
    return saved;
  }

  @override
  Future<Task> respondToDirectRequest({
    required String taskId,
    required String providerId,
    required bool accept,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    if (task.directRequestToId != providerId) {
      throw RepositoryException.notAllowed(
        'This request is not addressed to you.',
      );
    }
    if (task.status != TaskStatus.open) {
      throw RepositoryException.invalidState('This request is no longer open.');
    }
    final provider = _db.userById(providerId);
    final saved = accept
        ? task.copyWith(
            status: TaskStatus.assigned,
            assignedProviderId: providerId,
          )
        : task.copyWith(status: TaskStatus.cancelled);
    _db.saveTask(saved);
    _db.notify(
      userId: task.ownerId,
      type: accept
          ? NotificationType.directRequestAccepted
          : NotificationType.taskCancelled,
      taskId: task.id,
      taskTitle: task.title,
      actorName: provider.name,
    );
    return saved;
  }

  // ---- Validation helpers -------------------------------------------------

  /// Rules shared by createTask and updateTask (limits come from the screen
  /// plan: title 60 characters, description 500).
  void _validateContent({
    required String title,
    required String description,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    required String? city,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty || cleanTitle.length > 60) {
      throw RepositoryException.invalidInput(
        'Title must be 1 to 60 characters.',
      );
    }
    final cleanDescription = description.trim();
    if (cleanDescription.isEmpty || cleanDescription.length > 500) {
      throw RepositoryException.invalidInput(
        'Description must be 1 to 500 characters.',
      );
    }
    if (budget <= 0) {
      throw RepositoryException.invalidInput('Budget must be greater than 0.');
    }
    if (_dateOnly(deadline).isBefore(_dateOnly(_db.clock()))) {
      throw RepositoryException.invalidInput(
        'The deadline cannot be in the past.',
      );
    }
    if (mode == WorkMode.inPerson && _cleanCity(city) == null) {
      throw RepositoryException.invalidInput('A city is required in person.');
    }
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  String? _cleanCity(String? city) {
    final trimmed = city?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
