import 'package:flutter/material.dart';
import 'package:tasky/app.dart';

/// Application entry point.
///
/// Kept intentionally minimal: delegates theme, routing, state providers, and
/// localization configuration to [TaskyApp].
void main() {
  runApp(const TaskyApp());
}
