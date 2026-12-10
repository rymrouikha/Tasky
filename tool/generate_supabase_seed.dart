import 'dart:io';

import 'package:tasky/data/seed/supabase_seed_sql.dart';

/// Writes supabase/seed.sql from the in-memory seed data.
///
/// ```
/// dart run tool/generate_supabase_seed.dart
/// ```
///
/// Then paste the file into the Supabase SQL editor (after the migration),
/// or run `supabase db reset` with the Supabase CLI.
void main() {
  final file = File('supabase/seed.sql')
    ..writeAsStringSync(buildSupabaseSeedSql(DateTime.now()));
  stdout.writeln('Wrote ${file.path}');
}
