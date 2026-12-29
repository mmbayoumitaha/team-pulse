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

  test('overdue is caught every hour, not once a day', () {
    // The daily gate is gone: a task that crosses at 3pm is flagged at the
    // next hour instead of the next midnight.
    expect(source, isNot(contains('nowLocalHour === 0')));
    expect(source, isNot(contains('lastOverdueRunDate !== today')));
  });

  test('the per-member reminder stays daily', () {
    // The reminder is a nudge; running it every hour would nag.
    expect(source, contains('nowLocalHour === hour'));
    expect(source, contains("'Due today'"));
  });

  test('an overdue task is announced once, not every hour', () {
    // The decision lives in overdue.js so it can be tested on its own; the
    // sweep asks it before it writes anything.
    expect(source, contains('if (!isNewlyOverdue(task, today)) continue;'));
    expect(source, contains('overdueNotifiedAt: new Date().toISOString()'));
    final decision = File('workers/notify/src/overdue.js').readAsStringSync();
    expect(decision, contains('if (task.overdueNotifiedAt) return false;'));
    expect(decision, contains("['pendingReview', 'approved', 'overdue']"));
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

  test('the Worker refuses a PIN that is not six digits', () {
    // The app's PIN field is a numeric keypad: a letter PIN could never be
    // typed on a phone, so the Worker must not create one.
    expect(source, contains('export function isValidPin'));
    expect(source, contains(r'/^[0-9]{6,}$/'));
    expect(source, contains("error: 'bad_pin'"));
  });

  test('the app shows a digits-only PIN error in both languages', () {
    final strings = File('lib/core/i18n/strings.dart').readAsStringSync();
    expect(strings, contains('pinNotDigits'));
    final definitions = strings
        .split('\n')
        .where((line) => line.contains('String get pinNotDigits =>'))
        .length;
    expect(definitions, 2, reason: 'one English, one Arabic');
  });

  test('a muted event goes down the silent channel', () {
    expect(source, contains('ANDROID_SILENT_CHANNEL'));
    expect(source, contains('function wantsSound('));
    // The sound follows the same pref key as the push decision.
    expect(source, contains('wantsSound(person.prefs, message.pref)'));
    expect(source, contains('wantsSound(assignee.notificationPrefs'));
  });
}
