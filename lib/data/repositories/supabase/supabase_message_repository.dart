import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/core/database/cached.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// Supabase implementation of [MessageRepository].
///
/// A conversation exists only once a task is assigned. Messages are protected
/// by row-level security: only the task owner and the assigned provider can
/// read or write them. `watchMessages` uses Supabase Realtime (the migration
/// adds the messages table to the publication).
///
/// When [cache] is given, the thread list is network-first: the last good copy
/// is saved in sqflite and shown when the network fails (M1 offline).
class SupabaseMessageRepository implements MessageRepository {
  SupabaseMessageRepository(this.client, {this.cache});

  final SupabaseClient client;

  /// Local sqflite database; null on platforms without sqflite.
  final AppDatabase? cache;

  static String _cacheKey(String userId) => 'threads/$userId';

  @override
  Future<List<ChatThread>> threads(String userId) => guardSupabase(() async {
    final local = cache;
    if (local == null) return _fetchThreads(userId);

    final result = await cached<List<ChatThread>>(
      db: local,
      key: _cacheKey(userId),
      fetch: () => guardSupabase(() => _fetchThreads(userId)),
      encode: _encode,
      decode: _decode,
    );
    return result.data;
  });

  Future<List<ChatThread>> _fetchThreads(String userId) async {
    // The user can be the owner of a task or its assigned provider. Fetch
    // both sides, then keep one copy of each task.
    final owned = await client
        .from(SupabaseTables.tasks)
        .select()
        .eq(column('ownerId'), userId);
    final assigned = await client
        .from(SupabaseTables.tasks)
        .select()
        .eq(column('assignedProviderId'), userId);

    final tasksById = <String, Task>{};
    for (final row in [...owned, ...assigned]) {
      final task = _task(row);
      if (task.assignedProviderId != null) tasksById[task.id] = task;
    }
    if (tasksById.isEmpty) return const <ChatThread>[];

    final taskIds = tasksById.keys.toList();

    // Other participants, all in one read of the privacy view.
    final otherIds = {
      for (final task in tasksById.values)
        task.ownerId == userId ? task.assignedProviderId! : task.ownerId,
    };
    final profileRows = await client
        .from(SupabaseTables.publicProfiles)
        .select()
        .inFilter('id', otherIds.toList());
    final users = <String, AppUser>{};
    for (final row in profileRows) {
      final (id, map) = fromRow(row);
      users[id] = AppUser.fromMap(id, {'phone': '', ...map});
    }

    // Messages of every conversation, oldest first, then grouped by task.
    final messageRows = await client
        .from(SupabaseTables.messages)
        .select()
        .inFilter(column('taskId'), taskIds)
        .order(column('sentAt'));
    final messagesByTask = <String, List<Message>>{};
    for (final row in messageRows) {
      final message = _message(row);
      (messagesByTask[message.taskId] ??= []).add(message);
    }

    // Last time the user opened each chat (unread counts).
    final readRows = await client
        .from(SupabaseTables.chatReads)
        .select()
        .eq(column('userId'), userId)
        .inFilter(column('taskId'), taskIds);
    final lastRead = <String, DateTime>{
      for (final row in readRows)
        if (row[column('taskId')] is String)
          row[column('taskId')] as String: DateTime.fromMillisecondsSinceEpoch(
            (row[column('lastReadAt')] as num?)?.toInt() ?? 0,
          ),
    };

    final threads = <ChatThread>[];
    for (final task in tasksById.values) {
      final otherId = task.ownerId == userId
          ? task.assignedProviderId!
          : task.ownerId;
      final other = users[otherId];
      if (other == null) throw RepositoryException.notFound('User');

      final messages = messagesByTask[task.id] ?? const <Message>[];
      // A finished task whose chat is empty has nothing to read: hide it, so
      // M1 only lists conversations that exist or can still start.
      final isFinished =
          task.status == TaskStatus.completed ||
          task.status == TaskStatus.cancelled;
      if (messages.isEmpty && isFinished) continue;

      final readAt =
          lastRead[task.id] ?? DateTime.fromMillisecondsSinceEpoch(0);
      threads.add(
        ChatThread(
          task: task,
          otherUser: other,
          lastMessage: messages.isEmpty ? null : messages.last,
          unreadCount: messages
              .where((m) => m.senderId != userId && m.sentAt.isAfter(readAt))
              .length,
        ),
      );
    }

    DateTime activityOf(ChatThread thread) =>
        thread.lastMessage?.sentAt ?? thread.task.createdAt;
    threads.sort((a, b) => activityOf(b).compareTo(activityOf(a)));
    return threads;
  }

  @override
  Stream<List<Message>> watchMessages(String taskId) async* {
    try {
      // Realtime: the stream emits the current rows, then a new list after
      // every insert / update / delete on this task's messages.
      yield* client
          .from(SupabaseTables.messages)
          .stream(primaryKey: ['id'])
          .eq(column('taskId'), taskId)
          .order(column('sentAt'), ascending: true)
          .map((rows) => [for (final row in rows) _message(row)]);
    } on PostgrestException catch (e) {
      throw RepositoryException(
        postgrestErrorType(e.code),
        'postgrest/${e.code}: ${e.message}',
      );
    } on AuthException catch (e) {
      throw RepositoryException(
        authErrorType(e.code),
        'auth/${e.code ?? e.statusCode}: ${e.message}',
      );
    }
  }

  @override
  Future<Message> send({
    required String taskId,
    required String senderId,
    required String text,
  }) => guardSupabase(() async {
    final cleanText = text.trim();
    if (cleanText.isEmpty || cleanText.length > 1000) {
      throw RepositoryException.invalidInput(
        'A message has 1 to 1000 characters.',
      );
    }

    final task = await _taskById(taskId);
    if (senderId != task.ownerId && senderId != task.assignedProviderId) {
      throw RepositoryException.notAllowed('You are not part of this chat.');
    }
    // The history of finished tasks stays readable but cannot grow.
    if (task.status != TaskStatus.assigned) {
      throw RepositoryException.invalidState('This chat is closed.');
    }

    final message = Message(
      id: '', // The database generates the id.
      taskId: taskId,
      senderId: senderId,
      text: cleanText,
      sentAt: DateTime.now(),
    );
    final row = await client
        .from(SupabaseTables.messages)
        .insert(toRow('', message.toMap())..remove('id'))
        .select()
        .single();
    return _message(row);
  });

  @override
  Future<void> markThreadRead({
    required String taskId,
    required String userId,
  }) => guardSupabase(() async {
    await client.from(SupabaseTables.chatReads).upsert({
      column('taskId'): taskId,
      column('userId'): userId,
      column('lastReadAt'): DateTime.now().millisecondsSinceEpoch,
    });
  });

  // ---- Cache helpers ------------------------------------------------------

  List<Map<String, Object?>> _encode(List<ChatThread> threads) => [
    for (final thread in threads)
      {
        'task': {'id': thread.task.id, ...thread.task.toMap()},
        'otherUser': {'id': thread.otherUser.id, ...thread.otherUser.toMap()},
        'lastMessage': thread.lastMessage == null
            ? null
            : {'id': thread.lastMessage!.id, ...thread.lastMessage!.toMap()},
        'unreadCount': thread.unreadCount,
      },
  ];

  List<ChatThread> _decode(Object? json) => [
    for (final raw in (json! as List).cast<Map<String, Object?>>())
      ChatThread(
        task: _taskFromMap(raw['task']),
        otherUser: _userFromMap(raw['otherUser']),
        lastMessage: raw['lastMessage'] == null
            ? null
            : _messageFromMap(raw['lastMessage']),
        unreadCount: (raw['unreadCount'] as num?)?.toInt() ?? 0,
      ),
  ];

  Task _taskFromMap(Object? value) {
    final map = (value! as Map).cast<String, Object?>();
    return Task.fromMap(map['id']! as String, map);
  }

  AppUser _userFromMap(Object? value) {
    final map = (value! as Map).cast<String, Object?>();
    return AppUser.fromMap(map['id']! as String, map);
  }

  Message _messageFromMap(Object? value) {
    final map = (value! as Map).cast<String, Object?>();
    return Message.fromMap(map['id']! as String, map);
  }

  // ---- Helpers ------------------------------------------------------------

  Message _message(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return Message.fromMap(id, map);
  }

  Task _task(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return Task.fromMap(id, map);
  }

  Future<Task> _taskById(String id) async {
    final rows = await client
        .from(SupabaseTables.tasks)
        .select()
        .eq('id', id)
        .limit(1);
    if (rows.isEmpty) throw RepositoryException.notFound('Task');
    return _task(rows.first);
  }
}
