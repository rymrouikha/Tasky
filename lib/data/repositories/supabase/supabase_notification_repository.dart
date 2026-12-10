import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Supabase implementation of [NotificationRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this.client);

  final SupabaseClient client;

  @override
  Future<List<AppNotification>> forUser(String userId) {
    // TODO(Maissa): implement with the notifications table.
    throw UnimplementedError('SupabaseNotificationRepository.forUser');
  }

  @override
  Future<int> unreadCount(String userId) {
    // TODO(Maissa): implement with the notifications table.
    throw UnimplementedError('SupabaseNotificationRepository.unreadCount');
  }

  @override
  Future<void> markRead(String notificationId) {
    // TODO(Maissa): implement with the notifications table.
    throw UnimplementedError('SupabaseNotificationRepository.markRead');
  }

  @override
  Future<void> markAllRead(String userId) {
    // TODO(Maissa): implement with the notifications table.
    throw UnimplementedError('SupabaseNotificationRepository.markAllRead');
  }

  @override
  Future<void> addReviewReminder({
    required String userId,
    required String taskId,
    required String taskTitle,
    String? actorName,
  }) {
    // TODO(Maissa): implement with the notifications table.
    throw UnimplementedError(
      'SupabaseNotificationRepository.addReviewReminder',
    );
  }
}
