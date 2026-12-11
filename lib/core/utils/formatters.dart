import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Locale-aware formatting for amounts, ratings, dates and relative times.
/// Works in French, English and Arabic.
///
/// ```dart
/// final fmt = AppFormat.of(context);
/// fmt.dzd(45000);                 // "45 000 DZD"  /  "45 000 دج"
/// fmt.rating(4.876);              // "4,88"        /  "4.88"
/// fmt.date(task.deadline);        // "20/11/2026"
/// fmt.shortDate(task.deadline);   // "20 nov."
/// fmt.timeAgo(review.createdAt);  // "il y a 2 h"  /  "منذ 2 سا"
/// fmt.daysLeft(task.daysLeft(now)); // "dans 4 jours" / "بعد 4 أيام"
/// ```
///
/// Pass `now` in tests to get stable output.
class AppFormat {
  AppFormat(this.l10n, String localeName) : _locale = _intlLocale(localeName);

  factory AppFormat.of(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppFormat(l10n, l10n.localeName);
  }

  final AppLocalizations l10n;
  final String _locale;

  /// Algeria writes Arabic with Western digits, which is what `ar_DZ` gives.
  static String _intlLocale(String localeName) {
    if (localeName.startsWith('ar')) return 'ar_DZ';
    if (localeName.startsWith('en')) return 'en';
    return 'fr';
  }

  /// Whole dinars with grouping: "45 000 DZD".
  String dzd(int amount) =>
      l10n.commonAmountDzd(NumberFormat.decimalPattern(_locale).format(amount));

  /// Up to two decimals, locale separator: "4,95", "4,9", "5,0".
  /// Use only when `hasReviews`.
  String rating(double value) =>
      NumberFormat('0.0#', _locale).format((value * 100).round() / 100);

  /// Grouped integer, e.g. counts: "1 250".
  String number(int value) =>
      NumberFormat.decimalPattern(_locale).format(value);

  /// "20/11/2026".
  String date(DateTime value) =>
      DateFormat('dd/MM/yyyy', _locale).format(value);

  /// "20 nov." / "20 نوفمبر".
  String shortDate(DateTime value) => DateFormat.MMMd(_locale).format(value);

  /// "12 octobre 2024" / "12 أكتوبر 2024".
  String longDate(DateTime value) => DateFormat.yMMMMd(_locale).format(value);

  /// "À l'instant", "il y a 5 min", "il y a 2 h", "hier", "il y a 3 jours",
  /// then the plain [date] after a week.
  String timeAgo(DateTime value, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(value);
    if (diff.inMinutes < 1) return l10n.commonTimeJustNow;
    if (diff.inHours < 1) return l10n.commonTimeMinutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return l10n.commonTimeHoursAgo(diff.inHours);
    if (diff.inDays < 7) return l10n.commonTimeDaysAgo(diff.inDays);
    return date(value);
  }

  /// Deadline wording from `Task.daysLeft`: "aujourd'hui", "demain",
  /// "dans 4 jours", or "en retard" when negative.
  String daysLeft(int days) {
    if (days < 0) return l10n.commonTimeOverdue;
    if (days == 0) return l10n.commonTimeToday;
    return l10n.commonTimeDaysLeft(days);
  }
}

const _lri = '\u2066'; // left-to-right isolate
const _pdi = '\u2069'; // pop directional isolate

/// "555123456" -> "555 123 456" (also works on a partial number).
String groupPhoneDigits(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Normalised phone (9 digits) as "+213 555 123 456" (Figma A3), kept
/// left-to-right inside Arabic sentences.
String formatPhoneForDisplay(String normalized) =>
    '$_lri+213 ${groupPhoneDigits(normalized)}$_pdi';
