import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';

/// The device token is private to its owner: the roster can read every member
/// document, so the token must never travel on that document.
void main() {
  test('the member model never carries the device token', () {
    final user = UserModel.fromMap('a.b@teampulse.app', {
      'name': 'A',
      'role': 'member',
      'subTeam': 'software',
      'fcmToken': 'a-token-from-the-public-document',
    });
    expect(user.toMap().containsKey('fcmToken'), isFalse);
  });

  test(
    'the app mentions the token only where it writes the private document',
    () {
      final writers = <String>[];
      for (final file in Directory('lib').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        if (file.readAsStringSync().contains("'fcmToken'")) {
          writers.add(file.path);
        }
      }
      expect(writers, ['lib/features/auth/cubit/auth_cubit.dart']);
      final cubit = File('lib/features/auth/cubit/auth_cubit.dart')
          .readAsStringSync();
      expect(cubit, contains(".collection('private')"));
      expect(cubit, contains(".doc('push')"));
    },
  );
}
