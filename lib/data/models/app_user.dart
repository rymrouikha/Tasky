import 'package:tasky/data/models/enums.dart';

/// One item of a provider's optional portfolio (max 6, feature F2).
class PortfolioItem {
  const PortfolioItem({required this.id, required this.title, this.imageAsset});

  final String id;
  final String title;

  /// Path of the image. Null until real image upload exists.
  final String? imageAsset;
}

/// A Tasky account.
///
/// One account is BOTH a client and a provider (feature F1): there is no
/// "role" field. The Client/Provider switch is a UI mode, not account data.
///
/// The class is immutable: to "change" a user you build a new one with
/// [copyWith]. Immutability avoids a whole family of bugs where two screens
/// share the same object and one silently modifies it.
///
/// Ratings are NOT stored here. They are derived from reviews (see
/// `ReviewRepository.summaryFor`), so they can never disagree with the
/// reviews themselves.
class AppUser {
  const AppUser({
    required this.id,
    required this.phone,
    required this.name,
    required this.city,
    this.bio = '',
    this.avatarAsset,
    this.telegram,
    this.skills = const {},
    this.customTags = const [],
    this.portfolio = const [],
    this.verifications = const {},
  });

  final String id;

  /// Normalised national number: 9 digits, no "+213", no leading 0.
  final String phone;
  final String name;
  final String city;
  final String bio;

  /// Null means "show the initials fallback" (see [initials]).
  final String? avatarAsset;

  /// Optional Telegram username, shown in the contact links after assignment.
  final String? telegram;

  /// Categories the user offers. Empty = not hireable yet.
  final Set<TaskCategory> skills;

  /// Up to 5 free-text skill tags.
  final List<String> customTags;

  final List<PortfolioItem> portfolio;

  /// Status of each badge. A missing key means [VerificationStatus.notVerified].
  final Map<BadgeType, VerificationStatus> verifications;

  VerificationStatus verificationOf(BadgeType type) =>
      verifications[type] ?? VerificationStatus.notVerified;

  /// Badges to display on cards, profiles and chat: verified ones only.
  Set<BadgeType> get badges => {
    for (final entry in verifications.entries)
      if (entry.value == VerificationStatus.verified) entry.key,
  };

  /// The "Hire" button is shown only when the person offers skills.
  bool get canBeHired => skills.isNotEmpty;

  /// Fallback avatar text, e.g. "Amina Belkacem" -> "AB".
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  /// Returns a copy with the given fields replaced.
  ///
  /// Limitation: a nullable field ([avatarAsset], [telegram]) cannot be reset
  /// to null through this method. Nothing in version 1 needs that.
  AppUser copyWith({
    String? name,
    String? city,
    String? bio,
    String? avatarAsset,
    String? telegram,
    Set<TaskCategory>? skills,
    List<String>? customTags,
    List<PortfolioItem>? portfolio,
    Map<BadgeType, VerificationStatus>? verifications,
  }) {
    return AppUser(
      id: id,
      phone: phone,
      name: name ?? this.name,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      telegram: telegram ?? this.telegram,
      skills: skills ?? this.skills,
      customTags: customTags ?? this.customTags,
      portfolio: portfolio ?? this.portfolio,
      verifications: verifications ?? this.verifications,
    );
  }

  // Two users are "the same" when they have the same id, whatever their other
  // fields say. This makes `list.contains(user)` and `Set<AppUser>` behave.
  @override
  bool operator ==(Object other) => other is AppUser && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
