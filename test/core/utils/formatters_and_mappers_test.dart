import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/models/enums.dart';
import 'package:tasky/l10n/app_localizations.dart';

void main() {
  setUpAll(initializeDateFormatting);

  final now = DateTime(2026, 11, 30, 12);

  group('AppFormat (fr)', () {
    final fmt = AppFormat(lookupAppLocalizations(const Locale('fr')), 'fr');

    test('amounts and ratings', () {
      expect(fmt.dzd(45000), matches(RegExp(r'^45\s000 DZD$')));
      expect(fmt.rating(4.876), '4,88');
      expect(fmt.rating(4.9), '4,9');
      expect(fmt.longDate(DateTime(2024, 10, 12)), '12 octobre 2024');
      expect(fmt.rating(5), '5,0');
    });

    test('dates', () {
      expect(fmt.date(DateTime(2026, 11, 20)), '20/11/2026');
      expect(fmt.shortDate(DateTime(2026, 11, 20)), contains('20'));
    });

    test('time ago', () {
      expect(fmt.timeAgo(now, now: now), "À l'instant");
      expect(
        fmt.timeAgo(now.subtract(const Duration(minutes: 5)), now: now),
        'il y a 5 min',
      );
      expect(
        fmt.timeAgo(now.subtract(const Duration(hours: 2)), now: now),
        'il y a 2 h',
      );
      expect(
        fmt.timeAgo(now.subtract(const Duration(days: 1)), now: now),
        'hier',
      );
      expect(
        fmt.timeAgo(now.subtract(const Duration(days: 3)), now: now),
        'il y a 3 jours',
      );
      expect(fmt.timeAgo(DateTime(2026, 11, 2), now: now), '02/11/2026');
    });

    test('days left', () {
      expect(fmt.daysLeft(-1), 'en retard');
      expect(fmt.daysLeft(0), "aujourd'hui");
      expect(fmt.daysLeft(1), 'demain');
      expect(fmt.daysLeft(4), 'dans 4 jours');
    });
  });

  group('AppFormat (ar)', () {
    final fmt = AppFormat(lookupAppLocalizations(const Locale('ar')), 'ar');

    test('uses Western digits and Arabic words', () {
      expect(fmt.dzd(45000), contains('دج'));
      expect(fmt.dzd(45000), contains('45'));
      expect(fmt.date(DateTime(2026, 11, 20)), '20/11/2026');
      expect(fmt.daysLeft(1), 'غدًا');
      expect(fmt.daysLeft(4), 'بعد 4 أيام');
      expect(
        fmt.timeAgo(now.subtract(const Duration(days: 2)), now: now),
        'منذ يومين',
      );
    });
  });

  group('AppFormat (en)', () {
    final fmt = AppFormat(lookupAppLocalizations(const Locale('en')), 'en');

    test('amounts, dates and relative times', () {
      expect(fmt.dzd(45000), matches(RegExp(r'^45,000 DZD$')));
      expect(fmt.rating(4.876), '4.88');
      expect(fmt.longDate(DateTime(2024, 10, 12)), 'October 12, 2024');
      expect(fmt.date(DateTime(2026, 11, 20)), '20/11/2026');
      expect(fmt.daysLeft(1), 'tomorrow');
      expect(fmt.daysLeft(4), 'in 4 days');
      expect(
        fmt.timeAgo(now.subtract(const Duration(days: 1)), now: now),
        'yesterday',
      );
      expect(
        fmt.timeAgo(now.subtract(const Duration(days: 3)), now: now),
        '3 days ago',
      );
    });
  });

  group('mappers', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));

    test('every enum value maps', () {
      for (final s in TaskStatus.values) {
        expect(s.toApp().name, s.name);
        expect(s.label(l10n), isNotEmpty);
      }
      expect(BadgeType.student.toApp(), AppVerificationType.student);
      expect(BadgeType.id.toApp(), AppVerificationType.id);
      expect(BadgeType.id.label(l10n), 'ID vérifié');
      final icons = {for (final c in TaskCategory.values) c.icon};
      expect(icons, hasLength(TaskCategory.values.length));
      expect(TaskCategory.tutoring.label(l10n), 'Tutorat');
    });
  });
}
