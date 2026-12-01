import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/features/profile/screens/my_profile_screen.dart';

/// Opens P1 directly, signed in as the seed user "Yacine Benali".
///
///   flutter run -t lib/dev/profile_main.dart
///
/// From P1: "Modifier le profil" (P3), "Faire vérifier mon profil" (P4; the
/// seed user has a verified student badge and a rejected ID badge), and a
/// tap on a reviewer opens their public profile (P2).
void main() {
  runApp(const TaskyApp(home: MyProfileScreen()));
}
