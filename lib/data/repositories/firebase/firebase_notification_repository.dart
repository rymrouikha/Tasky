import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [NotificationRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseNotificationRepository implements NotificationRepository {
  FirebaseNotificationRepository(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<List<AppNotification>> forUser(String userId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseNotificationRepository.forUser');
  }

  @override
  Future<int> unreadCount(String userId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseNotificationRepository.unreadCount');
  }

  @override
  Future<void> markRead(String notificationId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseNotificationRepository.markRead');
  }

  @override
  Future<void> markAllRead(String userId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseNotificationRepository.markAllRead');
  }

  @override
  Future<void> addReviewReminder({
    required String userId,
    required String taskId,
    required String taskTitle,
    String? actorName,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError(
      'FirebaseNotificationRepository.addReviewReminder',
    );
  }
}
