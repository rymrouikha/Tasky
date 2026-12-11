import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/config/env.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/core/services/push_service.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/repositories/local/sqlite_settings_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_auth_repository.dart';
import 'package:tasky/firebase_options.dart';

/// The app's service locator: ask it for a repository with
/// `getIt<TaskRepository>()` or for all of them with `getIt<AppRepositories>()`.
final GetIt getIt = GetIt.instance;

/// Starts everything the app needs before the first screen, then registers
/// the repositories in [getIt]. Called once, first thing in `main()`:
///
/// ```
/// flutter run              # in-memory demo data
/// .\run.ps1                # Supabase, values from supabase.env.json
/// ```
// ignore: non_constant_identifier_names
Future<void> init_my_app() async {
  WidgetsFlutterBinding.ensureInitialized();

  // A second call (tests, restarts) starts from a clean locator.
  if (getIt.isRegistered<AppRepositories>()) await getIt.reset();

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

  final AppRepositories repositories;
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
    repositories = AppRepositories.supabase(
      client: client,
      auth: auth,
      settings: local.settings,
      db: local.db,
    );
  } else {
    repositories = AppRepositories.inMemory(
      signedIn: true,
      settings: local.settings,
      db: local.db,
    );
  }

  _registerRepositories(repositories);
}

/// True when push notifications can run: Android, with the Supabase backend
/// (the device token is saved in Supabase). `main()` starts [PushService]
/// after the first frame when this is true.
bool get pushEnabled => _firebaseConfigured && Env.backend == 'supabase';

void _registerRepositories(AppRepositories repos) {
  getIt
    ..registerSingleton<AppRepositories>(repos)
    ..registerSingleton<AuthRepository>(repos.auth)
    ..registerSingleton<UserRepository>(repos.users)
    ..registerSingleton<TaskRepository>(repos.tasks)
    ..registerSingleton<ApplicationRepository>(repos.applications)
    ..registerSingleton<ReviewRepository>(repos.reviews)
    ..registerSingleton<MessageRepository>(repos.messages)
    ..registerSingleton<NotificationRepository>(repos.notifications)
    ..registerSingleton<SafetyRepository>(repos.safety)
    ..registerSingleton<SettingsRepository>(repos.settings);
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