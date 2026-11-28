import 'package:tasky/data/models/enums.dart';

/// A report filed from the Report sheet (feature F12). In version 1 reports
/// are only stored; the team reviews them manually.
class Report {
  const Report({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.reason,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String reporterId;
  final ReportTarget targetType;

  /// A user id or a task id, depending on [targetType].
  final String targetId;
  final ReportReason reason;
  final String note;
  final DateTime createdAt;
}
