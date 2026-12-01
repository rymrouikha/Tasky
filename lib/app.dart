import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/bloc/settings_cubit.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/features/auth/screens/phone_screen.dart';
import 'package:tasky/features/auth/screens/welcome_screen.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Root widget of the Tasky application.
///
/// Centralizes app-wide configuration:
/// - Theme tokens from `core/theme/`
/// - The [AppRepositories] container and the global [SettingsCubit]
/// - French (`fr`, LTR) and Arabic (`ar`, RTL) localization from `l10n/`;
///   the locale follows the language saved in the settings.
class TaskyApp extends StatelessWidget {
  /// Creates the root [TaskyApp] widget.
  ///
  /// [locale] forces a locale (widget tests); otherwise the language saved in
  /// the settings applies, or the system locale before one is chosen.
  /// [repositories] replaces the default in-memory data, already signed in
  /// (pass `AppRepositories.inMemory()` to start at the welcome screen).
  /// [home] replaces [AppStartScreen] as the first screen (dev launchers in
  /// `lib/dev/`, widget tests).
  const TaskyApp({super.key, this.locale, this.repositories, this.home});

  final Locale? locale;
  final AppRepositories? repositories;
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    final app = BlocProvider<SettingsCubit>(
      create: (context) =>
          SettingsCubit(context.read<AppRepositories>().settings),
      child: BlocBuilder<SettingsCubit, AppSettings>(
        buildWhen: (previous, current) =>
            previous.languageCode != current.languageCode,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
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
    return const _HomePlaceholder();
  }
}

/// Temporary home until the H1/H2 screens are wired.
class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.appTagline,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
