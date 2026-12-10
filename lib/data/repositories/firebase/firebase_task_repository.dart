import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Cloud Firestore implementation of [TaskRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Rym. Wrap each Firestore call in `guardFirebase` so errors
/// reach the UI as a `RepositoryException`, and read/write documents with the
/// models' `toMap()` / `fromMap()`.
class FirebaseTaskRepository implements TaskRepository {
  FirebaseTaskRepository(this.firestore);

  final FirebaseFirestore firestore;

  @override
  Future<List<Task>> browse({
    required String viewerId,
    TaskFilter filter = TaskFilter.empty,
    int offset = 0,
    int limit = 20,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.browse');
  }

  @override
  Future<Task> getById(String id) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.getById');
  }

  @override
  Future<TaskDetails> details({
    required String taskId,
    required String viewerId,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.details');
  }

  @override
  Future<List<Task>> tasksOwnedBy(String userId) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.tasksOwnedBy');
  }

  @override
  Future<List<Task>> tasksInvolving(String providerId) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.tasksInvolving');
  }

  @override
  Future<Task> createTask({
    required String ownerId,
    required String title,
    required String description,
    required TaskCategory category,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    String? city,
    String? directRequestToId,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.createTask');
  }

  @override
  Future<Task> updateTask({
    required String taskId,
    required String actorId,
    required String title,
    required String description,
    required TaskCategory category,
    required int budget,
    required DateTime deadline,
    required WorkMode mode,
    String? city,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.updateTask');
  }

  @override
  Future<Task> cancelTask({
    required String taskId,
    required String actorId,
    String? reason,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.cancelTask');
  }

  @override
  Future<Task> markCompleted({
    required String taskId,
    required String providerId,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.markCompleted');
  }

  @override
  Future<Task> confirmCompletion({
    required String taskId,
    required String clientId,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.confirmCompletion');
  }

  @override
  Future<Task> respondToDirectRequest({
    required String taskId,
    required String providerId,
    required bool accept,
  }) {
    // TODO(Rym): implement with Cloud Firestore.
    throw UnimplementedError('FirebaseTaskRepository.respondToDirectRequest');
  }
}
