enum BlockerAudience { channelTreeAndLeader, allTeam }

enum OverdueMode { broadcastNames, directAndLeader }

class AppConfigModel {
  /// The earliest hour a daily alert may go out.
  ///
  /// The slider used to run down to 0, so a tap near its left edge set the
  /// team's daily alert to midnight - an hour nobody reads, and one the app
  /// then saved without saying anything.
  static const int alertHourFloor = 6;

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
    this.allowChannelLeadReview = true,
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
  /// The device notification itself.
  final bool push;

  /// An in-app popup while the app is open.
  final bool popup;

  /// A sound with the alert.
  final bool sound;

  const NotificationChannelPref({
    this.push = true,
    this.popup = true,
    this.sound = true,
  });

  factory NotificationChannelPref.fromMap(Map<String, dynamic>? map) {
    final data = map ?? const {};
    return NotificationChannelPref(
      push: data['push'] ?? true,
      // Older documents only carry `push`; the other two default on, so a
      // member who never opened the settings hears everything as before.
      popup: data['popup'] ?? true,
      sound: data['sound'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'push': push,
    'popup': popup,
    'sound': sound,
  };

  NotificationChannelPref copyWith({bool? push, bool? popup, bool? sound}) =>
      NotificationChannelPref(
        push: push ?? this.push,
        popup: popup ?? this.popup,
        sound: sound ?? this.sound,
      );

  /// Whether an alert of this kind shows a popup in the app.
  static bool popupFor(UserNotificationPrefs prefs, String kind) =>
      _for(prefs, kind).popup;

  /// Whether an alert of this kind plays a sound.
  static bool soundFor(UserNotificationPrefs prefs, String kind) =>
      _for(prefs, kind).sound;

  /// Whether an alert of this kind becomes a device notification.
  static bool pushFor(UserNotificationPrefs prefs, String kind) =>
      _for(prefs, kind).push;

  /// The event kinds the Worker sends, mapped to the member's settings.
  static NotificationChannelPref _for(
    UserNotificationPrefs prefs,
    String kind,
  ) => switch (kind) {
    'blocker' => prefs.blocker,
    'overdue' || 'daily' => prefs.overdue,
    'report' => prefs.reportSubmitted,
    'review' || 'rejected' => prefs.reportRejected,
    _ => const NotificationChannelPref(),
  };
}

class UserNotificationPrefs {
  final NotificationChannelPref blocker;
  final NotificationChannelPref overdue;
  final NotificationChannelPref reportSubmitted;
  final NotificationChannelPref reportRejected;

  /// Which channels may reach this person at all, by channel id. A channel
  /// that is not in the map is on: a person who never opened this screen hears
  /// everything, and a new channel does not arrive muted.
  final Map<String, bool> channels;

  /// Which people's new tasks reach this person, by their id. Absent is on,
  /// for the same reason.
  final Map<String, bool> people;

  const UserNotificationPrefs({
    this.blocker = const NotificationChannelPref(),
    this.overdue = const NotificationChannelPref(),
    this.reportSubmitted = const NotificationChannelPref(push: false),
    this.reportRejected = const NotificationChannelPref(),
    this.channels = const {},
    this.people = const {},
  });

  /// Whether activity in [channelId] may reach this person.
  bool wantsChannel(String channelId) => channels[channelId] ?? true;

  /// Whether a new task for [personId] may reach this person.
  bool wantsPerson(String personId) => people[personId] ?? true;

  factory UserNotificationPrefs.fromMap(Map<String, dynamic> map) =>
      UserNotificationPrefs(
        blocker: NotificationChannelPref.fromMap(map['blocker']),
        overdue: NotificationChannelPref.fromMap(map['overdue']),
        reportSubmitted: NotificationChannelPref.fromMap(
          map['reportSubmitted'],
        ),
        reportRejected: NotificationChannelPref.fromMap(map['reportRejected']),
        channels: _boolMap(map['channels']),
        people: _boolMap(map['people']),
      );

  static Map<String, bool> _boolMap(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        if (entry.value is bool) '${entry.key}': entry.value as bool,
    };
  }

  Map<String, dynamic> toMap() => {
    'blocker': blocker.toMap(),
    'overdue': overdue.toMap(),
    'reportSubmitted': reportSubmitted.toMap(),
    'reportRejected': reportRejected.toMap(),
    if (channels.isNotEmpty) 'channels': channels,
    if (people.isNotEmpty) 'people': people,
  };

  UserNotificationPrefs copyWith({
    NotificationChannelPref? blocker,
    NotificationChannelPref? overdue,
    NotificationChannelPref? reportSubmitted,
    NotificationChannelPref? reportRejected,
    Map<String, bool>? channels,
    Map<String, bool>? people,
  }) => UserNotificationPrefs(
    blocker: blocker ?? this.blocker,
    overdue: overdue ?? this.overdue,
    reportSubmitted: reportSubmitted ?? this.reportSubmitted,
    reportRejected: reportRejected ?? this.reportRejected,
    channels: channels ?? this.channels,
    people: people ?? this.people,
  );
}
