import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

/// App-wide device settings (language, Client | Provider mode, reminders).
///
/// Provided once at the app root, so any screen can read or change them:
///
/// ```dart
/// context.read<SettingsCubit>().setLanguage('ar');   // A1, P5
/// context.read<SettingsCubit>().setMode(AppMode.provider); // A5, H1/H2
/// final mode = context.watch<SettingsCubit>().state.mode;
/// ```
///
/// It also listens to `SettingsRepository.changes`, so a direct
/// `settings.save(...)` call elsewhere is reflected too. The app's locale
/// follows [AppSettings.languageCode] instantly.
class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repository) : super(_repository.current) {
    _subscription = _repository.changes.listen(emit);
  }

  final SettingsRepository _repository;
  late final StreamSubscription<AppSettings> _subscription;

  /// The locale to give `MaterialApp`, or null to follow the system.
  Locale? get locale =>
      state.languageCode == null ? null : Locale(state.languageCode!);

  Future<void> setLanguage(String languageCode) =>
      _save(state.copyWith(languageCode: languageCode));

  Future<void> setMode(AppMode mode) => _save(state.copyWith(mode: mode));

  Future<void> setRemindersEnabled(bool enabled) =>
      _save(state.copyWith(remindersEnabled: enabled));

  Future<void> markModeHintSeen() => _save(state.copyWith(modeHintSeen: true));

  Future<void> _save(AppSettings settings) async {
    emit(settings);
    await _repository.save(settings);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
