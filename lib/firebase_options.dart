// Firebase options for the TeamPulse project (teampulse-bde39).
// Only the Android app is registered today. Register the other platforms in
// the Firebase console and run `flutterfire configure` to fill them in.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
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
}
