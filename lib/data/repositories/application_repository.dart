import 'package:tasky/data/models/models.dart';

/// Applying to tasks and choosing a provider (matching mode 1, feature F6).
abstract interface class ApplicationRepository {
  /// Applications received by a task, newest first. Only the task owner may
  /// read them.
  Future<List<TaskApplication>> forTask({
    required String taskId,
    required String actorId,
  });

  /// How many applications a task has (for "3 applications" labels).
  Future<int> countForTask(String taskId);

  /// The applicant's own application to this task, or null if none.
  Future<TaskApplication?> myApplication({
    required String taskId,
    required String applicantId,
  });

  /// Every application sent by this provider.
  Future<List<TaskApplication>> byApplicant(String applicantId);

  /// Applies to an open task. The message needs at least 10 characters.
  Future<TaskApplication> apply({
    required String taskId,
    required String applicantId,
    required String message,
  });

  /// The client picks an applicant. In one step this assigns the task, marks
  /// the other applications as not selected and notifies everyone.
  /// Returns the updated task.
  Future<Task> accept({
    required String applicationId,
    required String clientId,
  });
}
