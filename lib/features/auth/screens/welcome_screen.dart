import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/features/auth/screens/phone_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// A1 "Welcome and language": the first screen ever shown. Picking a
/// language saves it and switches the whole app (RTL for Arabic) at once.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _busy = false;

  Future<void> _choose(String languageCode) async {
    if (_busy) return;
    setState(() => _busy = true);
    await context.read<SettingsCubit>().setLanguage(languageCode);
    if (!mounted) return;
    setState(() => _busy = false);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: PhoneScreen.routeName),
        builder: (_) => const PhoneScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                l10n.appTitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.title.copyWith(
                  fontSize: 44,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingM),
              Text(
                l10n.authWelcomeSubtitle,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.ink600),
              ),
              const Spacer(),
              Text(
                l10n.authWelcomeChooseLanguage,
                textAlign: TextAlign.center,
                style: AppTextStyles.label,
              ),
              const SizedBox(height: AppDimensions.spacingL),
              // The device language comes first and is highlighted.
              AppButton(
                label: l10n.authLanguageArabic,
                variant: isArabic
                    ? AppButtonVariant.primary
                    : AppButtonVariant.secondary,
                onPressed: _busy ? null : () => _choose('ar'),
              ),
              const SizedBox(height: AppDimensions.spacingM),
              AppButton(
                label: l10n.authLanguageFrench,
                variant: isArabic
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.primary,
                onPressed: _busy ? null : () => _choose('fr'),
              ),
              const SizedBox(height: AppDimensions.spacingL),
            ],
          ),
        ),
      ),
    );
  }
}
