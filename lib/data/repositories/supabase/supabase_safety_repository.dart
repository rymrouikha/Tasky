import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Supabase implementation of [SafetyRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Maissa. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseSafetyRepository implements SafetyRepository {
  SupabaseSafetyRepository(this.client);

  final SupabaseClient client;

  @override
  Future<void> report({
    required String reporterId,
    required ReportTarget targetType,
    required String targetId,
    required ReportReason reason,
    String note = '',
    bool alsoBlock = false,
  }) {
    // TODO(Maissa): implement with the reports and blocks tables.
    throw UnimplementedError('SupabaseSafetyRepository.report');
  }

  @override
  Future<void> blockUser({required String actorId, required String targetId}) {
    // TODO(Maissa): implement with the reports and blocks tables.
    throw UnimplementedError('SupabaseSafetyRepository.blockUser');
  }

  @override
  Future<void> unblockUser({
    required String actorId,
    required String targetId,
  }) {
    // TODO(Maissa): implement with the reports and blocks tables.
    throw UnimplementedError('SupabaseSafetyRepository.unblockUser');
  }

  @override
  Future<List<AppUser>> blockedUsers(String actorId) {
    // TODO(Maissa): implement with the reports and blocks tables.
    throw UnimplementedError('SupabaseSafetyRepository.blockedUsers');
  }
}
