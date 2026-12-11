import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// Supabase implementation of [SafetyRepository].
///
/// Reports are write-only for the reporter (the team reads them in the
/// dashboard). Blocks are private to the blocker, but both people can see the
/// row so they can hide each other.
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
  }) => guardSupabase(() async {
    final cleanNote = note.trim();
    if (cleanNote.length > 200) {
      throw RepositoryException.invalidInput(
        'The note is limited to 200 characters.',
      );
    }

    // Make sure the reported thing exists (notFound otherwise).
    switch (targetType) {
      case ReportTarget.user:
        if (targetId == reporterId) {
          throw RepositoryException.invalidInput('You cannot report yourself.');
        }
        await _ensureUser(targetId);
      case ReportTarget.task:
        await _ensureTask(targetId);
    }

    final report = Report(
      id: '', // The database generates the id.
      reporterId: reporterId,
      targetType: targetType,
      targetId: targetId,
      reason: reason,
      note: cleanNote,
      createdAt: DateTime.now(),
    );
    await client
        .from(SupabaseTables.reports)
        .insert(toRow('', report.toMap())..remove('id'));

    if (alsoBlock && targetType == ReportTarget.user) {
      await _block(reporterId, targetId);
    }
  });

  @override
  Future<void> blockUser({required String actorId, required String targetId}) =>
      guardSupabase(() async {
        if (actorId == targetId) {
          throw RepositoryException.invalidInput('You cannot block yourself.');
        }
        await _ensureUser(targetId);
        await _block(actorId, targetId);
      });

  @override
  Future<void> unblockUser({
    required String actorId,
    required String targetId,
  }) => guardSupabase(() async {
    await client
        .from(SupabaseTables.blocks)
        .delete()
        .eq(column('blockerId'), actorId)
        .eq(column('blockedId'), targetId);
  });

  @override
  Future<List<AppUser>> blockedUsers(String actorId) => guardSupabase(() async {
    final blocks = await client
        .from(SupabaseTables.blocks)
        .select(column('blockedId'))
        .eq(column('blockerId'), actorId);
    final ids = [
      for (final row in blocks)
        if (row[column('blockedId')] is String)
          row[column('blockedId')] as String,
    ];
    if (ids.isEmpty) return const <AppUser>[];

    final rows = await client
        .from(SupabaseTables.publicProfiles)
        .select()
        .inFilter('id', ids);
    final users = <AppUser>[];
    for (final row in rows) {
      final (id, map) = fromRow(row);
      users.add(AppUser.fromMap(id, {'phone': '', ...map}));
    }
    users.sort((a, b) => a.name.compareTo(b.name));
    return users;
  });

  // ---- Helpers ------------------------------------------------------------

  /// Inserts a block; running it twice is harmless.
  Future<void> _block(String actorId, String targetId) async {
    await client.from(SupabaseTables.blocks).upsert({
      column('blockerId'): actorId,
      column('blockedId'): targetId,
    }, ignoreDuplicates: true);
  }

  Future<void> _ensureUser(String userId) async {
    final rows = await client
        .from(SupabaseTables.publicProfiles)
        .select('id')
        .eq('id', userId)
        .limit(1);
    if (rows.isEmpty) throw RepositoryException.notFound('User');
  }

  Future<void> _ensureTask(String taskId) async {
    final rows = await client
        .from(SupabaseTables.tasks)
        .select('id')
        .eq('id', taskId)
        .limit(1);
    if (rows.isEmpty) throw RepositoryException.notFound('Task');
  }
}
