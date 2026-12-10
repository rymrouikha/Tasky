import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/map_reader.dart';

/// One item of a provider's optional portfolio (max 6, feature F2).
class PortfolioItem {
  const PortfolioItem({required this.id, required this.title, this.imageAsset});

  /// Reads a map written by [toMap]. Throws a `RepositoryException` on bad
  /// data.
  factory PortfolioItem.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'PortfolioItem');
    return PortfolioItem(
      id: id,
      title: r.string('title'),
      imageAsset: r.stringOrNull('imageAsset'),
    );
  }

  final String id;
  final String title;

  /// Path of the image. Null until real image upload exists.
  final String? imageAsset;

  /// The item without its [id] (the caller stores the id).
  Map<String, Object?> toMap() => {'title': title, 'imageAsset': ?imageAsset};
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
/// Ratings and task counts are NOT stored here. They are derived from reviews
/// and tasks (see `UserRepository.statsFor`), so they can never disagree with
/// the reviews themselves.
///
/// PRIVACY RULE: [phone] and [telegram] are contact details. Only the owner's
/// own profile (P1/P3) may show them. Everywhere else use
/// `UserRepository.contactLinksFor`, which refuses before assignment.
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
    this.rejections = const {},
    this.isDeleted = false,
  });

  /// Reads a map written by [toMap]; [id] is the document id. Throws a
  /// `RepositoryException` on bad data (unknown enum name, wrong type...).
  factory AppUser.fromMap(String id, Map<String, Object?> map) {
    final r = MapReader(map, 'AppUser');
    return AppUser(
      id: id,
      phone: r.string('phone'),
      name: r.string('name'),
      city: r.string('city'),
      bio: r.stringOrNull('bio') ?? '',
      avatarAsset: r.stringOrNull('avatarAsset'),
      telegram: r.stringOrNull('telegram'),
      skills: r.enumSet('skills', TaskCategory.values),
      customTags: r.strings('customTags'),
      portfolio: [
        for (final item in r.maps('portfolio'))
          PortfolioItem.fromMap(
            MapReader(item, 'PortfolioItem').string('id'),
            item,
          ),
      ],
      verifications: r.enumMap(
        'verifications',
        BadgeType.values,
        VerificationStatus.values,
      ),
      rejections: r.enumMap(
        'rejections',
        BadgeType.values,
        VerificationRejection.values,
      ),
      isDeleted: r.boolean('isDeleted'),
    );
  }

  final String id;

  /// Normalised national number: 9 digits, no "+213", no leading 0.
  /// Empty for a deleted account.
  final String phone;
  final String name;
  final String city;
  final String bio;

  /// Null means "show the initials fallback" (see [initials]).
  final String? avatarAsset;

  /// Optional Telegram username WITHOUT the "@". Shown in the contact links
  /// after assignment.
  final String? telegram;

  /// Categories the user offers. Empty = not hireable yet.
  final Set<TaskCategory> skills;

  /// Up to 5 free-text skill tags.
  final List<String> customTags;

  final List<PortfolioItem> portfolio;

  /// Status of each badge. A missing key means [VerificationStatus.notVerified].
  final Map<BadgeType, VerificationStatus> verifications;

  /// Why a badge was rejected. Only meaningful while that badge's status is
  /// [VerificationStatus.rejected]; read it through [rejectionOf].
  final Map<BadgeType, VerificationRejection> rejections;

  /// True after "Delete account". The record stays (anonymised) so the other
  /// people's task history and chats still make sense; the UI shows a
  /// translated "Deleted account" instead of the empty [name].
  final bool isDeleted;

  VerificationStatus verificationOf(BadgeType type) =>
      verifications[type] ?? VerificationStatus.notVerified;

  /// The reason to show next to a rejected badge, or null.
  VerificationRejection? rejectionOf(BadgeType type) =>
      verificationOf(type) == VerificationStatus.rejected
      ? rejections[type]
      : null;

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
  /// A nullable field cannot be reset to null by passing null (that means
  /// "keep the current value"). Use [clearAvatar] / [clearTelegram] for that.
  AppUser copyWith({
    String? name,
    String? city,
    String? bio,
    String? avatarAsset,
    bool clearAvatar = false,
    String? telegram,
    bool clearTelegram = false,
    Set<TaskCategory>? skills,
    List<String>? customTags,
    List<PortfolioItem>? portfolio,
    Map<BadgeType, VerificationStatus>? verifications,
    Map<BadgeType, VerificationRejection>? rejections,
    bool? isDeleted,
  }) {
    return AppUser(
      id: id,
      phone: phone,
      name: name ?? this.name,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      avatarAsset: clearAvatar ? null : (avatarAsset ?? this.avatarAsset),
      telegram: clearTelegram ? null : (telegram ?? this.telegram),
      skills: skills ?? this.skills,
      customTags: customTags ?? this.customTags,
      portfolio: portfolio ?? this.portfolio,
      verifications: verifications ?? this.verifications,
      rejections: rejections ?? this.rejections,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  /// Every field except [id] (the document id). Portfolio items are nested
  /// maps that DO carry their own `id`, since they are not documents.
  Map<String, Object?> toMap() => {
    'phone': phone,
    'name': name,
    'city': city,
    'bio': bio,
    'avatarAsset': ?avatarAsset,
    'telegram': ?telegram,
    'skills': [for (final skill in skills) skill.name],
    'customTags': customTags,
    'portfolio': [
      for (final item in portfolio) {'id': item.id, ...item.toMap()},
    ],
    'verifications': {
      for (final e in verifications.entries) e.key.name: e.value.name,
    },
    'rejections': {
      for (final e in rejections.entries) e.key.name: e.value.name,
    },
    'isDeleted': isDeleted,
  };

  // Two users are "the same" when they have the same id, whatever their other
  // fields say. This makes `list.contains(user)` and `Set<AppUser>` behave.
  @override
  bool operator ==(Object other) => other is AppUser && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
