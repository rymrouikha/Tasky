import 'package:tasky/data/models/models.dart';

/// Device preferences: language, last mode, reminders toggle, coach mark
/// (see [AppSettings]).
///
/// [current] is synchronous because settings are loaded once at startup
/// (before `runApp`), exactly like `AuthRepository.currentUser`. A Cubit
/// listens to [changes] so the locale and the mode switch update instantly.
abstract interface class SettingsRepository {
  AppSettings get current;

  /// Emits the new value after every [save].
  Stream<AppSettings> get changes;

  Future<void> save(AppSettings settings);
}
