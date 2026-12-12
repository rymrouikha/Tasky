import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tasky/core/router/app_router.dart';
import 'package:tasky/features/applications/presentation/screens/applications_screen.dart';
import 'package:tasky/features/messages/presentation/screens/chat_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/rate_screen.dart';
import 'package:tasky/features/tasks/presentation/screens/task_details_launcher.dart';
import 'package:tasky/firebase_options.dart';

/// Runs in its own isolate when a message arrives while the app is closed.
/// Must be a top-level function. The system tray already shows messages that
/// carry a title and body, so there is nothing else to do here.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Push notifications (FCM): receive them, and register this device's token
/// for the signed-in user so the backend can send to it.
class PushService {
  PushService._();

  static final PushService instance = PushService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  SupabaseClient? _client;
  bool _localReady = false;

  /// Every device joins this topic, so a message can be sent to all users
  /// at once (Firebase console -> Messaging -> topic) without their tokens.
  static const String topicAll = 'tasky_all';

  /// This device's FCM token (null until known).
  final ValueNotifier<String?> token = ValueNotifier<String?>(null);

  Future<void> init() async {
    try {
      await _initLocalNotifications();

      final settings = await _messaging.requestPermission();
      debugPrint('FCM permission: ${settings.authorizationStatus}');

      token.value = await _messaging.getToken();
      debugPrint('FCM token: ${token.value}');
      _messaging.onTokenRefresh.listen((value) {
        token.value = value;
        debugPrint('FCM token refreshed: $value');
      });

      // App open: Android shows nothing by itself, so show a local banner.
      FirebaseMessaging.onMessage.listen((message) {
        unawaited(_showInApp(message));
      });
      // App in the background and the user taps the notification.
      FirebaseMessaging.onMessageOpenedApp.listen(_open);
      // App was closed and the notification started it.
      final first = await _messaging.getInitialMessage();
      if (first != null) _open(first);

      await _subscribeToTopics();
    } on Exception catch (e) {
      // No Google Play services (some emulators): the app must still run.
      debugPrint('FCM unavailable: $e');
    }
  }

  /// Saves the token for the signed-in Supabase user: now, whenever the
  /// token changes, and whenever somebody signs in.
  void attachSupabase(SupabaseClient client) {
    _client = client;
    token.addListener(_register);
    client.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.signedIn) _register();
    });
    _register();
  }

  /// Call BEFORE `auth.signOut()`: after it the request is no longer
  /// authenticated and the token could not be removed.
  Future<void> unregister() async {
    final client = _client;
    final value = token.value;
    if (client == null || value == null) return;
    try {
      await client.rpc('unregister_device_token', params: {'p_token': value});
    } on Exception catch (e) {
      debugPrint('FCM unregister failed: $e');
    }
  }

  Future<void> _register() async {
    final client = _client;
    final value = token.value;
    if (client == null || value == null) return;
    if (client.auth.currentSession == null) return; // Not signed in yet.
    try {
      await client.rpc('register_device_token', params: {'p_token': value});
    } on Exception catch (e) {
      debugPrint('FCM register failed: $e');
    }
  }

  /// Joins the topics of this app. Kept apart so that a failure (offline at
  /// start-up) never stops the message listeners from working.
  Future<void> _subscribeToTopics() async {
    try {
      await _messaging.subscribeToTopic(topicAll);
    } on Exception catch (e) {
      debugPrint('FCM topic subscription failed: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _local.initialize(settings: settings);

    const channel = AndroidNotificationChannel(
      'tasky_messages',
      'Tasky',
      description: 'Tasky task and message notifications',
      importance: Importance.high,
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    _localReady = true;
  }

  Future<void> _showInApp(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? 'Tasky';
    final body = notification?.body ?? '';
    final text = [title, body].where((s) => s.isNotEmpty).join(' - ');
    if (text.isEmpty) return;

    if (_localReady) {
      try {
        await _local.show(
          id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
          title: title,
          body: body.isEmpty ? text : body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'tasky_messages',
              'Tasky',
              channelDescription: 'Tasky task and message notifications',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          payload: message.data['taskId'] as String?,
        );
        return;
      } on Exception catch (e) {
        debugPrint('Local notification failed: $e');
      }
    }

    // Fallback for a platform where the local plugin is unavailable.
    rootMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Opens the screen the notification is about, like a row of H5:
  /// applications (T4), the chat (M2), the rating screen (T7) or the task
  /// itself (T1) for every other event.
  void _open(RemoteMessage message) {
    final taskId = message.data['taskId'];
    final navigator = rootNavigatorKey.currentState;
    if (taskId is! String || taskId.isEmpty || navigator == null) return;

    final screen = switch (message.data['type']) {
      'newApplication' ||
      'unansweredApplications' => ApplicationsScreen(taskId: taskId),
      'applicationAccepted' ||
      'directRequestAccepted' => ChatScreen(taskId: taskId),
      'reviewReminder' => RateScreen(taskId: taskId),
      _ => buildTaskDetailsScreen(taskId),
    };
    navigator.push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}
