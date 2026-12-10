import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:tasky/app.dart';
import 'package:tasky/data/data.dart';
import 'package:tasky/firebase_options.dart';

/// Which data backend to use: `memory` (default) or `firebase`.
///
/// ```
/// flutter run                                  # in-memory demo data
/// flutter run --dart-define=BACKEND=firebase   # Firebase project
/// ```
const _backend = String.fromEnvironment('BACKEND', defaultValue: 'memory');

/// Application entry point.
///
/// Kept intentionally minimal: delegates theme, routing, state providers, and
/// localization configuration to [TaskyApp]. With the default in-memory
/// backend, [TaskyApp] builds the demo data itself, signed in as the seed
/// user.
Future<void> main() async {
  if (_backend == 'firebase') {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(
      TaskyApp(
        repositories: AppRepositories.firebase(
          firestore: FirebaseFirestore.instance,
          auth: FirebaseAuth.instance,
          // Auth is still in memory: start signed in, like the default.
          signedIn: true,
        ),
      ),
    );
    return;
  }
  runApp(const TaskyApp());
}
