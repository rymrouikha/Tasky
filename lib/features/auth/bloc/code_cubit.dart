import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum CodeStatus {
  editing,
  verifying,
  wrongCode,
  failed,

  /// The number already has an account: signed in, go home.
  signedIn,

  /// New number: go to A4.
  newUser,
}

class CodeState {
  const CodeState({
    this.status = CodeStatus.editing,
    this.resendIn = 0,
    this.resendCount = 0,
  });

  final CodeStatus status;

  /// Seconds before "Resend code" is enabled again. 0 = enabled.
  final int resendIn;

  /// Increases after each successful resend (the screen shows a snackbar).
  final int resendCount;

  bool get isVerifying => status == CodeStatus.verifying;
  bool get canResend => resendIn == 0 && !isVerifying;

  CodeState copyWith({CodeStatus? status, int? resendIn, int? resendCount}) {
    return CodeState(
      status: status ?? this.status,
      resendIn: resendIn ?? this.resendIn,
      resendCount: resendCount ?? this.resendCount,
    );
  }
}

/// A3 "One-time code": checks the code and handles the resend cooldown.
class CodeCubit extends Cubit<CodeState> {
  CodeCubit(this._auth, {required this.phone, this.cooldownSeconds = 30})
    : super(const CodeState()) {
    _startCooldown();
  }

  final AuthRepository _auth;
  final String phone;
  final int cooldownSeconds;
  Timer? _timer;

  void edited() {
    if (state.status == CodeStatus.wrongCode ||
        state.status == CodeStatus.failed) {
      emit(state.copyWith(status: CodeStatus.editing));
    }
  }

  Future<ReturnResult> verify(String code) async {
    if (state.isVerifying)
      return const ReturnResult.failure('Already verifying.');
    emit(state.copyWith(status: CodeStatus.verifying));
    try {
      final user = await _auth.verifyCode(phone: phone, code: code);
      emit(
        state.copyWith(
          status: user == null ? CodeStatus.newUser : CodeStatus.signedIn,
        ),
      );
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(
        state.copyWith(
          status: e.type == RepositoryErrorType.invalidInput
              ? CodeStatus.wrongCode
              : CodeStatus.failed,
        ),
      );
      return ReturnResult.failure(e.message);
    }
  }

  Future<ReturnResult> resend() async {
    if (!state.canResend)
      return const ReturnResult.failure('Cannot resend yet.');
    try {
      await _auth.requestCode(phone);
      emit(
        state.copyWith(
          status: CodeStatus.editing,
          resendCount: state.resendCount + 1,
        ),
      );
      _startCooldown();
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(status: CodeStatus.failed));
      return ReturnResult.failure(e.message);
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    if (cooldownSeconds <= 0) return;
    emit(state.copyWith(resendIn: cooldownSeconds));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendIn - 1;
      emit(state.copyWith(resendIn: left < 0 ? 0 : left));
      if (left <= 0) timer.cancel();
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
