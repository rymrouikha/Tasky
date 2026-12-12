import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/utils/return_result.dart';
import 'package:tasky/data/data.dart';

enum EditProfileStatus { editing, saving, failed, saved }

/// Limits shared with the data layer (feature F2).
abstract final class ProfileLimits {
  static const int minNameLength = 2;
  static const int maxNameLength = 60;
  static const int maxBioLength = 200;
  static const int maxCustomTags = 5;
  static const int maxTagLength = 20;
  static const int maxPortfolioItems = 6;
  static const int maxPortfolioTitleLength = 40;

  /// Telegram usernames: 5 to 32 letters, digits or underscores.
  static final RegExp telegram = RegExp(r'^[A-Za-z0-9_]{5,32}$');
}

class EditProfileState {
  const EditProfileState({
    required this.name,
    required this.city,
    required this.bio,
    required this.telegram,
    required this.skills,
    required this.customTags,
    required this.portfolio,
    this.avatarAsset,
    this.status = EditProfileStatus.editing,
    this.showErrors = false,
  });

  factory EditProfileState.fromUser(AppUser user) => EditProfileState(
    name: user.name,
    city: user.city,
    bio: user.bio,
    telegram: user.telegram ?? '',
    skills: user.skills,
    customTags: user.customTags,
    portfolio: user.portfolio,
    avatarAsset: user.avatarAsset,
  );

  final String name;
  final String city;
  final String bio;

  /// Without the "@"; empty means none.
  final String telegram;
  final Set<TaskCategory> skills;
  final List<String> customTags;
  final List<PortfolioItem> portfolio;

  /// A bundled asset path or a photo copied into the app documents folder.
  final String? avatarAsset;
  final EditProfileStatus status;

  /// True after a first "Save" tap, so errors don't show while typing.
  final bool showErrors;

  bool get nameValid => name.trim().length >= ProfileLimits.minNameLength;

  String get telegramHandle {
    final t = telegram.trim();
    return t.startsWith('@') ? t.substring(1) : t;
  }

  bool get telegramValid =>
      telegramHandle.isEmpty || ProfileLimits.telegram.hasMatch(telegramHandle);

  bool get isValid => nameValid && telegramValid;
  bool get canAddTag => customTags.length < ProfileLimits.maxCustomTags;
  bool get canAddPortfolioItem =>
      portfolio.length < ProfileLimits.maxPortfolioItems;

  /// True when something differs from [original] (asks before leaving).
  bool differsFrom(EditProfileState original) =>
      name.trim() != original.name.trim() ||
      city != original.city ||
      bio.trim() != original.bio.trim() ||
      avatarAsset != original.avatarAsset ||
      telegramHandle != original.telegramHandle ||
      !setEquals(skills, original.skills) ||
      !listEquals(customTags, original.customTags) ||
      !listEquals(
        portfolio.map((p) => p.id).toList(),
        original.portfolio.map((p) => p.id).toList(),
      );

  EditProfileState copyWith({
    String? name,
    String? city,
    String? bio,
    String? telegram,
    Set<TaskCategory>? skills,
    List<String>? customTags,
    List<PortfolioItem>? portfolio,
    String? avatarAsset,
    EditProfileStatus? status,
    bool? showErrors,
  }) {
    return EditProfileState(
      name: name ?? this.name,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      telegram: telegram ?? this.telegram,
      skills: skills ?? this.skills,
      customTags: customTags ?? this.customTags,
      portfolio: portfolio ?? this.portfolio,
      avatarAsset: avatarAsset ?? this.avatarAsset,
      status: status ?? EditProfileStatus.editing,
      showErrors: showErrors ?? this.showErrors,
    );
  }
}

/// P3 "Edit profile": the form state and the save.
class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._users, this._user)
    : original = EditProfileState.fromUser(_user),
      super(EditProfileState.fromUser(_user));

  final UserRepository _users;
  final AppUser _user;

  /// The values when the screen opened.
  final EditProfileState original;

  AppUser get user => _user;

  bool get hasChanges => state.differsFrom(original);

  void avatarChanged(String path) => emit(state.copyWith(avatarAsset: path));

  void nameChanged(String value) => emit(state.copyWith(name: value));
  void cityChanged(String value) => emit(state.copyWith(city: value));
  void bioChanged(String value) => emit(state.copyWith(bio: value));
  void telegramChanged(String value) => emit(state.copyWith(telegram: value));

  void toggleSkill(TaskCategory category) {
    final next = {...state.skills};
    if (!next.remove(category)) next.add(category);
    emit(state.copyWith(skills: next));
  }

  /// Returns false when the tag is empty, a duplicate or over the limit.
  bool addTag(String raw) {
    final tag = raw.trim();
    final duplicate = state.customTags.any(
      (t) => t.toLowerCase() == tag.toLowerCase(),
    );
    if (tag.isEmpty || duplicate || !state.canAddTag) return false;
    emit(state.copyWith(customTags: [...state.customTags, tag]));
    return true;
  }

  void removeTag(String tag) =>
      emit(state.copyWith(customTags: [...state.customTags]..remove(tag)));

  void addPortfolioItem(String title) {
    final clean = title.trim();
    if (clean.isEmpty || !state.canAddPortfolioItem) return;
    final item = PortfolioItem(
      id: 'pf_${DateTime.now().microsecondsSinceEpoch}',
      title: clean,
    );
    emit(state.copyWith(portfolio: [...state.portfolio, item]));
  }

  void removePortfolioItem(PortfolioItem item) => emit(
    state.copyWith(
      portfolio: state.portfolio.where((p) => p.id != item.id).toList(),
    ),
  );

  Future<ReturnResult> save() async {
    if (!state.isValid) {
      emit(state.copyWith(showErrors: true));
      return const ReturnResult.failure('Invalid form.');
    }
    emit(state.copyWith(status: EditProfileStatus.saving, showErrors: true));
    final handle = state.telegramHandle;
    try {
      await _users.updateProfile(
        _user.copyWith(
          name: state.name.trim(),
          city: state.city,
          bio: state.bio.trim(),
          avatarAsset: state.avatarAsset,
          telegram: handle.isEmpty ? null : handle,
          clearTelegram: handle.isEmpty,
          skills: state.skills,
          customTags: state.customTags,
          portfolio: state.portfolio,
        ),
      );
      emit(state.copyWith(status: EditProfileStatus.saved));
      return const ReturnResult.success();
    } on RepositoryException catch (e) {
      emit(state.copyWith(status: EditProfileStatus.failed));
      return ReturnResult.failure(e.message);
    }
  }
}
