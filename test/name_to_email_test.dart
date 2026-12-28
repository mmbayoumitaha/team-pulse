import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/auth/data/models/login_identity.dart';

/// The same table the Worker is tested against. The rule lives in
/// `workers/notify/src/name_to_email.js`; this side has to agree with it
/// exactly, or a leader's add and the member's sign-in derive two different
/// addresses and the member cannot log in.
void main() {
  final cases = jsonDecode(
    File('shared/name_to_email_cases.json').readAsStringSync(),
  ) as List<dynamic>;

  test('the shared table holds', () {
    for (final entry in cases) {
      final map = entry as Map<String, dynamic>;
      expect(
        LoginIdentity.emailForName(map['name'] as String),
        map['email'],
        reason: 'name: ${map['name']}',
      );
    }
  });

  test('the domain is the one the accounts are made under', () {
    expect(LoginIdentity.domain, 'teampulse.app');
    expect(LoginIdentity.emailForName('Ahmed Ali'), endsWith('@teampulse.app'));
  });
}
