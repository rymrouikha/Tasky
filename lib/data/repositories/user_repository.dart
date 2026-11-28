import 'package:tasky/data/models/models.dart';

/// Profiles, provider search and verification badges
/// (features F2, F3 and F7).
abstract interface class UserRepository {
  Future<AppUser> getById(String id);

  /// Provider directory for "Find a provider" (H4): users who offer at least
  /// one skill, excluding the viewer and blocked users. Best rated first.
  Future<List<AppUser>> searchProviders({
    required String viewerId,
    ProviderFilter filter = ProviderFilter.empty,
    int offset = 0,
    int limit = 20,
  });

  /// Saves the edited profile (P3). The id and phone are never changed.
  Future<AppUser> updateProfile(AppUser updated);

  /// Starts verification of one badge: the status becomes `inReview`.
  Future<AppUser> submitVerification({
    required String userId,
    required BadgeType type,
  });
}
