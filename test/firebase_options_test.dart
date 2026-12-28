import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/firebase_options.dart';

/// The Windows target has no app of its own in the Firebase project: the
/// console has no Windows app type, so FlutterFire reuses a web app. This
/// holds that link, so a later edit cannot leave Windows without a config or
/// pointing at a different project.
void main() {
  test('the windows entry is the web app config', () {
    const windows = DefaultFirebaseOptions.windows;
    const web = DefaultFirebaseOptions.web;

    expect(windows.projectId, web.projectId);
    expect(windows.apiKey, web.apiKey);
    expect(windows.appId, web.appId);
    expect(windows.messagingSenderId, web.messagingSenderId);
  });

  test('the windows entry is filled in, not a placeholder', () {
    expect(DefaultFirebaseOptions.windows.appId, isNotEmpty);
    expect(DefaultFirebaseOptions.windows.apiKey, isNotEmpty);
    expect(DefaultFirebaseOptions.windows.projectId, 'teampulse-bde39');
  });

  test('the android app keeps its own config', () {
    expect(
      DefaultFirebaseOptions.android.appId,
      isNot(DefaultFirebaseOptions.web.appId),
    );
    expect(DefaultFirebaseOptions.android.projectId, 'teampulse-bde39');
  });
}
