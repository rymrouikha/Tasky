import 'package:tasky/data/models/models.dart';

/// The in-app notification list (feature F11). Local deadline reminders are
/// scheduled by the UI layer later; push notifications are not in version 1.
abstract interface class NotificationRepository {
  /// Newest first.
  Future<List<AppNotification>> forUser(String userId);

  /// Number shown on the bell.
  Future<int> unreadCount(String userId);

  Future<void> markRead(String notificationId);

  Future<void> markAllRead(String userId);

  /// T7 "Plus tard": keeps a review reminder in H5 for this user.
  Future<void> addReviewReminder({
    required String userId,
    required String taskId,
    required String taskTitle,
    String? actorName,
  });
}
