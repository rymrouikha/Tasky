import 'package:tasky/data/models/app_user.dart';
import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/task.dart';
import 'package:tasky/data/models/task_application.dart';

/// What the person looking at a task is, and where the task stands. It decides
/// the sticky bottom bar of T1, one value per row of the table in section 7 of
/// the screen plan.
///
/// The rules live in the data layer ([TaskDetails.resolveViewerState]) so the
/// ten cases are written ONCE and unit-tested, instead of being re-invented as
/// nested `if`s inside the screen.
enum TaskViewerState {
  /// Owner, open: "View applications (n)", Edit, Close.
  ownerOpen(isOwner: true),

  /// Owner, assigned: "Open chat", Contact, Cancel.
  ownerAssigned(isOwner: true),

  /// Owner, the provider marked it done: "Confirm completion".
  ownerAwaitingConfirmation(isOwner: true),

  /// Owner, completed: "Rate [Name]" or "Reviewed", "Hire again".
  ownerCompleted(isOwner: true),

  /// Provider, open, not applied yet: "Apply".
  providerCanApply(isOwner: false),

  /// Provider, open, already applied: "Applied" (disabled).
  providerApplied(isOwner: false),

  /// Provider, open direct request addressed to me: "Accept" / "Decline".
  providerDirectRequest(isOwner: false),

  /// Provider, assigned to me: "Mark as completed", Open chat, Cancel.
  providerAssigned(isOwner: false),

  /// Provider, I marked it done: "Waiting for confirmation" (disabled).
  providerAwaitingConfirmation(isOwner: false),

  /// Provider, completed: "Rate [Name]" or "Reviewed".
  providerCompleted(isOwner: false),

  /// Anyone else, or any user on a cancelled task: "No longer available".
  unavailable(isOwner: false);

  const TaskViewerState({required this.isOwner});

  /// True for the four owner states.
  final bool isOwner;
}

/// Everything T1 needs, assembled in one call by `TaskRepository.details`
/// (a "read model", like `ChatThread`).
class TaskDetails {
  const TaskDetails({
    required this.task,
    required this.owner,
    required this.viewerState,
    this.assignedProvider,
    this.applicationCount = 0,
    this.myApplication,
    this.hasReviewed = false,
  });

  final Task task;

  /// The client. Shown in the person card for providers.
  final AppUser owner;

  /// Null until the task is assigned. Shown in the person card for the owner.
  final AppUser? assignedProvider;

  /// For "12 applications" and "View applications (n)".
  final int applicationCount;

  /// The viewer's own application, or null.
  final TaskApplication? myApplication;

  /// True when the viewer already reviewed this task ("Rate" -> "Reviewed").
  final bool hasReviewed;

  final TaskViewerState viewerState;

  /// Works out [TaskViewerState] from the plain facts. Pure function: no I/O,
  /// no clock, so it is trivial to test.
  static TaskViewerState resolveViewerState({
    required Task task,
    required String viewerId,
    TaskApplication? myApplication,
  }) {
    final isOwner = task.ownerId == viewerId;
    final isAssignedProvider = task.assignedProviderId == viewerId;

    switch (task.status) {
      case TaskStatus.cancelled:
        return TaskViewerState.unavailable;
      case TaskStatus.open:
        if (isOwner) return TaskViewerState.ownerOpen;
        if (task.directRequestToId == viewerId) {
          return TaskViewerState.providerDirectRequest;
        }
        // A direct request for somebody else is private.
        if (task.isDirectRequest) return TaskViewerState.unavailable;
        if (myApplication != null) return TaskViewerState.providerApplied;
        return TaskViewerState.providerCanApply;
      case TaskStatus.assigned:
        if (isOwner) {
          return task.providerMarkedDone
              ? TaskViewerState.ownerAwaitingConfirmation
              : TaskViewerState.ownerAssigned;
        }
        if (isAssignedProvider) {
          return task.providerMarkedDone
              ? TaskViewerState.providerAwaitingConfirmation
              : TaskViewerState.providerAssigned;
        }
        return TaskViewerState.unavailable;
      case TaskStatus.completed:
        if (isOwner) return TaskViewerState.ownerCompleted;
        if (isAssignedProvider) return TaskViewerState.providerCompleted;
        return TaskViewerState.unavailable;
    }
  }
}
