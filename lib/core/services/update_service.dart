import 'dart:convert';

import 'package:http/http.dart' as http;

/// A build of the app that can be installed over the one running now.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.apkUrl,
  });

  final String version;
  final int buildNumber;
  final String apkUrl;
}

/// What the phone should know about newer builds.
///
/// The team installs the APK by hand - there is no store here - so "the newest
/// build" is the asset on the repository's permanent `latest` release. Each
/// release also carries a small version.json, written by the release workflow,
/// because the APK's own version cannot be read from the outside.
class UpdateService {
  const UpdateService([this._client]);

  final http.Client? _client;

  static const _release =
      'https://api.github.com/repos/mmbayoumitaha/team-pulse/releases/tags/latest';

  /// The newest published build, or null when it cannot be read. A check that
  /// fails is not an error the person needs to see: the app they have works.
  Future<UpdateInfo?> latest() async {
    final client = _client ?? http.Client();
    try {
      final response = await client.get(
        Uri.parse(_release),
        headers: const {'Accept': 'application/vnd.github+json'},
      );
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body);
      if (body is! Map<String, dynamic>) return null;
      final assets = body['assets'];
      if (assets is! List) return null;
      String? versionJson;
      String? apk;
      for (final asset in assets) {
        if (asset is! Map<String, dynamic>) continue;
        final name = asset['name'];
        final url = asset['browser_download_url'];
        if (name is! String || url is! String) continue;
        if (name == 'version.json') versionJson = url;
        if (name.endsWith('.apk')) apk = url;
      }
      if (versionJson == null || apk == null) return null;
      final meta = await client.get(Uri.parse(versionJson));
      if (meta.statusCode != 200) return null;
      final data = jsonDecode(meta.body);
      if (data is! Map<String, dynamic>) return null;
      final version = data['version'];
      final build = data['build'];
      final buildNumber = build is int ? build : int.tryParse('$build');
      if (version is! String || buildNumber == null) return null;
      return UpdateInfo(version: version, buildNumber: buildNumber, apkUrl: apk);
    } catch (_) {
      return null;
    } finally {
      if (_client == null) client.close();
    }
  }

  /// Whether [latest] is newer than the build running now. A build number is
  /// the only thing that decides: it climbs with every release, and the same
  /// number means the same build.
  static bool isNewer(UpdateInfo? latest, int runningBuild) =>
      latest != null && latest.buildNumber > runningBuild;
}
