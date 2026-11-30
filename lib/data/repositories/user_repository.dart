import 'package:tasky/data/models/models.dart';

/// Profiles, provider search, stats, contact links and verification badges
/// (features F2, F3, F7 and F9).
abstract interface class UserRepository {
  Future<AppUser> getById(String id);

  /// Several users in ONE call, keyed by id. Use it to show the avatars and
  /// names of a list (task owners on H3, applicants on T4, reviewers on P1)
  /// instead of calling [getById] once per row. Throws notFound if one id is
  /// unknown.
  Future<Map<String, AppUser>> getByIds(Iterable<String> ids);

  /// Rating, review count and completed tasks of one person (P1, P2).
  Future<UserStats> statsFor(String userId);

  /// [statsFor] for a whole list in one call (H4, T4, H1 carousel).
  Future<Map<String, UserStats>> statsForMany(Iterable<String> userIds);

  /// Provider directory for "Find a provider" (H4): users who offer at least
  /// one skill, excluding the viewer and blocked users. Best rated first.
  /// Pair it with [statsForMany] to fill the cards.
  Future<List<AppUser>> searchProviders({
    required String viewerId,
    ProviderFilter filter = ProviderFilter.empty,
    int offset = 0,
    int limit = 20,
  });

  /// Saves the edited profile (P3). The id, phone, badges and rejections are
  /// never changed by this call. Unlike `copyWith`, a null avatar or Telegram
  /// in [updated] REMOVES the stored one, so the form can clear them.
  Future<AppUser> updateProfile(AppUser updated);

  /// Starts verification of one badge: the status becomes `inReview`.
  ///
  /// The student badge accepts [VerificationMethod.universityEmail] (then
  /// [universityEmail] is required) or [VerificationMethod.studentCard]; the
  /// ID badge needs [VerificationMethod.idPhoto]. When [method] is omitted it
  /// defaults to the student card (student badge) or the ID photo (ID badge).
  /// A rejected badge can be submitted again ("Try again"). The photo itself
  /// is not stored: photos are deleted after review, only the verified mark
  /// is kept.
  Future<AppUser> submitVerification({
    required String userId,
    required BadgeType type,
    VerificationMethod? method,
    String? universityEmail,
  });

  /// How to reach the OTHER person of a task (M3). Only the two people of the
  /// task may ask, and only once it is assigned (or completed): before that
  /// it throws, so no screen can show contact details too early.
  Future<ContactLinks> contactLinksFor({
    required String taskId,
    required String viewerId,
  });
}
