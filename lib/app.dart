import 'package:flutter/material.dart';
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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // TODO(theme): Replace with TaskyTheme.light from core/theme/.
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1E3A8A),
      ),
      // TODO(router): Switch to MaterialApp.router(routerConfig: ...) from core/router/.
      home: const _BootstrapScreen(),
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
