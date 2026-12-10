import 'package:tasky/data/models/enums.dart';
import 'package:tasky/data/models/map_reader.dart';

/// Preferences of THIS DEVICE (not of the account): they survive log-out and
/// are read before anyone is signed in. In version 1 they are stored with
/// `shared_preferences`; the in-memory version is used while building screens.
class AppSettings {
  const AppSettings({
    this.mode = AppMode.client,
    this.languageCode,
    this.remindersEnabled = true,
    this.modeHintSeen = false,
  });

  /// Reads a map written by [toMap] (settings have no id: there is one row
  /// per device). Missing keys fall back to the defaults above; bad data
  /// throws a `RepositoryException`.
  factory AppSettings.fromMap(Map<String, Object?> map) {
    final r = MapReader(map, 'AppSettings');
    return AppSettings(
      mode: r.enumOrNull('mode', AppMode.values) ?? AppMode.client,
      languageCode: r.stringOrNull('languageCode'),
      remindersEnabled: r.boolean('remindersEnabled', fallback: true),
      modeHintSeen: r.boolean('modeHintSeen'),
    );
  }

  /// The last Client | Provider mode ("the app remembers the last mode").
  final AppMode mode;

  /// "fr" or "ar". Null until the person picks a language on A1, which is how
  /// the router knows whether to show the welcome screen.
  final String? languageCode;

  /// Local deadline reminders (toggle in P5).
  final bool remindersEnabled;

  /// True once the coach mark on the mode switch has been shown (it shows
  /// only once, on first launch).
  final bool modeHintSeen;

  bool get hasChosenLanguage => languageCode != null;

  AppSettings copyWith({
    AppMode? mode,
    String? languageCode,
    bool? remindersEnabled,
    bool? modeHintSeen,
  }) {
    return AppSettings(
      mode: mode ?? this.mode,
      languageCode: languageCode ?? this.languageCode,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      modeHintSeen: modeHintSeen ?? this.modeHintSeen,
    );
  }

  Map<String, Object?> toMap() => {
    'mode': mode.name,
    'languageCode': ?languageCode,
    'remindersEnabled': remindersEnabled,
    'modeHintSeen': modeHintSeen,
  };
}
