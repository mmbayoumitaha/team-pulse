import '../config/app_config_model.dart';
import '../../features/auth/data/models/user_model.dart';

class PolicyEngine {
  /// The scope a role gives a flag when the person has no override.
  ///
  /// A leader covers the whole team: there is no tier above them, and a
  /// sub-team-scoped leader could not set the team up. A sub-lead covers their
  /// own channel and everything under it, and nothing else.
  static PermissionScope defaultScope(UserRole role, PermissionFlag flag) {
    if (role == UserRole.leader) return PermissionScope.team;
    if (role != UserRole.subLead) return PermissionScope.none;
    return switch (flag) {
      PermissionFlag.taskDelete ||
      PermissionFlag.memberManage ||
      PermissionFlag.memberPermissions => PermissionScope.none,
      PermissionFlag.channelManage ||
      PermissionFlag.taskEdit ||
      PermissionFlag.taskApprove ||
      PermissionFlag.taskReassign ||
      PermissionFlag.notifyAll => PermissionScope.ownChannel,
    };
  }

  /// The scope this person holds for a flag: their own override if they have
  /// one, the role default otherwise.
  static PermissionScope scopeFor(UserModel user, PermissionFlag flag) =>
      user.permissions[flag] ?? defaultScope(user.role, flag);

  /// Whether this person may use a flag on something filed at [channelPath].
  ///
  /// [channelLeads] maps a channel id to its lead, [channelSubTeams] to its
  /// sub-team; both are needed to answer "their own channel" and "their
  /// sub-team" without guessing.
  static bool can({
    required UserModel user,
    required PermissionFlag flag,
    required List<String> channelPath,
    Map<String, String?> channelLeads = const {},
    Map<String, String> channelSubTeams = const {},
  }) {
    final scope = scopeFor(user, flag);
    return switch (scope) {
      PermissionScope.none => false,
      PermissionScope.team => true,
      PermissionScope.ownChannel => _leadsPath(
        user.id,
        channelPath,
        channelLeads,
      ),
      PermissionScope.subTeam => channelPath.any(
        (id) => channelSubTeams[id] == user.subTeam.name,
      ),
    };
  }

  /// The nearest lead in the path decides; a path with no lead anywhere is
  /// nobody's channel.
  static bool _leadsPath(
    String userId,
    List<String> channelPath,
    Map<String, String?> channelLeads,
  ) {
    for (final id in channelPath.reversed) {
      final lead = channelLeads[id];
      if (lead != null && lead.isNotEmpty) return lead == userId;
    }
    return false;
  }

  /// Who may approve or reject a report.
  ///
  /// A leader always may. A channel lead may review inside their own channel
  /// and its subtree, and the nearest lead in the path wins over a lead
  /// higher up; a channel with no lead in its path falls back to the leader.
  /// `firestore.rules` repeats this over the first three levels of the path.
  static bool canReviewChannelReport({
    required String userId,
    required bool isLeader,
    required AppConfigModel config,
    required List<String> channelPath,
    required Map<String, String?> channelLeadsById,
    /// Who wrote the report. Nobody reviews their own work, whatever their
    /// role or their channel - the database refuses it too.
    String? reportAuthor,
  }) =>
      (reportAuthor == null || reportAuthor != userId) &&
      channelLeadMayReview(
    userId: userId,
    isLeader: isLeader,
    config: config,
    channelPath: channelPath,
    channelLeadsById: channelLeadsById,
  );

  /// The channel-lead rule the app is designed around, kept for the day the
  /// database can enforce it too.
  static bool channelLeadMayReview({
    required String userId,
    required bool isLeader,
    required AppConfigModel config,
    required List<String> channelPath,
    required Map<String, String?> channelLeadsById,
  }) {
    if (isLeader) return true;
    if (!config.allowChannelLeadReview) return false;

    for (final channelId in channelPath.reversed) {
      final leadId = channelLeadsById[channelId];
      if (leadId != null && leadId.isNotEmpty) {
        return leadId == userId;
      }
    }
    return false;
  }

  /// A leader shapes the team's structure. A sub-lead may add a sub-section
  /// under an existing channel, which is the one structural act the brief
  /// gives them; renaming and deleting stay with the leader.
  static bool canCreateChannel({
    required bool isLeader,
    required bool isSubLead,
  }) => isLeader || isSubLead;
}

/// The screens ask the same question the rules ask: may this person use this
/// permission here? Kept as an extension so a call site reads
/// `user.can(PermissionFlag.taskDelete, channelPath: task.channelPath)`.
extension UserPermissions on UserModel {
  PermissionScope scopeOf(PermissionFlag flag) =>
      PolicyEngine.scopeFor(this, flag);

  bool can(
    PermissionFlag flag, {
    List<String> channelPath = const [],
    Map<String, String?> channelLeads = const {},
    Map<String, String> channelSubTeams = const {},
  }) => PolicyEngine.can(
    user: this,
    flag: flag,
    channelPath: channelPath,
    channelLeads: channelLeads,
    channelSubTeams: channelSubTeams,
  );
}
