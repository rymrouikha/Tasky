import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/database/app_database.dart';
import 'package:tasky/data/models/models.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_application_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_auth_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_database.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_message_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_notification_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_review_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_safety_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_settings_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_task_repository.dart';
import 'package:tasky/data/repositories/in_memory/in_memory_user_repository.dart';
import 'package:tasky/data/repositories/repositories.dart';
import 'package:tasky/data/repositories/supabase/supabase_application_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_auth_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_message_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_notification_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_review_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_safety_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_task_repository.dart';
import 'package:tasky/data/repositories/supabase/supabase_user_repository.dart';
import 'package:tasky/data/seed/seed_data.dart';

/// Holds every repository of the app in ONE object.
///
/// It is created once in `main.dart` and given to the widget tree with
/// `Provider`. Any screen or state class then reads it with
/// `getIt<AppRepositories>().tasks`.
///
/// This is the ONLY place that knows which implementation is used:
/// [AppRepositories.inMemory] (the default) or [AppRepositories.supabase]
/// (chosen in `main.dart` with `--dart-define=BACKEND=supabase`). Screens
/// never change, because they only know the interfaces.
class AppRepositories {
  /// Repositories backed by fake data kept in memory.
  ///
  /// [signedIn] starts the app already logged in as the seed user, which is
  /// handy while building screens that are not the login flow.
  /// With [signedIn] the device language is already chosen (French), so the
  /// welcome screen is skipped too.
  /// [latency] is the artificial delay of every call (use [Duration.zero] in
  /// tests). [clock] replaces "now", so tests can freeze time.
  /// [settings] replaces the in-memory device settings (the app passes the
  /// sqflite-backed `SqliteSettingsRepository`; tests leave it null).
  /// [db] is the local sqflite database used for drafts and offline caches;
  /// it is null on platforms without sqflite (web, Linux, Windows).
  factory AppRepositories.inMemory({
    bool signedIn = false,
    Duration latency = const Duration(milliseconds: 350),
    DateTime Function()? clock,
    SettingsRepository? settings,
    AppDatabase? db,
  }) {
    final memory = InMemoryDatabase(
      latency: latency,
      clock: clock ?? DateTime.now,
    );
    SeedData.populate(memory);
    if (signedIn) memory.currentUserId = SeedData.meId;

    return AppRepositories(
      auth: InMemoryAuthRepository(memory),
      users: InMemoryUserRepository(memory),
      tasks: InMemoryTaskRepository(memory),
      applications: InMemoryApplicationRepository(memory),
      reviews: InMemoryReviewRepository(memory),
      messages: InMemoryMessageRepository(memory),
      notifications: InMemoryNotificationRepository(memory),
      safety: InMemorySafetyRepository(memory),
      settings:
          settings ??
          InMemorySettingsRepository(
            initial: AppSettings(languageCode: signedIn ? 'fr' : null),
          ),
      db: db,
    );
  }

  /// Repositories for the Supabase backend.
  ///
  /// [auth] is created before `runApp` with `SupabaseAuthRepository.load`,
  /// so the restored session is already known. [settings] has the same
  /// meaning as in [AppRepositories.inMemory].
  ///
  /// Every repository talks to Supabase (the schema is in
  /// `supabase/migrations/`). [db] is only used as the offline cache of
  /// the chat threads and the notifications.
  factory AppRepositories.supabase({
    required SupabaseClient client,
    required SupabaseAuthRepository auth,
    SettingsRepository? settings,
    AppDatabase? db,
  }) {
    return AppRepositories(
      auth: auth,
      users: SupabaseUserRepository(client, onOwnProfileSaved: auth.remember),
      tasks: SupabaseTaskRepository(client),
      applications: SupabaseApplicationRepository(client),
      reviews: SupabaseReviewRepository(client),
      messages: SupabaseMessageRepository(client, cache: db),
      notifications: SupabaseNotificationRepository(client, cache: db),
      safety: SupabaseSafetyRepository(client),
      // Device settings stay local: they are not account data. Someone
      // already signed in has chosen a language, as in the in-memory start.
      settings:
          settings ??
          InMemorySettingsRepository(
            initial: AppSettings(
              languageCode: auth.currentUser != null ? 'fr' : null,
            ),
          ),
      db: db,
    );
  }

  const AppRepositories({
    required this.auth,
    required this.users,
    required this.tasks,
    required this.applications,
    required this.reviews,
    required this.messages,
    required this.notifications,
    required this.safety,
    required this.settings,
    this.db,
  });

  final AuthRepository auth;
  final UserRepository users;
  final TaskRepository tasks;
  final ApplicationRepository applications;
  final ReviewRepository reviews;
  final MessageRepository messages;
  final NotificationRepository notifications;
  final SafetyRepository safety;
  final SettingsRepository settings;

  /// Local sqflite database for drafts and offline caches. Null on platforms
  /// without sqflite (web, Linux, Windows) and in tests that do not need it.
  final AppDatabase? db;
}
