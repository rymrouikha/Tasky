import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/services/push_service.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/local/app_database.dart';
import 'package:tasky/data/repositories/local/sqlite_settings_repository.dart';
import 'package:tasky/firebase_options.dart';

/// Which data backend to use: `memory` (default) or `supabase`.
///
/// ```
/// flutter run              # in-memory demo data
/// .\run.ps1                # Supabase, values from supabase.env.json
/// ```
const _backend = String.fromEnvironment('BACKEND', defaultValue: 'memory');

/// Supabase project, given with `--dart-define` (see run.ps1 and
/// supabase.env.example.json). Never put a service-role key here.
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
);

/// Application entry point.
///
/// Kept intentionally minimal: opens the local database for the device
/// settings, picks the backend, and delegates theme, routing, state
/// providers and localization configuration to [TaskyApp]. Both backends
/// start signed in as the seed user (auth is still in memory).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await _loadSettings();

  // Firebase is only used for push notifications (FCM), and is only
  // configured for Android (firebase_options.dart). On Windows, web... the
  // app runs without it, and so without push.
  if (_firebaseConfigured) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  if (_backend == 'supabase') {
    if (_supabaseUrl.isEmpty || _supabasePublishableKey.isEmpty) {
      throw StateError(
        'BACKEND=supabase needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY. '
        'Copy supabase.env.example.json to supabase.env.json, fill it in and '
        'start with .\\run.ps1.',
      );
    }
    await Supabase.initialize(
      url: _supabaseUrl,
      publishableKey: _supabasePublishableKey,
    );
    if (_firebaseConfigured) {
      PushService.instance.attachSupabase(Supabase.instance.client);
    }
    runApp(
      TaskyApp(
        connectivityChanges: Connectivity().onConnectivityChanged,
        repositories: AppRepositories.supabase(
          client: Supabase.instance.client,
          signedIn: true,
          settings: settings,
        ),
      ),
    );
    if (_firebaseConfigured) unawaited(PushService.instance.init());
    return;
  }

  runApp(
    TaskyApp(
      connectivityChanges: Connectivity().onConnectivityChanged,
      repositories: AppRepositories.inMemory(
        signedIn: true,
        settings: settings,
      ),
    ),
  );
}

/// True where `flutterfire configure` created options: Android only for now.
/// Add iOS here after running it for iOS.
bool get _firebaseConfigured =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Device settings saved with sqflite, or null (in-memory settings) where
/// sqflite has no native plugin: web, Windows and Linux. Desktop support
/// would need `sqflite_common_ffi`, which is only a dev dependency.
Future<SettingsRepository?> _loadSettings() async {
  final supported =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
  if (!supported) return null;

  final db = await AppDatabase.open();
  // Same default as the signed-in in-memory start: French already chosen.
  return SqliteSettingsRepository.load(
    db,
    fallback: const AppSettings(languageCode: 'fr'),
  );
}
