import 'package:tasky/data/models/app_user.dart';
import 'package:tasky/data/models/map_reader.dart';
import 'package:tasky/data/models/task.dart';

/// One text message in the chat of a task (feature F9).
class Message {
  const Message({
    required this.id,
    required this.taskId,
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  /// Reads a map written by [toMap]; [id] is the document id. Throws a
  /// `RepositoryException` on bad data.
  factory Message.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'Message');
    return Message(
      id: id,
      taskId: r.string('taskId'),
      senderId: r.string('senderId'),
      text: r.string('text'),
      sentAt: r.date('sentAt'),
    );
  }

  final String id;
  final String taskId;
  final String senderId;
  final String text;
  final DateTime sentAt;

  /// Every field except [id] (the document id).
  Map<String, Object?> toMap() => {
    'taskId': taskId,
    'senderId': senderId,
    'text': text,
    'sentAt': sentAt.millisecondsSinceEpoch,
  };

  @override
  bool operator ==(Object other) => other is Message && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One row of the Messages list (screen M1): a task's conversation seen from
/// one participant.
///
/// This is a "read model": it is assembled from several entities so a screen
/// needs a single call instead of four. It is never stored.
class ChatThread {
  const ChatThread({
    required this.task,
    required this.otherUser,
    this.lastMessage,
    this.unreadCount = 0,
  });

  final Task task;

  /// The other participant (the person who is not the viewer).
  final AppUser otherUser;
  final Message? lastMessage;
  final int unreadCount;
}
