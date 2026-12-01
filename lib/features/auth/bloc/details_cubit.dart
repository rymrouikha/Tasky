import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/data/data.dart';

enum DetailsStatus { editing, submitting, failed, done }

class DetailsState {
  const DetailsState({
    this.name = '',
    this.city,
    this.acceptedTerms = false,
    this.status = DetailsStatus.editing,
    this.showErrors = false,
  });

  final String name;
  final String? city;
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
    bool? acceptedTerms,
    DetailsStatus? status,
    bool? showErrors,
  }) {
    return DetailsState(
      name: name ?? this.name,
      city: city ?? this.city,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      status: status ?? this.status,
      showErrors: showErrors ?? this.showErrors,
    );
  }
}

/// A4 "Your details": name, city and terms, then creates the account.
class DetailsCubit extends Cubit<DetailsState> {
  DetailsCubit(this._auth, {required this.phone}) : super(const DetailsState());

  final AuthRepository _auth;
  final String phone;

  void nameChanged(String name) =>
      emit(state.copyWith(name: name, status: DetailsStatus.editing));

  void cityChanged(String city) =>
      emit(state.copyWith(city: city, status: DetailsStatus.editing));

  void termsChanged(bool accepted) => emit(
    state.copyWith(acceptedTerms: accepted, status: DetailsStatus.editing),
  );

  Future<void> submit() async {
    if (!state.canSubmit) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(status: DetailsStatus.submitting, showErrors: true));
    try {
      await _auth.completeRegistration(
        phone: phone,
        name: state.name.trim(),
        city: state.city!,
      );
      emit(state.copyWith(status: DetailsStatus.done));
    } on RepositoryException {
      emit(state.copyWith(status: DetailsStatus.failed));
    }
  }
}
