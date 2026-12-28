// Firebase options for the TeamPulse project (teampulse-bde39).
// The Android and web apps are registered. Register the other platforms in the
// Firebase console and run `flutterfire configure` to add them here.
//
// Windows: the desktop target exists in `windows/`, but the Windows app is not
// registered in the Firebase project yet, so there is no app id or API key for
// it. Register it, or run `flutterfire configure --platforms=windows`, then
// fill in [windows] below. Until then the app stops with a message that says
// exactly that, instead of failing somewhere inside Firebase.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        if (windows.appId.isEmpty || windows.apiKey.isEmpty) {
          throw UnsupportedError(
            'The Windows app is not registered in the Firebase project yet. '
            'Register it in the Firebase console, or run '
            '`flutterfire configure --platforms=windows`, then paste the '
            'generated values into DefaultFirebaseOptions.windows.',
          );
        }
        return windows;
      default:
        throw UnsupportedError(
          'Firebase is not configured for ${defaultTargetPlatform.name}. '
          'Register the platform in the Firebase console and run '
          '`flutterfire configure`.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDGZpLbC1XetoUpXEYUl0t4uHG97n-FKcU',
    appId: '1:149696955641:android:ed9aa390da5cf23fbb0e28',
    messagingSenderId: '149696955641',
    projectId: 'teampulse-bde39',
    storageBucket: 'teampulse-bde39.firebasestorage.app',
  );

  /// Filled in once the Windows app is registered in the project.
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: '',
    appId: '',
    messagingSenderId: '149696955641',
    projectId: 'teampulse-bde39',
    storageBucket: 'teampulse-bde39.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCl4NNDZ11DNc6Z3cQj9VWSEgH_trsIikQ',
    appId: '1:149696955641:web:ed4f17289d45eb39bb0e28',
    messagingSenderId: '149696955641',
    projectId: 'teampulse-bde39',
    authDomain: 'teampulse-bde39.firebaseapp.com',
    storageBucket: 'teampulse-bde39.firebasestorage.app',
  );
}
