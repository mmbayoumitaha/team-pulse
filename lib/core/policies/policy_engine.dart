import '../config/app_config_model.dart';

class PolicyEngine {
  /// Who may approve or reject a report.
  ///
  /// Leaders only, for now: the rules repeat this check, and a rule cannot
  /// loop over the channel path, so a channel lead outside the leader role
  /// would pass here and fail at the database. When the path rule moves to a
  /// Cloud Function, the channel-lead branch below comes back on.
  static bool canReviewChannelReport({
    required String userId,
    required bool isLeader,
    required AppConfigModel config,
    required List<String> channelPath,
    required Map<String, String?> channelLeadsById,
  }) {
    if (isLeader) return true;
    return false;
  }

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

  /// Only a leader shapes the team's structure. A sub-lead works inside a
  /// channel with tasks and reports, and does not create or rename one.
  static bool canCreateChannel({required bool isLeader}) => isLeader;
}
