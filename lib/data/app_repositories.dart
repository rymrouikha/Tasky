import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
import 'package:tasky/data/seed/seed_data.dart';

/// Holds every repository of the app in ONE object.
///
/// It is created once in `main.dart` and given to the widget tree with
/// `Provider`. Any screen or state class then reads it with
/// `context.read<AppRepositories>().tasks`.
///
/// This is the ONLY place that knows which implementation is used:
/// [AppRepositories.inMemory] (the default) or [AppRepositories.firebase]
/// (chosen in `main.dart` with `--dart-define=BACKEND=firebase`). Screens never
/// change, because they only know the interfaces.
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
  factory AppRepositories.inMemory({
    bool signedIn = false,
    Duration latency = const Duration(milliseconds: 350),
    DateTime Function()? clock,
    SettingsRepository? settings,
  }) {
    final db = InMemoryDatabase(latency: latency, clock: clock ?? DateTime.now);
    SeedData.populate(db);
    if (signedIn) db.currentUserId = SeedData.meId;

    return AppRepositories(
      auth: InMemoryAuthRepository(db),
      users: InMemoryUserRepository(db),
      tasks: InMemoryTaskRepository(db),
      applications: InMemoryApplicationRepository(db),
      reviews: InMemoryReviewRepository(db),
      messages: InMemoryMessageRepository(db),
      notifications: InMemoryNotificationRepository(db),
      safety: InMemorySafetyRepository(db),
      settings:
          settings ??
          InMemorySettingsRepository(
            initial: AppSettings(languageCode: signedIn ? 'fr' : null),
          ),
    );
  }

  /// Repositories for the Firebase backend.
  ///
  /// Sprint 1 transition: the Firebase repositories are still empty, so every
  /// slot is wired to the in-memory implementation (sharing one
  /// [InMemoryDatabase], exactly like [AppRepositories.inMemory]). When a
  /// Firebase repository is ready, swap its line for the commented one above
  /// it. [signedIn] and [settings] have the same meaning as in
  /// [AppRepositories.inMemory] (signedIn only while auth is in memory).
  factory AppRepositories.firebase({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    bool signedIn = false,
    SettingsRepository? settings,
  }) {
    final db = InMemoryDatabase(
      latency: const Duration(milliseconds: 350),
      clock: DateTime.now,
    );
    SeedData.populate(db);
    if (signedIn) db.currentUserId = SeedData.meId;

    return AppRepositories(
      // auth: FirebaseAuthRepository(firestore, auth),
      auth: InMemoryAuthRepository(db),
      // users: FirebaseUserRepository(firestore),
      users: InMemoryUserRepository(db),
      // tasks: FirebaseTaskRepository(firestore),
      tasks: InMemoryTaskRepository(db),
      // applications: FirebaseApplicationRepository(firestore),
      applications: InMemoryApplicationRepository(db),
      // reviews: FirebaseReviewRepository(firestore),
      reviews: InMemoryReviewRepository(db),
      // messages: FirebaseMessageRepository(firestore),
      messages: InMemoryMessageRepository(db),
      // notifications: FirebaseNotificationRepository(firestore),
      notifications: InMemoryNotificationRepository(db),
      // safety: FirebaseSafetyRepository(firestore),
      safety: InMemorySafetyRepository(db),
      // Device settings stay local: they are not account data.
      settings:
          settings ??
          InMemorySettingsRepository(
            initial: AppSettings(languageCode: signedIn ? 'fr' : null),
          ),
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
}
