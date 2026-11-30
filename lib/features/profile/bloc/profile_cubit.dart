import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

/// Everything a profile page shows, loaded together.
class ProfileData {
  const ProfileData({
    required this.user,
    required this.stats,
    required this.reviews,
    required this.reviewers,
  });

  final AppUser user;
  final UserStats stats;

  /// Visible reviews received, newest first, per role.
  final Map<ReviewRole, List<Review>> reviews;

  /// Authors of those reviews, by id.
  final Map<String, AppUser> reviewers;

  List<Review> reviewsAs(ReviewRole role) => reviews[role] ?? const [];
}

enum ProfileStatus { loading, loaded, failed }

class ProfileState {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.data,
    this.role = ReviewRole.asProvider,
  });

  final ProfileStatus status;

  /// Kept while reloading, so the page doesn't flash back to a skeleton.
  final ProfileData? data;

  /// Selected tab of the "As provider / As client" switch.
  final ReviewRole role;

  ProfileState copyWith({
    ProfileStatus? status,
    ProfileData? data,
    ReviewRole? role,
  }) {
    return ProfileState(
      status: status ?? this.status,
      data: data ?? this.data,
      role: role ?? this.role,
    );
  }
}

/// Loads one person's profile, stats and reviews (P1 and P2).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._users, this._reviews, {required this.userId})
    : super(const ProfileState());

  final UserRepository _users;
  final ReviewRepository _reviews;
  final String userId;

  Future<void> load() async {
    final firstLoad = state.data == null;
    emit(state.copyWith(status: ProfileStatus.loading));
    try {
      final results = await Future.wait([
        _users.getById(userId),
        _users.statsFor(userId),
        _reviews.forUser(userId: userId, role: ReviewRole.asProvider),
        _reviews.forUser(userId: userId, role: ReviewRole.asClient),
      ]);
      final user = results[0] as AppUser;
      final stats = results[1] as UserStats;
      final asProvider = results[2] as List<Review>;
      final asClient = results[3] as List<Review>;

      final authorIds = {
        for (final r in [...asProvider, ...asClient]) r.authorId,
      };
      final reviewers = authorIds.isEmpty
          ? const <String, AppUser>{}
          : await _users.getByIds(authorIds);

      emit(
        ProfileState(
          status: ProfileStatus.loaded,
          data: ProfileData(
            user: user,
            stats: stats,
            reviews: {
              ReviewRole.asProvider: asProvider,
              ReviewRole.asClient: asClient,
            },
            reviewers: reviewers,
          ),
          // First time: someone who offers no skill is mostly a client.
          role: firstLoad && !user.canBeHired
              ? ReviewRole.asClient
              : state.role,
        ),
      );
    } on RepositoryException {
      emit(state.copyWith(status: ProfileStatus.failed));
    }
  }

  void selectRole(ReviewRole role) => emit(state.copyWith(role: role));
}
