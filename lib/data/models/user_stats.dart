import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/review.dart';

/// The numbers shown on a profile and on every provider / applicant card
/// (feature F2: "rating, tasks completed and received reviews").
///
/// Like [ChatThread] this is a READ MODEL: computed on demand from reviews
/// and tasks, never stored, so it can never disagree with them. Get it with
/// `UserRepository.statsFor` (one person) or `statsForMany` (a whole list in
/// one call, which avoids a request per card).
///
/// Ratings count VISIBLE reviews only (a review stays hidden until both people
/// have reviewed, or 14 days have passed).
///
/// WHICH NUMBER WHERE (team decision D6 in the work-split document):
///  * provider cards, H4, T4 applications, P2 header -> [providerRating] and
///    [tasksCompletedAsProvider];
///  * the "As client" tab of a profile -> [clientRating] and
///    [tasksCompletedAsClient];
///  * [overallRating] / [reviewsCount] feed the stat row of P1/P2.
class UserStats {
  const UserStats({
    this.providerRating = ReviewSummary.empty,
    this.clientRating = ReviewSummary.empty,
    this.tasksCompletedAsProvider = 0,
    this.tasksCompletedAsClient = 0,
  });

  static const UserStats empty = UserStats();

  /// Reviews received while wearing the provider hat.
  final ReviewSummary providerRating;

  /// Reviews received while wearing the client hat.
  final ReviewSummary clientRating;

  /// Completed tasks where this person was the assigned provider.
  final int tasksCompletedAsProvider;

  /// Completed tasks that this person posted (and that had a provider).
  final int tasksCompletedAsClient;

  int get tasksCompleted => tasksCompletedAsProvider + tasksCompletedAsClient;

  /// Number of visible reviews received in both roles.
  int get reviewsCount => providerRating.count + clientRating.count;

  ReviewSummary ratingFor(ReviewRole role) => switch (role) {
    ReviewRole.asProvider => providerRating,
    ReviewRole.asClient => clientRating,
  };

  /// Average over every visible review, whatever the role.
  /// [ReviewSummary.empty] when there is none: check `hasReviews` first.
  ReviewSummary get overallRating {
    final count = reviewsCount;
    if (count == 0) return ReviewSummary.empty;
    final total =
        providerRating.average * providerRating.count +
        clientRating.average * clientRating.count;
    return ReviewSummary(average: total / count, count: count);
  }
}
