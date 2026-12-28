import '../config/app_config_model.dart';

class PolicyEngine {
  static bool canReviewChannelReport({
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

  static bool canCreateChannel({
    required bool isLeader,
    required bool isSubLead,
  }) => isLeader || isSubLead;
}
