import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:team_pulse/core/services/update_service.dart';

const _release = {
  'tag_name': 'latest',
  'assets': [
    {
      'name': 'app-release.apk',
      'browser_download_url': 'https://example.test/app-release.apk',
    },
    {
      'name': 'version.json',
      'browser_download_url': 'https://example.test/version.json',
    },
  ],
};

MockClient _client({int build = 42, int status = 200}) => MockClient((request) async {
  if (request.url.path.endsWith('version.json')) {
    return http.Response(jsonEncode({'version': '0.1.0', 'build': build}), 200);
  }
  return http.Response(jsonEncode(_release), status);
});

void main() {
  test('reads the newest build and its APK from the latest release', () async {
    final info = await UpdateService(_client(build: 42)).latest();
    expect(info, isNotNull);
    expect(info!.buildNumber, 42);
    expect(info.version, '0.1.0');
    expect(info.apkUrl, endsWith('app-release.apk'));
  });

  test('a newer build number is an update, the same one is not', () async {
    final info = await UpdateService(_client(build: 42)).latest();
    expect(UpdateService.isNewer(info, 41), isTrue);
    expect(UpdateService.isNewer(info, 42), isFalse);
    expect(UpdateService.isNewer(info, 43), isFalse);
    expect(UpdateService.isNewer(null, 1), isFalse);
  });

  test('a release that cannot be read is no update, not an error', () async {
    final failed = await UpdateService(_client(status: 500)).latest();
    expect(failed, isNull);
    final throwing = await UpdateService(
      MockClient((_) async => throw http.ClientException('offline')),
    ).latest();
    expect(throwing, isNull);
  });
}
