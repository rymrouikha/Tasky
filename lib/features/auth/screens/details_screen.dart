import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/bloc/details_cubit.dart';
import 'package:tasky/features/auth/screens/mode_screen.dart';
import 'package:tasky/features/auth/widgets/auth_widgets.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A4 "Your details": name, city and terms for a new number, then creates
/// the account (signed in) and moves on to A5.
class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DetailsCubit(context.read<AppRepositories>().auth, phone: phone),
      child: const _DetailsView(),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView();

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  final _cityController = TextEditingController();

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickCity(BuildContext context, String? current) async {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<DetailsCubit>();
    final city = await AppBottomSheet.show<String>(
      context,
      title: l10n.authDetailsCityLabel,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in kLaunchCities)
            AppSheetOption(
              label: c,
              icon: Icons.location_on_outlined,
              selected: c == current,
              onTap: () => Navigator.of(sheetContext).pop(c),
            ),
        ],
      ),
    );
    if (city == null) return;
    _cityController.text = city;
    cubit.cityChanged(city);
  }

  void _onState(BuildContext context, DetailsState state) {
    switch (state.status) {
      case DetailsStatus.done:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const ModeScreen()),
          (_) => false,
        );
      case DetailsStatus.failed:
        AppSnackBar.show(
          context,
          AppLocalizations.of(context).commonErrorMessage,
          isError: true,
        );
      case DetailsStatus.editing:
      case DetailsStatus.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocConsumer<DetailsCubit, DetailsState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _onState,
      builder: (context, state) {
        final cubit = context.read<DetailsCubit>();
        final showErrors = state.showErrors;
        return Scaffold(
          appBar: AppBar(backgroundColor: AppColors.background),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.screenPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  title: l10n.authDetailsTitle,
                  subtitle: l10n.authDetailsSubtitle,
                ),
                const SizedBox(height: AppDimensions.spacingXL),
                Center(child: _AvatarPreview(initials: state.initials)),
                const SizedBox(height: AppDimensions.spacingXL),
                AppTextField(
                  label: l10n.authDetailsNameLabel,
                  required: true,
                  hint: l10n.authDetailsNameHint,
                  maxLength: 60,
                  textInputAction: TextInputAction.next,
                  errorText: showErrors && !state.nameValid
                      ? l10n.authDetailsNameTooShort
                      : null,
                  onChanged: cubit.nameChanged,
                ),
                const SizedBox(height: AppDimensions.spacingL),
                AppTextField(
                  label: l10n.authDetailsCityLabel,
                  required: true,
                  hint: l10n.authDetailsCityHint,
                  controller: _cityController,
                  readOnly: true,
                  leadingIcon: Icons.location_on_outlined,
                  trailingIcon: Icons.keyboard_arrow_down_rounded,
                  errorText: showErrors && !state.cityValid
                      ? l10n.authDetailsCityRequired
                      : null,
                  onTap: () => _pickCity(context, state.city),
                ),
                const SizedBox(height: AppDimensions.spacingL),
                _TermsRow(
                  accepted: state.acceptedTerms,
                  label: l10n.authDetailsTerms,
                  onChanged: cubit.termsChanged,
                ),
                if (showErrors && !state.acceptedTerms)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 48),
                    child: Text(
                      l10n.authDetailsTermsRequired,
                      style: AppTextStyles.captionM.copyWith(
                        color: AppColors.primary700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          bottomNavigationBar: AppBottomActionBar(
            child: AppButton(
              label: l10n.authDetailsCreate,
              onPressed: state.status == DetailsStatus.submitting
                  ? null
                  : cubit.submit,
            ),
          ),
        );
      },
    );
  }
}

/// Live preview of the initials avatar. Photo upload comes later (the
/// account has no photo until P3 supports it).
class _AvatarPreview extends StatelessWidget {
  const _AvatarPreview({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    const size = 88.0;
    if (initials.isNotEmpty) return AppAvatar(initials: initials, size: size);
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.accent50,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.person_outline_rounded,
        size: 40,
        color: AppColors.accent700,
      ),
    );
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({
    required this.accepted,
    required this.label,
    required this.onChanged,
  });

  final bool accepted;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!accepted),
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: accepted,
              activeColor: AppColors.primary,
              onChanged: (value) => onChanged(value ?? false),
            ),
            const SizedBox(width: AppDimensions.spacingXS),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(label, style: AppTextStyles.bodyM),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
