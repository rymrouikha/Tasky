import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [ApplicationRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseApplicationRepository implements ApplicationRepository {
  FirebaseApplicationRepository(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<List<TaskApplication>> forTask({
    required String taskId,
    required String actorId,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseApplicationRepository.forTask');
  }

  @override
  Future<int> countForTask(String taskId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseApplicationRepository.countForTask');
  }

  @override
  Future<Map<String, int>> countsForTasks(Iterable<String> taskIds) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseApplicationRepository.countsForTasks');
  }

  @override
  Future<int> pendingCountForOwner(String ownerId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError(
      'FirebaseApplicationRepository.pendingCountForOwner',
    );
  }

  @override
  Future<TaskApplication?> myApplication({
    required String taskId,
    required String applicantId,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseApplicationRepository.myApplication');
  }

  @override
  Future<List<TaskApplication>> byApplicant(String applicantId) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseApplicationRepository.byApplicant');
  }

  @override
  Future<TaskApplication> apply({
    required String taskId,
    required String applicantId,
    required String message,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseApplicationRepository.apply');
  }

  @override
  Future<Task> accept({
    required String applicationId,
    required String clientId,
  }) {
    // TODO(Maissa): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseApplicationRepository.accept');
  }
}
