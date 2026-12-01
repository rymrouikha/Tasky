import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Locale-aware formatting for amounts, ratings, dates and relative times.
/// Works in French and Arabic.
///
/// ```dart
/// final fmt = AppFormat.of(context);
/// fmt.dzd(45000);                 // "45 000 DZD"  /  "45 000 دج"
/// fmt.rating(4.876);              // "4,9"         /  "4.9"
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
  static String _intlLocale(String localeName) =>
      localeName.startsWith('ar') ? 'ar_DZ' : 'fr';

  /// Whole dinars with grouping: "45 000 DZD".
  String dzd(int amount) =>
      l10n.commonAmountDzd(NumberFormat.decimalPattern(_locale).format(amount));

  /// One decimal, locale separator: "4,9". Use only when `hasReviews`.
  String rating(double value) =>
      NumberFormat('0.0', _locale).format((value * 10).round() / 10);

  /// Grouped integer, e.g. counts: "1 250".
  String number(int value) =>
      NumberFormat.decimalPattern(_locale).format(value);

  /// "20/11/2026".
  String date(DateTime value) =>
      DateFormat('dd/MM/yyyy', _locale).format(value);

  /// "20 nov." / "20 نوفمبر".
  String shortDate(DateTime value) => DateFormat.MMMd(_locale).format(value);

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
