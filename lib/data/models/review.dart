import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/map_reader.dart';

/// A rating (1-5) and an optional short comment about the other person on a
/// completed task (feature F10). One review per person per task.
class Review {
  const Review({
    required this.id,
    required this.taskId,
    required this.authorId,
    required this.targetId,
    required this.targetRole,
    required this.rating,
    required this.createdAt,
    this.comment = '',
    this.taskTitle,
  });

  /// Reads a map written by [toMap]; [id] is the document id. Throws a
  /// `RepositoryException` on bad data.
  factory Review.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'Review');
    return Review(
      id: id,
      taskId: r.string('taskId'),
      authorId: r.string('authorId'),
      targetId: r.string('targetId'),
      targetRole: r.enumValue('targetRole', ReviewRole.values),
      rating: r.integer('rating'),
      createdAt: r.date('createdAt'),
      comment: r.stringOrNull('comment') ?? '',
      taskTitle: r.stringOrNull('taskTitle'),
    );
  }

  final String id;
  final String taskId;
  final String authorId;

  /// The person being reviewed.
  final String targetId;

  /// Which hat the reviewed person wore on this task. This is what feeds the
  /// "As provider" / "As client" tabs on a profile.
  final ReviewRole targetRole;

  /// Whole stars, 1 to 5.
  final int rating;
  final String comment;
  final DateTime createdAt;

  /// Snapshot of the task title when the review was written, so a review card
  /// can say "Amina B. · Affiche pour le club" without loading the task.
  final String? taskTitle;

  /// Every field except [id] (the document id).
  Map<String, Object?> toMap() => {
    'taskId': taskId,
    'authorId': authorId,
    'targetId': targetId,
    'targetRole': targetRole.name,
    'rating': rating,
    'comment': comment,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'taskTitle': ?taskTitle,
  };

  @override
  bool operator ==(Object other) => other is Review && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Average and count shown on profile and cards, computed from the VISIBLE
/// reviews only.
class ReviewSummary {
  const ReviewSummary({required this.average, required this.count});

  /// 0 when there are no reviews yet. Check [hasReviews] before displaying.
  final double average;
  final int count;

  static const ReviewSummary empty = ReviewSummary(average: 0, count: 0);

  bool get hasReviews => count > 0;
}
