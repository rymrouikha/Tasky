import 'package:tasky/data/models/models.dart';

/// Reporting and blocking (feature F12).
abstract interface class SafetyRepository {
  /// Files a report. When [alsoBlock] is true and the target is a user, that
  /// user is blocked as well.
  Future<void> report({
    required String reporterId,
    required ReportTarget targetType,
    required String targetId,
    required ReportReason reason,
    String note = '',
    bool alsoBlock = false,
  });

  /// After blocking, neither person sees the other's tasks or providers.
  Future<void> blockUser({required String actorId, required String targetId});

  Future<void> unblockUser({required String actorId, required String targetId});

  /// The users this person blocked (Settings > Blocked users).
  Future<List<AppUser>> blockedUsers(String actorId);
}
