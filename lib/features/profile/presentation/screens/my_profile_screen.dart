import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/profile/logic/profile_cubit.dart';
import 'package:tasky/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:tasky/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:tasky/features/profile/presentation/screens/verification_screen.dart';
import 'package:tasky/features/profile/presentation/widgets/profile_body.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// P1 "Mon profil": the signed-in user's own page, the root of the
/// "Profil" tab. Reloads after editing (P3) or a verification request (P4).
class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key, this.onOpenSettings});

  /// Opens P5. The gear icon is hidden while null (P5 not wired yet).
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    return BlocProvider(
      create: (_) => ProfileCubit(
        repos.users,
        repos.reviews,
        userId: repos.auth.currentUser!.id,
      )..load(),
      child: _MyProfileView(onOpenSettings: onOpenSettings),
    );
  }
}

class _MyProfileView extends StatelessWidget {
  const _MyProfileView({this.onOpenSettings});

  final VoidCallback? onOpenSettings;

  Future<void> _open(BuildContext context, Widget screen) async {
    final cubit = context.read<ProfileCubit>();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Column(
        children: [
          AppPageHeader(
            title: l10n.profileMyTitle,
            trailing: onOpenSettings == null
                ? null
                : IconButton(
                    tooltip: l10n.profileSettingsTooltip,
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: onOpenSettings,
                  ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          Expanded(
            child: BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                final data = state.data;
                if (data == null) {
                  return state.status == ProfileStatus.failed
                      ? AppErrorState(
                          title: l10n.commonErrorTitle,
                          message: l10n.commonErrorMessage,
                          retryLabel: l10n.commonRetry,
                          onRetry: context.read<ProfileCubit>().load,
                        )
                      : const AppSkeletonList(count: 3);
                }
                final cubit = context.read<ProfileCubit>();
                final allVerified = BadgeType.values.every(
                  data.user.badges.contains,
                );
                return RefreshIndicator(
                  onRefresh: cubit.load,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    child: ProfileBody(
                      data: data,
                      role: state.role,
                      onRoleChanged: cubit.selectRole,
                      portfolioStyle: AppPortfolioGridStyle.cards,
                      onReviewerTap: (author) => _open(
                        context,
                        PublicProfileScreen(userId: author.id),
                      ),
                      headerAction: AppButton(
                        label: l10n.profileEditButton,
                        icon: Icons.edit_outlined,
                        onPressed: () =>
                            _open(context, EditProfileScreen(user: data.user)),
                      ),
                      afterPortfolio: allVerified
                          ? null
                          : _VerifyCard(
                              user: data.user,
                              onTap: () =>
                                  _open(context, const VerificationScreen()),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma "Faites vérifier votre profil" card, while a badge is missing.
class _VerifyCard extends StatelessWidget {
  const _VerifyCard({required this.user, required this.onTap});

  final AppUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inReview = BadgeType.values.any(
      (b) => user.verificationOf(b) == VerificationStatus.inReview,
    );

    return AppCard(
      radius: AppDimensions.radiusL,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: AppDimensions.iconM,
                color: AppColors.primary700,
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(
                child: Text(
                  l10n.profileVerifyCardTitle,
                  style: AppTextStyles.label,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Text(
            inReview
                ? l10n.profileGetVerifiedInReview
                : l10n.profileVerifyCardMessage,
            style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
          ),
          const SizedBox(height: AppDimensions.spacingL),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.profileGetVerified,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.primary700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.ink600),
            ],
          ),
        ],
      ),
    );
  }
}
