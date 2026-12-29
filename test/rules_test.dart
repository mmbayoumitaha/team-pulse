import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/config/app_config_model.dart';
import 'package:team_pulse/core/policies/policy_engine.dart';

/// Static checks over firestore.rules.
///
/// There is no Firestore emulator here, so these read the file the way a
/// reviewer would and hold the faults that were found by review: a write that
/// does not start from membership, a field a member may not own, a log entry
/// that can claim any action.
void main() {
  final source = File('firestore.rules').readAsStringSync();

  /// Every allow statement, from `allow` to its closing semicolon.
  List<String> statements() {
    final out = <String>[];
    final pattern = RegExp(r'allow [a-z, ]+:', multiLine: true);
    for (final match in pattern.allMatches(source)) {
      final end = source.indexOf(';', match.start);
      out.add(source.substring(match.start, end).replaceAll('\n', ' '));
    }
    return out;
  }

  group('every write starts from membership', () {
    test('no allow statement writes without a member check', () {
      // may() and mayOnTeam() both begin with isMember(), so a rule that
      // asks for a permission still starts from membership.
      const membership = [
        'isMember()',
        'isLeader()',
        'isSubLead()',
        'isManager()',
        'may(',
        'mayOnTeam(',
      ];
      final offenders = <String>[];
      for (final statement in statements()) {
        if (statement.contains('if false')) continue;
        if (!statement.startsWith('allow read')) {
          final guarded = membership.any(statement.contains);
          if (!guarded) offenders.add(statement);
        }
      }
      expect(offenders, isEmpty);
    });

    test('creating a side task still requires a member', () {
      final create = statements().firstWhere(
        (s) => s.startsWith('allow create') && s.contains('side'),
      );
      expect(create, contains('isMember()'));
    });
  });

  group('what a member may write', () {
    test('a member owns only their notification preferences', () {
      expect(
        source,
        contains("changedFields().hasOnly(['notificationPrefs'])"),
      );
      expect(source, isNot(contains("'streakDays'")));
    });

    test('the push token is not on the readable member document', () {
      expect(source, contains('match /private/{docId}'));
      expect(source, contains('userId == email()'));
    });

    test('the change-PIN flag belongs to the Worker alone', () {
      expect(source, contains("!changedFields().hasAny(['mustChangePin'])"));
    });

    test('a blocker is signed by the member raising it', () {
      // get() with a default, because a task that never had a blocker has no
      // blockerBy field, and reading a missing field is an evaluation error -
      // which Firestore treats as a denial.
      expect(source, contains("get('blockerBy', null) == email()"));
      expect(source, contains("get('blockerBy', null) == null"));
    });

    test('a blocker can be raised without moving the task forward', () {
      expect(source, contains("!changedFields().hasAny(['status'])"));
    });
  });

  group('who reviews and who hands out channels', () {
    test('the assigner reviews, and never the author', () {
      final update = statements().firstWhere(
        (s) => s.startsWith('allow update') && s.contains('reviewedBy'),
      );
      // The decision is the task's: who set it, or - for a task you set for
      // yourself - any leader or sub-lead. The author is refused first.
      expect(update, contains('mayApprove(resource.data.taskId)'));
      expect(update, contains('resource.data.userId != email()'));
      final helper = source.substring(
        source.indexOf('function mayApprove'),
        source.indexOf('function isKnownAuditAction'),
      );
      expect(helper, contains("task.get('createdBy', '')"));
      expect(helper, contains('assigner == assignee && isManager()'));
    });

    test('a sub-lead may add a sub-section, only a leader reshapes one', () {
      final create = statements().firstWhere(
        (s) => s.startsWith('allow create') && s.contains("may('channel.manage'"),
      );
      // A sub-lead may create one, but the create may not name a lead: a
      // channel that already names its lead is one its creator could review
      // their own work through.
      expect(create, contains("get('leadUserId', null) == null"));
      final reshape = statements().firstWhere(
        (s) => s.startsWith('allow update, delete'),
      );
      // Reshaping needs a scope wider than the sub-lead's own channel.
      expect(reshape, contains("scopeOf('channel.manage') != 'ownChannel'"));
    });
  });

  group('a member files work only for themselves', () {
    test('a side task a member creates is assigned to them', () {
      final create = statements().firstWhere(
        (s) => s.startsWith('allow create') && s.contains("type == 'side'"),
      );
      expect(create, contains('request.resource.data.assignedTo == email()'));
    });

    test('a report can only be filed against your own task', () {
      expect(
        source,
        contains('data.assignedTo == email()'),
        reason: 'the report create must read the task and check the assignee',
      );
    });
  });

  group('the audit log cannot be forged', () {
    test('an entry names its author, a known action and the server time', () {
      final create = statements().firstWhere(
        (s) => s.startsWith('allow create') && s.contains('actorId'),
      );
      expect(create, contains('isKnownAuditAction'));
      expect(create, contains('actorId == email()'));
      expect(create, contains('createdAt == request.time'));
      expect(create, contains('hasOnly('));
    });

    test('the log stays append-only', () {
      expect(source, contains('allow update, delete: if false'));
    });
  });

  group('review policy', () {
    const config = AppConfigModel(allowChannelLeadReview: true);
    const path = ['root', 'leaf'];
    const leads = {'root': 'lead@x.app', 'leaf': 'other@x.app'};

    test('a leader reviews', () {
      expect(
        PolicyEngine.canReviewChannelReport(
          userId: 'l@x.app',
          isLeader: true,
          config: config,
          channelPath: path,
          channelLeadsById: leads,
        ),
        isTrue,
      );
    });

    test('a channel lead reviews, and the rule carries the same check', () {
      expect(
        PolicyEngine.canReviewChannelReport(
          userId: 'other@x.app',
          isLeader: false,
          config: config,
          channelPath: path,
          channelLeadsById: leads,
        ),
        isTrue,
      );
      // The database repeats it: the channel-lead route lives in the helper
      // the report rule asks, and the setting still gates it.
      final helper = source.substring(
        source.indexOf('function mayApprove'),
        source.indexOf('function isKnownAuditAction'),
      );
      expect(helper, contains('channelLeadReviewOn()'));
      expect(helper, contains('nearestLeadIsMe(task.channelPath)'));
    });
  });
}
