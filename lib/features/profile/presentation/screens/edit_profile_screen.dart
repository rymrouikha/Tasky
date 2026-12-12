import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/utils/utils.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/logic/edit_profile_cubit.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// P3 "Edit profile". Pops after a successful save; asks before throwing
/// away unsaved changes.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key, required this.user});

  /// The profile as it is now (the signed-in user).
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          EditProfileCubit(getIt<AppRepositories>().users, user),
      child: const _EditProfileView(),
    );
  }
}

class _EditProfileView extends StatefulWidget {
  const _EditProfileView();

  @override
  State<_EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<_EditProfileView> {
  late final EditProfileState _initial = context
      .read<EditProfileCubit>()
      .original;
  late final _name = TextEditingController(text: _initial.name);
  late final _city = TextEditingController(text: _initial.city);
  late final _bio = TextEditingController(text: _initial.bio);
  late final _telegram = TextEditingController(text: _initial.telegram);
  final _tag = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _city, _bio, _telegram, _tag]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final cubit = context.read<EditProfileCubit>();
    try {
      final path = await pickAvatar(cubit.user.id);
      if (!mounted || path == null) return;
      cubit.avatarChanged(path);
    } on Exception {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        AppLocalizations.of(context).commonErrorMessage,
        isError: true,
      );
    }
  }

  Future<void> _pickCity() async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<EditProfileCubit>();
    final city = await AppBottomSheet.pickOne<String>(
      context,
      title: l10n.profileEditCityLabel,
      options: kLaunchCities,
      labelOf: (c) => c,
      selected: cubit.state.city,
      icon: Icons.location_on_outlined,
    );
    if (city == null) return;
    _city.text = city;
    cubit.cityChanged(city);
  }

  void _addTag() {
    if (context.read<EditProfileCubit>().addTag(_tag.text)) _tag.clear();
  }

  Future<void> _addPortfolioItem() async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<EditProfileCubit>();
    final title = await AppBottomSheet.show<String>(
      context,
      title: l10n.profileEditPortfolioAddTitle,
      builder: (sheetContext) => _PortfolioItemForm(
        onSubmit: (value) => Navigator.of(sheetContext).pop(value),
      ),
    );
    if (title != null) cubit.addPortfolioItem(title);
  }

  /// Back button / gesture: confirm when there are unsaved changes.
  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final discard = await AppConfirmDialog.show(
      context,
      title: l10n.profileEditDiscardTitle,
      message: l10n.profileEditDiscardMessage,
      confirmLabel: l10n.profileEditDiscardConfirm,
      cancelLabel: l10n.profileEditDiscardCancel,
    );
    if (discard ?? false) navigator.pop(false);
  }

  void _onState(BuildContext context, EditProfileState state) {
    final l10n = AppLocalizations.of(context);
    switch (state.status) {
      case EditProfileStatus.saved:
        AppSnackBar.show(context, l10n.profileEditSaved);
        // After the rebuild, so PopScope already allows leaving.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(this.context).pop(true);
        });
      case EditProfileStatus.failed:
        AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
      case EditProfileStatus.editing:
      case EditProfileStatus.saving:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onState,
      builder: (context, state) {
        final cubit = context.read<EditProfileCubit>();
        final saving = state.status == EditProfileStatus.saving;
        final dirty =
            cubit.hasChanges && state.status != EditProfileStatus.saved;

        return PopScope<bool>(
          canPop: !dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmLeave();
          },
          child: Scaffold(
            appBar: AppAppBar(title: l10n.profileEditTitle),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Semantics(
                      button: true,
                      label: l10n.profileEditChangePhoto,
                      child: InkWell(
                        onTap: _pickAvatar,
                        borderRadius: BorderRadius.circular(44),
                        child: Stack(
                          children: [
                            AppAvatar(
                              initials: _initialsOf(state.name),
                              image: avatarImage(state.avatarAsset),
                              size: 88,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.photo_camera_rounded,
                                  size: 16,
                                  color: AppColors.surface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingXL),
                  AppTextField(
                    label: l10n.profileEditNameLabel,
                    required: true,
                    controller: _name,
                    maxLength: ProfileLimits.maxNameLength,
                    textInputAction: TextInputAction.next,
                    errorText: state.showErrors && !state.nameValid
                        ? l10n.profileEditNameError
                        : null,
                    onChanged: cubit.nameChanged,
                  ),
                  const SizedBox(height: AppDimensions.spacingL),
                  AppTextField(
                    label: l10n.profileEditCityLabel,
                    required: true,
                    controller: _city,
                    readOnly: true,
                    leadingIcon: Icons.location_on_outlined,
                    trailingIcon: Icons.keyboard_arrow_down_rounded,
                    onTap: _pickCity,
                  ),
                  const SizedBox(height: AppDimensions.spacingL),
                  AppTextField(
                    label: l10n.profileEditBioLabel,
                    hint: l10n.profileEditBioHint,
                    controller: _bio,
                    maxLines: 4,
                    maxLength: ProfileLimits.maxBioLength,
                    showCounter: true,
                    onChanged: cubit.bioChanged,
                  ),
                  const SizedBox(height: AppDimensions.spacingL),
                  AppTextField(
                    label: l10n.profileEditTelegramLabel,
                    hint: l10n.profileEditTelegramHint,
                    helperText: l10n.profileEditTelegramHelper,
                    controller: _telegram,
                    prefixText: '@',
                    textDirection: TextDirection.ltr,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[@A-Za-z0-9_]'),
                      ),
                      LengthLimitingTextInputFormatter(33),
                    ],
                    errorText: state.showErrors && !state.telegramValid
                        ? l10n.profileEditTelegramError
                        : null,
                    onChanged: cubit.telegramChanged,
                  ),
                  const SizedBox(height: AppDimensions.spacingXL),
                  _SectionTitle(
                    title: l10n.profileEditSkillsTitle,
                    subtitle: l10n.profileEditSkillsSubtitle,
                  ),
                  Wrap(
                    spacing: AppDimensions.spacingS,
                    runSpacing: AppDimensions.spacingS,
                    children: [
                      for (final c in TaskCategory.values)
                        AppChoiceChip(
                          label: c.label(l10n),
                          selected: state.skills.contains(c),
                          showCheck: true,
                          onSelected: (_) => cubit.toggleSkill(c),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingXL),
                  _SectionTitle(
                    title: l10n.profileEditTagsTitle,
                    subtitle: l10n.profileEditTagsSubtitle(
                      ProfileLimits.maxCustomTags,
                    ),
                  ),
                  if (state.customTags.isNotEmpty) ...[
                    Wrap(
                      spacing: AppDimensions.spacingS,
                      runSpacing: AppDimensions.spacingS,
                      children: [
                        for (final tag in state.customTags)
                          _RemovableTag(
                            label: tag,
                            removeLabel: l10n.profileEditRemove,
                            onRemove: () => cubit.removeTag(tag),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingM),
                  ],
                  if (state.canAddTag)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            hint: l10n.profileEditTagHint,
                            controller: _tag,
                            maxLength: ProfileLimits.maxTagLength,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _addTag(),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingS),
                        AppIconButton(
                          icon: Icons.add_rounded,
                          tooltip: l10n.profileEditTagAdd,
                          onPressed: _addTag,
                        ),
                      ],
                    ),
                  const SizedBox(height: AppDimensions.spacingXL),
                  _SectionTitle(
                    title: l10n.profilePortfolioTitle,
                    subtitle: l10n.profileEditPortfolioSubtitle(
                      ProfileLimits.maxPortfolioItems,
                    ),
                  ),
                  AppPortfolioGrid(
                    items: [
                      for (final item in state.portfolio)
                        AppPortfolioTile(
                          title: item.title,
                          image: item.imageAsset == null
                              ? null
                              : AssetImage(item.imageAsset!),
                          removeLabel: l10n.profileEditRemove,
                          onRemove: () => cubit.removePortfolioItem(item),
                        ),
                    ],
                    onAdd: state.canAddPortfolioItem ? _addPortfolioItem : null,
                    addLabel: l10n.profileEditPortfolioAdd,
                  ),
                ],
              ),
            ),
            bottomNavigationBar: AppBottomActionBar(
              child: AppButton(
                label: l10n.profileEditSave,
                onPressed: saving ? null : cubit.save,
              ),
            ),
          ),
        );
      },
    );
  }

  static String _initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.label),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: AppTextStyles.captionM),
          ],
        ],
      ),
    );
  }
}

/// A custom tag with a small ✕.
class _RemovableTag extends StatelessWidget {
  const _RemovableTag({
    required this.label,
    required this.removeLabel,
    required this.onRemove,
  });

  final String label;
  final String removeLabel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.captionM.copyWith(color: AppColors.ink600),
          ),
          IconButton(
            tooltip: '$removeLabel $label',
            visualDensity: VisualDensity.compact,
            iconSize: AppDimensions.iconS,
            icon: const Icon(Icons.close_rounded, color: AppColors.ink600),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

/// Sheet content: the title of a new portfolio item.
class _PortfolioItemForm extends StatefulWidget {
  const _PortfolioItemForm({required this.onSubmit});

  final ValueChanged<String> onSubmit;

  @override
  State<_PortfolioItemForm> createState() => _PortfolioItemFormState();
}

class _PortfolioItemFormState extends State<_PortfolioItemForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _valid => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (_valid) widget.onSubmit(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.profileEditPortfolioItemLabel,
          hint: l10n.profileEditPortfolioItemHint,
          controller: _controller,
          maxLength: ProfileLimits.maxPortfolioTitleLength,
          showCounter: true,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        AppButton(
          label: l10n.profileEditPortfolioAdd,
          onPressed: _valid ? _submit : null,
        ),
      ],
    );
  }
}
