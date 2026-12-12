import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum BlockedUsersStatus { loading, loaded, failed }

class BlockedUsersState {
  const BlockedUsersState({
    this.status = BlockedUsersStatus.loading,
    this.users = const [],
    this.unblockingId,
    this.unblockedCount = 0,
    this.lastUnblockedName,
    this.failureCount = 0,
  });

  final BlockedUsersStatus status;
  final List<AppUser> users;

  /// Id of the row whose "Débloquer" is running.
  final String? unblockingId;

  /// Increase after a successful / failed action, for snackbars.
  final int unblockedCount;
  final String? lastUnblockedName;
  final int failureCount;

  BlockedUsersState copyWith({
    BlockedUsersStatus? status,
    List<AppUser>? users,
    String? unblockingId,
    bool clearUnblocking = false,
    int? unblockedCount,
    String? lastUnblockedName,
    int? failureCount,
  }) {
    return BlockedUsersState(
      status: status ?? this.status,
      users: users ?? this.users,
      unblockingId: clearUnblocking
          ? null
          : (unblockingId ?? this.unblockingId),
      unblockedCount: unblockedCount ?? this.unblockedCount,
      lastUnblockedName: lastUnblockedName ?? this.lastUnblockedName,
      failureCount: failureCount ?? this.failureCount,
    );
  }
}

/// P6 "Utilisateurs bloqués": list and unblock.
class BlockedUsersCubit extends Cubit<BlockedUsersState> {
  BlockedUsersCubit(this._safety, {required this.actorId})
    : super(const BlockedUsersState());

  final SafetyRepository _safety;
  final String actorId;

  Future<void> load() async {
    emit(state.copyWith(status: BlockedUsersStatus.loading));
    try {
      final users = await _safety.blockedUsers(actorId);
      emit(
        state.copyWith(
          status: BlockedUsersStatus.loaded,
          users: users,
          clearUnblocking: true,
        ),
      );
    } on RepositoryException {
      emit(state.copyWith(status: BlockedUsersStatus.failed));
    }
  }

  Future<ReturnResult> unblock(AppUser user) async {
    if (state.unblockingId != null) {
      return const ReturnResult.failure('Already unblocking.');
    }
    emit(state.copyWith(unblockingId: user.id));
    try {
      await _safety.unblockUser(actorId: actorId, targetId: user.id);
      emit(
        state.copyWith(
          users: state.users.where((u) => u.id != user.id).toList(),
          unblockedCount: state.unblockedCount + 1,
          lastUnblockedName: user.name,
          clearUnblocking: true,
        ),
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(
        state.copyWith(
          failureCount: state.failureCount + 1,
          clearUnblocking: true,
        ),
      );
      return ReturnResult.failure(e.message);
    }
  }
}
