import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import 'notify_client.dart';

/// One answer from the Worker.
class WorkerReply {
  const WorkerReply(this.status, this.body);

  final int status;
  final String body;

  bool get ok => status >= 200 && status < 300;

  /// The Worker's error code, when it sent one.
  String get error {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } catch (_) {}
    return '';
  }

  String get email {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['email'] is String) {
        return decoded['email'] as String;
      }
    } catch (_) {}
    return '';
  }
}

typedef WorkerSend = Future<WorkerReply> Function(
  Uri url,
  Map<String, String> headers,
  String body,
);

/// Calls the Worker's account endpoints.
///
/// The app never creates an Auth account, never changes a password and never
/// deletes one: the Worker holds the Admin credentials and does it, after
/// checking the caller's ID token and role.
class WorkerApi {
  const WorkerApi({this.baseUrl, this.idTokenProvider, this.send});

  /// The Worker's base URL. Built from the same build flag the notifier uses,
  /// with `/notify` trimmed off when it is there.
  final String? baseUrl;
  final Future<String?> Function()? idTokenProvider;
  final WorkerSend? send;

  static String get defaultBase {
    const notify = notifyEndpoint;
    if (notify.endsWith('/notify')) {
      return notify.substring(0, notify.length - '/notify'.length);
    }
    return notify;
  }

  Future<String?> _token() async {
    final provided = idTokenProvider;
    if (provided != null) return provided();
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken();
    } catch (_) {
      return null;
    }
  }

  Future<WorkerReply?> _call(String path, Map<String, dynamic> payload) async {
    final base = baseUrl ?? defaultBase;
    if (base.isEmpty) return null;
    try {
      final token = await _token();
      if (token == null || token.isEmpty) return null;
      final send_ =
          send ??
          (Uri url, Map<String, String> headers, String body) async {
            final client = HttpClient();
            try {
              final request = await client.postUrl(url);
              headers.forEach(request.headers.set);
              request.write(body);
              final response = await request.close();
              final text = await response.transform(utf8.decoder).join();
              return WorkerReply(response.statusCode, text);
            } finally {
              client.close(force: true);
            }
          };
      return await send_(Uri.parse('$base$path'), {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      }, jsonEncode(payload)).timeout(const Duration(seconds: 15));
    } catch (_) {
      return null;
    }
  }

  /// Creates the member's account and document. Returns the derived email, or
  /// null with a reason the screen can show.
  Future<({String? email, String error})> addMember({
    required String name,
    required String pin,
    required String role,
    required String subTeam,
  }) async {
    final reply = await _call('/members', {
      'name': name,
      'pin': pin,
      'role': role,
      'subTeam': subTeam,
    });
    if (reply == null) return (email: null, error: 'unreachable');
    if (!reply.ok) return (email: null, error: reply.error);
    return (email: reply.email, error: '');
  }

  /// Sets a new temporary PIN for a member and re-raises the change flag.
  Future<String> resetPin({required String email, required String pin}) async {
    final reply = await _call('/members/pin', {'email': email, 'pin': pin});
    if (reply == null) return 'unreachable';
    return reply.ok ? '' : reply.error;
  }

  /// Removes the member and the account behind them.
  Future<String> removeMember({required String email}) async {
    final reply = await _call('/members/delete', {'email': email});
    if (reply == null) return 'unreachable';
    return reply.ok ? '' : reply.error;
  }

  /// Changes the signed-in member's own PIN and clears the flag.
  Future<String> changePin({required String pin}) async {
    final reply = await _call('/pin', {'pin': pin});
    if (reply == null) return 'unreachable';
    return reply.ok ? '' : reply.error;
  }
}
