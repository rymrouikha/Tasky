import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:tasky/features/tasks/screens/task_details_launcher.dart';
import 'package:tasky/firebase_options.dart';

/// Lets the push code show a snackbar and open screens without a
/// BuildContext. Both are given to the MaterialApp in app.dart.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> rootMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Runs in its own isolate when a message arrives while the app is closed.
/// Must be a top-level function. The system tray already shows messages that
/// carry a title and body, so there is nothing else to do here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Push notifications (FCM), step 1: the device can receive them.
/// Step 2 (saving the token per user) comes next. 
/// It depends on Feriel's login, so it can wait.
class PushService {
  PushService._();

  static final PushService instance = PushService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// This device's FCM token (null until known). Step 2 will save it per user.
  final ValueNotifier<String?> token = ValueNotifier<String?>(null);

  Future<void> init() async {
    try {
      final settings = await _messaging.requestPermission();
      debugPrint('FCM permission: ${settings.authorizationStatus}');

      token.value = await _messaging.getToken();
      debugPrint('FCM token: ${token.value}');
      _messaging.onTokenRefresh.listen((value) {
        token.value = value;
        debugPrint('FCM token refreshed: $value');
      });

      // App open: Android shows nothing by itself, so show a snackbar.
      FirebaseMessaging.onMessage.listen(_showInApp);
      // App in the background and the user taps the notification.
      FirebaseMessaging.onMessageOpenedApp.listen(_open);
      // App was closed and the notification started it.
      final first = await _messaging.getInitialMessage();
      if (first != null) _open(first);
    } on Exception catch (e) {
      // No Google Play services (some emulators): the app must still run.
      debugPrint('FCM unavailable: $e');
    }
  }

  void _showInApp(RemoteMessage message) {
    final notification = message.notification;
    final text = [
      notification?.title,
      notification?.body,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' - ');
    if (text.isEmpty) return;
    rootMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
  }

  /// A message with a `taskId` in its data opens that task.
  void _open(RemoteMessage message) {
    final taskId = message.data['taskId'];
    final navigator = rootNavigatorKey.currentState;
    if (taskId is! String || taskId.isEmpty || navigator == null) return;
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => buildTaskDetailsScreen(taskId)),
    );
  }
}