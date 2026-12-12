import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum DetailsStatus { editing, submitting, failed, done }

class DetailsState {
  const DetailsState({
    this.name = '',
    this.city,
    this.avatarAsset,
    this.acceptedTerms = false,
    this.status = DetailsStatus.editing,
    this.showErrors = false,
  });

  final String name;
  final String? city;
  final String? avatarAsset;
  final bool acceptedTerms;
  final DetailsStatus status;

  /// True after a first "Create" tap, so errors don't show while typing.
  final bool showErrors;

  static const int minNameLength = 2;

  bool get nameValid => name.trim().length >= minNameLength;
  bool get cityValid => city != null;
  bool get canSubmit =>
      nameValid &&
      cityValid &&
      acceptedTerms &&
      status != DetailsStatus.submitting;

  /// "Amina Belkacem" -> "AB", for the avatar preview.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  DetailsState copyWith({
    String? name,
    String? city,
    String? avatarAsset,
    bool? acceptedTerms,
    DetailsStatus? status,
    bool? showErrors,
  }) {
    return DetailsState(
      name: name ?? this.name,
      city: city ?? this.city,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      status: status ?? this.status,
      showErrors: showErrors ?? this.showErrors,
    );
  }
}

/// A4 "Your details": name, city and terms, then creates the account.
class DetailsCubit extends Cubit<DetailsState> {
  DetailsCubit(this._auth, {required this.phone, this.users})
    : super(const DetailsState());

  final AuthRepository _auth;

  /// Used once, after registration, to attach the optional avatar.
  final UserRepository? users;
  final String phone;

  void nameChanged(String name) =>
      emit(state.copyWith(name: name, status: DetailsStatus.editing));

  void cityChanged(String city) =>
      emit(state.copyWith(city: city, status: DetailsStatus.editing));

  void avatarChanged(String path) =>
      emit(state.copyWith(avatarAsset: path, status: DetailsStatus.editing));

  void termsChanged(bool accepted) => emit(
    state.copyWith(acceptedTerms: accepted, status: DetailsStatus.editing),
  );

  Future<ReturnResult> submit() async {
    if (!state.canSubmit) {
      emit(state.copyWith(showErrors: true));
      return const ReturnResult.failure('Invalid form.');
    }
    emit(state.copyWith(status: DetailsStatus.submitting, showErrors: true));
    try {
      final user = await _auth.completeRegistration(
        phone: phone,
        name: state.name.trim(),
        city: state.city!,
      );
      final avatar = state.avatarAsset;
      final users = this.users;
      if (avatar != null && users != null) {
        try {
          await users.updateProfile(user.copyWith(avatarAsset: avatar));
        } on RepositoryException {
          // The account exists; a missing avatar is not worth blocking A5.
        }
      }
      emit(state.copyWith(status: DetailsStatus.done));
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(status: DetailsStatus.failed));
      return ReturnResult.failure(e.message);
    }
  }
}
