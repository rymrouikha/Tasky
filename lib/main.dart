import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/core/config/init_my_app.dart';
import 'package:tasky/core/services/push_service.dart';
import 'package:tasky/core/config/env.dart';

/// Application entry point.
///
/// Everything that must be ready before the first screen (local database,
/// Firebase, Supabase, repositories) happens in [init_my_app]; this only
/// starts the widget tree. Theme, routing, state providers and localization
/// are configured by [TaskyApp].
///
/// ```
/// flutter run              # in-memory demo data
/// .\run.ps1                # Supabase, values from supabase.env.json
/// ```
Future<void> main() async {
  await init_my_app();

  runApp(TaskyApp(connectivityChanges: Connectivity().onConnectivityChanged));

  // Asks for the notification permission once the first screen is showing.
  debugPrint('push: enabled=$pushEnabled backend=${Env.backend}');
  if (pushEnabled) unawaited(PushService.instance.init());
}
