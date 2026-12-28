import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/config/app_config_model.dart';
import 'package:team_pulse/core/policies/policy_engine.dart';

void main() {
  group('PolicyEngine.canReviewChannelReport', () {
    const openConfig = AppConfigModel(allowChannelLeadReview: true);
    const closedConfig = AppConfigModel(allowChannelLeadReview: false);
    const channelPath = ['root', 'embedded', 'stm32'];
    const leads = {'root': 'leader-id', 'embedded': 'sub-lead-id'};

    test('a leader can always review', () {
      expect(
        PolicyEngine.canReviewChannelReport(
          userId: 'anyone',
          isLeader: true,
          config: closedConfig,
          channelPath: channelPath,
          channelLeadsById: const {},
        ),
        isTrue,
      );
    });

    test('a member cannot review when channel lead review is off', () {
      expect(
        PolicyEngine.canReviewChannelReport(
          userId: 'sub-lead-id',
          isLeader: false,
          config: closedConfig,
          channelPath: channelPath,
          channelLeadsById: leads,
        ),
        isFalse,
      );
    });

    // The database cannot loop over the channel path, so review is a leader
    // action until that rule moves server-side. The channel-lead rule is kept
    // in the engine and exercised on its own.
    test('a channel lead is held back from reviewing for now', () {
      expect(
        PolicyEngine.canReviewChannelReport(
          userId: 'sub-lead-id',
          isLeader: false,
          config: openConfig,
          channelPath: channelPath,
          channelLeadsById: leads,
        ),
        isFalse,
      );
    });

    test('the nearest channel lead in the path may review once allowed', () {
      expect(
        PolicyEngine.channelLeadMayReview(
          userId: 'sub-lead-id',
          isLeader: false,
          config: openConfig,
          channelPath: channelPath,
          channelLeadsById: leads,
        ),
        isTrue,
      );
    });

    test('a lead higher up cannot review a sub-team led by someone else', () {
      expect(
        PolicyEngine.canReviewChannelReport(
          userId: 'leader-id',
          isLeader: false,
          config: openConfig,
          channelPath: channelPath,
          channelLeadsById: const {
            'root': 'leader-id',
            'embedded': 'sub-lead-id',
          },
        ),
        isFalse,
      );
    });

    test('a member with no lead anywhere in the path cannot review', () {
      expect(
        PolicyEngine.canReviewChannelReport(
          userId: 'member-id',
          isLeader: false,
          config: openConfig,
          channelPath: channelPath,
          channelLeadsById: const {},
        ),
        isFalse,
      );
    });
  });

  group('PolicyEngine.canCreateChannel', () {
    test('leader and sub-lead can create channels', () {
      expect(
        PolicyEngine.canCreateChannel(isLeader: true, isSubLead: false),
        isTrue,
      );
      expect(
        PolicyEngine.canCreateChannel(isLeader: false, isSubLead: true),
        isTrue,
      );
    });

    test('a member cannot create channels', () {
      expect(
        PolicyEngine.canCreateChannel(isLeader: false, isSubLead: false),
        isFalse,
      );
    });
  });
}
