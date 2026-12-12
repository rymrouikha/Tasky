import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum VerificationLoad { loading, loaded, failed }

class VerificationState {
  const VerificationState({
    this.load = VerificationLoad.loading,
    this.user,
    this.submitting,
    this.invalidEmail = false,
    this.submitFailed = 0,
    this.submitted = 0,
  });

  final VerificationLoad load;
  final AppUser? user;

  /// The badge being sent, or null.
  final BadgeType? submitting;

  /// The university e-mail was refused (shown under the field).
  final bool invalidEmail;

  /// Increase on each failed / successful submission (the screen shows a
  /// snackbar when they change).
  final int submitFailed;
  final int submitted;

  VerificationState copyWith({
    VerificationLoad? load,
    AppUser? user,
    BadgeType? submitting,
    bool clearSubmitting = false,
    bool? invalidEmail,
    int? submitFailed,
    int? submitted,
  }) {
    return VerificationState(
      load: load ?? this.load,
      user: user ?? this.user,
      submitting: clearSubmitting ? null : (submitting ?? this.submitting),
      invalidEmail: invalidEmail ?? this.invalidEmail,
      submitFailed: submitFailed ?? this.submitFailed,
      submitted: submitted ?? this.submitted,
    );
  }
}

/// P4 "Verification badges": the current status of both badges and the
/// submission of a request.
class VerificationCubit extends Cubit<VerificationState> {
  VerificationCubit(this._users, {required this.userId})
    : super(const VerificationState());

  final UserRepository _users;
  final String userId;

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> load() async {
    emit(state.copyWith(load: VerificationLoad.loading));
    try {
      final user = await _users.getById(userId);
      emit(state.copyWith(load: VerificationLoad.loaded, user: user));
    } on RepositoryException {
      emit(state.copyWith(load: VerificationLoad.failed));
    }
  }

  void emailEdited() {
    if (state.invalidEmail) emit(state.copyWith(invalidEmail: false));
  }

  Future<ReturnResult> submit(
    BadgeType type,
    VerificationMethod method, {
    String? universityEmail,
  }) async {
    if (state.submitting != null) {
      return const ReturnResult.failure('Already submitting.');
    }
    if (method == VerificationMethod.universityEmail &&
        !_email.hasMatch(universityEmail?.trim() ?? '')) {
      emit(state.copyWith(invalidEmail: true));
      return const ReturnResult.failure('Invalid e-mail.');
    }
    emit(state.copyWith(submitting: type, invalidEmail: false));
    try {
      final user = await _users.submitVerification(
        userId: userId,
        type: type,
        method: method,
        universityEmail: universityEmail?.trim(),
      );
      emit(
        state.copyWith(
          user: user,
          clearSubmitting: true,
          submitted: state.submitted + 1,
        ),
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(
        state.copyWith(
          clearSubmitting: true,
          invalidEmail:
              method == VerificationMethod.universityEmail &&
              e.type == RepositoryErrorType.invalidInput,
          submitFailed: state.submitFailed + 1,
        ),
      );
      return ReturnResult.failure(e.message);
    }
  }
}
