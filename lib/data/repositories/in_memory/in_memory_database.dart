import 'dart:async';

import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repository_exception.dart';

/// How long a review stays hidden when the other person never reviews.
const Duration reviewRevealDelay = Duration(days: 14);

/// The fake "server": ONE object holding all the data in memory.
///
/// WHY ONE SHARED OBJECT: accepting an applicant changes the application, the
/// task and the notifications at the same time. If each repository kept its
/// own private list, those changes could not be done consistently. A real
/// backend (Supabase, Firebase) is also one shared database, so this mirrors
/// the real architecture.
///
/// This class is internal to the in-memory implementation. Screens never see
/// it; they only talk to the repository interfaces.
class InMemoryDatabase {
  InMemoryDatabase({required this.latency, required this.clock});

  /// Artificial delay applied to every call so loading skeletons, retry and
  /// double-tap bugs show up during development. Use [Duration.zero] in tests.
  final Duration latency;

  /// The current time. Injected so tests can freeze it and the seed data can
  /// be built relative to "now" (a hardcoded date goes stale and makes
  /// deadlines "overdue" a week later).
  final DateTime Function() clock;

  // ---- Tables -------------------------------------------------------------
  final List<AppUser> users = [];
  final List<Task> tasks = [];
  final List<TaskApplication> applications = [];
  final List<Review> reviews = [];
  final List<Message> messages = [];
  final List<AppNotification> notifications = [];
  final List<Report> reports = [];

  /// blocker id -> ids of the users they blocked.
  final Map<String, Set<String>> blocks = {};

  /// "taskId|userId" -> when that user last opened that chat.
  final Map<String, DateTime> _lastRead = {};

  /// Fires after every chat change so `watchMessages` streams can refresh.
  final StreamController<void> messageChanges =
      StreamController<void>.broadcast();

  /// Id of the signed-in user, null when signed out.
  String? currentUserId;

  // Starts high so generated ids never collide with the ids used in seed data.
  int _counter = 1000;

  // ---- Helpers ------------------------------------------------------------

  /// Unique id such as "t_1001".
  String newId(String prefix) => '${prefix}_${_counter++}';

  Future<void> simulateLatency() => Future<void>.delayed(latency);

  AppUser userById(String id) {
    for (final user in users) {
      if (user.id == id) return user;
    }
    throw RepositoryException.notFound('User');
  }

  AppUser? userByPhone(String phone) {
    for (final user in users) {
      if (user.phone == phone) return user;
    }
    return null;
  }

  Task taskById(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    throw RepositoryException.notFound('Task');
  }

  TaskApplication applicationById(String id) {
    for (final application in applications) {
      if (application.id == id) return application;
    }
    throw RepositoryException.notFound('Application');
  }

  // Immutable models are "saved" by replacing the old object in the list.
  void saveUser(AppUser user) => _save(users, (u) => u.id == user.id, user);
  void saveTask(Task task) => _save(tasks, (t) => t.id == task.id, task);
  void saveApplication(TaskApplication application) =>
      _save(applications, (a) => a.id == application.id, application);
  void saveNotification(AppNotification notification) =>
      _save(notifications, (n) => n.id == notification.id, notification);

  void _save<T>(List<T> list, bool Function(T) matches, T item) {
    final index = list.indexWhere(matches);
    if (index < 0) {
      list.add(item);
    } else {
      list[index] = item;
    }
  }

  /// Records an event for [userId]. In a real backend this would be done by
  /// the server; here the repositories call it when something happens.
  void notify({
    required String userId,
    required NotificationType type,
    String? taskId,
    String? taskTitle,
    String? actorName,
  }) {
    notifications.add(
      AppNotification(
        id: newId('n'),
        userId: userId,
        type: type,
        createdAt: clock(),
        taskId: taskId,
        taskTitle: taskTitle,
        actorName: actorName,
      ),
    );
  }

  /// True if either person blocked the other.
  bool isBlockedBetween(String a, String b) =>
      (blocks[a]?.contains(b) ?? false) || (blocks[b]?.contains(a) ?? false);

  // ---- Chat read markers --------------------------------------------------

  DateTime lastReadAt(String taskId, String userId) =>
      _lastRead['$taskId|$userId'] ?? DateTime.fromMillisecondsSinceEpoch(0);

  void markRead(String taskId, String userId) =>
      _lastRead['$taskId|$userId'] = clock();

  // ---- Reviews ------------------------------------------------------------

  /// A review is public once the person it is about has reviewed the same
  /// task too, or once [reviewRevealDelay] has passed.
  bool isRevealed(Review review) {
    final counterpartReviewed = reviews.any(
      (other) =>
          other.taskId == review.taskId && other.authorId == review.targetId,
    );
    final expired = clock().difference(review.createdAt) >= reviewRevealDelay;
    return counterpartReviewed || expired;
  }

  /// Visible reviews received by [userId] in [role], newest first.
  List<Review> visibleReviews(String userId, ReviewRole role) {
    return reviews
        .where(
          (r) => r.targetId == userId && r.targetRole == role && isRevealed(r),
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // ---- Stats --------------------------------------------------------------

  /// Rating, review count and completed tasks of one person. Recomputed on
  /// every call from the reviews and tasks, so it cannot go stale.
  UserStats statsOf(String userId) {
    var asProvider = 0;
    var asClient = 0;
    for (final task in tasks) {
      if (task.status != TaskStatus.completed) continue;
      if (task.assignedProviderId == userId) asProvider++;
      if (task.ownerId == userId && task.assignedProviderId != null) {
        asClient++;
      }
    }
    return UserStats(
      providerRating: summaryOf(visibleReviews(userId, ReviewRole.asProvider)),
      clientRating: summaryOf(visibleReviews(userId, ReviewRole.asClient)),
      tasksCompletedAsProvider: asProvider,
      tasksCompletedAsClient: asClient,
    );
  }

  // ---- Verification -------------------------------------------------------

  /// Stands in for the team's MANUAL review of a badge request. Real reviews
  /// happen outside the app; tests and demo controls call this to move a badge
  /// from "in review" to "verified" or "rejected".
  void resolveVerification({
    required String userId,
    required BadgeType type,
    required bool approved,
    VerificationRejection rejection = VerificationRejection.other,
  }) {
    final user = userById(userId);
    final rejections = {...user.rejections};
    if (approved) {
      rejections.remove(type);
    } else {
      rejections[type] = rejection;
    }
    saveUser(
      user.copyWith(
        verifications: {
          ...user.verifications,
          type: approved
              ? VerificationStatus.verified
              : VerificationStatus.rejected,
        },
        rejections: rejections,
      ),
    );
  }

  ReviewSummary summaryOf(List<Review> visible) {
    if (visible.isEmpty) return ReviewSummary.empty;
    final total = visible.fold<int>(0, (sum, r) => sum + r.rating);
    return ReviewSummary(
      average: total / visible.length,
      count: visible.length,
    );
  }
}

/// Returns one page of [items]. Shared by every paged list.
List<T> pageOf<T>(List<T> items, int offset, int limit) =>
    items.skip(offset).take(limit).toList();
