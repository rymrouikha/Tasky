import 'package:tasky/data/models/models.dart';

/// Everything about tasks and their status (features F4, F5, F7, F8).
///
/// Methods that change a task take the id of the person acting ([actorId],
/// `clientId`, `providerId`) and check that this person may do it. A real
/// backend enforces the same rules with access policies, so the screens never
/// have to know where the rules live.
abstract interface class TaskRepository {
  /// Public task list (H3): open tasks not owned by the viewer, excluding
  /// direct requests and blocked users. Newest first, paged.
  Future<List<Task>> browse({
    required String viewerId,
    TaskFilter filter = TaskFilter.empty,
    int offset = 0,
    int limit = 20,
  });

  Future<Task> getById(String id);

  /// Everything the Task details screen (T1) needs in ONE call: the task, its
  /// owner, the assigned provider, the application count, the viewer's own
  /// application, whether the viewer already reviewed, and the
  /// [TaskViewerState] that decides the bottom bar.
  Future<TaskDetails> details({
    required String taskId,
    required String viewerId,
  });

  /// Tasks posted by this user (client mode of My Tasks).
  Future<List<Task>> tasksOwnedBy(String userId);

  /// Tasks the provider applied to, was assigned, or received as a direct
  /// request (provider mode of My Tasks). The UI splits them into tabs using
  /// the task status and `ApplicationRepository.byApplicant`.
  Future<List<Task>> tasksInvolving(String providerId);

  /// Publishes a task. When [directRequestToId] is set the task is sent only
  /// to that provider instead of appearing in the public list.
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
  });

  /// Edits an OPEN task. Only its owner may do it.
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
  });

  /// Cancels (or "closes") a task. The owner may cancel an open or assigned
  /// task; the assigned provider may cancel an assigned task. A [reason] is
  /// required when the task is already assigned.
  Future<Task> cancelTask({
    required String taskId,
    required String actorId,
    String? reason,
  });

  /// The assigned provider says the work is done.
  Future<Task> markCompleted({
    required String taskId,
    required String providerId,
  });

  /// The client confirms the work is done: the task becomes completed.
  Future<Task> confirmCompletion({
    required String taskId,
    required String clientId,
  });

  /// The provider accepts or declines a direct request.
  Future<Task> respondToDirectRequest({
    required String taskId,
    required String providerId,
    required bool accept,
  });
}
