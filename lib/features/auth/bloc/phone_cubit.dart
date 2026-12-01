import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

enum PhoneStatus { editing, sending, invalidNumber, failed, codeSent }

/// State of A2. [phone] is the normalised number once the code is sent.
class PhoneState {
  const PhoneState({this.status = PhoneStatus.editing, this.phone});

  final PhoneStatus status;
  final String? phone;

  bool get isSending => status == PhoneStatus.sending;
}

/// A2 "Phone number": validates the number and asks for a code.
class PhoneCubit extends Cubit<PhoneState> {
  PhoneCubit(this._auth) : super(const PhoneState());

  final AuthRepository _auth;

  /// Clears an error as soon as the person edits the number again.
  void edited() {
    if (state.status != PhoneStatus.editing) emit(const PhoneState());
  }

  Future<void> submit(String raw) async {
    if (state.isSending) return;
    final String phone;
    try {
      phone = normalizePhone(raw);
    } on RepositoryException {
      emit(const PhoneState(status: PhoneStatus.invalidNumber));
      return;
    }
    emit(const PhoneState(status: PhoneStatus.sending));
    try {
      await _auth.requestCode(phone);
      emit(PhoneState(status: PhoneStatus.codeSent, phone: phone));
    } on RepositoryException catch (e) {
      emit(
        PhoneState(
          status: e.type == RepositoryErrorType.invalidInput
              ? PhoneStatus.invalidNumber
              : PhoneStatus.failed,
        ),
      );
    }
  }

  /// Back on A2 after A3 ("Change number"): ready to send again.
  void reset() => emit(const PhoneState());
}
