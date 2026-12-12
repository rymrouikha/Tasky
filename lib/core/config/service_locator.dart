import 'package:get_it/get_it.dart';
import 'package:tasky/data/data.dart';

/// The app's service locator. Ask it for the repositories anywhere, without a
/// BuildContext: `getIt<AppRepositories>().tasks`, or one by type with
/// `getIt<TaskRepository>()`. They are registered by `init_my_app()`.
final GetIt getIt = GetIt.instance;

/// Registers [repos] and each of its repositories in [getIt]. Registering
/// again replaces the previous ones (widget tests, restarts).
void registerRepositories(AppRepositories repos) {
  getIt
    ..allowReassignment = true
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
