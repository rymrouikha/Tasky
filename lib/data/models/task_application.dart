import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/map_reader.dart';

/// A provider's application to an open task (matching mode 1, feature F6).
///
/// Named `TaskApplication` rather than `Application` to avoid confusion with
/// the app itself. An application is only a message: the price is the
/// client's budget, and any price discussion happens in chat.
///
/// A direct hire (feature F7) is NOT an application: it is a [Task] with
/// `directRequestToId` set.
class TaskApplication {
  const TaskApplication({
    required this.id,
    required this.taskId,
    required this.applicantId,
    required this.message,
    required this.createdAt,
    this.status = ApplicationStatus.pending,
  });

  /// Reads a map written by [toMap]; [id] is the document id. Throws a
  /// `RepositoryException` on bad data.
  factory TaskApplication.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'TaskApplication');
    return TaskApplication(
      id: id,
      taskId: r.string('taskId'),
      applicantId: r.string('applicantId'),
      message: r.string('message'),
      createdAt: r.date('createdAt'),
      status: r.enumValue('status', ApplicationStatus.values),
    );
  }

  final String id;
  final String taskId;
  final String applicantId;
  final String message;
  final DateTime createdAt;
  final ApplicationStatus status;

  TaskApplication copyWith({ApplicationStatus? status}) {
    return TaskApplication(
      id: id,
      taskId: taskId,
      applicantId: applicantId,
      message: message,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  /// Every field except [id] (the document id).
  Map<String, Object?> toMap() => {
    'taskId': taskId,
    'applicantId': applicantId,
    'message': message,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'status': status.name,
  };

  @override
  bool operator ==(Object other) => other is TaskApplication && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
