import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/core/database/cached.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// Supabase implementation of [NotificationRepository].
///
/// Row-level security only lets a user read and mark their own rows. Creating
/// a notification for someone else is allowed to any signed-in user, as in
/// the in-memory backend; a database trigger will take this over later.
///
/// When [cache] is given, the list is network-first: the last good copy is
/// saved in sqflite and shown when the network fails (H5 offline).
class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this.client, {this.cache});

  final SupabaseClient client;

  /// Local sqflite database; null on platforms without sqflite.
  final AppDatabase? cache;

  static String _cacheKey(String userId) => 'notifications/$userId';

  @override
  Future<List<AppNotification>> forUser(String userId) =>
      guardSupabase(() async {
        final local = cache;
        if (local == null) return _fetch(userId);

        final result = await cached<List<AppNotification>>(
          db: local,
          key: _cacheKey(userId),
          fetch: () => guardSupabase(() => _fetch(userId)),
          encode: _encode,
          decode: _decode,
        );
        return result.data;
      });

  @override
  Future<int> unreadCount(String userId) => guardSupabase(() async {
    try {
      // `count()` runs a HEAD request and reads Content-Range, so no rows are
      // transferred just to show the bell badge.
      return await guardSupabase(() => _serverUnreadCount(userId));
    } on RepositoryException {
      final local = cache;
      if (local == null) rethrow;
      final saved = await local.getCache(_cacheKey(userId));
      if (saved == null) rethrow;
      return _decode(saved.value).where((n) => !n.isRead).length;
    }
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

  Future<List<AppNotification>> _fetch(String userId) async {
    final rows = await client
        .from(SupabaseTables.notifications)
        .select()
        .eq(column('userId'), userId)
        .order(column('createdAt'), ascending: false);
    return [for (final row in rows) _notification(row)];
  }

  Future<int> _serverUnreadCount(String userId) {
    return client
        .from(SupabaseTables.notifications)
        .count()
        .eq(column('userId'), userId)
        .eq(column('isRead'), false);
  }

  List<Map<String, Object?>> _encode(List<AppNotification> items) => [
    for (final notification in items)
      {'id': notification.id, ...notification.toMap()},
  ];

  List<AppNotification> _decode(Object? json) => [
    for (final row in (json! as List).cast<Map<String, Object?>>())
      AppNotification.fromMap(row['id']! as String, row),
  ];

  AppNotification _notification(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return AppNotification.fromMap(id, map);
  }
}
