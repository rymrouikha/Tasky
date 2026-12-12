import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/repositories.dart';

class InMemoryUserRepository implements UserRepository {
  InMemoryUserRepository(this._db);

  final InMemoryDatabase _db;

  // ---- Reading ------------------------------------------------------------

  @override
  Future<AppUser> getById(String id) async {
    await _db.simulateLatency();
    return _db.userById(id);
  }

  @override
  Future<Map<String, AppUser>> getByIds(Iterable<String> ids) async {
    await _db.simulateLatency();
    return {for (final id in ids.toSet()) id: _db.userById(id)};
  }

  @override
  Future<UserStats> statsFor(String userId) async {
    await _db.simulateLatency();
    _db.userById(userId); // Throws notFound for an unknown user.
    return _db.statsOf(userId);
  }

  @override
  Future<Map<String, UserStats>> statsForMany(Iterable<String> userIds) async {
    await _db.simulateLatency();
    final result = <String, UserStats>{};
    for (final id in userIds.toSet()) {
      _db.userById(id); // Throws notFound for an unknown user.
      result[id] = _db.statsOf(id);
    }
    return result;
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
        user.id: _db.statsOf(user.id).providerRating.average,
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
  Future<ContactLinks> contactLinksFor({
    required String taskId,
    required String viewerId,
  }) async {
    await _db.simulateLatency();
    final task = _db.taskById(taskId);
    final providerId = task.assignedProviderId;

    // The person who received a direct request counts as a participant: they
    // get "not available yet", not "not allowed".
    final isParticipant =
        viewerId == task.ownerId ||
        viewerId == providerId ||
        viewerId == task.directRequestToId;
    if (!isParticipant) {
      throw RepositoryException.notAllowed('You are not part of this task.');
    }
    // The rule that protects the business model (risk R1): no contact details
    // before the client has chosen a provider.
    final isAssignedOrDone =
        task.status == TaskStatus.assigned ||
        task.status == TaskStatus.completed;
    if (providerId == null || !isAssignedOrDone) {
      throw RepositoryException.invalidState(
        'Contact links are available once the task is assigned.',
      );
    }

    final other = _db.userById(
      viewerId == task.ownerId ? providerId : task.ownerId,
    );
    return ContactLinks(
      userId: other.id,
      name: other.name,
      phone: other.phone,
      telegram: other.telegram,
    );
  }

  // ---- Writing ------------------------------------------------------------

  @override
  Future<AppUser> updateProfile(AppUser updated) async {
    await _db.simulateLatency();
    final current = _db.userById(updated.id);
    if (current.isDeleted) {
      throw RepositoryException.notAllowed('This account was deleted.');
    }
    final name = updated.name.trim();
    final bio = updated.bio.trim();
    if (name.isEmpty || updated.city.trim().isEmpty) {
      throw RepositoryException.invalidInput('Name and city are required.');
    }
    if (bio.length > 200) {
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
    final telegram = _cleanTelegram(updated.telegram);

    // Built field by field (not with copyWith) so a null avatar or Telegram
    // really clears the stored value. Identity, phone, badges and rejections
    // are copied from the stored user: a profile form cannot change them.
    final saved = AppUser(
      id: current.id,
      phone: current.phone,
      name: name,
      city: updated.city,
      bio: bio,
      avatarAsset: updated.avatarAsset,
      telegram: telegram,
      skills: updated.skills,
      customTags: updated.customTags,
      portfolio: updated.portfolio,
      verifications: current.verifications,
      rejections: current.rejections,
    );
    _db.saveUser(saved);
    return saved;
  }

  @override
  Future<AppUser> submitVerification({
    required String userId,
    required BadgeType type,
    VerificationMethod? method,
    String? universityEmail,
  }) async {
    await _db.simulateLatency();
    final user = _db.userById(userId);

    final chosen =
        method ??
        (type == BadgeType.student
            ? VerificationMethod.studentCard
            : VerificationMethod.idPhoto);
    final methodFits = switch (type) {
      BadgeType.student =>
        chosen == VerificationMethod.universityEmail ||
            chosen == VerificationMethod.studentCard,
      BadgeType.id => chosen == VerificationMethod.idPhoto,
    };
    if (!methodFits) {
      throw RepositoryException.invalidInput(
        'This method does not apply to this badge.',
      );
    }
    if (chosen == VerificationMethod.universityEmail) {
      final email = universityEmail?.trim() ?? '';
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        throw RepositoryException.invalidInput(
          'A valid university e-mail is required.',
        );
      }
    }

    final status = user.verificationOf(type);
    if (status == VerificationStatus.verified) {
      throw RepositoryException.invalidState('Badge already verified.');
    }
    if (status == VerificationStatus.inReview) {
      throw RepositoryException.invalidState(
        'This badge is already in review.',
      );
    }

    // A rejected badge can be submitted again: the old reason is dropped.
    final rejections = {...user.rejections};
    rejections.remove(type);
    final saved = user.copyWith(
      verifications: {...user.verifications, type: VerificationStatus.inReview},
      rejections: rejections,
    );
    _db.saveUser(saved);
    return saved;
  }

  // ---- Helpers ------------------------------------------------------------

  /// Telegram usernames are 5 to 32 letters, digits or underscores. A leading
  /// "@" is accepted and removed; an empty value means "none".
  String? _cleanTelegram(String? raw) {
    var handle = raw?.trim() ?? '';
    if (handle.startsWith('@')) handle = handle.substring(1);
    if (handle.isEmpty) return null;
    if (!RegExp(r'^[A-Za-z0-9_]{5,32}$').hasMatch(handle)) {
      throw RepositoryException.invalidInput('Invalid Telegram username.');
    }
    return handle;
  }
}
