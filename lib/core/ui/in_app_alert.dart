import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config_model.dart';
import '../services/push_service.dart';
import '../theme/tokens.dart';
import 'bidi_text.dart';

/// Shows an alert inside the app while it is open.
///
/// The member's settings decide both halves: a popup for the event kinds they
/// kept popups for, and a sound for the kinds they kept sounds for. The device
/// notification still arrives separately; this is what stops a blocker from
/// being a silent line in a list while somebody is looking at the app.
class InAppAlertHost extends StatefulWidget {
  const InAppAlertHost({
    super.key,
    required this.prefs,
    required this.child,
    this.stream,
  });

  final UserNotificationPrefs prefs;
  final Widget child;

  /// Overridden in tests; the app listens to the push service.
  final Stream<RemoteMessage>? stream;

  @override
  State<InAppAlertHost> createState() => _InAppAlertHostState();
}

class _InAppAlertHostState extends State<InAppAlertHost> {
  StreamSubscription<RemoteMessage>? _sub;
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    _sub = (widget.stream ?? PushService.incoming).listen(_onMessage);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _onMessage(RemoteMessage message) async {
    final kind = (message.data['kind'] ?? '').toString();
    final prefs = widget.prefs;
    if (NotificationChannelPref.soundFor(prefs, kind)) {
      // The platform's own alert tone: no asset to ship and no audio package.
      // A platform without one (a test binding, a muted device) must not stop
      // the popup that follows.
      // Not awaited: a platform that never answers must not hold the popup.
      unawaited(
        SystemSound.play(SystemSoundType.alert).catchError((Object _) {}),
      );
    }
    if (!NotificationChannelPref.popupFor(prefs, kind)) return;
    final notification = message.notification;
    final title =
        notification?.title ?? (message.data['title'] ?? '').toString();
    final body = notification?.body ?? (message.data['body'] ?? '').toString();
    if (title.isEmpty && body.isEmpty) return;
    if (!mounted || _showing) return;
    _showing = true;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: BidiText(title, style: TypeScale.title),
        content: BidiText(
          body,
          style: TypeScale.bodySmall.copyWith(color: context.colors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
    _showing = false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
