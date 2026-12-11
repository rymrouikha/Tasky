import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// Supabase implementation of [NotificationRepository].
///
/// Row-level security only lets a user read and mark their own rows. Creating
/// a notification for someone else is allowed to any signed-in user, as in
/// the in-memory backend; a database trigger will take this over later.
class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this.client);

  final SupabaseClient client;

  @override
  Future<List<AppNotification>> forUser(String userId) =>
      guardSupabase(() async {
        final rows = await client
            .from(SupabaseTables.notifications)
            .select()
            .eq(column('userId'), userId)
            .order(column('createdAt'), ascending: false);
        return [for (final row in rows) _notification(row)];
      });

  @override
  Future<int> unreadCount(String userId) => guardSupabase(() async {
    // `count()` runs a HEAD request and reads Content-Range, so no rows are
    // transferred just to show the bell badge.
    return client
        .from(SupabaseTables.notifications)
        .count()
        .eq(column('userId'), userId)
        .eq(column('isRead'), false);
  });

  @override
  Future<void> markRead(String notificationId) => guardSupabase(() async {
    final rows = await client
        .from(SupabaseTables.notifications)
        .update({column('isRead'): true})
        .eq('id', notificationId)
        .select('id');
    if (rows.isEmpty) {
      throw RepositoryException.notFound('Notification');
    }
  });

  @override
  Future<void> markAllRead(String userId) => guardSupabase(() async {
    await client
        .from(SupabaseTables.notifications)
        .update({column('isRead'): true})
        .eq(column('userId'), userId)
        .eq(column('isRead'), false);
  });

  @override
  Future<void> addReviewReminder({
    required String userId,
    required String taskId,
    required String taskTitle,
    String? actorName,
  }) => guardSupabase(() async {
    final notification = AppNotification(
      id: '', // The database generates the id.
      userId: userId,
      type: NotificationType.reviewReminder,
      createdAt: DateTime.now(),
      taskId: taskId,
      taskTitle: taskTitle,
      actorName: actorName,
    );
    await client
        .from(SupabaseTables.notifications)
        .insert(toRow('', notification.toMap())..remove('id'));
  });

  AppNotification _notification(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return AppNotification.fromMap(id, map);
  }
}
