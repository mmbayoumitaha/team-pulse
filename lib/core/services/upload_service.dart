import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'notify_client.dart';

/// Where a file ends up is not the app's business: this is the one seam.
///
/// The bytes go to the Worker with the member's ID token; the Worker checks
/// the token and does the upload itself, so no storage credential ever ships
/// inside the app. Swapping the provider later means changing the Worker and
/// nothing here.
class UploadService {
  const UploadService({this.endpoint, this.idTokenProvider});

  /// Defaults to the Worker's /upload next to /notify.
  final String? endpoint;
  final Future<String?> Function()? idTokenProvider;

  String get _url {
    final configured = endpoint;
    if (configured != null) return configured;
    const notify = notifyEndpoint;
    return notify.replaceFirst(RegExp(r'/notify$'), '/upload');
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

  /// Uploads one file and returns its address, or null with a reason the
  /// caller can show.
  Future<({String? url, String? error})> uploadFile(
    Uint8List bytes, {
    required String filename,
    required String kind,
  }) async {
    try {
      final token = await _token();
      if (token == null || token.isEmpty) {
        return (url: null, error: 'not_signed_in');
      }
      final request = http.MultipartRequest('POST', Uri.parse(_url))
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['kind'] = kind
        ..files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: filename),
        );
      final streamed = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final body = await streamed.stream.bytesToString();
      if (streamed.statusCode != 200) {
        return (url: null, error: _reason(body, streamed.statusCode));
      }
      final url = _urlFrom(body);
      return (url: url, error: url == null ? 'no_url' : null);
    } catch (e) {
      return (url: null, error: '$e');
    }
  }

  static String _reason(String body, int status) {
    final match = RegExp(r'"error"\s*:\s*"([^"]+)"').firstMatch(body);
    return match == null ? 'failed ($status)' : '${match.group(1)} ($status)';
  }

  static String? _urlFrom(String body) {
    final match = RegExp(r'"url"\s*:\s*"([^"]+)"').firstMatch(body);
    return match?.group(1);
  }
}
