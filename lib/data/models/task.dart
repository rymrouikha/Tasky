import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/map_reader.dart';

/// A task posted by a client (features F4 and F8).
///
/// Immutable, like every model. Lifecycle:
///
///   open -> assigned -> completed
///      \         \
///       +---------+--> cancelled
///
/// "Provider marked it done, client has not confirmed yet" is the
/// [providerMarkedDone] flag on an assigned task, not a fifth status.
class Task {
  const Task({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.category,
    required this.budget,
    required this.deadline,
    required this.mode,
    required this.createdAt,
    this.city,
    this.status = TaskStatus.open,
    this.assignedProviderId,
    this.directRequestToId,
    this.providerMarkedDone = false,
    this.cancelReason,
  });

  /// Reads a map written by [toMap]; [id] is the document id. Throws a
  /// `RepositoryException` on bad data.
  factory Task.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'Task');
    return Task(
      id: id,
      ownerId: r.string('ownerId'),
      title: r.string('title'),
      description: r.string('description'),
      category: r.enumValue('category', TaskCategory.values),
      budget: r.integer('budget'),
      deadline: r.date('deadline'),
      mode: r.enumValue('mode', WorkMode.values),
      createdAt: r.date('createdAt'),
      city: r.stringOrNull('city'),
      status: r.enumValue('status', TaskStatus.values),
      assignedProviderId: r.stringOrNull('assignedProviderId'),
      directRequestToId: r.stringOrNull('directRequestToId'),
      providerMarkedDone: r.boolean('providerMarkedDone'),
      cancelReason: r.stringOrNull('cancelReason'),
    );
  }

  final String id;

  /// The client who posted the task.
  final String ownerId;
  final String title;
  final String description;
  final TaskCategory category;

  /// Budget in DZD, as whole dinars (no decimals). Set by the client; an
  /// application is only a message and never proposes another price.
  final int budget;

  /// Last day to deliver. Only the date matters, not the time.
  final DateTime deadline;
  final WorkMode mode;
  final DateTime createdAt;

  /// Required for in-person tasks, optional for remote ones.
  final String? city;

  final TaskStatus status;

  /// Set when the task becomes assigned. It is kept after completion or
  /// cancellation so the chat history stays readable.
  final String? assignedProviderId;

  /// Non-null for a direct hire: the task was sent to ONE provider, who can
  /// accept or decline. Such tasks never appear in the public browse list.
  final String? directRequestToId;

  final bool providerMarkedDone;

  /// Short reason given when an assigned task is cancelled.
  final String? cancelReason;

  bool get isRemote => mode == WorkMode.remote;
  bool get isDirectRequest => directRequestToId != null;
  bool get isWaitingForConfirmation =>
      status == TaskStatus.assigned && providerMarkedDone;

  /// Whole days between [now] and the deadline, counting calendar dates.
  /// 0 = due today, negative = overdue.
  ///
  /// [now] is a parameter (instead of calling DateTime.now() here) so tests
  /// can use a fixed clock. Dates are converted to UTC midnight first so
  /// daylight-saving changes cannot shift the result by one day.
  int daysLeft(DateTime now) {
    final today = DateTime.utc(now.year, now.month, now.day);
    final due = DateTime.utc(deadline.year, deadline.month, deadline.day);
    return due.difference(today).inDays;
  }

  Task copyWith({
    String? title,
    String? description,
    TaskCategory? category,
    int? budget,
    DateTime? deadline,
    WorkMode? mode,
    String? city,
    TaskStatus? status,
    String? assignedProviderId,
    bool? providerMarkedDone,
    String? cancelReason,
  }) {
    return Task(
      id: id,
      ownerId: ownerId,
      createdAt: createdAt,
      directRequestToId: directRequestToId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      budget: budget ?? this.budget,
      deadline: deadline ?? this.deadline,
      mode: mode ?? this.mode,
      city: city ?? this.city,
      status: status ?? this.status,
      assignedProviderId: assignedProviderId ?? this.assignedProviderId,
      providerMarkedDone: providerMarkedDone ?? this.providerMarkedDone,
      cancelReason: cancelReason ?? this.cancelReason,
    );
  }

  /// Every field except [id] (the document id).
  Map<String, Object?> toMap() => {
    'ownerId': ownerId,
    'title': title,
    'description': description,
    'category': category.name,
    'budget': budget,
    'deadline': deadline.millisecondsSinceEpoch,
    'mode': mode.name,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'city': ?city,
    'status': status.name,
    'assignedProviderId': ?assignedProviderId,
    'directRequestToId': ?directRequestToId,
    'providerMarkedDone': providerMarkedDone,
    'cancelReason': ?cancelReason,
  };

  @override
  bool operator ==(Object other) => other is Task && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
