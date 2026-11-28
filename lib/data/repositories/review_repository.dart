import 'package:tasky/data/models/models.dart';

/// Two-way ratings and reviews (feature F10).
///
/// Visibility rule: a review is hidden until BOTH people have reviewed the
/// task, which limits retaliation. A review also appears on its own after
/// 14 days, so a silent user cannot block the other (open decision no. 3 in
/// the screen plan).
abstract interface class ReviewRepository {
  /// Posts the author's review of the OTHER person of a completed task.
  /// The target and the role are worked out from the task.
  Future<Review> submit({
    required String taskId,
    required String authorId,
    required int rating,
    String comment = '',
  });

  /// Visible reviews received by a user in one role, newest first.
  Future<List<Review>> forUser({
    required String userId,
    required ReviewRole role,
  });

  /// Average and count of the visible reviews (shown next to the stars).
  Future<ReviewSummary> summaryFor({
    required String userId,
    required ReviewRole role,
  });

  /// True when the author already reviewed this task (hides the Rate button).
  Future<bool> hasReviewed({required String taskId, required String authorId});
}
