import 'dart:convert';

import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/supabase/supabase_rows.dart';
import 'package:tasky/data/seed/seed_data.dart';

/// Builds `supabase/seed.sql`: the demo content of [SeedData] as SQL
/// `INSERT`s for the tables of `supabase/migrations/`, using the same
/// `toRow(id, model.toMap())` as the Supabase repositories.
///
/// Why SQL and not an in-app seeder: with row-level security the app's
/// publishable key cannot write other people's rows, and the service-role
/// key that could must never ship in the app. The SQL runs in the Supabase
/// SQL editor (or `supabase db reset`) with admin rights instead.
///
/// Every seed date is relative to [now], so regenerate the file before a
/// demo: `dart run tool/generate_supabase_seed.dart`.
String buildSupabaseSeedSql(DateTime now) {
  final db = InMemoryDatabase(latency: Duration.zero, clock: () => now);
  SeedData.populate(db);

  final out = StringBuffer()
    ..writeln('-- Tasky demo data, generated from lib/data/seed/seed_data.dart')
    ..writeln('-- by tool/generate_supabase_seed.dart. Do not edit by hand.')
    ..writeln('-- Dates are relative to ${now.toIso8601String()}.')
    ..writeln('-- Safe to run twice: existing rows are kept.')
    ..writeln()
    ..writeln('begin;');

  void table(String name, List<Map<String, Object?>> rows) {
    if (rows.isEmpty) return;
    final columns = <String>{for (final row in rows) ...row.keys}.toList();
    out
      ..writeln()
      ..writeln('insert into public.$name (${columns.join(', ')}) values');
    for (var i = 0; i < rows.length; i++) {
      final values = [for (final c in columns) sqlLiteral(rows[i][c])];
      out.writeln('  (${values.join(', ')})${i == rows.length - 1 ? '' : ','}');
    }
    out.writeln('on conflict do nothing;');
  }

  // Parents before children (foreign keys).
  table(SupabaseTables.users, [
    for (final u in db.users) toRow(u.id, u.toMap()),
  ]);
  table(SupabaseTables.tasks, [
    for (final t in db.tasks) toRow(t.id, t.toMap()),
  ]);
  table(SupabaseTables.applications, [
    for (final a in db.applications) toRow(a.id, a.toMap()),
  ]);
  table(SupabaseTables.reviews, [
    for (final r in db.reviews) toRow(r.id, r.toMap()),
  ]);
  table(SupabaseTables.messages, [
    for (final m in db.messages) toRow(m.id, m.toMap()),
  ]);
  table(SupabaseTables.notifications, [
    for (final n in db.notifications) toRow(n.id, n.toMap()),
  ]);
  table(SupabaseTables.reports, [
    for (final r in db.reports) toRow(r.id, r.toMap()),
  ]);
  table(SupabaseTables.blocks, [
    for (final entry in db.blocks.entries)
      for (final blocked in entry.value)
        {'blocker_id': entry.key, 'blocked_id': blocked},
  ]);

  out
    ..writeln()
    ..writeln('commit;');
  return out.toString();
}

/// One SQL literal: text with doubled quotes, numbers, booleans, `null`,
/// and lists / maps as `jsonb`.
String sqlLiteral(Object? value) => switch (value) {
  null => 'null',
  bool() => value ? 'true' : 'false',
  int() || double() => '$value',
  String() => _quote(value),
  List<Object?>() ||
  Map<Object?, Object?>() => '${_quote(jsonEncode(value))}::jsonb',
  _ => throw ArgumentError.value(value, 'value', 'has no SQL literal'),
};

String _quote(String text) => "'${text.replaceAll("'", "''")}'";
