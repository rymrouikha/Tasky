import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [SafetyRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseSafetyRepository implements SafetyRepository {
  FirebaseSafetyRepository(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<void> report({
    required String reporterId,
    required ReportTarget targetType,
    required String targetId,
    required ReportReason reason,
    String note = '',
    bool alsoBlock = false,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseSafetyRepository.report');
  }

  @override
  Future<void> blockUser({required String actorId, required String targetId}) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseSafetyRepository.blockUser');
  }

  @override
  Future<void> unblockUser({
    required String actorId,
    required String targetId,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseSafetyRepository.unblockUser');
  }

  @override
  Future<List<AppUser>> blockedUsers(String actorId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseSafetyRepository.blockedUsers');
  }
}
