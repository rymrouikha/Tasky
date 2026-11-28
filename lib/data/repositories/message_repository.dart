import 'package:tasky/data/models/models.dart';

/// Text chat, one conversation per task (feature F9).
///
/// A chat exists only once a task is assigned. It stays readable after the
/// task is completed or cancelled, but nobody can send new messages then.
abstract interface class MessageRepository {
  /// The viewer's conversations, most recent first (M1).
  Future<List<ChatThread>> threads(String userId);

  /// Live list of a task's messages, oldest first. Emits the current list
  /// immediately, then again after every new message.
  Stream<List<Message>> watchMessages(String taskId);

  Future<Message> send({
    required String taskId,
    required String senderId,
    required String text,
  });

  /// Marks everything in the conversation as read for this user.
  Future<void> markThreadRead({required String taskId, required String userId});
}
