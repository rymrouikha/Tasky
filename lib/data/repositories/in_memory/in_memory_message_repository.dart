import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemoryMessageRepository implements MessageRepository {
  InMemoryMessageRepository(this._db);

  final InMemoryDatabase _db;

  @override
  Future<List<ChatThread>> threads(String userId) async {
    await _db.simulateLatency();

    // A thread exists for every task that was assigned to or by the user.
    final tasks = _db.tasks.where(
      (t) =>
          t.assignedProviderId != null &&
          (t.ownerId == userId || t.assignedProviderId == userId),
    );

    final threads = <ChatThread>[];
    for (final task in tasks) {
      final otherId = task.ownerId == userId
          ? task.assignedProviderId!
          : task.ownerId;
      final messages = _messagesFor(task.id);
      // A finished task whose chat is empty has nothing to read: hide it, so
      // M1 only lists conversations that exist or can still start.
      final isFinished =
          task.status == TaskStatus.completed ||
          task.status == TaskStatus.cancelled;
      if (messages.isEmpty && isFinished) continue;
      final lastRead = _db.lastReadAt(task.id, userId);
      threads.add(
        ChatThread(
          task: task,
          otherUser: _db.userById(otherId),
          lastMessage: messages.isEmpty ? null : messages.last,
          unreadCount: messages
              .where((m) => m.senderId != userId && m.sentAt.isAfter(lastRead))
              .length,
        ),
      );
    }

    DateTime activityOf(ChatThread t) =>
        t.lastMessage?.sentAt ?? t.task.createdAt;
    threads.sort((a, b) => activityOf(b).compareTo(activityOf(a)));
    return threads;
  }

  @override
  Stream<List<Message>> watchMessages(String taskId) async* {
    // Current state first, so the screen is never empty while it waits.
    yield _messagesFor(taskId);
    // Then a fresh list after every change anywhere in the chat table.
    await for (final _ in _db.messageChanges.stream) {
      yield _messagesFor(taskId);
    }
  }

  @override
  Future<Message> send({
    required String taskId,
    required String senderId,
    required String text,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    final cleanText = text.trim();

    if (cleanText.isEmpty || cleanText.length > 1000) {
      throw RepositoryException.invalidInput(
        'A message has 1 to 1000 characters.',
      );
    }
    if (senderId != task.ownerId && senderId != task.assignedProviderId) {
      throw RepositoryException.notAllowed('You are not part of this chat.');
    }
    // The history of finished tasks stays readable but cannot grow.
    if (task.status != TaskStatus.assigned) {
      throw RepositoryException.invalidState('This chat is closed.');
    }

    final message = Message(
      id: _db.newId('m'),
      taskId: taskId,
      senderId: senderId,
      text: cleanText,
      sentAt: _db.clock(),
    );
    _db.messages.add(message);
    _db.messageChanges.add(null); // Wake up every watchMessages stream.
    return message;
  }

  @override
  Future<void> markThreadRead({
    required String taskId,
    required String userId,
  }) async {
    await _db.simulateLatency();
    _db.markRead(taskId, userId);
  }

  /// A task's messages, oldest first.
  List<Message> _messagesFor(String taskId) =>
      _db.messages.where((m) => m.taskId == taskId).toList()
        ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
}
