import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/map_reader.dart';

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

  /// Reads a map written by [toMap]; [id] is the document id. Throws a
  /// `RepositoryException` on bad data.
  factory Report.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'Report');
    return Report(
      id: id,
      reporterId: r.string('reporterId'),
      targetType: r.enumValue('targetType', ReportTarget.values),
      targetId: r.string('targetId'),
      reason: r.enumValue('reason', ReportReason.values),
      createdAt: r.date('createdAt'),
      note: r.stringOrNull('note') ?? '',
    );
  }

  final String id;
  final String reporterId;
  final ReportTarget targetType;

  /// A user id or a task id, depending on [targetType].
  final String targetId;
  final ReportReason reason;
  final String note;
  final DateTime createdAt;

  /// Every field except [id] (the document id).
  Map<String, Object?> toMap() => {
    'reporterId': reporterId,
    'targetType': targetType.name,
    'targetId': targetId,
    'reason': reason.name,
    'note': note,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };
}
