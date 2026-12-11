import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/supabase/supabase_message_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_notification_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

import 'supabase_fake.dart';

/// Network-first reads with the sqflite fallback: after a successful read, a
/// network failure returns the last saved copy instead of an error.
void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late FakeSupabase fake;
  late AppDatabase db;

  setUp(() async {
    fake = FakeSupabase();
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    fake.tables['public_profiles'] = [
      toRow(_provider.id, {..._provider.toMap(), 'phone': ''}),
    ];
  });

  tearDown(() => db.close());

  test(
    'notifications: the list and unread count fall back to the cache',
    () async {
      fake.tables['notifications'] = [
        toRow(
          'n1',
          AppNotification(
            id: 'n1',
            userId: _me,
            type: NotificationType.newApplication,
            createdAt: DateTime(2026, 12, 2),
          ).toMap(),
        ),
      ];
      final repo = SupabaseNotificationRepository(fake.client, cache: db);

      expect(await repo.forUser(_me), hasLength(1));
      expect(await repo.unreadCount(_me), 1);

      fake.errors['GET notifications'] = '42501';
      fake.errors['HEAD notifications'] = '42501';

      final cached = await repo.forUser(_me);
      expect(cached.single.id, 'n1');
      expect(await repo.unreadCount(_me), 1);
    },
  );

  test('messages: the thread list falls back to the cache', () async {
    fake.tables['tasks'] = [
      toRow(
        _taskId,
        Task(
          id: _taskId,
          ownerId: _me,
          title: 'Assigned task',
          description: 'Description',
          category: TaskCategory.design,
          budget: 3000,
          deadline: DateTime(2026, 12, 20),
          mode: WorkMode.remote,
          createdAt: DateTime(2026, 12),
          status: TaskStatus.assigned,
          assignedProviderId: _provider.id,
        ).toMap(),
      ),
    ];
    fake.tables['messages'] = [
      toRow(
        'm1',
        Message(
          id: 'm1',
          taskId: _taskId,
          senderId: _provider.id,
          text: 'Hello',
          sentAt: DateTime(2026, 12, 2),
        ).toMap(),
      ),
    ];
    fake.tables['chat_reads'] = [];

    final repo = SupabaseMessageRepository(fake.client, cache: db);
    final online = await repo.threads(_me);
    expect(online.single.otherUser.id, _provider.id);
    expect(online.single.lastMessage?.text, 'Hello');

    fake.errors['GET tasks'] = '42501';

    final cached = await repo.threads(_me);
    expect(cached.single.otherUser.id, _provider.id);
    expect(cached.single.lastMessage?.text, 'Hello');
  });
}

const _me = 'u_me';
const _taskId = 't_assigned';

const _provider = AppUser(
  id: 'u_provider',
  phone: '555000002',
  name: 'Provider One',
  city: 'Oran',
  skills: {TaskCategory.design},
);
