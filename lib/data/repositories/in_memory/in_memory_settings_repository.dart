import 'dart:async';

import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/repositories.dart';

/// Device settings kept in memory. The real version will read and write
/// `shared_preferences`; the interface stays the same.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({AppSettings initial = const AppSettings()})
    : _current = initial;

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
    _changes.add(settings);
  }
}
