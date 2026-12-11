import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/config/env.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/core/services/push_service.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/local/sqlite_settings_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_auth_repository.dart';
import 'package:tasky/firebase_options.dart';

/// Which data backend to use: `memory` (default) or `supabase`.
///
/// ```
/// flutter run              # in-memory demo data
/// .\run.ps1                # Supabase, values from supabase.env.json
/// ```

/// Application entry point.
///
/// Kept intentionally minimal: opens the local database for the device
/// settings, picks the backend, and delegates theme, routing, state
/// providers and localization configuration to [TaskyApp]. The in-memory
/// backend starts signed in as the seed user; the Supabase backend restores
/// the saved session (or shows the sign-in screens).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final local = await _loadLocal();

  // Firebase is only used for push notifications (FCM), and is only
  // configured for Android (firebase_options.dart). On Windows, web... the
  // app runs without it, and so without push.
  if (_firebaseConfigured) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  if (Env.backend == 'supabase') {
    if (Env.supabaseUrl.isEmpty || Env.supabasePublishableKey.isEmpty) {
      throw StateError(
        'BACKEND=supabase needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY. '
        'Copy supabase.env.example.json to supabase.env.json, fill it in and '
        'start with .\\run.ps1.',
      );
    }
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    final client = Supabase.instance.client;
    if (_firebaseConfigured) PushService.instance.attachSupabase(client);
    // Restores the saved session and reads the signed-in user's row, so
    // auth.currentUser is known before the first screen.
    final auth = await SupabaseAuthRepository.load(
      client,
      // Must run while the session is still valid.
      beforeSignOut: _firebaseConfigured
          ? PushService.instance.unregister
          : null,
    );
    runApp(
      TaskyApp(
        connectivityChanges: Connectivity().onConnectivityChanged,
        repositories: AppRepositories.supabase(
          client: client,
          auth: auth,
          settings: local.settings,
          db: local.db,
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
        settings: local.settings,
        db: local.db,
      ),
    ),
  );
}

/// True where `flutterfire configure` created options: Android only for now.
/// Add iOS here after running it for iOS.
bool get _firebaseConfigured =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Device settings and local cache saved with sqflite, or nulls (in-memory
/// settings, no cache) where sqflite has no native plugin: web, Windows and
/// Linux. Desktop support would need `sqflite_common_ffi`, which is only a
/// dev dependency.
Future<({AppDatabase? db, SettingsRepository? settings})> _loadLocal() async {
  final supported =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
  if (!supported) return (db: null, settings: null);

  final db = await AppDatabase.open();
  // Same default as the signed-in in-memory start: French already chosen.
  final settings = await SqliteSettingsRepository.load(
    db,
    fallback: const AppSettings(languageCode: 'fr'),
  );
  return (db: db, settings: settings);
}
