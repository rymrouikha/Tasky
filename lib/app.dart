import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/connectivity_cubit.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/screens/phone_screen.dart';
import 'package:tasky/features/auth/screens/welcome_screen.dart';
import 'package:tasky/features/home/screens/home_shell.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/services/push_service.dart';

/// Root widget of the Tasky application.
///
/// Centralizes app-wide configuration:
/// - Theme tokens from `core/theme/`
/// - The [AppRepositories] container, the global [SettingsCubit] and the
///   [ConnectivityCubit] behind the offline banner
/// - French (`fr`, LTR) and Arabic (`ar`, RTL) localization from `l10n/`;
///   the locale follows the language saved in the settings.
class TaskyApp extends StatelessWidget {
  /// Creates the root [TaskyApp] widget.
  ///
  /// [locale] forces a locale (widget tests); otherwise the language saved in
  /// the settings applies, or the system locale before one is chosen.
  /// [home] replaces [AppStartScreen] as the first screen (widget tests).
  /// [repositories] replaces the default in-memory data, already signed in
  /// (pass `AppRepositories.inMemory()` to start at the welcome screen).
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
    final app = MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>(
          create: (context) =>
              SettingsCubit(context.read<AppRepositories>().settings),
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

    final repos = repositories;
    return repos == null
        ? RepositoryProvider<AppRepositories>(
            create: (_) => AppRepositories.inMemory(signedIn: true),
            child: app,
          )
        : RepositoryProvider<AppRepositories>.value(value: repos, child: app);
  }
}

/// Decides the first screen: welcome (no language yet), phone sign-in (no
/// user) or home. Also the target of "go to the start" after sign-in.
class AppStartScreen extends StatelessWidget {
  const AppStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repos = context.read<AppRepositories>();
    if (repos.auth.currentUser == null) {
      return repos.settings.current.hasChosenLanguage
          ? const PhoneScreen()
          : const WelcomeScreen();
    }
    return const HomeShell();
  }
}
