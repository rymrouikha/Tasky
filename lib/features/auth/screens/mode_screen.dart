import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/screens/skills_screen.dart';
import 'package:tasky/features/auth/widgets/auth_widgets.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A5 "How will you use Tasky": saves the starting Client | Provider mode.
/// Provider continues to A6 (skills); client and "later" go home.
class ModeScreen extends StatelessWidget {
  const ModeScreen({super.key});

  Future<void> _choose(BuildContext context, AppMode mode) async {
    await context.read<SettingsCubit>().setMode(mode);
    if (!context.mounted) return;
    if (mode == AppMode.provider) {
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const SkillsScreen()));
    } else {
      finishOnboarding(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppDimensions.spacingXL),
              AuthHeader(
                title: l10n.authModeTitle,
                subtitle: l10n.authModeSubtitle,
              ),
              const SizedBox(height: AppDimensions.spacingXL),
              _ModeOption(
                icon: Icons.assignment_outlined,
                title: l10n.authModeClientTitle,
                message: l10n.authModeClientMessage,
                onTap: () => _choose(context, AppMode.client),
              ),
              const SizedBox(height: AppDimensions.spacingM),
              _ModeOption(
                icon: Icons.handyman_outlined,
                title: l10n.authModeProviderTitle,
                message: l10n.authModeProviderMessage,
                onTap: () => _choose(context, AppMode.provider),
              ),
              const SizedBox(height: AppDimensions.spacingXL),
              Center(
                child: AppTextButton(
                  label: l10n.authModeLater,
                  color: AppColors.ink600,
                  onPressed: () => finishOnboarding(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.icon,
    required this.title,
    required this.message,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: AppCard(
        radius: AppDimensions.radiusL,
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              ),
              child: Icon(icon, color: AppColors.primary700),
            ),
            const SizedBox(width: AppDimensions.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.label),
                  const SizedBox(height: AppDimensions.spacingXS),
                  Text(message, style: AppTextStyles.captionM),
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spacingS),
            const Icon(Icons.chevron_right_rounded, color: AppColors.ink500),
          ],
        ),
      ),
    );
  }
}
