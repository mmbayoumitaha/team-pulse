import 'package:material_ui/material_ui.dart';

/// Every user-facing string in the app, in English and Arabic.
///
/// Widgets never hold text: they read `context.strings`, which comes from the
/// locale the member picked in Settings (or the device locale on first run).
abstract class AppStrings {
  const AppStrings();

  Locale get locale;
  TextDirection get direction;
  String get languageName;

  // Accounts
  String get changePinTitle;
  String get changePinAction;
  String get changePinMessage;
  String get newPinLabel;
  String get confirmPinLabel;
  String get savePin;
  String get pinMismatch;
  String get pinUpdated;
  String get tempPinLabel;
  String get tempPinHelper;
  String get workerUnreachable;
  String get workerNotMember;
  String get workerFailed;
  String get resetPin;
  String pinReset(String name);
  String get memberNotAdded;
  String get alreadyMember;
  String get lastLeaderOnServer;

  // Messages the cubits raise. They carry a code, not words, so the screen
  // that shows them resolves them in the language in force at that moment.
  String get authNameLatin;
  String authPinTooShort(int min);
  String authNoMembership(String name);
  String authNoAccount(String name);
  String authLoginFailed(String detail);
  String get authWrongPin;
  String get authNoConnection;
  String get authTooManyAttempts;

  String channelsSyncError(String detail);
  String reportsSyncError(String detail);
  String get channelCreateNotAllowed;
  String channelCreateFailed(String detail);
  String get channelChangeNotAllowed;
  String get channelNameRequired;
  String channelSaveFailed(String detail);
  String get channelLeadNotAllowed;
  String channelLeadFailed(String detail);
  String get channelDeleteNotAllowed;
  String channelDeleteFailed(String detail);
  String get reportDeleteNotAllowed;
  String reportDeleteFailed(String detail);

  String get reportTaskAlreadyPending;
  String reportTooShort(int min, int current);
  String get reportSubmitted;
  String reportSubmitFailed(String detail);
  String get reportReviewNotAllowed;
  String get reportRejectNeedsReason;
  String get reportApproved;
  String get reportRejected;
  String reportReviewFailed(String detail);

  String taskSyncError(String detail);
  String get taskCreateNotAllowed;
  String taskCreateFailed(String detail);
  String taskStartFailed(String detail);
  String taskBlockerFailed(String detail);
  String get taskDeleteNotAllowed;
  String taskDeleteFailed(String detail);

  // Leader management
  String get channelFieldLabel;
  String get noChannelsToPick;
  String get manage;
  String get newChannel;
  String get newSubChannel;
  String get subChannels;
  String get editChannel;
  String get deleteChannel;
  String get channelNameLabel;
  String get channelNameHint;
  String get channelLeadLabel;
  String get noLead;
  String get saved;
  String channelSaved(String name);
  String channelDeleted(String name);
  String deleteChannelTitle(String name);
  String deleteChannelMessage(String name, int branches, int reports);
  String get deleteChannelConfirm;
  String get removeMember;
  String removeMemberTitle(String name);
  String removeMemberMessage(String name);
  String get removeMemberConfirm;
  String memberRemoved(String name);
  String roleChanged(String name, String role);
  String get roleChangeFailed;
  String get changeRole;
  String get channelsLed;
  String get noChannelsLed;
  String get openWork;
  String get nothingOpen;
  String get personActions;
  String get controlScreen;
  String get controlScreenHint;
  String get setLead;
  String get clearLead;
  String get noChannelsYet;
  String leadChanged(String channel, String name);
  String ledBy(String name);
  String branchCount(int count);
  String get channelsAddHint;
  String get permissionsTitle;
  String get contributionsTitle;
  String reportsFiled(int count);
  String tasksFinished(int count);
  String get nothingYet;
  String get roleDefault;
  String get scopeNone;
  String get scopeOwnChannel;
  String get scopeTeam;
  String permissionFlag(String wire);
  String get notifyChannelsTitle;
  String get notifyPeopleTitle;
  String get taskSettings;
  String get taskMinWords;
  String get taskMinWordsHelper;
  String get taskAudience;
  String get taskAudienceDefault;
  String get taskAudienceAssignee;
  String get taskAudienceTeam;
  String get taskAudienceChannel;
  String get taskAudienceBranch;
  String get taskNeedsText;
  String get taskNeedsLinks;
  String get taskNeedsProof;
  String get taskLinkGroups;
  String get taskLinkGroupName;
  String get taskLinkGroupLinks;
  String get addGroup;
  String get remove;
  String get proofRequired;
  String get voiceRequired;
  String get nothingRequired;
  String get reportNeedsLink;
  String get reportNeedsProof;
  String get deviceRegistered;
  String get deviceNotRegistered;
  String get registerDevice;
  String get deviceRegisteredNow;
  String get deviceRegisterFailed;
  String get links;
  String get linksHint;
  String get addLink;
  String get linkName;
  String get linkDescription;
  String get linkUrl;
  String get linkGroup;
  String get linkGroupHelper;
  String get noLinksYet;
  String get ungrouped;
  String get deleteLink;
  String get linkAddFailed;
  String get sendTestAlert;
  String testAlertSent(int count);
  String testAlertFailed(String why);
  String get optional;
  String get filesIntoBranch;
  String get fieldUntitled;
  String reportMissingField(String label);
  String get taskFields;
  String get fieldLabel;
  String get fieldOptions;
  String get fieldOptionsHelper;
  String get fieldBranch;
  String get fieldBranchAny;
  String get addField;
  String get fieldTypeText;
  String get fieldTypeChoice;
  String get fieldTypeLinks;
  String get fieldTypeImage;
  String get fieldTypeVoice;
  String get chooseImage;
  String get recordVoice;
  String get stopRecording;
  String get uploading;
  String get appVersionLine;
  String updateAvailable(String version);
  String get updateOpenPage;
  String get micRefused;
  String get noVoiceNotesTitle;
  String get noVoiceNotesMessage;
  String get onTask;
  String get fileCouldNotOpen;
  String uploadFailedFor(String label, String reason);
  String get playing;
  String get close;
  String get captionLabel;
  String get captionImageHint;
  String get captionVoiceHint;
  String get captionLinkHint;
  String get linkNameInLinks;
  String get fieldTargetWords;
  String get fieldTargetWordsHelper;
  String fieldNeedsWords(int count);
  String fieldTooShort(String label, int min, int current);
  String get imageAttached;
  String answersGiven(int count);
  String get voiceAttached;
  String get playRecording;
  String get stopPlaying;
  String get uploadFailed;
  String get required;
  String get moveUp;
  String get moveDown;
  String get lastLeaderBlocked;
  String get deleteTask;
  String deleteTaskTitle(String title);
  String deleteTaskMessage(String title, int reports);
  String get deleteTaskConfirm;
  String taskDeleted(String title);
  String get deleteReport;
  String get deleteReportTitle;
  String get deleteReportMessage;
  String get deleteReportConfirm;
  String get reportDeleted;
  String leadAssigned(String name);
  String get leadCleared;
  String get onlyLeaderManages;

  // Login
  String get tagline;
  String get nameLabel;
  String get nameHint;
  String get pinLabel;
  String get pinHelper;
  String get pinTooShort;
  String get pinNotDigits;
  String get nameRequired;
  String get signIn;
  String get firstSignInNote;
  String get showPin;
  String get hidePin;

  // Shell
  String get channels;
  String get tasks;
  String get profile;
  String get settings;
  String get signOut;
  String get alerts;
  String get noAlerts;
  String alertKind(String type);

  // Channels
  String get channelsSection;
  String branchesCount(int count);
  String get noBranches;
  String get unassigned;
  String get channelsExplainer;
  String get statChannels;
  String get statBranches;
  String get statLeads;
  String get noChannelsTitle;
  String get noChannelsMessage;

  // Channel detail
  String get tabAll;
  String get tabVoice;
  String get tabKnowledge;
  String get nothingHereTitle;
  String get nothingHereMessage;
  String wordsOf(int count, int required);
  String wordsCount(int count);
  String get wordsUnit;
  String get approve;
  String get reject;
  String get rejectTitle;
  String get reasonLabel;
  String get cancel;
  String get couldNotLoad;
  String get tryAgain;

  // Tasks
  String get noTasksTitle;
  String get noTasksMessage;
  String get createFirstTask;
  String get newTask;
  String get start;
  String get report;
  String get blocker;
  String get blocked;
  String dueDate(String date);
  String taskMeta(
    String assignee,
    String channel,
    String milestone,
    String date,
  );
  String get reportBlockerTitle;
  String get blockerQuestion;
  String get audienceChannelAndLeader;
  String get audienceWholeTeam;
  String get sendAlert;
  String get titleLabel;
  String get descriptionLabel;
  String get milestoneLabel;
  String get assigneeLabel;
  String get core;
  String get side;
  String get create;
  String get change;

  // Reports
  String reportFor(String task);
  String get whatYouDid;
  String get whatYouLearned;
  String get blockersOptional;
  String get tagsOptional;
  String get proofOptional;
  String get voiceOptional;
  String get submitForReview;

  // Profile
  String get history;
  String get noReportsTitle;
  String get noReportsMessage;
  String reportsApproved(int approved, int total);
  String learned(String text);
  String get learnedLabel;
  String get rejectedLabel;
  String rejected(String reason);

  // Settings
  String get teamSettings;
  String get minWordsLabel;
  String get timezoneLabel;
  String alertHour(int hour);
  String get blockerAudienceLabel;
  String get overdueModeLabel;
  String get overdueBroadcast;
  String get overdueDirect;
  String get channelLeadReview;
  String get save;
  String get saving;
  String get teamSettingsSaved;
  String get members;
  String get addMember;
  String get addMemberTitle;
  String get nameLatinLabel;
  String get roleLabel;
  String get notifications;
  String get eventBlockers;
  String get eventOverdue;
  String get eventReportSubmitted;
  String get eventReportRejected;
  String get push;
  String get popup;
  String get exportTitle;
  String get auditLog;
  String get auditLogEmpty;
  String get auditLogHint;
  String get exportCsv;
  String get exportMarkdown;
  String get exportEmpty;
  String exportSaved(String where);
  String get sound;
  String get notificationsSaved;
  String memberAdded(String name);
  String couldNotAdd(String error);

  // Shell and settings
  String topBarSubtitle(String name, String role);
  String get appearance;
  String get modeLabel;
  String get systemMode;
  String get lightMode;
  String get darkMode;
  String get languageSection;
  String get languageLabel;
  String get deviceLanguage;
  String get signOutConfirm;
  String get noMembersYet;
  String get noDescription;
  String createdOn(String date);
  String get channelLabel;
  String blockerRaisedBy(String name);
  String get reportSection;
  String get noReportTitle;
  String get noReportMessage;
  String get tagsLabel;
  String get proofLabel;
  String get linkCouldNotOpen;
  String get voiceLabel;
  String reviewedBy(String name, String date);
  String get add;
  String get signOutQuestion;

  // Roles, statuses, sub-teams
  String role(String value);
  String status(String value);
}

class StringsEn extends AppStrings {
  const StringsEn();

  @override
  Locale get locale => const Locale('en');
  @override
  TextDirection get direction => TextDirection.ltr;
  @override
  String get languageName => 'English';

  // Accounts
  @override
  String get changePinTitle => 'Choose your PIN';
  @override
  String get changePinAction => 'Change PIN';
  @override
  String get changePinMessage =>
      'The PIN you signed in with was set by your leader. Pick one only you know.';
  @override
  String get newPinLabel => 'New PIN';
  @override
  String get confirmPinLabel => 'Repeat the PIN';
  @override
  String get savePin => 'Save PIN';
  @override
  String get pinMismatch => 'The two PINs do not match.';
  @override
  String get pinUpdated => 'PIN saved.';
  @override
  String get tempPinLabel => 'Temporary PIN';
  @override
  String get tempPinHelper =>
      'Six digits or more. Tell the member; they change it on first sign-in.';
  @override
  String get workerUnreachable =>
      'Could not reach the server. Check the connection and try again.';
  @override
  String get workerNotMember => 'You are not a member of this team.';
  @override
  String get workerFailed => 'That did not go through. Try again.';
  @override
  String get resetPin => 'Reset PIN';
  @override
  String pinReset(String name) => 'A new temporary PIN is set for $name.';
  @override
  String get memberNotAdded =>
      'The account was not created. Ask the leader to try again.';
  @override
  String get alreadyMember => 'That name already has a member.';
  @override
  String get lastLeaderOnServer => 'The team needs one leader.';

  // Leader management
  @override
  String get channelFieldLabel => 'Channel';
  @override
  String get noChannelsToPick =>
      'No channel yet. A leader creates one first, then tasks can be filed under it.';
  @override
  String get manage => 'Manage';
  @override
  String get newChannel => 'New channel';
  @override
  String get newSubChannel => 'New sub-channel';
  @override
  String get subChannels => 'Sub-channels';
  @override
  String get editChannel => 'Edit channel';
  @override
  String get deleteChannel => 'Delete channel';
  @override
  String get channelNameLabel => 'Channel name';
  @override
  String get channelNameHint => 'Connectors';
  @override
  String get channelNameRequired => 'A channel needs a name.';
  @override
  String get channelLeadLabel => 'Channel lead';
  @override
  String get noLead => 'No lead';
  @override
  String get saved => 'Saved';
  @override
  String get linkCouldNotOpen => 'That link would not open';
  @override
  String get save => 'Save';
  @override
  String channelSaved(String name) => '$name saved.';
  @override
  String channelDeleted(String name) => '$name deleted.';
  @override
  String deleteChannelTitle(String name) => 'Delete $name?';
  @override
  String deleteChannelMessage(String name, int branches, int reports) {
    final parts = <String>[
      if (branches > 0) branches == 1 ? '1 branch' : '$branches branches',
      if (reports > 0) reports == 1 ? '1 report' : '$reports reports',
    ];
    if (parts.isEmpty) {
      return 'This removes the channel for everyone, along with its tasks.';
    }
    return 'This removes the channel for everyone, along with its tasks and '
        '${parts.join(' and ')} filed under it.';
  }

  @override
  String get deleteChannelConfirm => 'Delete channel';
  @override
  String get removeMember => 'Remove from team';
  @override
  String removeMemberTitle(String name) => 'Remove $name?';
  @override
  String removeMemberMessage(String name) =>
      '$name loses access straight away. The channels they led go back to the '
      'team, their open tasks are left unassigned, and their past reports stay '
      'where they are.';
  @override
  String get removeMemberConfirm => 'Remove member';
  @override
  String memberRemoved(String name) => '$name removed.';
  @override
  String roleChanged(String name, String role) => '$name is now $role.';
  @override
  String get roleChangeFailed =>
      'That change did not go through. Only a leader changes a role, and '
      'nobody changes their own.';
  @override
  String get changeRole => 'Change role';
  @override
  String get channelsLed => 'Channels they lead';
  @override
  String get noChannelsLed => 'Not leading a channel.';
  @override
  String get openWork => 'Open work';
  @override
  String get nothingOpen => 'Nothing open.';
  @override
  String get personActions => 'On this person';
  @override
  String get controlScreen => 'Control';
  @override
  String get controlScreenHint => 'Every channel, what it sits under and who leads it';
  @override
  String get setLead => 'Lead';
  @override
  String get clearLead => 'No lead';
  @override
  String get noChannelsYet => 'No channels yet.';
  @override
  String leadChanged(String channel, String name) => '$channel is led by $name.';
  @override
  String ledBy(String name) => 'Led by $name';
  @override
  String branchCount(int count) => count == 1 ? '1 branch' : '$count branches';
  @override
  String get channelsAddHint =>
      'Open the channel list to add, rename or delete a channel';
  @override
  String get permissionsTitle => 'What they are allowed';
  @override
  String get contributionsTitle => 'What they have done';
  @override
  String reportsFiled(int count) =>
      count == 1 ? '1 report filed' : '$count reports filed';
  @override
  String tasksFinished(int count) =>
      count == 1 ? '1 task finished' : '$count tasks finished';
  @override
  String get nothingYet => 'Nothing yet.';
  @override
  String get roleDefault => 'Role default';
  @override
  String get scopeNone => 'No';
  @override
  String get scopeOwnChannel => 'Own channel';
  @override
  String get scopeTeam => 'Whole team';
  @override
  String get taskSettings => 'This task';
  @override
  String get taskMinWords => 'Minimum words';
  @override
  String get taskMinWordsHelper => 'Empty means the team number';
  @override
  String get taskAudience => 'Alerts reach';
  @override
  String get taskAudienceDefault => 'The team default';
  @override
  String get taskAudienceAssignee => 'The person it is for';
  @override
  String get taskAudienceTeam => 'The whole team';
  @override
  String get taskAudienceChannel => 'Its channel';
  @override
  String get taskAudienceBranch => 'Its branch only';
  @override
  String get taskNeedsText => 'A written report';
  @override
  String get taskNeedsLinks => 'Links';
  @override
  String get taskNeedsProof => 'Proof';
  @override
  String get taskLinkGroups => 'Links, in groups';
  @override
  String get taskLinkGroupName => 'Group name';
  @override
  String get taskLinkGroupLinks => 'Group links';
  @override
  String get addGroup => 'Add group';
  @override
  String get remove => 'Remove';
  @override
  String get proofRequired => 'Proof link (required on this task)';
  @override
  String get voiceRequired => 'Voice note (required on this task)';
  @override
  String get nothingRequired => 'Nothing is required on this task.';
  @override
  String get reportNeedsLink => 'This task needs a link with the report.';
  @override
  String get reportNeedsProof => 'This task needs a voice note with the report.';
  @override
  String get deviceRegistered => 'This device is registered for alerts.';
  @override
  String get deviceNotRegistered =>
      'This device has not registered for alerts, so nothing will arrive here.';
  @override
  String get registerDevice => 'Register';
  @override
  String get deviceRegisteredNow => 'This device is registered now.';
  @override
  String get deviceRegisterFailed =>
      'Could not register this device for alerts.';
  @override
  String get links => 'Links';
  @override
  String get linksHint => 'Every link the team keeps, under its own group';
  @override
  String get addLink => 'Add link';
  @override
  String get linkName => 'Name';
  @override
  String get linkDescription => 'What it is for';
  @override
  String get linkUrl => 'Address';
  @override
  String get linkGroup => 'Group';
  @override
  String get linkGroupHelper => 'A heading like Design or Videos';
  @override
  String get noLinksYet => 'No links yet.';
  @override
  String get ungrouped => 'Ungrouped';
  @override
  String get deleteLink => 'Delete link';
  @override
  String get linkAddFailed => 'The link was not saved.';
  @override
  String get sendTestAlert => 'Send me a test alert';
  @override
  String testAlertSent(int count) => count == 1
      ? 'The Worker sent it to 1 device.'
      : 'The Worker sent it to $count devices.';
  @override
  String testAlertFailed(String why) => 'The Worker refused it: $why';
  @override
  String get optional => 'Optional';
  @override
  String get filesIntoBranch => 'A link, filed into this branch';
  @override
  String get fieldUntitled => 'Untitled field';
  @override
  String reportMissingField(String label) => 'This report needs "$label".';
  @override
  String get taskFields => 'What this task asks for';
  @override
  String get fieldLabel => 'Field label';
  @override
  String get fieldOptions => 'Options';
  @override
  String get fieldOptionsHelper => 'Separated by commas';
  @override
  String get fieldBranch => 'Files into';
  @override
  String get fieldBranchAny => 'No particular branch';
  @override
  String get addField => 'Add field';
  @override
  String get fieldTypeText => 'Written';
  @override
  String get fieldTypeChoice => 'Choice';
  @override
  String get fieldTypeLinks => 'Links';
  @override
  String get fieldTypeImage => 'Image';
  @override
  String get fieldTypeVoice => 'Voice note';
  @override
  String get chooseImage => 'Choose an image';
  @override
  String get recordVoice => 'Record a voice note';
  @override
  String get stopRecording => 'Stop and attach';
  @override
  String get uploading => 'Uploading…';
  @override
  String get appVersionLine => 'This build';
  @override
  String updateAvailable(String version) => 'Update available · $version';
  @override
  String get updateOpenPage => 'Get the new build';
  @override
  String get noVoiceNotesTitle => 'No voice notes in this channel yet';
  @override
  String get noVoiceNotesMessage =>
      "A note recorded in a task's voice field lands here, with the caption its recorder wrote.";
  @override
  String get onTask => 'On';
  @override
  String get fileCouldNotOpen => 'This file could not be opened.';
  @override
  String uploadFailedFor(String label, String reason) =>
      '"$label" did not upload ($reason). Try again.';
  @override
  String get playing => 'Playing…';
  @override
  String get close => 'Close';
  @override
  String get captionLabel => 'Caption';
  @override
  String get captionImageHint => 'What this picture shows';
  @override
  String get captionVoiceHint => 'What this note is about';
  @override
  String get captionLinkHint => 'What this link is';
  @override
  String get linkNameInLinks => 'Name in Links';
  @override
  String get fieldTargetWords => 'Target words for this field';
  @override
  String get fieldTargetWordsHelper =>
      'Optional. The answer is not accepted until it reaches this many words.';
  @override
  String fieldNeedsWords(int count) => '$count words';
  @override
  String fieldTooShort(String label, int min, int current) =>
      '"$label" needs $min words, it has $current.';
  @override
  String get imageAttached => 'Image attached';
  @override
  String answersGiven(int count) => count == 1 ? '1 answer' : '$count answers';
  @override
  String get voiceAttached => 'Voice note attached';
  @override
  String get micRefused =>
      'The microphone is not allowed. Allow it in the phone settings, then record again.';
  @override
  String get playRecording => 'Play the note';
  @override
  String get stopPlaying => 'Stop';
  @override
  String get uploadFailed => 'The file did not upload.';
  @override
  @override
  String get notifyChannelsTitle => 'Channels that reach me';
  @override
  String get notifyPeopleTitle => 'People whose new tasks reach me';
  @override
  String permissionFlag(String wire) => switch (wire) {
    'task.edit' => 'Edit a task',
    'task.delete' => 'Delete a task',
    'task.approve' => 'Approve a report',
    'task.reassign' => 'Reassign a task',
    'channel.manage' => 'Manage channels',
    'member.manage' => 'Manage members',
    'member.permissions' => 'Change permissions',
    'notify.all' => 'Notify the whole team',
    _ => wire,
  };
  @override
  String get lastLeaderBlocked =>
      'The team needs one leader. Make someone else a leader first.';
  @override
  String get deleteTask => 'Delete task';
  @override
  String deleteTaskTitle(String title) => 'Delete "$title"?';
  @override
  String deleteTaskMessage(String title, int reports) {
    if (reports == 0) return 'This removes the task for everyone.';
    return 'This removes the task for everyone, along with ${reports == 1 ? '1 report' : '$reports reports'} filed against it.';
  }

  @override
  String get deleteTaskConfirm => 'Delete task';
  @override
  String taskDeleted(String title) => '"$title" deleted.';
  @override
  String get deleteReport => 'Delete report';
  @override
  String get deleteReportTitle => 'Delete this report?';
  @override
  String get deleteReportMessage =>
      'This removes the report for everyone, and it cannot be brought back.';
  @override
  String get deleteReportConfirm => 'Delete report';
  @override
  String get reportDeleted => 'Report deleted.';
  @override
  String leadAssigned(String name) => '$name now leads this channel.';
  @override
  String get leadCleared => 'This channel has no lead now.';
  @override
  String get onlyLeaderManages => 'Only a leader can change this.';

  @override
  String get tagline => 'Daily reports, tasks and channels for the team.';
  @override
  String get nameLabel => 'Name';
  @override
  String get nameHint => 'Ahmed Ali';
  @override
  String get pinLabel => 'PIN';
  @override
  String get pinHelper => 'At least 6 digits.';
  @override
  String get pinTooShort => 'The PIN must be at least 6 digits.';
  @override
  String get pinNotDigits => 'The PIN must be numbers only, at least 6 digits.';
  @override
  String get nameRequired => 'Enter your name.';
  @override
  String get signIn => 'Sign in';
  @override
  String get firstSignInNote =>
      'The team leader creates accounts. If you do not have one yet, ask your '
      'leader to add you.';
  @override
  String get showPin => 'Show PIN';
  @override
  String get hidePin => 'Hide PIN';

  @override
  String get channels => 'Channels';
  @override
  String get tasks => 'Tasks';
  @override
  String get profile => 'Profile';
  @override
  String get settings => 'Settings';
  @override
  String get signOut => 'Sign out';
  @override
  String get alerts => 'Your alerts';
  @override
  String get noAlerts => 'Nothing has been raised about your work.';
  @override
  String alertKind(String type) => switch (type) {
    'blocker' => 'Blocker',
    'overdue' => 'Overdue',
    _ => 'Alert',
  };

  @override
  String get channelsSection => 'CHANNELS';
  @override
  String branchesCount(int count) =>
      count == 1 ? '1 branch' : '$count branches';
  @override
  String get noBranches => 'No branches';
  @override
  String get unassigned => 'Unassigned';
  @override
  String get channelsExplainer =>
      'Each channel holds the reports of one sub-track. Opening one shows '
      'every report and voice note underneath it, with All, Voice and '
      'Knowledge tabs.';
  @override
  String get statChannels => 'channels';
  @override
  String get statBranches => 'branches';
  @override
  String get statLeads => 'leads';
  @override
  String get noChannelsTitle => 'No channels yet';
  @override
  String get noChannelsMessage =>
      'Channels appear here once the team leader creates them. Each channel '
      'holds the reports of one sub-track.';

  @override
  String get tabAll => 'All';
  @override
  String get tabVoice => 'Voice';
  @override
  String get tabKnowledge => 'Knowledge';
  @override
  String get nothingHereTitle => 'Nothing here yet';
  @override
  String get nothingHereMessage =>
      'Reports and messages for this channel show up here.';
  @override
  String wordsOf(int count, int required) => '$count / $required words';
  @override
  String wordsCount(int count) => count == 1 ? '1 word' : '$count words';
  @override
  String get wordsUnit => 'words';
  @override
  String get approve => 'Approve';
  @override
  String get reject => 'Reject';
  @override
  String get rejectTitle => 'Reject report';
  @override
  String get reasonLabel => 'Reason';
  @override
  String get cancel => 'Cancel';
  @override
  String get couldNotLoad => 'Could not load this';
  @override
  String get tryAgain => 'Try again';

  @override
  String get noTasksTitle => 'No tasks yet';
  @override
  String get noTasksMessage =>
      'Tasks for the whole team appear here, newest deadline first.';
  @override
  String get createFirstTask => 'Create the first task';
  @override
  String get newTask => 'New task';
  @override
  String get start => 'Start';
  @override
  String get report => 'Report';
  @override
  String get blocker => 'Blocker';
  @override
  String get blocked => 'Blocked';
  @override
  String dueDate(String date) => 'due $date';
  @override
  String taskMeta(
    String assignee,
    String channel,
    String milestone,
    String date,
  ) =>
      '${[assignee, if (channel.isNotEmpty) channel, if (milestone.isNotEmpty) milestone].join(' · ')} · due $date';
  @override
  String get reportBlockerTitle => 'Report a blocker';
  @override
  String get blockerQuestion => 'What is blocking you?';
  @override
  String get audienceChannelAndLeader => 'Channel and leader';
  @override
  String get audienceWholeTeam => 'Whole team';
  @override
  String get sendAlert => 'Send alert';
  @override
  String get titleLabel => 'Title';
  @override
  String get descriptionLabel => 'Description';
  @override
  String get milestoneLabel => 'Milestone';
  @override
  String get assigneeLabel => 'Assignee';
  @override
  String get core => 'Core';
  @override
  String get side => 'Side';
  @override
  String get create => 'Create';
  @override
  String get change => 'Change';

  @override
  String reportFor(String task) => 'Report · $task';
  @override
  String get whatYouDid => 'What you did';
  @override
  String get whatYouLearned => 'What you learned';
  @override
  String get blockersOptional => 'Blockers and solutions (optional)';
  @override
  String get tagsOptional => 'Tags, separated by commas (optional)';
  @override
  String get proofOptional => 'Proof link (optional)';
  @override
  String get voiceOptional => 'Voice note link (optional)';
  @override
  String get submitForReview => 'Submit for review';
  @override
  String get required => 'Required.';
  @override
  String get moveUp => 'Move up';
  @override
  String get moveDown => 'Move down';

  @override
  String get history => 'HISTORY';
  @override
  String get noReportsTitle => 'No reports yet';
  @override
  String get noReportsMessage =>
      'Reports you submit show up here with their review status.';
  @override
  String reportsApproved(int approved, int total) =>
      '$approved of $total reports approved';
  @override
  String learned(String text) => 'Learned: $text';
  @override
  String get learnedLabel => 'Learned';
  @override
  String get rejectedLabel => 'Rejected';
  @override
  String rejected(String reason) => 'Rejected: $reason';

  @override
  String get teamSettings => 'TEAM SETTINGS';
  @override
  String get minWordsLabel => 'Minimum report words';
  @override
  String get timezoneLabel => 'Time zone offset in hours';
  @override
  String alertHour(int hour) => 'Daily alert hour: $hour:00';
  @override
  String get blockerAudienceLabel => 'Blocker alerts go to';
  @override
  String get overdueModeLabel => 'Overdue alerts';
  @override
  String get overdueBroadcast => 'Broadcast the names';
  @override
  String get overdueDirect => 'Private message + leader';
  @override
  String get channelLeadReview => 'Channel leads can review their channel';
  @override
  String get saving => 'Saving…';
  @override
  String get teamSettingsSaved => 'Team settings saved.';
  @override
  String get members => 'MEMBERS';
  @override
  String get addMember => 'Add member';
  @override
  String get addMemberTitle => 'Add member';
  @override
  String get nameLatinLabel => 'Name in Latin letters';
  @override
  String get roleLabel => 'Role';
  @override
  @override
  String get notifications => 'NOTIFICATIONS';
  @override
  String get eventBlockers => 'Blockers';
  @override
  String get eventOverdue => 'Overdue tasks';
  @override
  String get eventReportSubmitted => 'Report submitted';
  @override
  String get eventReportRejected => 'Report rejected';
  @override
  String get push => 'Push';
  @override
  String get popup => 'Popup';
  @override
  String get exportTitle => 'Export';
  @override
  String get auditLog => 'Audit log';
  @override
  String get auditLogEmpty => 'Nothing has been recorded yet.';
  @override
  String get auditLogHint => 'Who changed what, newest first.';
  @override
  String get exportCsv => 'CSV';
  @override
  String get exportMarkdown => 'Markdown';
  @override
  String get exportEmpty => 'Nothing to export yet.';
  @override
  String exportSaved(String where) => 'Saved to $where';
  @override
  String get sound => 'Sound';
  @override
  String get notificationsSaved => 'Notification settings saved.';
  @override
  String memberAdded(String name) => '$name added.';
  @override
  String couldNotAdd(String error) => 'Could not add: $error';

  @override
  String topBarSubtitle(String name, String role) => '$name · $role';
  @override
  @override
  String get appearance => 'APPEARANCE';
  @override
  @override
  String get modeLabel => 'Mode';
  @override
  String get systemMode => 'System';
  @override
  String get lightMode => 'Light';
  @override
  String get darkMode => 'Dark';
  @override
  String get languageSection => 'LANGUAGE';
  @override
  String get languageLabel => 'App language';
  @override
  String get deviceLanguage => 'Device language';
  @override
  String get signOutConfirm => 'Sign out';
  @override
  String get signOutQuestion => 'Sign out of TeamPulse?';
  @override
  String get noMembersYet => 'No members yet.';
  @override
  String get noDescription => 'No description.';
  @override
  String createdOn(String date) => 'Created $date';
  @override
  String get channelLabel => 'Channel';
  @override
  String blockerRaisedBy(String name) => 'Raised by $name';
  @override
  String get reportSection => 'REPORT';
  @override
  String get noReportTitle => 'No report yet';
  @override
  String get noReportMessage =>
      'The report appears here once the assignee submits it.';
  @override
  String get tagsLabel => 'Tags';
  @override
  String get proofLabel => 'Proof';
  @override
  String get voiceLabel => 'Voice note';
  @override
  String reviewedBy(String name, String date) => 'Reviewed by $name on $date';
  @override
  @override
  String get add => 'Add';

  @override
  String role(String value) => switch (value) {
    'leader' => 'Leader',
    'subLead' => 'Sub-lead',
    _ => 'Member',
  };
  @override
  String status(String value) => switch (value) {
    'todo' => 'To do',
    'inProgress' => 'In progress',
    'pendingReview' => 'In review',
    'approved' => 'Approved',
    'rejected' => 'Rejected',
    'overdue' => 'Overdue',
    _ => value,
  };
  @override

  @override
  String get authNameLatin =>
      'Use Latin letters for your name, for example "Ahmed Ali".';
  @override
  String authPinTooShort(int min) => 'The PIN must be at least $min digits.';
  @override
  String authNoMembership(String name) =>
      'No membership for "$name" yet. Ask the team leader to add you.';
  @override
  String authNoAccount(String name) =>
      'No account for "$name" yet. Ask the team leader to add you.';
  @override
  String authLoginFailed(String detail) => 'Login failed: $detail';
  @override
  String get authWrongPin => 'Wrong PIN.';
  @override
  String get authNoConnection => 'No connection. Try again.';
  @override
  String get authTooManyAttempts =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String channelsSyncError(String detail) => 'Channels sync error: $detail';
  @override
  String reportsSyncError(String detail) => 'Reports sync error: $detail';
  @override
  String get channelCreateNotAllowed => 'Only a leader can create a channel.';
  @override
  String channelCreateFailed(String detail) =>
      'Failed to create channel: $detail';
  @override
  String get channelChangeNotAllowed => 'Only a leader can change a channel.';
  @override
  String channelSaveFailed(String detail) => 'Failed to save channel: $detail';
  @override
  String get channelLeadNotAllowed => 'Only a leader can hand out a channel.';
  @override
  String channelLeadFailed(String detail) =>
      'Failed to set the channel lead: $detail';
  @override
  String get channelDeleteNotAllowed => 'Only a leader can delete a channel.';
  @override
  String channelDeleteFailed(String detail) =>
      'Failed to delete the channel: $detail';
  @override
  String get reportDeleteNotAllowed => 'Only a leader can delete a report.';
  @override
  String reportDeleteFailed(String detail) =>
      'Failed to delete the report: $detail';

  @override
  String get reportTaskAlreadyPending =>
      'This task is already waiting for review or approved.';
  @override
  String reportTooShort(int min, int current) =>
      'Minimum $min words required (current: $current).';
  @override
  String get reportSubmitted => 'Report submitted for review.';
  @override
  String reportSubmitFailed(String detail) =>
      'Failed to submit report: $detail';
  @override
  String get reportReviewNotAllowed =>
      'You cannot review reports in this channel.';
  @override
  String get reportRejectNeedsReason => 'A rejection needs a reason.';
  @override
  String get reportApproved => 'Report approved.';
  @override
  String get reportRejected => 'Report rejected.';
  @override
  String reportReviewFailed(String detail) => 'Review failed: $detail';

  @override
  String taskSyncError(String detail) => 'Task sync error: $detail';
  @override
  String get taskCreateNotAllowed =>
      'Only a leader or a sub-lead can create core tasks.';
  @override
  String taskCreateFailed(String detail) => 'Failed to create task: $detail';
  @override
  String taskStartFailed(String detail) => 'Failed to start task: $detail';
  @override
  String taskBlockerFailed(String detail) =>
      'Failed to update blocker: $detail';
  @override
  String get taskDeleteNotAllowed => 'Only a leader can delete a task.';
  @override
  String taskDeleteFailed(String detail) =>
      'Failed to delete the task: $detail';
}

class StringsAr extends AppStrings {
  const StringsAr();

  @override
  Locale get locale => const Locale('ar');
  @override
  TextDirection get direction => TextDirection.rtl;
  @override
  String get languageName => 'العربية';

  // Accounts
  @override
  String get changePinTitle => 'اختار رقمك السري';
  @override
  String get changePinAction => 'تغيير الرقم السري';
  @override
  String get changePinMessage =>
      'الرقم اللي دخلت بيه القائد هو اللي حدده. اختار رقم يعرفه انت بس.';
  @override
  String get newPinLabel => 'الرقم السري الجديد';
  @override
  String get confirmPinLabel => 'أعد كتابة الرقم';
  @override
  String get savePin => 'حفظ الرقم';
  @override
  String get pinMismatch => 'الرقمين مش زي بعض.';
  @override
  String get pinUpdated => 'تم حفظ الرقم.';
  @override
  String get tempPinLabel => 'رقم سري مؤقت';
  @override
  String get tempPinHelper =>
      'ستة أرقام أو أكتر. قوله للعضو، وهو بيغيّره أول ما يدخل.';
  @override
  String get workerUnreachable =>
      'مش قادر أوصل للسيرفر. اتأكد من الاتصال وجرب تاني.';
  @override
  String get workerNotMember => 'انت مش عضو في الفريق ده.';
  @override
  String get workerFailed => 'ماحصلش. جرب تاني.';
  @override
  String get resetPin => 'إعادة تعيين الرقم';
  @override
  String pinReset(String name) => 'تم تعيين رقم سري مؤقت جديد لـ $name.';
  @override
  String get memberNotAdded => 'الحساب ماتعملش. قول للقائد يجرب تاني.';
  @override
  String get alreadyMember => 'الاسم ده ليه عضو بالفعل.';
  @override
  String get lastLeaderOnServer => 'الفريق محتاج قائد واحد.';

  // Leader management
  @override
  String get channelFieldLabel => 'القناة';
  @override
  String get noChannelsToPick =>
      'مفيش قناة لسه. القائد يعمل قناة الأول، وبعدها المهام تتحفظ تحتها.';
  @override
  String get manage => 'إدارة';
  @override
  String get newChannel => 'قناة جديدة';
  @override
  String get newSubChannel => 'قناة فرعية جديدة';
  @override
  String get subChannels => 'القنوات الفرعية';
  @override
  String get editChannel => 'تعديل القناة';
  @override
  String get deleteChannel => 'حذف القناة';
  @override
  String get channelNameLabel => 'اسم القناة';
  @override
  String get channelNameHint => 'الموصلات';
  @override
  String get channelNameRequired => 'القناة لازم يكون لها اسم.';
  @override
  String get channelLeadLabel => 'مسؤول القناة';
  @override
  String get noLead => 'بدون مسؤول';
  @override
  String get saved => 'تم الحفظ';
  @override
  String get linkCouldNotOpen => 'الرابط ده مش بيفتح';
  @override
  String get save => 'حفظ';
  @override
  String channelSaved(String name) => 'تم حفظ $name.';
  @override
  String channelDeleted(String name) => 'تم حذف $name.';
  @override
  String deleteChannelTitle(String name) => 'حذف $name؟';
  @override
  String deleteChannelMessage(String name, int branches, int reports) {
    final parts = <String>[
      if (branches > 0)
        branches == 1
            ? 'فرع واحد'
            : branches == 2
            ? 'فرعين'
            : '$branches فروع',
      if (reports > 0)
        reports == 1
            ? 'تقرير واحد'
            : reports == 2
            ? 'تقريرين'
            : '$reports تقارير',
    ];
    if (parts.isEmpty) return 'هيتم حذف القناة للجميع، ومعاها مهامها.';
    return 'هيتم حذف القناة للجميع، ومعاها مهامها و${parts.join(' و')} مسجّلة تحتها.';
  }

  @override
  String get deleteChannelConfirm => 'حذف القناة';
  @override
  String get removeMember => 'إزالة من الفريق';
  @override
  String removeMemberTitle(String name) => 'إزالة $name؟';
  @override
  String removeMemberMessage(String name) =>
      '$name هيفقد الوصول فورًا. القنوات اللي كان قائدها ترجع للفريق، '
      'ومهامه المفتوحة تفضل من غير مسؤول، وتقاريره القديمة تفضل زي ما هي.';
  @override
  String get removeMemberConfirm => 'إزالة العضو';
  @override
  String memberRemoved(String name) => 'تمت إزالة $name.';
  @override
  String roleChanged(String name, String role) => '$name بقى $role.';
  @override
  String get roleChangeFailed =>
      'التغيير ما تمّش. القائد بس هو اللي بيغيّر الدور، ومحدش يغيّر دوره بنفسه.';
  @override
  String get changeRole => 'تغيير الدور';
  @override
  String get channelsLed => 'القنوات اللي بيقودها';
  @override
  String get noChannelsLed => 'مش قائد أي قناة.';
  @override
  String get openWork => 'شغل مفتوح';
  @override
  String get nothingOpen => 'مفيش حاجة مفتوحة.';
  @override
  String get personActions => 'على الشخص ده';
  @override
  String get controlScreen => 'التحكم';
  @override
  String get controlScreenHint => 'كل القنوات، تحت إيه، ومين قائدها';
  @override
  String get setLead => 'القائد';
  @override
  String get clearLead => 'من غير قائد';
  @override
  String get noChannelsYet => 'مفيش قنوات لسه.';
  @override
  String leadChanged(String channel, String name) => '$channel بقى قائدها $name.';
  @override
  String ledBy(String name) => 'قائدها $name';
  @override
  String branchCount(int count) => count == 1 ? 'فرع واحد' : '$count فروع';
  @override
  String get channelsAddHint =>
      'افتح قايمة القنوات عشان تضيف أو تعدّل أو تحذف قناة';
  @override
  String get permissionsTitle => 'مسموح له بإيه';
  @override
  String get contributionsTitle => 'عمل إيه';
  @override
  String reportsFiled(int count) =>
      count == 1 ? 'تقرير واحد اتسلّم' : '$count تقارير اتسلّمت';
  @override
  String tasksFinished(int count) =>
      count == 1 ? 'مهمة واحدة خلصت' : '$count مهام خلصت';
  @override
  String get nothingYet => 'لسه مفيش حاجة.';
  @override
  String get roleDefault => 'افتراضي الدور';
  @override
  String get scopeNone => 'لأ';
  @override
  String get scopeOwnChannel => 'قناته';
  @override
  String get scopeTeam => 'الفريق كله';
  @override
  String get taskSettings => 'المهمة دي';
  @override
  String get taskMinWords => 'أقل عدد كلمات';
  @override
  String get taskMinWordsHelper => 'فاضي يعني رقم الفريق';
  @override
  String get taskAudience => 'التنبيهات توصل لمين';
  @override
  String get taskAudienceDefault => 'افتراضي الفريق';
  @override
  String get taskAudienceAssignee => 'اللي المهمة ليه';
  @override
  String get taskAudienceTeam => 'الفريق كله';
  @override
  String get taskAudienceChannel => 'قناته';
  @override
  String get taskAudienceBranch => 'الفرع بتاعه بس';
  @override
  String get taskNeedsText => 'تقرير مكتوب';
  @override
  String get taskNeedsLinks => 'لينكات';
  @override
  String get taskNeedsProof => 'إثبات';
  @override
  String get taskLinkGroups => 'اللينكات، مجمّعة';
  @override
  String get taskLinkGroupName => 'اسم المجموعة';
  @override
  String get taskLinkGroupLinks => 'لينكات المجموعة';
  @override
  String get addGroup => 'ضيف مجموعة';
  @override
  String get remove => 'شيل';
  @override
  String get proofRequired => 'لينك الإثبات (مطلوب في المهمة دي)';
  @override
  String get voiceRequired => 'رسالة صوتية (مطلوبة في المهمة دي)';
  @override
  String get nothingRequired => 'المهمة دي مش مطلوب فيها حاجة.';
  @override
  String get reportNeedsLink => 'المهمة دي محتاجة لينك مع التقرير.';
  @override
  String get reportNeedsProof => 'المهمة دي محتاجة رسالة صوتية مع التقرير.';
  @override
  String get deviceRegistered => 'الجهاز ده متسجل للتنبيهات.';
  @override
  String get deviceNotRegistered =>
      'الجهاز ده مش متسجل للتنبيهات، فمش هيوصل عليه حاجة.';
  @override
  String get registerDevice => 'سجّل';
  @override
  String get deviceRegisteredNow => 'الجهاز اتسجل دلوقتي.';
  @override
  String get deviceRegisterFailed => 'مقدرتش أسجل الجهاز للتنبيهات.';
  @override
  String get links => 'اللينكات';
  @override
  String get linksHint => 'كل لينك للفريق، تحت مجموعته';
  @override
  String get addLink => 'ضيف لينك';
  @override
  String get linkName => 'الاسم';
  @override
  String get linkDescription => 'بيستعمل في إيه';
  @override
  String get linkUrl => 'العنوان';
  @override
  String get linkGroup => 'المجموعة';
  @override
  String get linkGroupHelper => 'عنوان زي التصميم أو الفيديوهات';
  @override
  String get noLinksYet => 'مفيش لينكات لسه.';
  @override
  String get ungrouped => 'من غير مجموعة';
  @override
  String get deleteLink => 'امسح اللينك';
  @override
  String get linkAddFailed => 'اللينك ما اتسجلش.';
  @override
  String get sendTestAlert => 'ابعتلي تنبيه تجربة';
  @override
  String testAlertSent(int count) => count == 1
      ? 'الوركر بعته لجهاز واحد.'
      : 'الوركر بعته لـ $count أجهزة.';
  @override
  String testAlertFailed(String why) => 'الوركر رفضه: $why';
  @override
  String get optional => 'اختياري';
  @override
  String get filesIntoBranch => 'لينك، بيتحفظ في الفرع ده';
  @override
  String get fieldUntitled => 'خانة من غير عنوان';
  @override
  String reportMissingField(String label) => 'التقرير محتاج "$label".';
  @override
  String get taskFields => 'المهمة دي عايزة إيه';
  @override
  String get fieldLabel => 'عنوان الخانة';
  @override
  String get fieldOptions => 'الاختيارات';
  @override
  String get fieldOptionsHelper => 'بينهم فاصلة';
  @override
  String get fieldBranch => 'بتتحفظ في';
  @override
  String get fieldBranchAny => 'مش فرع معين';
  @override
  String get addField => 'ضيف خانة';
  @override
  String get fieldTypeText => 'كتابة';
  @override
  String get fieldTypeChoice => 'اختيار';
  @override
  String get fieldTypeLinks => 'لينكات';
  @override
  String get fieldTypeImage => 'صورة';
  @override
  String get fieldTypeVoice => 'رسالة صوتية';
  @override
  String get chooseImage => 'اختار صورة';
  @override
  String get recordVoice => 'سجّل رسالة صوتية';
  @override
  String get stopRecording => 'اقفل وارفع';
  @override
  String get uploading => 'بيترفع…';
  @override
  String get appVersionLine => 'الإصدار اللي عندك';
  @override
  String updateAvailable(String version) => 'تحديث متاح · $version';
  @override
  String get updateOpenPage => 'نزّل الإصدار الجديد';
  @override
  String get noVoiceNotesTitle => 'مفيش رسايل صوتية في القناة دي لسه';
  @override
  String get noVoiceNotesMessage =>
      'أي رسالة تتسجل في حقل صوتي في مهمة بتوصل هنا، ومعاها العنوان اللي كاتبه اللي سجلها.';
  @override
  String get onTask => 'في مهمة';
  @override
  String get fileCouldNotOpen => 'الملف ده مش عارف يفتح.';
  @override
  String uploadFailedFor(String label, String reason) =>
      '"$label" مرفعش ($reason). جرّب تاني.';
  @override
  String get playing => 'بيتشغّل…';
  @override
  String get close => 'اقفل';
  @override
  String get captionLabel => 'عنوان المرفق';
  @override
  String get captionImageHint => 'الصورة دي بتوضح إيه';
  @override
  String get captionVoiceHint => 'الرسالة دي عن إيه';
  @override
  String get captionLinkHint => 'اللينك ده إيه';
  @override
  String get linkNameInLinks => 'الاسم في اللينكات';
  @override
  String get fieldTargetWords => 'عدد الكلمات المطلوب للحقل ده';
  @override
  String get fieldTargetWordsHelper =>
      'اختياري. الإجابة مش بتتقبل غير لما توصل للعدد ده.';
  @override
  String fieldNeedsWords(int count) => '$count كلمة';
  @override
  String fieldTooShort(String label, int min, int current) =>
      '"$label" محتاج $min كلمة، وفيه $current.';
  @override
  String get imageAttached => 'فيه صورة مرفقة';
  @override
  String answersGiven(int count) => '$count إجابة';
  @override
  String get voiceAttached => 'فيه رسالة صوتية مرفقة';
  @override
  String get micRefused =>
      'المايك مش مسموح. اسمح له من إعدادات الموبايل وبعدين سجّل تاني.';
  @override
  String get playRecording => 'شغّل التسجيل';
  @override
  String get stopPlaying => 'اقفل';
  @override
  String get uploadFailed => 'الملف ما اترفعش.';
  @override
  @override
  String get notifyChannelsTitle => 'القنوات اللي توصلني';
  @override
  String get notifyPeopleTitle => 'الناس اللي مهامهم الجديدة توصلني';
  @override
  String permissionFlag(String wire) => switch (wire) {
    'task.edit' => 'تعديل مهمة',
    'task.delete' => 'حذف مهمة',
    'task.approve' => 'مراجعة تقرير',
    'task.reassign' => 'تحويل مهمة لحد تاني',
    'channel.manage' => 'إدارة القنوات',
    'member.manage' => 'إدارة الأعضاء',
    'member.permissions' => 'تغيير الصلاحيات',
    'notify.all' => 'تنبيه الفريق كله',
    _ => wire,
  };
  @override
  String get lastLeaderBlocked =>
      'الفريق محتاج قائد واحد على الأقل. خلّي حد تاني قائد الأول.';
  @override
  String get deleteTask => 'حذف المهمة';
  @override
  String deleteTaskTitle(String title) => 'حذف "$title"؟';
  @override
  String deleteTaskMessage(String title, int reports) {
    if (reports == 0) return 'هيتم حذف المهمة للجميع.';
    final count = reports == 1
        ? 'تقرير واحد'
        : reports == 2
        ? 'تقريرين'
        : '$reports تقارير';
    return 'هيتم حذف المهمة للجميع، ومعاها $count مقدّمة عليها.';
  }

  @override
  String get deleteTaskConfirm => 'حذف المهمة';
  @override
  String taskDeleted(String title) => 'تم حذف "$title".';
  @override
  String get deleteReport => 'حذف التقرير';
  @override
  String get deleteReportTitle => 'حذف التقرير ده؟';
  @override
  String get deleteReportMessage =>
      'هيتم حذف التقرير للجميع، ومش هينفع ترجّعه.';
  @override
  String get deleteReportConfirm => 'حذف التقرير';
  @override
  String get reportDeleted => 'تم حذف التقرير.';
  @override
  String leadAssigned(String name) => '$name بقى مسؤول القناة.';
  @override
  String get leadCleared => 'القناة مبقاش لها مسؤول.';
  @override
  String get onlyLeaderManages => 'القائد بس هو اللي يقدر يغيّر ده.';

  @override
  String get tagline => 'تقارير يومية ومهام وقنوات للفريق.';
  @override
  String get nameLabel => 'الاسم';
  @override
  String get nameHint => 'أحمد علي';
  @override
  String get pinLabel => 'الرقم السري';
  @override
  String get pinHelper => '6 أرقام على الأقل.';
  @override
  String get pinTooShort => 'الرقم السري لازم 6 أرقام على الأقل.';
  @override
  String get pinNotDigits => 'الرقم السري لازم أرقام بس، 6 أرقام على الأقل.';
  @override
  String get nameRequired => 'اكتب اسمك.';
  @override
  String get signIn => 'دخول';
  @override
  String get firstSignInNote =>
      'الحساب بيعمله قائد الفريق. لو معندكش حساب، اطلب منه يضيفك.';
  @override
  String get showPin => 'إظهار الرقم';
  @override
  String get hidePin => 'إخفاء الرقم';

  @override
  String get channels => 'القنوات';
  @override
  String get tasks => 'المهام';
  @override
  String get profile => 'حسابي';
  @override
  String get settings => 'الإعدادات';
  @override
  String get signOut => 'خروج';
  @override
  String get alerts => 'تنبيهاتك';
  @override
  String get noAlerts => 'مفيش حاجة اترفعت عن شغلك.';
  @override
  String alertKind(String type) => switch (type) {
    'blocker' => 'عائق',
    'overdue' => 'متأخرة',
    _ => 'تنبيه',
  };

  @override
  String get channelsSection => 'القنوات';
  @override
  String branchesCount(int count) => count == 1 ? 'فرع واحد' : '$count فروع';
  @override
  String get noBranches => 'من غير فروع';
  @override
  String get unassigned => 'من غير مسؤول';
  @override
  String get channelsExplainer =>
      'كل قناة فيها تقارير تراك واحد. لما تفتحها تشوف كل التقارير '
      'والفويسات اللي تحتها، في تابات الكل والصوت والمعرفة.';
  @override
  String get statChannels => 'قنوات';
  @override
  String get statBranches => 'فروع';
  @override
  String get statLeads => 'مسؤولين';
  @override
  String get noChannelsTitle => 'مفيش قنوات لسه';
  @override
  String get noChannelsMessage =>
      'القنوات هتظهر هنا لما قائد الفريق يعملها. كل قناة فيها تقارير '
      'تراك واحد.';

  @override
  String get tabAll => 'الكل';
  @override
  String get tabVoice => 'الصوت';
  @override
  String get tabKnowledge => 'المعرفة';
  @override
  String get nothingHereTitle => 'مفيش حاجة هنا لسه';
  @override
  String get nothingHereMessage => 'تقارير ورسايل القناة دي هتظهر هنا.';
  @override
  String wordsOf(int count, int required) => '$count / $required كلمة';
  @override
  String wordsCount(int count) => '$count كلمة';
  @override
  String get wordsUnit => 'كلمة';
  @override
  String get approve => 'قبول';
  @override
  String get reject => 'رفض';
  @override
  String get rejectTitle => 'رفض التقرير';
  @override
  String get reasonLabel => 'السبب';
  @override
  String get cancel => 'إلغاء';
  @override
  String get couldNotLoad => 'مش قادرين نحمّل ده';
  @override
  String get tryAgain => 'جرّب تاني';

  @override
  String get noTasksTitle => 'مفيش مهام لسه';
  @override
  String get noTasksMessage =>
      'مهام الفريق كلها هتظهر هنا، الأقرب تسليمًا الأول.';
  @override
  String get createFirstTask => 'اعمل أول مهمة';
  @override
  String get newTask => 'مهمة جديدة';
  @override
  String get start => 'ابدأ';
  @override
  String get report => 'تقرير';
  @override
  String get blocker => 'عقبة';
  @override
  String get blocked => 'متوقف';
  @override
  String dueDate(String date) => 'التسليم $date';
  @override
  String taskMeta(
    String assignee,
    String channel,
    String milestone,
    String date,
  ) =>
      '${[assignee, if (channel.isNotEmpty) channel, if (milestone.isNotEmpty) milestone].join(' · ')} · \u2067التسليم $date\u2069';
  @override
  String get reportBlockerTitle => 'بلّغ عن عقبة';
  @override
  String get blockerQuestion => 'إيه اللي واقف في طريقك؟';
  @override
  String get audienceChannelAndLeader => 'القناة والمسؤول';
  @override
  String get audienceWholeTeam => 'الفريق كله';
  @override
  String get sendAlert => 'ابعت التنبيه';
  @override
  String get titleLabel => 'العنوان';
  @override
  String get descriptionLabel => 'الوصف';
  @override
  String get milestoneLabel => 'المرحلة';
  @override
  String get assigneeLabel => 'المسؤول';
  @override
  String get core => 'أساسية';
  @override
  String get side => 'جانبية';
  @override
  String get create => 'إنشاء';
  @override
  String get change => 'تغيير';

  @override
  String reportFor(String task) => 'تقرير · $task';
  @override
  String get whatYouDid => 'عملت إيه';
  @override
  String get whatYouLearned => 'اتعلمت إيه';
  @override
  String get blockersOptional => 'العقبات والحلول (اختياري)';
  @override
  String get tagsOptional => 'تاجات بينهم فاصلة (اختياري)';
  @override
  String get proofOptional => 'لينك الإثبات (اختياري)';
  @override
  String get voiceOptional => 'لينك الفويس (اختياري)';
  @override
  String get submitForReview => 'ابعت للمراجعة';
  @override
  String get required => 'مطلوب.';
  @override
  String get moveUp => 'طلّع';
  @override
  String get moveDown => 'نزّل';

  @override
  String get history => 'السجل';
  @override
  String get noReportsTitle => 'مفيش تقارير لسه';
  @override
  String get noReportsMessage =>
      'التقارير اللي تبعتاها هتظهر هنا مع حالة المراجعة.';
  @override
  String reportsApproved(int approved, int total) =>
      '$approved من $total تقارير مقبولة';
  @override
  String learned(String text) => 'اتعلمت: $text';
  @override
  String get learnedLabel => 'اتعلمت';
  @override
  String get rejectedLabel => 'مرفوض';
  @override
  String rejected(String reason) => 'مرفوض: $reason';

  @override
  String get teamSettings => 'إعدادات الفريق';
  @override
  String get minWordsLabel => 'أقل عدد كلمات للتقرير';
  @override
  String get timezoneLabel => 'فرق التوقيت بالساعات';
  @override
  String alertHour(int hour) => 'ساعة التنبيه اليومي: $hour';
  @override
  String get blockerAudienceLabel => 'تنبيهات العقبات تروح لمين';
  @override
  String get overdueModeLabel => 'تنبيهات التأخير';
  @override
  String get overdueBroadcast => 'أسماء المتأخرين للكل';
  @override
  String get overdueDirect => 'رسالة خاصة + القائد';
  @override
  String get channelLeadReview => 'مسؤول القناة يراجع قناته';
  @override
  String get saving => 'بيتحفظ…';
  @override
  String get teamSettingsSaved => 'إعدادات الفريق اتحفظت.';
  @override
  String get members => 'الأعضاء';
  @override
  String get addMember => 'إضافة عضو';
  @override
  String get addMemberTitle => 'إضافة عضو';
  @override
  String get nameLatinLabel => 'الاسم بحروف إنجليزي';
  @override
  String get roleLabel => 'الدور';
  @override
  @override
  String get notifications => 'الإشعارات';
  @override
  String get eventBlockers => 'العقبات';
  @override
  String get eventOverdue => 'المهام المتأخرة';
  @override
  String get eventReportSubmitted => 'تقرير اتبعت';
  @override
  String get eventReportRejected => 'تقرير اترفض';
  @override
  String get push => 'إشعار';
  @override
  String get popup => 'منبثقة';
  @override
  String get exportTitle => 'تصدير';
  @override
  String get auditLog => 'سجل التغييرات';
  @override
  String get auditLogEmpty => 'مفيش حاجة متسجلة لسه.';
  @override
  String get auditLogHint => 'مين غيّر إيه، الأحدث الأول.';
  @override
  String get exportCsv => 'CSV';
  @override
  String get exportMarkdown => 'Markdown';
  @override
  String get exportEmpty => 'مفيش حاجة تتصدّر لسه.';
  @override
  String exportSaved(String where) => 'اتحفظ في $where';
  @override
  String get sound => 'صوت';
  @override
  String get notificationsSaved => 'إعدادات الإشعارات اتحفظت.';
  @override
  String memberAdded(String name) => '$name اتضاف.';
  @override
  String couldNotAdd(String error) => 'مش قادرين نضيف: $error';

  @override
  String topBarSubtitle(String name, String role) => '$name · $role';
  @override
  @override
  String get appearance => 'المظهر';
  @override
  @override
  String get modeLabel => 'الوضع';
  @override
  String get systemMode => 'حسب الجهاز';
  @override
  String get lightMode => 'نهاري';
  @override
  String get darkMode => 'ليلي';
  @override
  String get languageSection => 'اللغة';
  @override
  String get languageLabel => 'لغة التطبيق';
  @override
  String get deviceLanguage => 'لغة الجهاز';
  @override
  String get signOutConfirm => 'خروج';
  @override
  String get signOutQuestion => 'تخرج من TeamPulse؟';
  @override
  String get noMembersYet => 'مفيش أعضاء لسه.';
  @override
  String get noDescription => 'مفيش وصف.';
  @override
  String createdOn(String date) => 'اتعملت $date';
  @override
  String get channelLabel => 'القناة';
  @override
  String blockerRaisedBy(String name) => 'رفعها $name';
  @override
  String get reportSection => 'التقرير';
  @override
  String get noReportTitle => 'مفيش تقرير لسه';
  @override
  String get noReportMessage => 'التقرير هيظهر هنا لما المسؤول يبعته.';
  @override
  String get tagsLabel => 'تاجات';
  @override
  String get proofLabel => 'الإثبات';
  @override
  String get voiceLabel => 'الفويس';
  @override
  String reviewedBy(String name, String date) => 'راجعها $name في $date';
  @override
  @override
  String get add => 'إضافة';

  @override
  String role(String value) => switch (value) {
    'leader' => 'قائد',
    'subLead' => 'قائد مساعد',
    _ => 'عضو',
  };
  @override
  String status(String value) => switch (value) {
    'todo' => 'للتنفيذ',
    'inProgress' => 'قيد العمل',
    'pendingReview' => 'قيد المراجعة',
    'approved' => 'مقبول',
    'rejected' => 'مرفوض',
    'overdue' => 'متأخر',
    _ => value,
  };
  @override

  @override
  String get authNameLatin => 'اكتب اسمك بحروف إنجليزية، زي "Ahmed Ali".';
  @override
  String authPinTooShort(int min) => 'الرقم السري لازم $min أرقام على الأقل.';
  @override
  String authNoMembership(String name) =>
      'مفيش عضوية لـ"$name" لحد الآن. اطلب من قائد الفريق يضيفك.';
  @override
  String authNoAccount(String name) =>
      'مفيش حساب لـ"$name" لحد الآن. اطلب من قائد الفريق يضيفك.';
  @override
  String authLoginFailed(String detail) => 'الدخول ماحصلش: $detail';
  @override
  String get authWrongPin => 'الرقم السري غلط.';
  @override
  String get authNoConnection => 'مفيش اتصال. جرب تاني.';
  @override
  String get authTooManyAttempts => 'محاولات كتير. استنى شوية وجرب تاني.';

  @override
  String channelsSyncError(String detail) => 'مشكلة في مزامنة القنوات: $detail';
  @override
  String reportsSyncError(String detail) => 'مشكلة في مزامنة التقارير: $detail';
  @override
  String get channelCreateNotAllowed => 'إنشاء القنوات للقائد بس.';
  @override
  String channelCreateFailed(String detail) => 'إنشاء القناة ماحصلش: $detail';
  @override
  String get channelChangeNotAllowed => 'تعديل القناة للقائد بس.';
  @override
  String channelSaveFailed(String detail) => 'حفظ القناة ماحصلش: $detail';
  @override
  String get channelLeadNotAllowed => 'تسليم القناة لقائد للقائد بس.';
  @override
  String channelLeadFailed(String detail) =>
      'تحديد قائد القناة ماحصلش: $detail';
  @override
  String get channelDeleteNotAllowed => 'حذف القناة للقائد بس.';
  @override
  String channelDeleteFailed(String detail) => 'حذف القناة ماحصلش: $detail';
  @override
  String get reportDeleteNotAllowed => 'حذف التقرير للقائد بس.';
  @override
  String reportDeleteFailed(String detail) => 'حذف التقرير ماحصلش: $detail';

  @override
  String get reportTaskAlreadyPending =>
      'المهمة دي في المراجعة أو معتمدة خلاص.';
  @override
  String reportTooShort(int min, int current) =>
      'لازم $min كلمة على الأقل (كتبت $current).';
  @override
  String get reportSubmitted => 'التقرير اتبعت للمراجعة.';
  @override
  String reportSubmitFailed(String detail) => 'إرسال التقرير ماحصلش: $detail';
  @override
  String get reportReviewNotAllowed => 'مش من حقك تراجع تقارير في القناة دي.';
  @override
  String get reportRejectNeedsReason => 'الرفض محتاج سبب.';
  @override
  String get reportApproved => 'التقرير اتعتمد.';
  @override
  String get reportRejected => 'التقرير اترفض.';
  @override
  String reportReviewFailed(String detail) => 'المراجعة ماحصلتش: $detail';

  @override
  String taskSyncError(String detail) => 'مشكلة في مزامنة المهام: $detail';
  @override
  String get taskCreateNotAllowed =>
      'إنشاء المهام الأساسية للقائد أو نائبه بس.';
  @override
  String taskCreateFailed(String detail) => 'إنشاء المهمة ماحصلش: $detail';
  @override
  String taskStartFailed(String detail) => 'بدء المهمة ماحصلش: $detail';
  @override
  String taskBlockerFailed(String detail) => 'تحديث العائق ماحصلش: $detail';
  @override
  String get taskDeleteNotAllowed => 'حذف المهمة للقائد بس.';
  @override
  String taskDeleteFailed(String detail) => 'حذف المهمة ماحصلش: $detail';
}

class AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'en' || locale.languageCode == 'ar';

  @override
  Future<AppStrings> load(Locale locale) async =>
      locale.languageCode == 'ar' ? const StringsAr() : const StringsEn();

  @override
  bool shouldReload(AppStringsDelegate old) => false;
}

extension AppStringsContext on BuildContext {
  AppStrings get strings =>
      Localizations.of<AppStrings>(this, AppStrings) ?? const StringsEn();
}

/// Words a cubit raises, resolved by the screen that shows them.
typedef MessageText = String Function(AppStrings s);
