import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemoryNotificationRepository implements NotificationRepository {
  InMemoryNotificationRepository(this._db);

  final InMemoryDatabase _db;

  @override
  Future<List<AppNotification>> forUser(String userId) async {
    await _db.simulateLatency();
    return _db.notifications.where((n) => n.userId == userId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<int> unreadCount(String userId) async {
    await _db.simulateLatency();
    return _db.notifications
        .where((n) => n.userId == userId && !n.isRead)
        .length;
  }

  @override
  Future<void> markRead(String notificationId) async {
    await _db.simulateLatency();
    for (final notification in _db.notifications.toList()) {
      if (notification.id == notificationId) {
        _db.saveNotification(notification.copyWith(isRead: true));
        return;
      }
    }
    throw RepositoryException.notFound('Notification');
  }

  @override
  Future<void> markAllRead(String userId) async {
    await _db.simulateLatency();
    for (final notification in _db.notifications.toList()) {
      if (notification.userId == userId && !notification.isRead) {
        _db.saveNotification(notification.copyWith(isRead: true));
      }
    }
  }

  @override
  Future<void> addReviewReminder({
    required String userId,
    required String taskId,
    required String taskTitle,
    String? actorName,
  }) async {
    await _db.simulateLatency();
    _db.notify(
      userId: userId,
      type: NotificationType.reviewReminder,
      taskId: taskId,
      taskTitle: taskTitle,
      actorName: actorName,
    );
  }
}
