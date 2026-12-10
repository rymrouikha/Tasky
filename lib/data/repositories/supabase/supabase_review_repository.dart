import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_guard.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';

/// How long a review stays hidden when the other person never reviews.
const Duration _revealDelay = Duration(days: 14);

/// Supabase implementation of [ReviewRepository].
///
/// Empty skeleton for Sprint 1: every method throws [UnimplementedError].
/// Owner: Rym. Wrap each call in `guardSupabase` so errors reach the UI
/// as a `RepositoryException`, and convert rows with `toRow` / `fromRow`
/// (supabase_rows.dart) plus the models' `toMap()` / `fromMap()`.
class SupabaseReviewRepository implements ReviewRepository {
  SupabaseReviewRepository(this.client);

  final SupabaseClient client;

  /// checks the rating, the 200-character limit, that the task is completed,
  /// that the author took part, and that they haven't reviewed yet. 
  /// It works out the target person and role from the task and inserts
  @override
  Future<Review> submit({
    required String taskId,
    required String authorId,
    required int rating,
    String comment = '',
  }) => guardSupabase(() async {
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

    final taskRow = await client
        .from(SupabaseTables.tasks)
        .select()
        .eq('id', taskId)
        .maybeSingle();
    if (taskRow == null) throw RepositoryException.notFound('Task');
    final (taskRowId, taskMap) = fromRow(taskRow);
    final task = Task.fromMap(taskRowId, taskMap);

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
    if (await _hasReviewed(taskId, authorId)) {
      throw RepositoryException.invalidState('You already reviewed this task.');
    }

    final review = Review(
      id: '', // The database generates the id.
      taskId: taskId,
      authorId: authorId,
      targetId: authorIsOwner ? providerId : task.ownerId,
      targetRole: authorIsOwner ? ReviewRole.asProvider : ReviewRole.asClient,
      rating: rating,
      comment: cleanComment,
      createdAt: DateTime.now(),
      taskTitle: task.title,
    );
    final row = await client
        .from(SupabaseTables.reviews)
        .insert(toRow('', review.toMap())..remove('id'))
        .select()
        .single();
    return _review(row);
  });

  /// loads the reviews the user received in that role. Reviews younger
  /// than 14 days (_revealDelay) are kept only if the user reviewed the
  /// same task back. the result is newest first
  @override
  Future<List<Review>> forUser({
    required String userId,
    required ReviewRole role,
  })  => guardSupabase(() => _visibleReviews(userId, role));


  /// average and count over the visible reviews only
  @override
  Future<ReviewSummary> summaryFor({
    required String userId,
    required ReviewRole role,
  }) => guardSupabase(() async {
    final visible = await _visibleReviews(userId, role);
    if (visible.isEmpty) return ReviewSummary.empty;
    final total = visible.fold<int>(0, (sum, r) => sum + r.rating);
    return ReviewSummary(
      average: total / visible.length,
      count: visible.length,
    );
  });

  // true if this author already has a review on the task
  @override
  Future<bool> hasReviewed({required String taskId, required String authorId}) 
  => guardSupabase(() => _hasReviewed(taskId, authorId));


  // helpers
    Review _review(Map<String, dynamic> row) {
    final (id, map) = fromRow(row);
    return Review.fromMap(id, map);
  }

  Future<bool> _hasReviewed(String taskId, String authorId) async {
    final rows = await client
        .from(SupabaseTables.reviews)
        .select('id')
        .eq(column('taskId'), taskId)
        .eq(column('authorId'), authorId)
        .limit(1);
    return rows.isNotEmpty;
  }

  Future<List<Review>> _visibleReviews(String userId, ReviewRole role) async {
    final rows = await client
        .from(SupabaseTables.reviews)
        .select()
        .eq(column('targetId'), userId)
        .eq(column('targetRole'), role.name)
        .order(column('createdAt'), ascending: false);
    final received = [for (final row in rows) _review(row)];

    final now = DateTime.now();
    final waiting = [
      for (final review in received)
        if (now.difference(review.createdAt) < _revealDelay) review,
    ];
    if (waiting.isEmpty) return received;

    final answered = await client
        .from(SupabaseTables.reviews)
        .select(column('taskId'))
        .eq(column('authorId'), userId)
        .inFilter(column('taskId'), [for (final r in waiting) r.taskId]);
    final reviewedBack = {
      for (final row in answered) row[column('taskId')] as String,
    };

    return [
      for (final review in received)
        if (!waiting.contains(review) || reviewedBack.contains(review.taskId))
          review,
    ];
  }
}
