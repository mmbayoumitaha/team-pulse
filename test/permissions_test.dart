import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/policies/policy_engine.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';

UserModel person(
  UserRole role, {
  Map<PermissionFlag, PermissionScope> permissions = const {},
  SubTeam subTeam = SubTeam.software,
}) => UserModel(
  id: '${role.name}@teampulse.app',
  name: role.name,
  role: role,
  subTeam: subTeam,
  permissions: permissions,
);

void main() {
  test('a member holds nothing by default', () {
    final member = person(UserRole.member);
    for (final flag in PermissionFlag.values) {
      expect(
        PolicyEngine.scopeFor(member, flag),
        PermissionScope.none,
        reason: flag.wire,
      );
    }
  });

  test('a sub-lead works inside their own channel and not outside it', () {
    final subLead = person(UserRole.subLead);
    expect(
      PolicyEngine.scopeFor(subLead, PermissionFlag.taskEdit),
      PermissionScope.ownChannel,
    );
    expect(
      PolicyEngine.scopeFor(subLead, PermissionFlag.channelManage),
      PermissionScope.ownChannel,
    );
    // Deleting is the leader's, and handing out permissions is the general
    // leader's alone.
    expect(
      PolicyEngine.scopeFor(subLead, PermissionFlag.taskDelete),
      PermissionScope.none,
    );
    expect(
      PolicyEngine.scopeFor(subLead, PermissionFlag.memberPermissions),
      PermissionScope.none,
    );
  });

  test('a leader reaches their sub-team, never the team', () {
    final leader = person(UserRole.leader);
    for (final flag in [
      PermissionFlag.taskEdit,
      PermissionFlag.taskDelete,
      PermissionFlag.taskApprove,
      PermissionFlag.channelManage,
    ]) {
      expect(
        PolicyEngine.scopeFor(leader, flag),
        PermissionScope.subTeam,
        reason: flag.wire,
      );
    }
    // A leader cannot grant anything, including to themselves.
    expect(
      PolicyEngine.scopeFor(leader, PermissionFlag.memberPermissions),
      PermissionScope.none,
    );
    expect(
      PolicyEngine.scopeFor(leader, PermissionFlag.memberManage),
      PermissionScope.none,
    );
  });

  test('the general leader reaches the whole team', () {
    final general = person(UserRole.generalLeader);
    for (final flag in PermissionFlag.values) {
      expect(
        PolicyEngine.scopeFor(general, flag),
        PermissionScope.team,
        reason: flag.wire,
      );
    }
  });

  test('an override beats the role default, in both directions', () {
    final member = person(
      UserRole.member,
      permissions: {PermissionFlag.taskEdit: PermissionScope.team},
    );
    expect(
      PolicyEngine.scopeFor(member, PermissionFlag.taskEdit),
      PermissionScope.team,
    );
    final leader = person(
      UserRole.leader,
      permissions: {PermissionFlag.taskDelete: PermissionScope.none},
    );
    expect(
      PolicyEngine.scopeFor(leader, PermissionFlag.taskDelete),
      PermissionScope.none,
    );
  });

  group('scope is decided by the channel, not by the role', () {
    final subLead = person(UserRole.subLead);
    const path = ['root', 'branch'];
    final leads = {'root': 'someone@teampulse.app', 'branch': subLead.id};

    test('their own channel and its branches are in scope', () {
      expect(
        PolicyEngine.can(
          user: subLead,
          flag: PermissionFlag.taskEdit,
          channelPath: path,
          channelLeads: leads,
        ),
        isTrue,
      );
    });

    test('another channel is out of scope', () {
      expect(
        PolicyEngine.can(
          user: subLead,
          flag: PermissionFlag.taskEdit,
          channelPath: const ['other'],
          channelLeads: const {'other': 'someone@teampulse.app'},
        ),
        isFalse,
      );
    });

    test('a sub-team scope follows the sub-team of the channel', () {
      final leader = person(UserRole.leader, subTeam: SubTeam.hardware);
      expect(
        PolicyEngine.can(
          user: leader,
          flag: PermissionFlag.taskEdit,
          channelPath: const ['hardware-root'],
          channelSubTeams: const {'hardware-root': 'hardware'},
        ),
        isTrue,
      );
      expect(
        PolicyEngine.can(
          user: leader,
          flag: PermissionFlag.taskEdit,
          channelPath: const ['software-root'],
          channelSubTeams: const {'software-root': 'software'},
        ),
        isFalse,
      );
    });

    test('a flag nobody holds refuses even inside their own channel', () {
      expect(
        PolicyEngine.can(
          user: subLead,
          flag: PermissionFlag.memberManage,
          channelPath: path,
          channelLeads: leads,
        ),
        isFalse,
      );
    });
  });

  test('a person document carries overrides by wire name', () {
    final parsed = UserModel.fromMap('x@teampulse.app', {
      'name': 'X',
      'role': 'leader',
      'subTeam': 'software',
      'permissions': {'task.approve': 'team', 'nonsense': 'team'},
    });
    expect(parsed.role, UserRole.leader);
    expect(
      PolicyEngine.scopeFor(parsed, PermissionFlag.taskApprove),
      PermissionScope.team,
    );
    expect(parsed.permissions.length, 1);
  });
}
