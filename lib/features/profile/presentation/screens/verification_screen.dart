import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/logic/verification_cubit.dart';
import 'package:tasky/features/profile/presentation/widgets/profile_labels.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// P4 "Vérification du profil": the student and ID badges of the
/// signed-in user, their status, and how to request them.
///
/// "Choisir une photo" sends the request without a picture for now:
/// picking a photo needs a package such as `image_picker`, not added yet.
/// The data layer does not store the photo anyway (deleted after review).
class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) =>
          VerificationCubit(repos.users, userId: repos.auth.currentUser!.id)
            ..load(),
      child: const _VerificationView(),
    );
  }
}

class _VerificationView extends StatelessWidget {
  const _VerificationView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<VerificationCubit, VerificationState>(
          listenWhen: (p, c) => c.submitted > p.submitted,
          listener: (context, _) =>
              AppSnackBar.show(context, l10n.profileVerifySent),
        ),
        BlocListener<VerificationCubit, VerificationState>(
          listenWhen: (p, c) =>
              c.submitFailed > p.submitFailed && !c.invalidEmail,
          listener: (context, _) =>
              AppSnackBar.show(context, l10n.commonErrorMessage, isError: true),
        ),
      ],
      child: Scaffold(
        appBar: AppAppBar(title: l10n.profileVerifyTitle),
        body: BlocBuilder<VerificationCubit, VerificationState>(
          builder: (context, state) {
            final user = state.user;
            if (user == null) {
              return state.load == VerificationLoad.failed
                  ? AppErrorState(
                      title: l10n.commonErrorTitle,
                      message: l10n.commonErrorMessage,
                      retryLabel: l10n.commonRetry,
                      onRetry: context.read<VerificationCubit>().load,
                    )
                  : const AppSkeletonList(count: 2);
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.profileVerifyHeading, style: AppTextStyles.title),
                  const SizedBox(height: AppDimensions.spacingS),
                  Text(
                    l10n.profileVerifyIntro,
                    style: AppTextStyles.bodyM.copyWith(
                      color: AppColors.ink600,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingL),
                  for (final type in BadgeType.values) ...[
                    _BadgeCard(type: type, user: user, state: state),
                    const SizedBox(height: AppDimensions.spacingM),
                  ],
                  const SizedBox(height: AppDimensions.spacingS),
                  AppSafetyBanner(
                    icon: Icons.delete_outline_rounded,
                    title: l10n.profileVerifyPrivacyTitle,
                    message: l10n.profileVerifyPrivacyMessage,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BadgeCard extends StatefulWidget {
  const _BadgeCard({
    required this.type,
    required this.user,
    required this.state,
  });

  final BadgeType type;
  final AppUser user;
  final VerificationState state;

  @override
  State<_BadgeCard> createState() => _BadgeCardState();
}

class _BadgeCardState extends State<_BadgeCard> {
  /// Student badge: the option picked ("Une seule méthode suffit"), or null.
  VerificationMethod? _method;
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  bool get _isStudent => widget.type == BadgeType.student;

  void _submit(VerificationMethod method) {
    context.read<VerificationCubit>().submit(
      widget.type,
      method,
      universityEmail: method == VerificationMethod.universityEmail
          ? _email.text
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = widget.user.verificationOf(widget.type);
    final reason = widget.user.rejectionOf(widget.type);
    final busy = widget.state.submitting != null;
    final canRequest =
        status == VerificationStatus.notVerified ||
        status == VerificationStatus.rejected;

    return AppCard(
      radius: AppDimensions.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _isStudent ? AppColors.accent50 : AppColors.primary50,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                child: Icon(
                  _isStudent ? Icons.school_rounded : Icons.badge_rounded,
                  size: AppDimensions.iconM,
                  color: _isStudent
                      ? AppColors.accent700
                      : AppColors.primary700,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(
                child: Text(
                  _isStudent
                      ? l10n.profileVerifyStudentTitle
                      : l10n.profileVerifyIdTitle,
                  style: AppTextStyles.titleM,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _StatusPill(status: status),
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Text(
            _isStudent
                ? l10n.profileVerifyStudentDescription
                : l10n.profileVerifyIdDescription,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
          ),
          if (status == VerificationStatus.verified) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Text(
              l10n.profileVerifyVerifiedMessage,
              style: AppTextStyles.bodyM.copyWith(color: AppColors.success),
            ),
          ],
          if (status == VerificationStatus.inReview) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Text(
              l10n.profileVerifyInReviewMessage,
              style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
            ),
          ],
          if (status == VerificationStatus.rejected) ...[
            const SizedBox(height: AppDimensions.spacingM),
            Container(
              padding: const EdgeInsets.all(AppDimensions.spacingM),
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(AppDimensions.radiusS),
              ),
              child: Text(
                l10n.profileVerifyRejectedMessage(
                  l10n.rejectionReason(reason ?? VerificationRejection.other),
                ),
                style: AppTextStyles.bodyM.copyWith(
                  color: AppColors.primary700,
                ),
              ),
            ),
          ],
          if (canRequest) ...[
            const SizedBox(height: AppDimensions.spacingL),
            if (_isStudent)
              ..._studentMethods(l10n, busy)
            else ...[
              Text(l10n.profileVerifyIdDocument, style: AppTextStyles.label),
              const SizedBox(height: AppDimensions.spacingS),
              _ChoosePhotoButton(
                label: l10n.profileVerifyChoosePhoto,
                onPressed: busy
                    ? null
                    : () => _submit(VerificationMethod.idPhoto),
              ),
            ],
          ],
        ],
      ),
    );
  }

  List<Widget> _studentMethods(AppLocalizations l10n, bool busy) {
    return [
      Text(l10n.profileVerifyOneMethod, style: AppTextStyles.labelS),
      const SizedBox(height: AppDimensions.spacingS),
      _MethodOption(
        icon: Icons.mail_rounded,
        label: l10n.profileVerifyMethodEmail,
        selected: _method == VerificationMethod.universityEmail,
        onTap: () =>
            setState(() => _method = VerificationMethod.universityEmail),
      ),
      const SizedBox(height: AppDimensions.spacingS),
      _MethodOption(
        icon: Icons.badge_rounded,
        label: l10n.profileVerifyMethodCard,
        selected: _method == VerificationMethod.studentCard,
        onTap: () => setState(() => _method = VerificationMethod.studentCard),
      ),
      if (_method == VerificationMethod.universityEmail) ...[
        const SizedBox(height: AppDimensions.spacingL),
        AppTextField(
          label: l10n.profileVerifyEmailLabel,
          hint: l10n.profileVerifyEmailHint,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          errorText: widget.state.invalidEmail
              ? l10n.profileVerifyEmailError
              : null,
          onChanged: (_) => context.read<VerificationCubit>().emailEdited(),
          onSubmitted: (_) => _submit(VerificationMethod.universityEmail),
        ),
        const SizedBox(height: AppDimensions.spacingM),
        AppButton(
          label: l10n.profileVerifySendEmail,
          onPressed: busy
              ? null
              : () => _submit(VerificationMethod.universityEmail),
        ),
      ],
      if (_method == VerificationMethod.studentCard) ...[
        const SizedBox(height: AppDimensions.spacingM),
        _ChoosePhotoButton(
          label: l10n.profileVerifyChoosePhoto,
          onPressed: busy
              ? null
              : () => _submit(VerificationMethod.studentCard),
        ),
      ],
    ];
  }
}

/// Full-width outlined option with a leading icon (Figma "E-mail
/// universitaire" / "Carte étudiant"). Selected: orange border and fill.
class _MethodOption extends StatelessWidget {
  const _MethodOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary50 : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: AppDimensions.buttonHeight,
            child: Row(
              children: [
                const SizedBox(width: AppDimensions.spacingL),
                Icon(icon, size: AppDimensions.iconM, color: AppColors.ink),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.label,
                  ),
                ),
                // Balances the icon so the label stays centred.
                const SizedBox(width: AppDimensions.spacingL + 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoosePhotoButton extends StatelessWidget {
  const _ChoosePhotoButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      icon: Icons.file_upload_rounded,
      onPressed: onPressed,
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      VerificationStatus.verified => (AppColors.success50, AppColors.success),
      VerificationStatus.inReview => (AppColors.accent50, AppColors.accent700),
      VerificationStatus.rejected => (
        AppColors.primary50,
        AppColors.primary700,
      ),
      VerificationStatus.notVerified => (
        AppColors.surfaceMuted,
        AppColors.ink600,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      ),
      child: Text(
        AppLocalizations.of(context).verificationStatus(status),
        style: AppTextStyles.labelS.copyWith(color: fg),
      ),
    );
  }
}
