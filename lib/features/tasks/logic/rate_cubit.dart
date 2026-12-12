import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum RateStatus { loading, ready, sending, sent, failed, loadFailed }

class RateState {
  const RateState({
    this.status = RateStatus.loading,
    this.task,
    this.other,
    this.rating = 0,
    this.comment = '',
    this.alreadyReviewed = false,
    this.otherHasReviewed = false,
  });

  final RateStatus status;
  final Task? task;

  /// The person being rated.
  final AppUser? other;

  /// 0 until a star is tapped, then 1 to 5.
  final int rating;
  final String comment;

  /// The viewer had already reviewed this task when the screen opened.
  final bool alreadyReviewed;

  /// The other person reviewed too: both reviews are now visible.
  final bool otherHasReviewed;

  static const int maxComment = 200;

  bool get canSend =>
      rating >= 1 && status != RateStatus.sending && !alreadyReviewed;

  RateState copyWith({
    RateStatus? status,
    Task? task,
    AppUser? other,
    int? rating,
    String? comment,
    bool? alreadyReviewed,
    bool? otherHasReviewed,
  }) {
    return RateState(
      status: status ?? this.status,
      task: task ?? this.task,
      other: other ?? this.other,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      alreadyReviewed: alreadyReviewed ?? this.alreadyReviewed,
      otherHasReviewed: otherHasReviewed ?? this.otherHasReviewed,
    );
  }
}

/// T7 "Noter et donner un avis" for a completed task.
class RateCubit extends Cubit<RateState> {
  RateCubit(this._repos, {required this.taskId, required this.viewerId})
    : super(const RateState());

  final AppRepositories _repos;
  final String taskId;
  final String viewerId;

  /// T7 "Plus tard": keeps a reminder in H5 instead of rating now.
  Future<ReturnResult> leaveForLater() async {
    final task = state.task;
    if (task == null) return const ReturnResult.failure('No task.');
    try {
      await _repos.notifications.addReviewReminder(
        userId: viewerId,
        taskId: task.id,
        taskTitle: task.title,
        actorName: state.other?.name,
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      // The screen still closes: a missing reminder is not blocking.
      return ReturnResult.failure(e.message);
    }
  }

  Future<void> load() async {
    emit(state.copyWith(status: RateStatus.loading));
    try {
      final details = await _repos.tasks.details(
        taskId: taskId,
        viewerId: viewerId,
      );
      final other = details.viewerState.isOwner
          ? details.assignedProvider
          : details.owner;
      emit(
        state.copyWith(
          status: RateStatus.ready,
          task: details.task,
          other: other,
          alreadyReviewed: details.hasReviewed,
        ),
      );
    } on RepositoryException {
      emit(state.copyWith(status: RateStatus.loadFailed));
    }
  }

  void ratingChanged(int stars) =>
      emit(state.copyWith(rating: stars, status: RateStatus.ready));

  void commentChanged(String text) =>
      emit(state.copyWith(comment: text, status: RateStatus.ready));

  Future<ReturnResult> send() async {
    if (!state.canSend) return const ReturnResult.failure('Cannot send yet.');
    emit(state.copyWith(status: RateStatus.sending));
    try {
      await _repos.reviews.submit(
        taskId: taskId,
        authorId: viewerId,
        rating: state.rating,
        comment: state.comment.trim(),
      );
      final other = state.other;
      final otherDone = other == null
          ? false
          : await _repos.reviews.hasReviewed(
              taskId: taskId,
              authorId: other.id,
            );
      emit(
        state.copyWith(status: RateStatus.sent, otherHasReviewed: otherDone),
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(status: RateStatus.failed));
      return ReturnResult.failure(e.message);
    }
  }
}
