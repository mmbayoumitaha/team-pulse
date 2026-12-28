enum BlockerAudience { channelTreeAndLeader, allTeam }

enum OverdueMode { broadcastNames, directAndLeader }

class AppConfigModel {
  final int dailyAlertHour;
  final int timezoneOffsetHours;
  final int minReportWords;
  final BlockerAudience blockerAudience;
  final OverdueMode overdueMode;
  final bool allowChannelLeadReview;

  const AppConfigModel({
    this.dailyAlertHour = 23,
    this.timezoneOffsetHours = 2,
    this.minReportWords = 50,
    this.blockerAudience = BlockerAudience.channelTreeAndLeader,
    this.overdueMode = OverdueMode.broadcastNames,
    this.allowChannelLeadReview = false,
  });

  AppConfigModel copyWith({
    int? dailyAlertHour,
    int? timezoneOffsetHours,
    int? minReportWords,
    BlockerAudience? blockerAudience,
    OverdueMode? overdueMode,
    bool? allowChannelLeadReview,
  }) => AppConfigModel(
    dailyAlertHour: dailyAlertHour ?? this.dailyAlertHour,
    timezoneOffsetHours: timezoneOffsetHours ?? this.timezoneOffsetHours,
    minReportWords: minReportWords ?? this.minReportWords,
    blockerAudience: blockerAudience ?? this.blockerAudience,
    overdueMode: overdueMode ?? this.overdueMode,
    allowChannelLeadReview:
        allowChannelLeadReview ?? this.allowChannelLeadReview,
  );

  factory AppConfigModel.fromMap(Map<String, dynamic> map) => AppConfigModel(
    dailyAlertHour: map['dailyAlertHour'] ?? 23,
    timezoneOffsetHours: map['timezoneOffsetHours'] ?? 2,
    minReportWords: map['minReportWords'] ?? 50,
    blockerAudience: BlockerAudience.values.firstWhere(
      (e) => e.name == map['blockerAudience'],
      orElse: () => BlockerAudience.channelTreeAndLeader,
    ),
    overdueMode: OverdueMode.values.firstWhere(
      (e) => e.name == map['overdueMode'],
      orElse: () => OverdueMode.broadcastNames,
    ),
    allowChannelLeadReview: map['allowChannelLeadReview'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'dailyAlertHour': dailyAlertHour,
    'timezoneOffsetHours': timezoneOffsetHours,
    'minReportWords': minReportWords,
    'blockerAudience': blockerAudience.name,
    'overdueMode': overdueMode.name,
    'allowChannelLeadReview': allowChannelLeadReview,
  };
}

/// One kind of alert, and whether the member wants it pushed at all.
///
/// It holds `push` and nothing else on purpose: a switch the app cannot
/// honour is worse than no switch. Android delivers everything through one
/// notification channel, so a separate popup or sound setting would have to be
/// a second channel to mean anything, and it is not built.
class NotificationChannelPref {
  final bool push;

  const NotificationChannelPref({this.push = true});

  factory NotificationChannelPref.fromMap(Map<String, dynamic>? map) {
    final data = map ?? const {};
    return NotificationChannelPref(push: data['push'] ?? true);
  }

  Map<String, dynamic> toMap() => {'push': push};
}

class UserNotificationPrefs {
  final NotificationChannelPref blocker;
  final NotificationChannelPref overdue;
  final NotificationChannelPref reportSubmitted;
  final NotificationChannelPref reportRejected;

  const UserNotificationPrefs({
    this.blocker = const NotificationChannelPref(),
    this.overdue = const NotificationChannelPref(),
    this.reportSubmitted = const NotificationChannelPref(push: false),
    this.reportRejected = const NotificationChannelPref(),
  });

  factory UserNotificationPrefs.fromMap(Map<String, dynamic> map) =>
      UserNotificationPrefs(
        blocker: NotificationChannelPref.fromMap(map['blocker']),
        overdue: NotificationChannelPref.fromMap(map['overdue']),
        reportSubmitted: NotificationChannelPref.fromMap(
          map['reportSubmitted'],
        ),
        reportRejected: NotificationChannelPref.fromMap(map['reportRejected']),
      );

  Map<String, dynamic> toMap() => {
    'blocker': blocker.toMap(),
    'overdue': overdue.toMap(),
    'reportSubmitted': reportSubmitted.toMap(),
    'reportRejected': reportRejected.toMap(),
  };
}
