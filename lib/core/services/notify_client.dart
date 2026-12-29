import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// The Worker URL. It is fixed here so a plain `flutter build apk` still
/// notifies: the address is public and not a secret, and a build that quietly
/// lost its notifications would be far worse than one with the URL written
/// down. `--dart-define=NOTIFY_ENDPOINT=...` still overrides it, for a
/// different deployment or a local Worker.
const _configuredNotifyEndpoint = String.fromEnvironment('NOTIFY_ENDPOINT');

const defaultNotifyEndpoint =
    'https://teampulse-notify.mmbayoumitaha.workers.dev/notify';

const notifyEndpoint = _configuredNotifyEndpoint == ''
    ? defaultNotifyEndpoint
    : _configuredNotifyEndpoint;

/// The app's notifier, or one that does nothing when the endpoint is missing.
NotifyClient defaultNotifyClient() =>
    const NotifyClient(endpoint: notifyEndpoint);

/// Posts one notification event to the Worker and forgets about it.
typedef NotifyPost = Future<void> Function(
  Uri url,
  Map<String, String> headers,
  String body,
);

/// Asks the notification Worker to tell the right people about something.
///
/// The app never decides who hears about a change or what the message says: it
/// sends the event and the Worker works both out from Firestore. Every call is
/// fire and forget, so a slow or missing Worker can never block or fail the
/// write that triggered it. Anything that goes wrong here is swallowed; the
/// Worker's daily sweep picks up what a missed call left behind.
class NotifyClient {
  const NotifyClient({this.endpoint, this.idTokenProvider, this.post});

  /// The deployed Worker URL, passed at build time with
  /// `--dart-define=NOTIFY_ENDPOINT=https://<worker>/notify`. When it is
  /// missing, [notify] does nothing at all.
  final String? endpoint;

  /// Reads the member's Firebase ID token; overridden in tests.
  final Future<String?> Function()? idTokenProvider;

  /// Delivers the request; overridden in tests.
  final NotifyPost? post;

  static const reportSubmitted = 'report';
  static const blockerRaised = 'blocker';
  static const reviewDecided = 'review';

  Future<String?> _token() async {
    final provided = idTokenProvider;
    if (provided != null) return provided();
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken();
    } catch (_) {
      return null;
    }
  }

  /// Sends one event. Never throws, whatever happens on the way, and says
  /// whether it got through so the caller can record a failure instead of
  /// letting it look like nothing happened.
  Future<bool> notify({
    required String kind,
    required String targetId,
  }) async {
    final url = endpoint;
    if (url == null || url.isEmpty) return false;
    try {
      final token = await _token();
      if (token == null || token.isEmpty) return false;
      final body = jsonEncode({'kind': kind, 'targetId': targetId});
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      final send = post ?? _httpPost;
      // The Worker resolves the audience and calls FCM, which took four to
      // seven seconds on a cold start. At five the app was cutting the request
      // off before it could answer, so the push never went out and nothing
      // said why. It is fire and forget: waiting longer costs the screen
      // nothing.
      await send(
        Uri.parse(url),
        headers,
        body,
      ).timeout(const Duration(seconds: 20));
      return true;
    } catch (e) {
      // A notification that does not go out must never reach the caller. It
      // does not vanish either: the caller records it where a person can see
      // it, which is why this returns false rather than nothing.
      if (kDebugMode) debugPrint('notify failed: $e');
      return false;
    }
  }

  /// The same send, but it hands back what the Worker said: how many devices
  /// it reached, or why it refused. A person checking their own device needs
  /// the reason on screen, not only in Firestore.
  Future<({bool ok, int sent, String detail})> sendAndExplain({
    required String kind,
    required String targetId,
  }) async {
    final url = endpoint;
    if (url == null || url.isEmpty) {
      return (ok: false, sent: 0, detail: 'no endpoint');
    }
    try {
      final token = await _token();
      if (token == null || token.isEmpty) {
        return (ok: false, sent: 0, detail: 'not signed in');
      }
      final response = await http
          .post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'kind': kind, 'targetId': targetId}),
          )
          .timeout(const Duration(seconds: 20));
      final body = jsonDecode(response.body.isEmpty ? '{}' : response.body);
      if (response.statusCode != 200) {
        final error = body is Map ? (body['error'] ?? 'failed') : 'failed';
        return (ok: false, sent: 0, detail: '$error (${response.statusCode})');
      }
      final sent = body is Map && body['sent'] is int ? body['sent'] as int : 0;
      return (ok: true, sent: sent, detail: 'sent');
    } catch (e) {
      return (ok: false, sent: 0, detail: '$e');
    }
  }

  /// package:http, because dart:io's HttpClient does not exist in a browser
  /// and every notification sent from the web build died on construction.
  static Future<void> _httpPost(
    Uri url,
    Map<String, String> headers,
    String body,
  ) async {
    await http.post(url, headers: headers, body: body);
  }
}
