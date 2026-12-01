import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/features/home/screens/find_provider_screen.dart';

/// Opens H4 directly, signed in as the seed user "Yacine Benali".
///
///   flutter run -t lib/dev/find_provider_main.dart
///
/// The seed has 7 providers besides Yacine, so the list shows 2 pages.
/// Try the search ("Hadj", "Figma"), the Catégorie / Ville / Badge chips and
/// "Note 4+". A card opens the public profile (P2).
void main() {
  runApp(const TaskyApp(home: FindProviderScreen()));
}
