import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Supabase implementation of [ApplicationRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseApplicationRepository implements ApplicationRepository {
  SupabaseApplicationRepository(this.client);

  final SupabaseClient client;

  @override
  Future<List<TaskApplication>> forTask({
    required String taskId,
    required String actorId,
  }) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError('SupabaseApplicationRepository.forTask');
  }

  @override
  Future<int> countForTask(String taskId) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError('SupabaseApplicationRepository.countForTask');
  }

  @override
  Future<Map<String, int>> countsForTasks(Iterable<String> taskIds) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError('SupabaseApplicationRepository.countsForTasks');
  }

  @override
  Future<int> pendingCountForOwner(String ownerId) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError(
      'SupabaseApplicationRepository.pendingCountForOwner',
    );
  }

  @override
  Future<TaskApplication?> myApplication({
    required String taskId,
    required String applicantId,
  }) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError('SupabaseApplicationRepository.myApplication');
  }

  @override
  Future<List<TaskApplication>> byApplicant(String applicantId) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError('SupabaseApplicationRepository.byApplicant');
  }

  @override
  Future<TaskApplication> apply({
    required String taskId,
    required String applicantId,
    required String message,
  }) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError('SupabaseApplicationRepository.apply');
  }

  @override
  Future<Task> accept({
    required String applicationId,
    required String clientId,
  }) {
    // TODO(Maissa): implement with the applications table.
    throw UnimplementedError('SupabaseApplicationRepository.accept');
  }
}
