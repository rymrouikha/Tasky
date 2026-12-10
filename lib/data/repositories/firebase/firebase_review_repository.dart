import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [ReviewRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Rym. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseReviewRepository implements ReviewRepository {
  FirebaseReviewRepository(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<Review> submit({
    required String taskId,
    required String authorId,
    required int rating,
    String comment = '',
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseReviewRepository.submit');
  }

  @override
  Future<List<Review>> forUser({
    required String userId,
    required ReviewRole role,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseReviewRepository.forUser');
  }

  @override
  Future<ReviewSummary> summaryFor({
    required String userId,
    required ReviewRole role,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseReviewRepository.summaryFor');
  }

  @override
  Future<bool> hasReviewed({required String taskId, required String authorId}) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseReviewRepository.hasReviewed');
  }
}
