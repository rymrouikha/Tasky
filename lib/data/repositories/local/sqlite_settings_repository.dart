import 'dart:async';
import 'dart:developer' as developer;

import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Device settings saved in the local SQLite database, so the language, the
/// last mode and the reminders toggle survive a restart.
///
/// Create it with [load] before `runApp`: the saved row is read once, then
/// [current] stays synchronous as the interface requires.
class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository._(this._db, this._current);

  /// Reads the saved settings, or uses [fallback] when nothing was saved yet
  /// (the same defaults as `InMemorySettingsRepository`). A corrupt row is
  /// logged and replaced by [fallback] rather than blocking start-up.
  static Future<SqliteSettingsRepository> load(
    AppDatabase db, {
    AppSettings fallback = const AppSettings(),
  }) async {
    AppSettings? saved;
    try {
      saved = await db.readSettings();
    } on RepositoryException catch (e) {
      developer.log('Ignoring saved settings: $e', name: 'tasky.settings');
    }
    return SqliteSettingsRepository._(db, saved ?? fallback);
  }

  final AppDatabase _db;
  AppSettings _current;
  final StreamController<AppSettings> _changes =
      StreamController<AppSettings>.broadcast();

  @override
  AppSettings get current => _current;

  @override
  Stream<AppSettings> get changes => _changes.stream;

  @override
  Future<void> save(AppSettings settings) async {
    _current = settings;
    await _db.writeSettings(settings);
    _changes.add(settings);
  }
}
