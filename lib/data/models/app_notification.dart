import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/map_reader.dart';

/// One entry of the in-app notification list (feature F11).
///
/// Named `AppNotification` because Flutter already has a `Notification` class.
///
/// It stores the event TYPE plus a few snapshot strings, not the final text:
/// the UI builds the sentence from the translation files, so the same
/// notification reads correctly in French, English and Arabic.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.createdAt,
    this.taskId,
    this.taskTitle,
    this.actorName,
    this.isRead = false,
  });

  /// Reads a map written by [toMap]; [id] is the document id. Throws a
  /// `RepositoryException` on bad data.
  factory AppNotification.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'AppNotification');
    return AppNotification(
      id: id,
      userId: r.string('userId'),
      type: r.enumValue('type', NotificationType.values),
      createdAt: r.date('createdAt'),
      taskId: r.stringOrNull('taskId'),
      taskTitle: r.stringOrNull('taskTitle'),
      actorName: r.stringOrNull('actorName'),
      isRead: r.boolean('isRead'),
    );
  }

  final String id;

  /// The person who receives the notification.
  final String userId;
  final NotificationType type;
  final DateTime createdAt;

  /// The task to open when the row is tapped.
  final String? taskId;

  /// Snapshot of the task title when the event happened.
  final String? taskTitle;

  /// Name of the person who caused the event (the applicant, the client...).
  final String? actorName;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      userId: userId,
      type: type,
      createdAt: createdAt,
      taskId: taskId,
      taskTitle: taskTitle,
      actorName: actorName,
      isRead: isRead ?? this.isRead,
    );
  }

  /// Every field except [id] (the document id).
  Map<String, Object?> toMap() => {
    'userId': userId,
    'type': type.name,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'taskId': ?taskId,
    'taskTitle': ?taskTitle,
    'actorName': ?actorName,
    'isRead': isRead,
  };

  @override
  bool operator ==(Object other) => other is AppNotification && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
