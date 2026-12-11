import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:tasky/data/models/app_settings.dart';

/// The app's local SQLite database (sqflite), shared by the offline cache,
/// unsent drafts and the device settings.
///
/// Values are stored as JSON text: `jsonEncode` of a model's `toMap()` (or of
/// a list of them). Decoding back into models is the caller's job, with the
/// models' `fromMap()`.
///
/// Tables:
/// - `cache`    (key, json, updated_at): last good copy of a server result;
/// - `drafts`   (id, json, updated_at): forms the user has not sent yet;
/// - `settings` (key, json): device preferences, one row ([_settingsKey]).
class AppDatabase {
  AppDatabase._(this._db);

  /// Opens (and creates on first run) the database.
  ///
  /// [path] defaults to `tasky.db` in the platform's databases folder. Tests
  /// pass `inMemoryDatabasePath` or a temporary file, after selecting the
  /// `sqflite_common_ffi` factory.
  static Future<AppDatabase> open({String? path}) async {
    final db = await openDatabase(
      path ?? p.join(await getDatabasesPath(), 'tasky.db'),
      version: 1,
      onCreate: (db, version) async {
        final batch = db.batch()
          ..execute(
            'CREATE TABLE cache (key TEXT PRIMARY KEY, json TEXT NOT NULL, '
            'updated_at INTEGER NOT NULL)',
          )
          ..execute(
            'CREATE TABLE drafts (id TEXT PRIMARY KEY, json TEXT NOT NULL, '
            'updated_at INTEGER NOT NULL)',
          )
          ..execute(
            'CREATE TABLE settings (key TEXT PRIMARY KEY, json TEXT NOT NULL)',
          );
        await batch.commit(noResult: true);
      },
    );
    return AppDatabase._(db);
  }

  static const String _settingsKey = 'app';

  final Database _db;

  Future<void> close() => _db.close();

  // ---- Cache --------------------------------------------------------------

  /// Saves [value] (already a `toMap()` output or a list of them) under
  /// [key], replacing any previous copy.
  Future<void> putCache(String key, Object? value) => _db.insert('cache', {
    'key': key,
    'json': jsonEncode(value),
    'updated_at': DateTime.now().millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// The saved copy under [key], or null when there is none. `value` is the
  /// decoded JSON (maps, lists, strings, numbers...).
  Future<({Object? value, DateTime updatedAt})?> getCache(String key) async {
    final rows = await _db.query(
      'cache',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return (
      value: jsonDecode(row['json']! as String),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at']! as int),
    );
  }

  // ---- Drafts -------------------------------------------------------------

  Future<void> putDraft(String id, Map<String, Object?> map) =>
      _db.insert('drafts', {
        'id': id,
        'json': jsonEncode(map),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// The saved draft, or null.
  Future<Map<String, Object?>?> getDraft(String id) async {
    final rows = await _db.query(
      'drafts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (jsonDecode(rows.single['json']! as String) as Map)
        .cast<String, Object?>();
  }

  Future<void> deleteDraft(String id) =>
      _db.delete('drafts', where: 'id = ?', whereArgs: [id]);

  // ---- Settings -----------------------------------------------------------

  /// The saved settings, or null before the first [writeSettings]. Throws a
  /// `RepositoryException` if the saved row is not valid settings.
  Future<AppSettings?> readSettings() async {
    final rows = await _db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [_settingsKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final json = jsonDecode(rows.single['json']! as String) as Map;
    return AppSettings.fromMap(json.cast<String, Object?>());
  }

  Future<void> writeSettings(AppSettings settings) => _db.insert('settings', {
    'key': _settingsKey,
    'json': jsonEncode(settings.toMap()),
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}
