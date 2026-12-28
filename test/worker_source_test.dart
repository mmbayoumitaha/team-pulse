import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Static checks over the notification Worker.
///
/// The Worker cannot run here: it needs deployed secrets. These hold the
/// decisions that a later edit could quietly undo.
void main() {
  final source = File('workers/notify/src/index.js').readAsStringSync();

  test('the app decides nothing: no recipients or text from the request', () {
    expect(source, isNot(contains('body.recipients')));
    expect(source, isNot(contains('body.body')));
    expect(source, isNot(contains('body.title')));
  });

  test('the caller is checked before anything is read', () {
    expect(source, contains('verifyIdToken'));
    expect(source, contains('request.headers.get(\'Authorization\')'));
  });

  test('preferences come from the field the app actually writes', () {
    expect(source, contains('notificationPrefs'));
    expect(source, isNot(contains('user.prefs')));
  });

  test('the device token is read from the private document', () {
    expect(source, contains(r'users/${email}/private/push'));
    expect(source, isNot(contains('u.fcmToken')));
  });

  test('the overdue sweep records who the alert was for', () {
    expect(source, contains('audience:'));
    expect(source, contains('allTeam'));
  });

  test('the account endpoints exist and check the caller is a leader', () {
    expect(source, contains("'/members': handleCreateMember"));
    expect(source, contains("'/members/pin': handleResetPin"));
    expect(source, contains("'/members/delete': handleDeleteMember"));
    expect(source, contains("'/pin': handleChangePin"));
    expect(source, contains('isLeader(env, token, caller)'));
  });

  test('the Worker creates accounts with the shared name rule', () {
    expect(source, contains("from './name_to_email.js'"));
    expect(source, contains('createAuthUser'));
    expect(source, contains('mustChangePin: true'));
  });

  test('the daily reminder runs from a cron trigger', () {
    expect(source, contains('async scheduled'));
    expect(
      File('workers/notify/wrangler.toml').readAsStringSync(),
      contains('crons'),
    );
  });
}
