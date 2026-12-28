import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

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

  /// Sends one event. Never throws, whatever happens on the way.
  Future<void> notify({required String kind, required String targetId}) async {
    final url = endpoint;
    if (url == null || url.isEmpty) return;
    try {
      final token = await _token();
      if (token == null || token.isEmpty) return;
      final body = jsonEncode({'kind': kind, 'targetId': targetId});
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      final send = post ?? _httpPost;
      await send(
        Uri.parse(url),
        headers,
        body,
      ).timeout(const Duration(seconds: 5));
    } catch (_) {
      // A notification that does not go out must never reach the caller.
    }
  }

  static Future<void> _httpPost(
    Uri url,
    Map<String, String> headers,
    String body,
  ) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(url);
      headers.forEach(request.headers.set);
      request.write(body);
      final response = await request.close();
      await response.drain<void>();
    } finally {
      client.close(force: true);
    }
  }
}
