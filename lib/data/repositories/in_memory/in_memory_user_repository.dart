import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemoryUserRepository implements UserRepository {
  InMemoryUserRepository(this._db);

  final InMemoryDatabase _db;

  @override
  Future<AppUser> getById(String id) async {
    await _db.simulateLatency();
    return _db.userById(id);
  }

  @override
  Future<List<AppUser>> searchProviders({
    required String viewerId,
    ProviderFilter filter = ProviderFilter.empty,
    int offset = 0,
    int limit = 20,
  }) async {
    await _db.simulateLatency();
    final query = filter.query.trim().toLowerCase();

    // Provider-role average per user, computed once for filtering AND sorting.
    final averages = <String, double>{
      for (final user in _db.users)
        user.id: _db
            .summaryOf(_db.visibleReviews(user.id, ReviewRole.asProvider))
            .average,
    };

    bool matches(AppUser user) {
      if (user.id == viewerId) return false;
      if (!user.canBeHired) return false;
      if (_db.isBlockedBetween(viewerId, user.id)) return false;
      if (filter.category != null && !user.skills.contains(filter.category)) {
        return false;
      }
      if (filter.city != null && user.city != filter.city) return false;
      if (filter.badge != null && !user.badges.contains(filter.badge)) {
        return false;
      }
      final minRating = filter.minRating;
      if (minRating != null && averages[user.id]! < minRating) return false;
      if (query.isNotEmpty) {
        // Skills are enums, so only the name and free-text tags are searched
        // here. A real backend would search translated category names too.
        final inName = user.name.toLowerCase().contains(query);
        final inTags = user.customTags.any(
          (t) => t.toLowerCase().contains(query),
        );
        if (!inName && !inTags) return false;
      }
      return true;
    }

    final results = _db.users.where(matches).toList()
      ..sort((a, b) {
        final byRating = averages[b.id]!.compareTo(averages[a.id]!);
        return byRating != 0 ? byRating : a.name.compareTo(b.name);
      });
    return pageOf(results, offset, limit);
  }

  @override
  Future<AppUser> updateProfile(AppUser updated) async {
    await _db.simulateLatency();
    final current = _db.userById(updated.id);
    if (updated.name.trim().isEmpty || updated.city.trim().isEmpty) {
      throw RepositoryException.invalidInput('Name and city are required.');
    }
    if (updated.bio.length > 200) {
      throw RepositoryException.invalidInput(
        'Bio is limited to 200 characters.',
      );
    }
    if (updated.portfolio.length > 6) {
      throw RepositoryException.invalidInput(
        'Portfolio is limited to 6 items.',
      );
    }
    if (updated.customTags.length > 5) {
      throw RepositoryException.invalidInput('Up to 5 custom tags.');
    }
    // Only editable fields are taken from [updated]. Identity, phone and
    // verification statuses cannot be changed from a profile form.
    final saved = current.copyWith(
      name: updated.name.trim(),
      city: updated.city,
      bio: updated.bio,
      avatarAsset: updated.avatarAsset,
      telegram: updated.telegram,
      skills: updated.skills,
      customTags: updated.customTags,
      portfolio: updated.portfolio,
    );
    _db.saveUser(saved);
    return saved;
  }

  @override
  Future<AppUser> submitVerification({
    required String userId,
    required BadgeType type,
  }) async {
    await _db.simulateLatency();
    final user = _db.userById(userId);
    if (user.verificationOf(type) == VerificationStatus.verified) {
      throw RepositoryException.invalidState('Badge already verified.');
    }
    final saved = user.copyWith(
      verifications: {...user.verifications, type: VerificationStatus.inReview},
    );
    _db.saveUser(saved);
    return saved;
  }
}
