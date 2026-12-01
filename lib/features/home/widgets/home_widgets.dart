import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/app_dimensions.dart';
import 'package:tasky/core/theme/app_text_styles.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Top bar of H1 / H2: logo, Client | Prestataire switch, bell, avatar.
///
/// The switch saves the mode through [SettingsCubit], so the Home tab swaps
/// between H1 and H2 at once and the choice is remembered.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.me,
    required this.unreadNotifications,
    required this.onNotifications,
    required this.onProfile,
  });

  final AppUser? me;
  final int unreadNotifications;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mode = context.select((SettingsCubit c) => c.state.mode);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.screenPadding,
            AppDimensions.spacingS,
            AppDimensions.spacingS,
            AppDimensions.spacingS,
          ),
          child: Row(
            children: [
              const AppLogo(height: 28),
              const SizedBox(width: AppDimensions.spacingS),
              // Shrinks on narrow phones instead of pushing the icons out.
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AppSegmentedControl(
                      compact: true,
                      segments: [l10n.homeModeClient, l10n.homeModeProvider],
                      selectedIndex: mode == AppMode.client ? 0 : 1,
                      onChanged: (i) => context.read<SettingsCubit>().setMode(
                        i == 0 ? AppMode.client : AppMode.provider,
                      ),
                    ),
                  ),
                ),
              ),
              AppCountBadge.overlay(
                count: unreadNotifications,
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.homeNotificationsTooltip,
                  icon: const Icon(Icons.notifications_none_rounded),
                  onPressed: onNotifications,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.homeProfileTooltip,
                onPressed: onProfile,
                icon: me == null
                    ? const Icon(Icons.person_outline_rounded)
                    : AppAvatar(
                        initials: me!.initials,
                        image: me!.avatarAsset == null
                            ? null
                            : AssetImage(me!.avatarAsset!),
                        size: 32,
                        bordered: true,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dark card at the top of H1 / H2: a small pill ("Vue Client"), a big
/// question, a line of text and the main action.
class HomeHeroCard extends StatelessWidget {
  const HomeHeroCard({
    super.key,
    required this.badge,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.actionIcon,
    this.actionTrailingArrow = false,
  });

  final String badge;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final IconData? actionIcon;

  /// "Parcourir les missions →".
  final bool actionTrailingArrow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.ink, Color(0xFF1E293B), Color(0xFF3A2216)],
          stops: [0, 0.6, 1],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  badge,
                  style: AppTextStyles.labelS.copyWith(
                    color: AppColors.surface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Text(
            title,
            style: AppTextStyles.title.copyWith(
              color: AppColors.surface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingS),
          Text(
            message,
            style: AppTextStyles.bodyM.copyWith(
              color: AppColors.surface.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingL),
          AppButton(
            label: actionTrailingArrow
                ? '$actionLabel  ${_forwardArrow(context)}'
                : actionLabel,
            icon: actionIcon,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}

/// "→" in French, "←" in Arabic (right to left).
String _forwardArrow(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl ? '←' : '→';

/// "Bientôt disponible." for buttons that lead to screens not built yet.
void showComingSoon(BuildContext context) =>
    AppSnackBar.show(context, AppLocalizations.of(context).commonComingSoon);

/// "À distance • Alger" / "Sur place • Oran".
String taskPlace(AppLocalizations l10n, Task task) {
  final mode = task.isRemote ? l10n.homeRemote : l10n.homeInPerson;
  final city = task.city;
  return city == null || city.isEmpty ? mode : '$mode • $city';
}
