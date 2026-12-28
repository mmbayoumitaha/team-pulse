import '../config/app_config_model.dart';

class PolicyEngine {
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
  }) => channelLeadMayReview(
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
