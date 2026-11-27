import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFFF630F); // orange
  static const Color accent = Color(0xFF00D8FF); // cyan
  static const Color yellow = Color(0xFFFFC300);

  static const Color ink = Color(0xFF0F172A);
  static const Color background = Color(0xFFF5F8FA);
  static const Color surface = Color(0xFFFFFFFF);

  // Tints and shades from the Figma variables (primary-50/700, accent-50/700).
  static const Color primary50 = Color(0xFFFFF0E6);
  static const Color primary700 = Color(0xFFC44400);
  static const Color accent50 = Color(0xFFE0FAFF);
  static const Color accent700 = Color(0xFF007A94);

  // Text greys (Figma ink-500 / ink-600).
  static const Color ink500 = Color(0xFF64748B);
  static const Color ink600 = Color(0xFF475569);

  // Borders and muted surfaces (Figma line / line-strong).
  static const Color line = Color(0xFFE2E8F0);
  static const Color lineStrong = Color(0xFFCBD5E1);
  static const Color surfaceMuted = Color(0xFFF1F5F9);

  // Success (ID verified badge, online dot, completed status).
  static const Color success = Color(0xFF15803D);
  static const Color success50 = Color(0xFFE8F7EE);
}
