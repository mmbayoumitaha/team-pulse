import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../theme/palette.dart';

/// Push plumbing: the Android channel every notification lands in, the runtime
/// permission, and the device token the team's alerts are addressed to.
///
/// Nothing here throws. A denied permission or a phone without Play services
/// must not stop the app from starting.
/// Where a notification asks the app to go: the kind of event the Worker sent
/// and the document it is about.
class PushTap {
  const PushTap(this.kind, this.targetId);

  final String kind;
  final String? targetId;

  /// A tap on a task-shaped event: the kinds whose target is a task.
  static const taskKinds = {'report', 'blocker', 'overdue'};

  factory PushTap.fromMessage(RemoteMessage message) => PushTap(
    (message.data['kind'] ?? '').toString(),
    message.data['targetId']?.toString(),
  );
}

class PushService {
  const PushService._();

  static const channelId = 'teampulse_default';

  /// Android 8+ takes the sound from the channel, so a member who mutes one
  /// event's sound gets that event on a silent channel instead.
  static const silentChannelId = 'teampulse_silent';
  static const _channelName = 'TeamPulse';
  static const _channelDescription =
      'Blockers, overdue tasks and report updates.';

  static final _local = FlutterLocalNotificationsPlugin();
  static final _taps = StreamController<PushTap>.broadcast();
  static final _incoming = StreamController<RemoteMessage>.broadcast();

  /// Messages that arrive while the app is open, for the in-app popup.
  static Stream<RemoteMessage> get incoming => _incoming.stream;

  /// Taps on a notification, including the one that started the app.
  static Stream<PushTap> get taps => _taps.stream;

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
      FirebaseMessaging.onMessageOpenedApp.listen(
        (message) => _taps.add(PushTap.fromMessage(message)),
      );
      final launched = await FirebaseMessaging.instance.getInitialMessage();
      if (launched != null) _taps.add(PushTap.fromMessage(launched));
    } catch (_) {
      // Push is optional; the app works without it.
    }
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    // Whoever is listening decides whether this becomes a popup and whether it
    // makes a sound; the notification below is the fallback.
    if (!_incoming.isClosed) _incoming.add(message);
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
            color: kBrandSage,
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
