import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/connectivity_cubit.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/widgets/app_widgets.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/home/presentation/screens/client_home_screen.dart';
import 'package:tasky/features/home/presentation/screens/provider_home_screen.dart';
import 'package:tasky/features/messages/presentation/screens/messages_screen.dart';
import 'package:tasky/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:tasky/features/profile/presentation/screens/my_profile_screen.dart';
import 'package:tasky/features/profile/presentation/screens/settings_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/browse_tasks_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/my_tasks_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// The signed-in app: bottom bar with Accueil, Mes Missions, Messages and
/// Profil.
///
/// - Accueil shows H1 (client) or H2 (provider) depending on the mode saved
///   in [SettingsCubit]; the switch in the header changes it.
/// - Mes Missions (T6) and Messages (M1) are the real screens.
/// - Profil is P1; its gear opens P5, whose "blocked users" row opens P6.
///
/// A tab is built the first time it is opened and then kept alive, so its
/// scroll position and data survive tab switches.
///
/// While [ConnectivityCubit] says the device is offline, an
/// [AppOfflineBanner] sits above every tab.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialTab = HomeTab.home});

  final HomeTab initialTab;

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

  /// The bell on H1 / H2: H5.
  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
    );
  }

  /// H2 "Parcourir les tâches": H3.
  void _openBrowseTasks() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const BrowseTasksScreen()));
  }

  void _open(HomeTab tab) => setState(() {
    _tab = tab;
    _opened.add(tab);
  });

  Widget _build(HomeTab tab) {
    if (!_opened.contains(tab)) return const SizedBox.shrink();
    return switch (tab) {
      HomeTab.home => BlocBuilder<SettingsCubit, AppSettings>(
        buildWhen: (p, c) => p.mode != c.mode,
        builder: (context, settings) => settings.mode == AppMode.client
            ? ClientHomeScreen(
                key: const ValueKey(AppMode.client),
                onOpenMyTasks: () => _open(HomeTab.myTasks),
                onOpenProfile: () => _open(HomeTab.profile),
                onOpenNotifications: _openNotifications,
              )
            : ProviderHomeScreen(
                key: const ValueKey(AppMode.provider),
                onOpenMyTasks: () => _open(HomeTab.myTasks),
                onOpenProfile: () => _open(HomeTab.profile),
                onBrowseTasks: _openBrowseTasks,
                onOpenNotifications: _openNotifications,
              ),
      ),
      HomeTab.myTasks => const MyTasksScreen(),
      HomeTab.messages => const MessagesScreen(),
      HomeTab.profile => MyProfileScreen(onOpenSettings: _openSettings),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: _tab == HomeTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tab != HomeTab.home) _open(HomeTab.home);
      },
      child: Scaffold(
        body: BlocBuilder<ConnectivityCubit, bool>(
          builder: (context, online) => Column(
            children: [
              AppOfflineBanner(
                isOffline: !online,
                message: l10n.commonOfflineBanner,
              ),
              Expanded(
                // The banner already covers the status bar while offline.
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: !online,
                  child: IndexedStack(
                    index: _tab.index,
                    children: [for (final tab in HomeTab.values) _build(tab)],
                  ),
                ),
              ),
            ],
          ),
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
      ),
    );
  }
}
