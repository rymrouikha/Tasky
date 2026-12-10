import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/config/backend.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/data/seed/firestore_seeder.dart';
import 'package:tasky/features/profile/screens/edit_profile_screen.dart';
import 'package:tasky/features/profile/screens/verification_screen.dart';
import 'package:tasky/features/safety/screens/blocked_users_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// P5 "Paramètres" (no Figma frame: built from the screen split and the
/// shared widgets).
///
/// Language and reminders go through [SettingsCubit], so the whole app
/// follows at once. Sign out and delete account return to the start
/// ([AppStartScreen] then shows the phone screen).
///
/// "Blocked users" opens P6 by default; [onOpenBlockedUsers] overrides it
/// for tests or a different navigation.
///
/// In debug builds on the Firebase backend a last button copies the demo
/// data into Firestore ([FirestoreSeeder]). [showDebugSeed] and [onDebugSeed]
/// override that for tests.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    this.onOpenBlockedUsers,
    this.showDebugSeed = kDebugMode && isFirebaseBackend,
    this.onDebugSeed,
  });

  final VoidCallback? onOpenBlockedUsers;
  final bool showDebugSeed;

  /// Runs the seed; returns false when Firestore was already seeded.
  final Future<bool> Function()? onDebugSeed;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Sign out or delete account is running.
  bool _busy = false;

  static const _languages = ['fr', 'ar'];

  String _languageName(AppLocalizations l10n, String? code) =>
      code == 'ar' ? l10n.authLanguageArabic : l10n.authLanguageFrench;

  Future<void> _pickLanguage(String? current) async {
    final l10n = AppLocalizations.of(context);
    final settings = context.read<SettingsCubit>();
    final picked = await AppBottomSheet.pickOne<String>(
      context,
      title: l10n.settingsLanguage,
      options: _languages,
      labelOf: (code) => _languageName(l10n, code),
      selected: current ?? Localizations.localeOf(context).languageCode,
      icon: Icons.translate_rounded,
    );
    if (picked != null) await settings.setLanguage(picked);
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  /// Back to the start: the phone screen, as nobody is signed in any more.
  void _backToStart() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const AppStartScreen()),
      (_) => false,
    );
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AppRepositories>().auth;
    final ok = await AppConfirmDialog.show(
      context,
      title: l10n.settingsSignOutTitle,
      message: l10n.settingsSignOutMessage,
      confirmLabel: l10n.settingsSignOut,
      cancelLabel: l10n.settingsCancel,
    );
    if (!(ok ?? false)) return;
    await _run(auth.signOut);
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AppRepositories>().auth;
    final me = auth.currentUser;
    if (me == null) return;
    final ok = await AppConfirmDialog.show(
      context,
      title: l10n.settingsDeleteTitle,
      message: l10n.settingsDeleteMessage,
      confirmLabel: l10n.settingsDeleteConfirm,
      cancelLabel: l10n.settingsCancel,
    );
    if (!(ok ?? false)) return;
    await _run(() => auth.deleteAccount(me.id));
  }

  /// Debug only: copies [SeedData] into Firestore once.
  Future<void> _seedFirestore() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final seed =
        widget.onDebugSeed ?? FirestoreSeeder(FirebaseFirestore.instance).seed;
    setState(() => _busy = true);
    try {
      final written = await seed();
      if (!mounted) return;
      AppSnackBar.show(
        context,
        written ? l10n.settingsDebugSeedDone : l10n.settingsDebugSeedSkipped,
      );
    } on RepositoryException {
      if (!mounted) return;
      AppSnackBar.show(context, l10n.commonErrorMessage, isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) _backToStart();
    } on RepositoryException {
      if (!mounted) return;
      setState(() => _busy = false);
      AppSnackBar.show(
        context,
        AppLocalizations.of(context).commonErrorMessage,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.watch<SettingsCubit>().state;
    final me = context.read<AppRepositories>().auth.currentUser;
    const gap = SizedBox(height: AppDimensions.spacingS);

    return Scaffold(
      appBar: AppAppBar(title: l10n.settingsTitle),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          children: [
            _SectionTitle(l10n.settingsPreferences),
            AppActionTile(
              icon: Icons.translate_rounded,
              title: l10n.settingsLanguage,
              subtitle: _languageName(
                l10n,
                settings.languageCode ??
                    Localizations.localeOf(context).languageCode,
              ),
              onTap: () => _pickLanguage(settings.languageCode),
            ),
            gap,
            _SwitchTile(
              icon: Icons.notifications_active_outlined,
              title: l10n.settingsReminders,
              subtitle: l10n.settingsRemindersSubtitle,
              value: settings.remindersEnabled,
              onChanged: context.read<SettingsCubit>().setRemindersEnabled,
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            _SectionTitle(l10n.settingsAccount),
            if (me != null) ...[
              AppActionTile(
                icon: Icons.edit_outlined,
                title: l10n.profileEditButton,
                onTap: () => _open(EditProfileScreen(user: me)),
              ),
              gap,
              AppActionTile(
                icon: Icons.verified_user_outlined,
                title: l10n.settingsBadges,
                onTap: () => _open(const VerificationScreen()),
              ),
              gap,
            ],
            AppActionTile(
              icon: Icons.block_rounded,
              title: l10n.settingsBlockedUsers,
              onTap:
                  widget.onOpenBlockedUsers ??
                  () => _open(const BlockedUsersScreen()),
            ),
            gap,
            AppActionTile(
              icon: Icons.health_and_safety_outlined,
              title: l10n.settingsSafetyTips,
              onTap: () => _open(
                _InfoScreen(
                  title: l10n.settingsSafetyTips,
                  body: l10n.settingsSafetyBody,
                ),
              ),
            ),
            gap,
            AppActionTile(
              icon: Icons.privacy_tip_outlined,
              title: l10n.settingsTerms,
              onTap: () => _open(
                _InfoScreen(
                  title: l10n.settingsTerms,
                  body: l10n.settingsTermsBody,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            AppActionTile(
              icon: Icons.logout_rounded,
              title: l10n.settingsSignOut,
              onTap: _signOut,
            ),
            gap,
            AppActionTile(
              icon: Icons.delete_outline_rounded,
              title: l10n.settingsDeleteAccount,
              titleColor: AppColors.primary700,
              onTap: _deleteAccount,
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            Center(
              child: Text(
                l10n.settingsVersion('1.0.0'),
                style: AppTextStyles.captionM,
              ),
            ),
            if (widget.showDebugSeed) ...[
              const SizedBox(height: AppDimensions.spacingXL),
              AppActionTile(
                icon: Icons.cloud_upload_outlined,
                title: l10n.settingsDebugSeed,
                onTap: _seedFirestore,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Static page behind "Safety tips" and "Terms and Privacy".
class _InfoScreen extends StatelessWidget {
  const _InfoScreen({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppAppBar(title: title),
      body: ListView(
        padding: const EdgeInsets.all(AppDimensions.screenPadding),
        children: [
          AppCard(
            radius: AppDimensions.radiusL,
            child: Text(
              body,
              style: AppTextStyles.bodyM.copyWith(color: AppColors.ink600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.labelS.copyWith(
          color: AppColors.ink500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Same look as [AppActionTile], with a switch instead of the chevron.
class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: AppCard(
        onTap: () => onChanged(!value),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.cardPadding,
          vertical: AppDimensions.spacingM,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: AppColors.accent50,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: AppColors.accent700),
            ),
            const SizedBox(width: AppDimensions.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.label),
                  Text(subtitle, style: AppTextStyles.captionM),
                ],
              ),
            ),
            Switch(
              value: value,
              activeThumbColor: AppColors.surface,
              activeTrackColor: AppColors.primary,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
