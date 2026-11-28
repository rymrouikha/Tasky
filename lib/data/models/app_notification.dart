import 'package:tasky/data/models/enums.dart';

/// One entry of the in-app notification list (feature F11).
///
/// Named `AppNotification` because Flutter already has a `Notification` class.
///
/// It stores the event TYPE plus a few snapshot strings, not the final text:
/// the UI builds the sentence from the translation files, so the same
/// notification reads correctly in French and Arabic.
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

  @override
  bool operator ==(Object other) => other is AppNotification && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
