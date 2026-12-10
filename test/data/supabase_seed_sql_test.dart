import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/seed/supabase_seed_sql.dart';

import 'test_support.dart';

/// The generator of supabase/seed.sql. (The SQL itself was also run against
/// Postgres 16 with the migration; see supabase/README.md.)
void main() {
  final sql = buildSupabaseSeedSql(fixedNow);

  test('one insert per non-empty table, parents before children', () {
    final order = [
      'users',
      'tasks',
      'applications',
      'reviews',
      'messages',
      'notifications',
    ];
    final positions = [
      for (final t in order) sql.indexOf('insert into public.$t ('),
    ];
    expect(positions, everyElement(greaterThan(0)));
    expect([...positions]..sort(), positions);
    expect(sql.trim(), endsWith('commit;'));
  });

  test('has one row per seed record', () {
    final db = InMemoryDatabase(latency: Duration.zero, clock: () => fixedNow);
    SeedData.populate(db);
    final rows = RegExp(r'^  \(', multiLine: true).allMatches(sql).length;
    expect(
      rows,
      db.users.length +
          db.tasks.length +
          db.applications.length +
          db.reviews.length +
          db.messages.length +
          db.notifications.length,
    );
    expect(sql, contains("'${SeedData.meId}'"));
  });

  test('columns are snake_case and dates are epoch milliseconds', () {
    expect(sql, contains('owner_id'));
    expect(sql, isNot(contains('ownerId,')));
    final db = InMemoryDatabase(latency: Duration.zero, clock: () => fixedNow);
    SeedData.populate(db);
    final poster = db.taskById(SeedData.taskPosterId);
    expect(sql, contains('${poster.deadline.millisecondsSinceEpoch}'));
    expect(sql, contains('${poster.createdAt.millisecondsSinceEpoch}'));
  });

  test('sqlLiteral quotes text, keeps numbers and encodes jsonb', () {
    expect(sqlLiteral(null), 'null');
    expect(sqlLiteral(true), 'true');
    expect(sqlLiteral(1200), '1200');
    expect(sqlLiteral("l'affiche"), "'l''affiche'");
    expect(sqlLiteral(['design']), '\'["design"]\'::jsonb');
    expect(sqlLiteral({'student': "it's"}), '\'{"student":"it\'\'s"}\'::jsonb');
    expect(() => sqlLiteral(DateTime(2026)), throwsArgumentError);
  });
}
