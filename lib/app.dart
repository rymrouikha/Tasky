import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/connectivity_cubit.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/config/service_locator.dart';
import 'package:tasky/core/router/app_router.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/presentation/screens/phone_screen.dart';
import 'package:tasky/features/auth/presentation/screens/welcome_screen.dart';
import 'package:tasky/features/home/presentation/screens/home_shell.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Root widget of the Tasky application.
///
/// Centralizes app-wide configuration:
/// - Theme tokens from `core/theme/`
/// - The [AppRepositories] container, the global [SettingsCubit] and the
///   [ConnectivityCubit] behind the offline banner
/// - French, English (LTR) and Arabic (RTL) localization from `l10n/`;
///   the locale follows the language saved in the settings.
class TaskyApp extends StatelessWidget {
  /// Creates the root [TaskyApp] widget.
  ///
  /// [locale] forces a locale (widget tests); otherwise the language saved in
  /// the settings applies, or the system locale before one is chosen.
  /// [home] replaces [AppStartScreen] as the first screen (widget tests).
  /// [repositories] replaces the ones registered in `getIt` (widget tests).
  /// When none were registered (no `init_my_app()`), the in-memory data is
  /// used, already signed in.
  /// [connectivityChanges] feeds [ConnectivityCubit]; `main.dart` passes
  /// `Connectivity().onConnectivityChanged`. When null the app is always
  /// online (widget tests, no platform plugin needed).
  const TaskyApp({
    super.key,
    this.locale,
    this.repositories,
    this.home,
    this.connectivityChanges,
  });

  final Locale? locale;
  final AppRepositories? repositories;
  final Widget? home;
  final Stream<List<ConnectivityResult>>? connectivityChanges;

  @override
  Widget build(BuildContext context) {
    final repos = repositories;
    if (repos != null) {
      registerRepositories(repos);
    } else if (!getIt.isRegistered<AppRepositories>()) {
      registerRepositories(AppRepositories.inMemory(signedIn: true));
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(
          create: (context) => SettingsCubit(getIt<AppRepositories>().settings),
        ),
        BlocProvider<ConnectivityCubit>(
          create: (_) => ConnectivityCubit(
            changes: connectivityChanges ?? const Stream.empty(),
          ),
        ),
      ],
      child: BlocBuilder<SettingsCubit, AppSettings>(
        buildWhen: (previous, current) =>
            previous.languageCode != current.languageCode,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: rootNavigatorKey,
          scaffoldMessengerKey: rootMessengerKey,
          locale: locale ?? context.read<SettingsCubit>().locale,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          home: home ?? const AppStartScreen(),
        ),
      ),
    );
  }
}

/// Decides the first screen: welcome (no language yet), phone sign-in (no
/// user) or home. Also the target of "go to the start" after sign-in.
class AppStartScreen extends StatelessWidget {
  const AppStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = getIt<AppRepositories>();
    if (repos.auth.currentUser == null) {
      return repos.settings.current.hasChosenLanguage
          ? const PhoneScreen()
          : const WelcomeScreen();
    }
    return const HomeShell();
  }
}
