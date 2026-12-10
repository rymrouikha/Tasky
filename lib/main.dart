import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/local/app_database.dart';
import 'package:tasky/data/repositories/local/sqlite_settings_repository.dart';
import 'package:tasky/firebase_options.dart';

/// Which data backend to use: `memory` (default) or `firebase`.
///
/// ```
/// flutter run                                  # in-memory demo data
/// flutter run --dart-define=BACKEND=firebase   # Firebase project
/// ```
const _backend = String.fromEnvironment('BACKEND', defaultValue: 'memory');

/// Application entry point.
///
/// Kept intentionally minimal: opens the local database for the device
/// settings, picks the backend, and delegates theme, routing, state
/// providers and localization configuration to [TaskyApp]. Both backends
/// start signed in as the seed user (auth is still in memory).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await _loadSettings();

  if (_backend == 'firebase') {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(
      TaskyApp(
        connectivityChanges: Connectivity().onConnectivityChanged,
        repositories: AppRepositories.firebase(
          firestore: FirebaseFirestore.instance,
          auth: FirebaseAuth.instance,
          signedIn: true,
          settings: settings,
        ),
      ),
    );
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
