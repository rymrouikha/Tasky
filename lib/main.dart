import 'package:flutter/material.dart';
import 'package:tasky/app.dart';

/// Application entry point.
///
/// Kept intentionally minimal: delegates theme, routing, state providers, and
/// localization configuration to [TaskyApp].
/// 
/// Run with `--dart-define=SIGNED_OUT=true` to start at the welcome screen.
const _signedOut = bool.fromEnvironment('SIGNED_OUT');
void main() {
  runApp(const TaskyApp());
}
