import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

/// Application entry point.
///
/// Kept intentionally minimal: delegates theme, routing, state providers, and
/// localization configuration to [TaskyApp].
/// 
/// Run with `--dart-define=SIGNED_OUT=true` to start at the welcome screen.
const _signedOut = bool.fromEnvironment('SIGNED_OUT');
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const TaskyApp());
}
