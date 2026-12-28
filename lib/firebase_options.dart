// Firebase options for the TeamPulse project (teampulse-bde39).
// The Android and web apps are registered. Register the other platforms in the
// Firebase console and run `flutterfire configure` to add them here.
//
// Windows: the Firebase console has no Windows app type. FlutterFire's CLI
// reuses a web app for a Windows target, so [windows] is the web app's config.
// Firebase documents Windows support as for local development, not production.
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

  // Hand-maintained: the Firebase console has no Windows app type, so this is
  // the project's web app config copied by hand, which is what `flutterfire
  // configure` would write for a Windows target. A later `flutterfire
  // configure` run may overwrite this block - if it does, check that the appId
  // is still the web app's and put the comment back.
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCl4NNDZ11DNc6Z3cQj9VWSEgH_trsIikQ',
    appId: '1:149696955641:web:ed4f17289d45eb39bb0e28',
    messagingSenderId: '149696955641',
    projectId: 'teampulse-bde39',
    authDomain: 'teampulse-bde39.firebaseapp.com',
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
