import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/screens/client_home_screen.dart';
import 'package:tasky/features/home/screens/provider_home_screen.dart';
import 'package:tasky/features/profile/screens/my_profile_screen.dart';
import 'package:tasky/features/profile/screens/settings_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// The signed-in app: bottom bar with Accueil, Mes Missions, Messages and
/// Profil.
///
/// - Accueil shows H1 (client) or H2 (provider) depending on the mode saved
///   in [SettingsCubit]; the switch in the header changes it.
/// - Mes Missions (T6) and Messages (M1) show "Bientôt disponible" until
///   they are built: pass them in [myTasksTab] / [messagesTab].
/// - Profil is P1; its gear opens P5.
///
/// A tab is built the first time it is opened and then kept alive, so its
/// scroll position and data survive tab switches.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    this.initialTab = HomeTab.home,
    this.myTasksTab,
    this.messagesTab,
  });

  final HomeTab initialTab;
  final Widget? myTasksTab;
  final Widget? messagesTab;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

enum HomeTab { home, myTasks, messages, profile }

class _HomeShellState extends State<HomeShell> {
  late HomeTab _tab = widget.initialTab;
  late final Set<HomeTab> _opened = {widget.initialTab};

  /// P1's gear: P5.
  void _openSettings() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()));
  }

  void _open(HomeTab tab) => setState(() {
    _tab = tab;
    _opened.add(tab);
  });

  Widget _build(HomeTab tab, AppLocalizations l10n) {
    if (!_opened.contains(tab)) return const SizedBox.shrink();
    return switch (tab) {
      HomeTab.home => BlocBuilder<SettingsCubit, AppSettings>(
        buildWhen: (p, c) => p.mode != c.mode,
        builder: (context, settings) => settings.mode == AppMode.client
            ? ClientHomeScreen(
                key: const ValueKey(AppMode.client),
                onOpenMyTasks: () => _open(HomeTab.myTasks),
                onOpenProfile: () => _open(HomeTab.profile),
              )
            : ProviderHomeScreen(
                key: const ValueKey(AppMode.provider),
                onOpenMyTasks: () => _open(HomeTab.myTasks),
                onOpenProfile: () => _open(HomeTab.profile),
              ),
      ),
      HomeTab.myTasks =>
        widget.myTasksTab ??
            _ComingSoonTab(title: l10n.homeTabTasks, icon: Icons.assignment),
      HomeTab.messages =>
        widget.messagesTab ??
            _ComingSoonTab(
              title: l10n.homeTabMessages,
              icon: Icons.chat_bubble_outline_rounded,
            ),
      HomeTab.profile => MyProfileScreen(onOpenSettings: _openSettings),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _tab.index,
        children: [for (final tab in HomeTab.values) _build(tab, l10n)],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _tab.index,
        onTap: (i) => _open(HomeTab.values[i]),
        items: [
          AppBottomNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: l10n.homeTabHome,
          ),
          AppBottomNavItem(
            icon: Icons.assignment_outlined,
            activeIcon: Icons.assignment_rounded,
            label: l10n.homeTabTasks,
          ),
          AppBottomNavItem(
            icon: Icons.chat_bubble_outline_rounded,
            activeIcon: Icons.chat_bubble_rounded,
            label: l10n.homeTabMessages,
          ),
          AppBottomNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: l10n.homeTabProfile,
          ),
        ],
      ),
    );
  }
}

/// Placeholder for a tab whose screen is not built yet.
class _ComingSoonTab extends StatelessWidget {
  const _ComingSoonTab({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppPageHeader(title: title),
        Expanded(
          child: AppEmptyState(
            icon: icon,
            title: AppLocalizations.of(context).commonComingSoon,
          ),
        ),
      ],
    );
  }
}
