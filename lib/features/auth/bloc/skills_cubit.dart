import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum SkillsStatus { editing, saving, failed, done }

class SkillsState {
  const SkillsState({
    this.selected = const {},
    this.status = SkillsStatus.editing,
  });

  final Set<TaskCategory> selected;
  final SkillsStatus status;

  bool get canSave => selected.isNotEmpty && status != SkillsStatus.saving;
}

/// A6 "Pick your skills": multi-select of the 8 categories, saved on the
/// signed-in user's profile.
class SkillsCubit extends Cubit<SkillsState> {
  SkillsCubit(this._auth, this._users)
    : super(SkillsState(selected: _auth.currentUser?.skills ?? const {}));

  final AuthRepository _auth;
  final UserRepository _users;

  void toggle(TaskCategory category) {
    final next = {...state.selected};
    if (!next.remove(category)) next.add(category);
    emit(SkillsState(selected: next));
  }

  Future<ReturnResult> save() async {
    final me = _auth.currentUser;
    if (!state.canSave || me == null) {
      return const ReturnResult.failure('Nothing to save.');
    }
    emit(SkillsState(selected: state.selected, status: SkillsStatus.saving));
    try {
      await _users.updateProfile(me.copyWith(skills: state.selected));
      emit(SkillsState(selected: state.selected, status: SkillsStatus.done));
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(SkillsState(selected: state.selected, status: SkillsStatus.failed));
      return ReturnResult.failure(e.message);
    }
  }
}
