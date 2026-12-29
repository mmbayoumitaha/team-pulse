import 'package:cloud_firestore/cloud_firestore.dart';

enum ReportStatus { pendingReview, approved, rejected }

enum EntryType { report, message, voice }

class ReportModel {
  final String id;
  final String taskId;
  final String userId;
  final String userName;
  final List<String> channelPath;
  final EntryType entryType;
  final String whatDone;

  /// What was written into each of the task's own fields, by field id. A task
  /// that asks for a choice or a link keeps the answer here, so the report is
  /// the shape the creator designed rather than two fixed boxes.
  final Map<String, String> answers;

  /// The label and the kind of each field the answers belong to, carried with
  /// the report so a card can say "Screenshot of the result" and know it holds
  /// an image without reading the task.
  final Map<String, String> fieldLabels;
  final Map<String, String> fieldKinds;

  /// What the person wrote above each attachment: what the picture shows, what
  /// the voice note is about, the name the link is filed under. It travels
  /// with the report so the caption is there wherever the file is.
  final Map<String, String> captions;

  /// How long each recorded note runs, in seconds, by field id. The row that
  /// plays it says how long it is, and the number is the recorder's, not a
  /// guess.
  final Map<String, int> durations;

  /// The task this report answers, by its name, so a row can say which piece
  /// of work the note belongs to without reading the task first.
  final String taskTitle;
  final String whatLearned;
  final List<String> tags;
  final String? blockersSolutions;
  final String? proofUrl;
  final String? voiceUrl;
  final int? voiceDurationSec;
  final ReportStatus status;
  final String? rejectReason;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final int wordCount;
  final DateTime submittedAt;

  const ReportModel({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.userName,
    required this.channelPath,
    this.entryType = EntryType.report,
    required this.whatDone,
    required this.whatLearned,
    this.tags = const [],
    this.blockersSolutions,
    this.proofUrl,
    this.voiceUrl,
    this.voiceDurationSec,
    this.status = ReportStatus.pendingReview,
    this.rejectReason,
    this.reviewedBy,
    this.reviewedAt,
    this.answers = const {},
    this.fieldLabels = const {},
    this.fieldKinds = const {},
    this.captions = const {},
    this.durations = const {},
    this.taskTitle = '',
    required this.wordCount,
    required this.submittedAt,
  });

  factory ReportModel.fromMap(String id, Map<String, dynamic> map) =>
      ReportModel(
        id: id,
        taskId: map['taskId'] ?? '',
        userId: map['userId'] ?? '',
        userName: map['userName'] ?? '',
        channelPath: List<String>.from(map['channelPath'] ?? const []),
        entryType: EntryType.values.firstWhere(
          (e) => e.name == map['entryType'],
          orElse: () => EntryType.report,
        ),
        whatDone: map['whatDone'] ?? '',
        answers: {
          for (final entry in (map['answers'] as Map? ?? const {}).entries)
            '${entry.key}': '${entry.value}',
        },
        fieldLabels: {
          for (final entry in (map['fieldLabels'] as Map? ?? const {}).entries)
            '${entry.key}': '${entry.value}',
        },
        fieldKinds: {
          for (final entry in (map['fieldKinds'] as Map? ?? const {}).entries)
            '${entry.key}': '${entry.value}',
        },
        captions: {
          for (final entry in (map['captions'] as Map? ?? const {}).entries)
            '${entry.key}': '${entry.value}',
        },
        durations: {
          for (final entry in (map['durations'] as Map? ?? const {}).entries)
            '${entry.key}': int.tryParse('${entry.value}') ?? 0,
        },
        taskTitle: '${map['taskTitle'] ?? ''}',
        whatLearned: map['whatLearned'] ?? '',
        tags: List<String>.from(map['tags'] ?? const []),
        blockersSolutions: map['blockersSolutions'],
        proofUrl: map['proofUrl'],
        voiceUrl: map['voiceUrl'],
        voiceDurationSec: map['voiceDurationSec'],
        status: ReportStatus.values.firstWhere(
          (e) => e.name == map['status'],
          orElse: () => ReportStatus.pendingReview,
        ),
        rejectReason: map['rejectReason'],
        reviewedBy: map['reviewedBy'],
        reviewedAt: (map['reviewedAt'] as Timestamp?)?.toDate(),
        wordCount: map['wordCount'] ?? 0,
        submittedAt:
            (map['submittedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
    if (answers.isNotEmpty) 'answers': answers,
    if (fieldLabels.isNotEmpty) 'fieldLabels': fieldLabels,
    if (fieldKinds.isNotEmpty) 'fieldKinds': fieldKinds,
    if (captions.isNotEmpty) 'captions': captions,
    if (durations.isNotEmpty) 'durations': durations,
    if (taskTitle.isNotEmpty) 'taskTitle': taskTitle,
    'taskId': taskId,
    'userId': userId,
    'userName': userName,
    'channelPath': channelPath,
    'entryType': entryType.name,
    'whatDone': whatDone,
    'whatLearned': whatLearned,
    'tags': tags,
    'blockersSolutions': blockersSolutions,
    'proofUrl': proofUrl,
    'voiceUrl': voiceUrl,
    'voiceDurationSec': voiceDurationSec,
    'status': status.name,
    'rejectReason': rejectReason,
    if (reviewedBy != null) 'reviewedBy': reviewedBy,
    if (reviewedAt != null) 'reviewedAt': Timestamp.fromDate(reviewedAt!),
    'wordCount': wordCount,
    'submittedAt': Timestamp.fromDate(submittedAt),
  };
}
