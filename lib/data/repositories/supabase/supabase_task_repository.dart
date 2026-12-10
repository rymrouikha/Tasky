import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Supabase implementation of [TaskRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Rym. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseTaskRepository implements TaskRepository {
  SupabaseTaskRepository(this.client);

  final SupabaseClient client;

  @override
  Future<List<Task>> browse({
    required String viewerId,
    TaskFilter filter = TaskFilter.empty,
    int offset = 0,
    int limit = 20,
  }) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.browse');
  }

  @override
  Future<Task> getById(String id) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.getById');
  }

  @override
  Future<TaskDetails> details({
    required String taskId,
    required String viewerId,
  }) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.details');
  }

  @override
  Future<List<Task>> tasksOwnedBy(String userId) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.tasksOwnedBy');
  }

  @override
  Future<List<Task>> tasksInvolving(String providerId) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.tasksInvolving');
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
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.createTask');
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
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.updateTask');
  }

  @override
  Future<Task> cancelTask({
    required String taskId,
    required String actorId,
    String? reason,
  }) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.cancelTask');
  }

  @override
  Future<Task> markCompleted({
    required String taskId,
    required String providerId,
  }) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.markCompleted');
  }

  @override
  Future<Task> confirmCompletion({
    required String taskId,
    required String clientId,
  }) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.confirmCompletion');
  }

  @override
  Future<Task> respondToDirectRequest({
    required String taskId,
    required String providerId,
    required bool accept,
  }) {
    // TODO(Rym): implement with the tasks table.
    throw UnimplementedError('SupabaseTaskRepository.respondToDirectRequest');
  }
}
