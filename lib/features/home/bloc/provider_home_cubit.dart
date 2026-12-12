import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum ProviderHomeStatus { loading, loaded, failed }

/// What is still missing from the provider's profile, in the order the
/// "Complétez votre profil" card asks for it.
enum ProfileGap { skills, bio, portfolio, badge }

/// What H2 shows, loaded together.
class ProviderHomeData {
  const ProviderHomeData({
    required this.me,
    required this.recommended,
    required this.owners,
    required this.offerCounts,
    required this.directRequests,
    required this.activeTasks,
    required this.pendingApplications,
    required this.unreadNotifications,
  });

  final AppUser me;

  /// Open tasks in my skills (all open tasks when I have none), newest first.
  final List<Task> recommended;

  /// Owners of [recommended] and [directRequests], by id.
  final Map<String, AppUser> owners;

  /// Applications per recommended task ("3 offres").
  final Map<String, int> offerCounts;

  /// Open direct requests sent to me, newest first.
  final List<Task> directRequests;

  /// Tasks assigned to me and not finished, nearest deadline first.
  final List<Task> activeTasks;

  /// My applications still waiting for an answer.
  final int pendingApplications;

  final int unreadNotifications;

  /// Portfolio items asked for by the profile card.
  static const int wantedPortfolio = 2;

  List<ProfileGap> get profileGaps => [
    if (me.skills.isEmpty) ProfileGap.skills,
    if (me.bio.trim().isEmpty) ProfileGap.bio,
    if (me.portfolio.length < wantedPortfolio) ProfileGap.portfolio,
    if (me.badges.isEmpty) ProfileGap.badge,
  ];

  /// 0 to 100, in steps of 25 (one per [ProfileGap]).
  int get profilePercent =>
      ((ProfileGap.values.length - profileGaps.length) *
              100 /
              ProfileGap.values.length)
          .round();
}

class ProviderHomeState {
  const ProviderHomeState({
    this.status = ProviderHomeStatus.loading,
    this.data,
    this.category,
  });

  final ProviderHomeStatus status;
  final ProviderHomeData? data;

  /// Chip selected above the recommended list; null = "Toutes".
  final TaskCategory? category;

  List<Task> get visibleRecommended {
    final all = data?.recommended ?? const <Task>[];
    final c = category;
    return c == null ? all : all.where((t) => t.category == c).toList();
  }
}

/// H2 "Accueil, prestataire".
class ProviderHomeCubit extends Cubit<ProviderHomeState> {
  ProviderHomeCubit(this._repos, {required this.userId})
    : super(const ProviderHomeState());

  final AppRepositories _repos;
  final String userId;

  /// Recommended tasks loaded (the chips filter them locally).
  static const int recommendedLimit = 20;

  Future<void> load() async {
    emit(ProviderHomeState(data: state.data, category: state.category));
    try {
      final me = await _repos.users.getById(userId);
      final results = await Future.wait([
        _repos.tasks.browse(
          viewerId: userId,
          filter: TaskFilter(categories: me.skills),
        ),
        _repos.tasks.tasksInvolving(userId),
        _repos.applications.byApplicant(userId),
        _repos.notifications.unreadCount(userId),
      ]);
      final recommended = results[0] as List<Task>;
      final involving = results[1] as List<Task>;
      final applications = results[2] as List<TaskApplication>;
      final unread = results[3] as int;

      final direct =
          involving
              .where(
                (t) =>
                    t.isDirectRequest &&
                    t.directRequestToId == userId &&
                    t.status == TaskStatus.open,
              )
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final active =
          involving
              .where(
                (t) =>
                    t.status == TaskStatus.assigned &&
                    t.assignedProviderId == userId,
              )
              .toList()
            ..sort((a, b) => a.deadline.compareTo(b.deadline));
      final pending = applications
          .where((a) => a.status == ApplicationStatus.pending)
          .length;

      final ownerIds = {
        for (final t in [...recommended, ...direct]) t.ownerId,
      };
      final more = await Future.wait([
        ownerIds.isEmpty
            ? Future.value(const <String, AppUser>{})
            : _repos.users.getByIds(ownerIds),
        _repos.applications.countsForTasks(recommended.map((t) => t.id)),
      ]);

      // The screen can be disposed while the repositories are loading (tab or
      // client/provider switch); emitting on a closed cubit throws.
      if (isClosed) return;
      emit(
        ProviderHomeState(
          status: ProviderHomeStatus.loaded,
          category: _keepCategory(me),
          data: ProviderHomeData(
            me: me,
            recommended: recommended,
            owners: more[0] as Map<String, AppUser>,
            offerCounts: more[1] as Map<String, int>,
            directRequests: direct,
            activeTasks: active,
            pendingApplications: pending,
            unreadNotifications: unread,
          ),
        ),
      );
    } on RepositoryException {
      if (isClosed) return;
      emit(
        ProviderHomeState(
          status: ProviderHomeStatus.failed,
          data: state.data,
          category: state.category,
        ),
      );
    }
  }

  void selectCategory(TaskCategory? category) => emit(
    ProviderHomeState(
      status: state.status,
      data: state.data,
      category: category,
    ),
  );

  /// "Ignorer" on a direct request. Returns false when it failed.
  Future<ReturnResult> declineDirectRequest(Task task) async {
    try {
      await _repos.tasks.respondToDirectRequest(
        taskId: task.id,
        providerId: userId,
        accept: false,
      );
      await load();
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      return ReturnResult.failure(e.message);
    }
  }

  /// Drops the chip when that skill was removed in the meantime.
  TaskCategory? _keepCategory(AppUser me) {
    final c = state.category;
    return c != null && me.skills.contains(c) ? c : null;
  }
}
