import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemorySafetyRepository implements SafetyRepository {
  InMemorySafetyRepository(this._db);

  final InMemoryDatabase _db;

  @override
  Future<void> report({
    required String reporterId,
    required ReportTarget targetType,
    required String targetId,
    required ReportReason reason,
    String note = '',
    bool alsoBlock = false,
  }) async {
    await _db.simulateLatency();
    if (note.trim().length > 200) {
      throw RepositoryException.invalidInput(
        'The note is limited to 200 characters.',
      );
    }
    // Make sure the reported thing exists (throws notFound otherwise).
    switch (targetType) {
      case ReportTarget.user:
        if (targetId == reporterId) {
          throw RepositoryException.invalidInput('You cannot report yourself.');
        }
        _db.userById(targetId);
      case ReportTarget.task:
        _db.taskById(targetId);
    }

    _db.reports.add(
      Report(
        id: _db.newId('rp'),
        reporterId: reporterId,
        targetType: targetType,
        targetId: targetId,
        reason: reason,
        note: note.trim(),
        createdAt: _db.clock(),
      ),
    );

    if (alsoBlock && targetType == ReportTarget.user) {
      _block(reporterId, targetId);
    }
  }

  @override
  Future<void> blockUser({
    required String actorId,
    required String targetId,
  }) async {
    await _db.simulateLatency();
    _block(actorId, targetId);
  }

  @override
  Future<void> unblockUser({
    required String actorId,
    required String targetId,
  }) async {
    await _db.simulateLatency();
    _db.blocks[actorId]?.remove(targetId);
  }

  @override
  Future<List<AppUser>> blockedUsers(String actorId) async {
    await _db.simulateLatency();
    final ids = _db.blocks[actorId] ?? const <String>{};
    return ids.map(_db.userById).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  void _block(String actorId, String targetId) {
    if (actorId == targetId) {
      throw RepositoryException.invalidInput('You cannot block yourself.');
    }
    _db.userById(targetId); // Throws notFound for an unknown user.
    _db.blocks.putIfAbsent(actorId, () => <String>{}).add(targetId);
  }
}
