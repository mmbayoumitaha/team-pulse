import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every collection the app touches must have a rule. A write with no rule is
/// refused by the database and shows up in the app as a silent failure, which
/// is the hardest kind of bug to find from the phone.
void main() {
  final rules = File('firestore.rules').readAsStringSync();

  test('every collection the app uses has a rule', () {
    final used = <String>{};
    final pattern = RegExp(r"collection\('([a-z_]+)'\)");
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final match in pattern.allMatches(entity.readAsStringSync())) {
        used.add(match.group(1)!);
      }
    }
    expect(used, isNotEmpty, reason: 'the scan found no collections at all');
    final unruled = used.where((name) => !rules.contains('match /$name/'));
    expect(unruled, isEmpty, reason: 'no rule for: ${unruled.join(', ')}');
  });

  test('the alert fields the app writes are the ones the rule allows', () {
    final create = rules
        .split('\n')
        .firstWhere((line) => line.contains("['type', 'taskId', 'audience'"));
    for (final field in [
      'type',
      'taskId',
      'audience',
      'channelPath',
      'message',
      'createdAt',
    ]) {
      expect(create, contains("'$field'"));
    }
  });

  test('a sub-lead may create a channel and may not reshape one', () {
    final channels = rules.substring(
      rules.indexOf('match /channels/'),
      rules.indexOf('match /tasks/'),
    );
    expect(channels, contains("may('channel.manage'"));
    // A sub-lead's channel may not name a lead, or they could review their
    // own reports through the channel they just made.
    expect(channels, contains("get('leadUserId', null) == null"));
    // Reshaping a channel is not the own-channel scope's to do.
    expect(channels, contains("scopeOf('channel.manage') != 'ownChannel'"));
  });

  test('a channel lead in the path may review, under the team setting', () {
    final reports = rules.substring(
      rules.indexOf('match /reports/'),
      rules.indexOf('match /alerts/'),
    );
    expect(reports, contains('mayApprove(resource.data.taskId)'));
    // The review path comes from the task, not from the report: the reporter
    // writes the report document, so its own channelPath cannot pick the
    // reviewer.
    final helper = rules.substring(
      rules.indexOf('function mayApprove'),
      rules.indexOf('function isKnownAuditAction'),
    );
    expect(helper, contains('channelLeadReviewOn()'));
    expect(helper, contains('nearestLeadIsMe(task.channelPath)'));
    // Nobody reviews their own work.
    expect(reports, contains('resource.data.userId != email()'));
    // The reviewer still signs as themselves at the server's time.
    expect(reports, contains('request.resource.data.reviewedBy == email()'));
  });

  test('the nearest lead wins, and the path is read in order', () {
    final helper = rules.substring(
      rules.indexOf('function nearestLeadIsMe'),
      rules.indexOf('function isKnownAuditAction'),
    );
    // Deepest first: level 2 decides before level 1 before level 0.
    expect(helper.indexOf('l2 !='), lessThan(helper.indexOf('l1 !=')));
    expect(helper.indexOf('l1 !='), lessThan(helper.indexOf('l0 !=')));
    // A missing channel document must not error the rule.
    expect(helper, contains('exists(channelDoc('));
  });
}
