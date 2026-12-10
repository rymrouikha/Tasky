import 'package:tasky/data/repositories/repository_exception.dart';

/// Table names of the Supabase schema (`supabase/migrations/`).
abstract final class SupabaseTables {
  static const String users = 'users';

  /// Every user without the private contact columns (phone, telegram):
  /// read other people's profiles from here, not from [users].
  static const String publicProfiles = 'public_profiles';
  static const String tasks = 'tasks';
  static const String applications = 'applications';
  static const String reviews = 'reviews';
  static const String messages = 'messages';
  static const String chatReads = 'chat_reads';
  static const String notifications = 'notifications';
  static const String reports = 'reports';
  static const String blocks = 'blocks';
}

/// A model's `toMap()` as a table row: top-level keys go from camelCase to
/// snake_case (`ownerId` -> `owner_id`) and [id] is added as the `id`
/// column. Nested values (portfolio items, badge maps) are stored as `jsonb`
/// and keep their keys.
///
/// ```dart
/// await client.from(SupabaseTables.tasks).insert(toRow(task.id, task.toMap()));
/// ```
Map<String, Object?> toRow(String id, Map<String, Object?> map) => {
  'id': id,
  for (final entry in map.entries) _snake(entry.key): entry.value,
};

/// The reverse of [toRow]: the row's `id` and the map for `fromMap`.
///
/// ```dart
/// final (id, map) = fromRow(row);
/// return Task.fromMap(id, map);
/// ```
(String, Map<String, Object?>) fromRow(Map<String, dynamic> row) {
  final id = row['id'];
  if (id is! String) {
    throw RepositoryException.invalidInput('Row without a text "id": $row');
  }
  return (
    id,
    {
      for (final entry in row.entries)
        if (entry.key != 'id') _camel(entry.key): entry.value,
    },
  );
}

/// A column name for a model field, e.g. `assignedProviderId` ->
/// `assigned_provider_id`. Use it in filters: `.eq(column('ownerId'), me)`.
String column(String field) => _snake(field);

String _snake(String key) =>
    key.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

String _camel(String column) =>
    column.replaceAllMapped(RegExp('_([a-z0-9])'), (m) => m[1]!.toUpperCase());
