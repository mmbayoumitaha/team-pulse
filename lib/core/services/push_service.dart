import 'dart:ui' show Color;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Push plumbing: the Android channel every notification lands in, the runtime
/// permission, and the device token the team's alerts are addressed to.
///
/// Nothing here throws. A denied permission or a phone without Play services
/// must not stop the app from starting.
class PushService {
  const PushService._();

  static const channelId = 'teampulse_default';
  static const _channelName = 'TeamPulse';
  static const _channelDescription =
      'Blockers, overdue tasks and report updates.';

  static final _local = FlutterLocalNotificationsPlugin();

  /// Called once at startup, after Firebase.
  static Future<void> init() async {
    try {
      await _local.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
      );
      final android = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
      await android?.requestNotificationsPermission();
      await FirebaseMessaging.instance.requestPermission();
      // A message that arrives while the app is in the foreground does not
      // draw a notification by itself; it is shown through the same channel
      // so the member sees it wherever they are.
      FirebaseMessaging.onMessage.listen(_showForeground);
    } catch (_) {
      // Push is optional; the app works without it.
    }
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    try {
      final notification = message.notification;
      if (notification == null) return;
      await _local.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_notification',
            color: Color(0xFF4F7A5C),
          ),
        ),
      );
    } catch (_) {
      // Showing it is a courtesy; never let it break the app.
    }
  }

  /// The device token, or null when messaging is unavailable.
  ///
  /// getToken is deprecated in favour of register(), but register() hands back
  /// a Firebase Installation ID instead of an FCM token and needs a console
  /// toggle; the team's alerts are addressed by token, so this stays until the
  /// sending side moves too.
  static Future<String?> token() async {
    try {
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }
}
