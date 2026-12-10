import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [MessageRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseMessageRepository implements MessageRepository {
  FirebaseMessageRepository(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<List<ChatThread>> threads(String userId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseMessageRepository.threads');
  }

  @override
  Stream<List<Message>> watchMessages(String taskId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseMessageRepository.watchMessages');
  }

  @override
  Future<Message> send({
    required String taskId,
    required String senderId,
    required String text,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseMessageRepository.send');
  }

  @override
  Future<void> markThreadRead({
    required String taskId,
    required String userId,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseMessageRepository.markThreadRead');
  }
}
