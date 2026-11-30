/// How to reach the other person of an assigned task (screen M3, feature F9).
///
/// Obtained ONLY through `UserRepository.contactLinksFor`, which refuses
/// before the task is assigned: contact links are never shown before
/// assignment, on any screen (screen plan, M3).
///
/// The getters build the [Uri]s to hand to `url_launcher`, so no screen has to
/// know how a WhatsApp or Telegram link is written. Algerian numbers are
/// stored without the country code, so "+213" is added here.
class ContactLinks {
  const ContactLinks({
    required this.userId,
    required this.name,
    required this.phone,
    this.telegram,
  });

  final String userId;
  final String name;

  /// National number, 9 digits (see `AppUser.phone`).
  final String phone;

  /// Telegram username without "@", or null when the person added none.
  final String? telegram;

  /// "Call" row, e.g. `tel:+213555123456`.
  Uri get callUri => Uri(scheme: 'tel', path: '+213$phone');

  /// "WhatsApp" row, e.g. `https://wa.me/213555123456`.
  Uri get whatsappUri => Uri.https('wa.me', '/213$phone');

  /// "Telegram" row; null means the row is not shown.
  Uri? get telegramUri {
    final handle = telegram;
    if (handle == null || handle.isEmpty) return null;
    return Uri.https('t.me', '/$handle');
  }
}
