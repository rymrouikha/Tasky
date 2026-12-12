import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

enum ClientHomeStatus { loading, loaded, failed }

/// What H1 shows, loaded together.
class ClientHomeData {
  const ClientHomeData({
    required this.activeTasks,
    required this.activeCount,
    required this.applicationCounts,
    required this.pendingApplications,
    required this.assignedProviders,
    required this.providers,
    required this.providerStats,
    required this.unreadNotifications,
  });

  /// Open and assigned tasks, newest first, at most [ClientHomeCubit.shown].
  final List<Task> activeTasks;

  /// All open and assigned tasks ("Voir tout (n)", stat tile).
  final int activeCount;

  /// Applications per task id.
  final Map<String, int> applicationCounts;

  /// Pending applications on my open tasks ("Candidatures 5 · Nouvelles").
  final int pendingApplications;

  /// The provider of each assigned task, by user id.
  final Map<String, AppUser> assignedProviders;

  /// "Trouver un prestataire" carousel, best rated first.
  final List<AppUser> providers;
  final Map<String, UserStats> providerStats;

  final int unreadNotifications;
}

class ClientHomeState {
  const ClientHomeState({this.status = ClientHomeStatus.loading, this.data});

  final ClientHomeStatus status;

  /// Kept while reloading, so pull-to-refresh doesn't flash a skeleton.
  final ClientHomeData? data;
}

/// H1 "Accueil, client".
class ClientHomeCubit extends Cubit<ClientHomeState> {
  ClientHomeCubit(this._repos, {required this.userId})
    : super(const ClientHomeState());

  final AppRepositories _repos;
  final String userId;

  /// Active tasks shown on the home (the rest is in "Mes Missions").
  static const int shown = 3;

  /// Providers in the carousel.
  static const int carouselSize = 6;

  Future<void> load() async {
    emit(ClientHomeState(data: state.data));
    try {
      final results = await Future.wait([
        _repos.tasks.tasksOwnedBy(userId),
        _repos.applications.pendingCountForOwner(userId),
        _repos.users.searchProviders(viewerId: userId, limit: carouselSize),
        _repos.notifications.unreadCount(userId),
      ]);
      final owned = results[0] as List<Task>;
      final pending = results[1] as int;
      final providers = results[2] as List<AppUser>;
      final unread = results[3] as int;

      final active =
          owned
              .where(
                (t) =>
                    t.status == TaskStatus.open ||
                    t.status == TaskStatus.assigned,
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final shownTasks = active.take(shown).toList();
      final assignedIds = {
        for (final t in shownTasks)
          if (t.assignedProviderId != null) t.assignedProviderId!,
      };

      final more = await Future.wait([
        _repos.applications.countsForTasks(shownTasks.map((t) => t.id)),
        assignedIds.isEmpty
            ? Future.value(const <String, AppUser>{})
            : _repos.users.getByIds(assignedIds),
        providers.isEmpty
            ? Future.value(const <String, UserStats>{})
            : _repos.users.statsForMany(providers.map((u) => u.id)),
      ]);

      // The screen can be disposed while the repositories are loading (tab or
      // client/provider switch); emitting on a closed cubit throws.
      if (isClosed) return;
      emit(
        ClientHomeState(
          status: ClientHomeStatus.loaded,
          data: ClientHomeData(
            activeTasks: shownTasks,
            activeCount: active.length,
            applicationCounts: more[0] as Map<String, int>,
            pendingApplications: pending,
            assignedProviders: more[1] as Map<String, AppUser>,
            providers: providers,
            providerStats: more[2] as Map<String, UserStats>,
            unreadNotifications: unread,
          ),
        ),
      );
    } on RepositoryException {
      if (isClosed) return;
      emit(ClientHomeState(status: ClientHomeStatus.failed, data: state.data));
    }
  }
}
