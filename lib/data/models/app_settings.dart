import 'package:tasky/data/models/enums.dart';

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
}
