import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/bloc/details_cubit.dart';
import 'package:tasky/features/auth/screens/mode_screen.dart';
import 'package:tasky/features/auth/screens/phone_screen.dart';
import 'package:tasky/features/auth/widgets/auth_widgets.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A4 "Un profil, et c'est parti": name, city and terms for a new number,
/// then creates the account (signed in) and moves on to A5.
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
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = _comingSoon;
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = _comingSoon;

  @override
  void dispose() {
    _cityController.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  /// Photo upload and the legal pages are not built yet.
  void _comingSoon() =>
      AppSnackBar.show(context, AppLocalizations.of(context).authComingSoon);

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

  /// "Se connecter": back to A2 to use the number of an existing account.
  void _backToSignIn() {
    Navigator.of(context).popUntil(
      (route) => route.settings.name == PhoneScreen.routeName || route.isFirst,
    );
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
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthHeader(
                          title: l10n.authDetailsTitle,
                          subtitle: l10n.authDetailsSubtitle,
                        ),
                        const SizedBox(height: AppDimensions.spacingXL),
                        _AddPhoto(
                          title: l10n.authDetailsPhotoTitle,
                          subtitle: l10n.authDetailsPhotoSubtitle,
                          onTap: _comingSoon,
                        ),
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
                          leadingIcon: Icons.location_on_rounded,
                          trailingIcon: Icons.keyboard_arrow_down_rounded,
                          errorText: showErrors && !state.cityValid
                              ? l10n.authDetailsCityRequired
                              : null,
                          onTap: () => _pickCity(context, state.city),
                        ),
                        const SizedBox(height: AppDimensions.spacingL),
                        _TermsRow(
                          accepted: state.acceptedTerms,
                          onChanged: cubit.termsChanged,
                          before: l10n.authDetailsTermsBefore,
                          terms: l10n.authDetailsTermsLink,
                          between: l10n.authDetailsTermsBetween,
                          privacy: l10n.authDetailsPrivacyLink,
                          after: l10n.authDetailsTermsAfter,
                          termsTap: _termsTap,
                          privacyTap: _privacyTap,
                        ),
                        if (showErrors && !state.acceptedTerms)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 48,
                            ),
                            child: Text(
                              l10n.authDetailsTermsRequired,
                              style: AppTextStyles.captionM.copyWith(
                                color: AppColors.primary700,
                              ),
                            ),
                          ),
                        const Spacer(),
                        const SizedBox(height: AppDimensions.spacingXL),
                        AuthFooterLink(
                          question: l10n.authDetailsHaveAccount,
                          linkLabel: l10n.authDetailsSignIn,
                          onTap: _backToSignIn,
                        ),
                      ],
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

/// Figma "Ajouter une photo": camera box + title and grey hint.
class _AddPhoto extends StatelessWidget {
  const _AddPhoto({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                border: Border.all(color: AppColors.line),
              ),
              child: const Icon(
                Icons.photo_camera_rounded,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingL),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.label),
                  const SizedBox(height: AppDimensions.spacingXS),
                  Text(
                    subtitle,
                    style: AppTextStyles.captionM.copyWith(
                      color: AppColors.ink600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Checkbox + "J'accepte les Conditions d'utilisation et la Politique de
/// confidentialité." with the two names underlined as links.
class _TermsRow extends StatelessWidget {
  const _TermsRow({
    required this.accepted,
    required this.onChanged,
    required this.before,
    required this.terms,
    required this.between,
    required this.privacy,
    required this.after,
    required this.termsTap,
    required this.privacyTap,
  });

  final bool accepted;
  final ValueChanged<bool> onChanged;
  final String before;
  final String terms;
  final String between;
  final String privacy;
  final String after;
  final TapGestureRecognizer termsTap;
  final TapGestureRecognizer privacyTap;

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.bodyM.copyWith(color: AppColors.ink600);
    final link = base.copyWith(
      decoration: TextDecoration.underline,
      decorationColor: AppColors.ink600,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: accepted,
          activeColor: AppColors.accent700,
          onChanged: (value) => onChanged(value ?? false),
        ),
        const SizedBox(width: AppDimensions.spacingXS),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: GestureDetector(
              onTap: () => onChanged(!accepted),
              child: Text.rich(
                TextSpan(
                  style: base,
                  children: [
                    TextSpan(text: before),
                    TextSpan(text: terms, style: link, recognizer: termsTap),
                    TextSpan(text: between),
                    TextSpan(
                      text: privacy,
                      style: link,
                      recognizer: privacyTap,
                    ),
                    TextSpan(text: after),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
