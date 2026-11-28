import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/theme/app_theme.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/l10n/app_localizations.dart';

/// Root widget of the Tasky application.
///
/// Centralizes app-wide configuration:
/// - Theme tokens from `core/theme/`
/// - Declarative `go_router` navigation from `core/router/`
/// - State providers (`provider`) across features
/// - French (`fr`, LTR) and Arabic (`ar`, RTL) localization from `l10n/`
class TaskyApp extends StatelessWidget {
  /// Creates the root [TaskyApp] widget.
  ///
  /// An optional [locale] override can be provided by the user's language
  /// setting or widget tests; otherwise the system/preferred locale applies.
  const TaskyApp({super.key, this.locale});

  /// Active locale override (`fr` or `ar`), or `null` to follow system locale.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AppRepositories>(
      create: (_) => AppRepositories.inMemory(signedIn: true),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.lightTheme,
        home: const _BootstrapScreen(),
      ),
    );
  }
}

/// Temporary bootstrap view displayed until feature routes (auth/home) are wired.
class _BootstrapScreen extends StatelessWidget {
  const _BootstrapScreen();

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
