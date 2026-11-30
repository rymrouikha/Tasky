import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';

/// Runs the app signed out, with no language chosen, so it starts at A1.
///
///   flutter run -t lib/dev/onboarding_main.dart
///
/// Any 6-digit code works on A3 except 000000 (wrong-code state).
/// Number 555 12 34 56 is the existing seed user (goes straight home);
/// any other number creates a new account (A4 -> A5 -> A6).
void main() {
  runApp(TaskyApp(repositories: AppRepositories.inMemory()));
}
