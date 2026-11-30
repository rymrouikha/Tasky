import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemoryReviewRepository implements ReviewRepository {
  InMemoryReviewRepository(this._db);

  final InMemoryDatabase _db;

  @override
  Future<Review> submit({
    required String taskId,
    required String authorId,
    required int rating,
    String comment = '',
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    final cleanComment = comment.trim();

    if (rating < 1 || rating > 5) {
      throw RepositoryException.invalidInput(
        'The rating must be 1 to 5 stars.',
      );
    }
    if (cleanComment.length > 200) {
      throw RepositoryException.invalidInput(
        'The review is limited to 200 characters.',
      );
    }
    final providerId = task.assignedProviderId;
    if (task.status != TaskStatus.completed || providerId == null) {
      throw RepositoryException.invalidState(
        'Only completed tasks can be reviewed.',
      );
    }
    final authorIsOwner = authorId == task.ownerId;
    if (!authorIsOwner && authorId != providerId) {
      throw RepositoryException.notAllowed(
        'You did not take part in this task.',
      );
    }
    final alreadyReviewed = _db.reviews.any(
      (r) => r.taskId == taskId && r.authorId == authorId,
    );
    if (alreadyReviewed) {
      throw RepositoryException.invalidState('You already reviewed this task.');
    }

    final review = Review(
      id: _db.newId('r'),
      taskId: taskId,
      authorId: authorId,
      // The client reviews the provider; the provider reviews the client.
      targetId: authorIsOwner ? providerId : task.ownerId,
      targetRole: authorIsOwner ? ReviewRole.asProvider : ReviewRole.asClient,
      rating: rating,
      comment: cleanComment,
      createdAt: _db.clock(),
      taskTitle: task.title,
    );
    _db.reviews.add(review);
    return review;
  }

  @override
  Future<List<Review>> forUser({
    required String userId,
    required ReviewRole role,
  }) async {
    await _db.simulateLatency();
    return _db.visibleReviews(userId, role);
  }

  @override
  Future<ReviewSummary> summaryFor({
    required String userId,
    required ReviewRole role,
  }) async {
    await _db.simulateLatency();
    return _db.summaryOf(_db.visibleReviews(userId, role));
  }

  @override
  Future<bool> hasReviewed({
    required String taskId,
    required String authorId,
  }) async {
    await _db.simulateLatency();
    return _db.reviews.any((r) => r.taskId == taskId && r.authorId == authorId);
  }
}
