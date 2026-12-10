import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Supabase implementation of [ReviewRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Rym. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseReviewRepository implements ReviewRepository {
  SupabaseReviewRepository(this.client);

  final SupabaseClient client;

  @override
  Future<Review> submit({
    required String taskId,
    required String authorId,
    required int rating,
    String comment = '',
  }) {
    // TODO(Rym): implement with the reviews table.
    throw UnimplementedError('SupabaseReviewRepository.submit');
  }

  @override
  Future<List<Review>> forUser({
    required String userId,
    required ReviewRole role,
  }) {
    // TODO(Rym): implement with the reviews table.
    throw UnimplementedError('SupabaseReviewRepository.forUser');
  }

  @override
  Future<ReviewSummary> summaryFor({
    required String userId,
    required ReviewRole role,
  }) {
    // TODO(Rym): implement with the reviews table.
    throw UnimplementedError('SupabaseReviewRepository.summaryFor');
  }

  @override
  Future<bool> hasReviewed({required String taskId, required String authorId}) {
    // TODO(Rym): implement with the reviews table.
    throw UnimplementedError('SupabaseReviewRepository.hasReviewed');
  }
}
