import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskType { core, side }

enum TaskStatus { todo, inProgress, pendingReview, approved, rejected, overdue }

/// Who a task's alerts reach. The task's creator picks it; the team settings
/// are only the starting point. A person who turned that kind of alert off, or
/// muted the channel or the person, still hears nothing - the task's choice can
/// narrow the list, never override somebody's no.
enum TaskAudience { assignee, team, channel, branch }

/// One field the task asks for. The creator decides the list; the report form
/// renders it, so a task can ask for a choice, a written answer, or a link
/// that files itself into a branch.
enum TaskFieldType { text, choice, links, image, voice }

class TaskField {
  /// Stable across edits, so an answer already written keeps pointing at the
  /// field it was written for.
  final String id;
  final TaskFieldType type;
  final String label;
  final bool required;

  /// For a choice field: the options, in the order the creator put them.
  final List<String> options;

  /// For a links field: the branch the links file into, as a channel path.
  final List<String> targetPath;

  /// For a text field: the word minimum, when the creator set one.
  final int? minWords;

  const TaskField({
    required this.id,
    required this.type,
    required this.label,
    this.required = false,
    this.options = const [],
    this.targetPath = const [],
    this.minWords,
  });

  factory TaskField.fromMap(Map<String, dynamic> map) => TaskField(
    id: '${map['id'] ?? ''}',
    type: TaskFieldType.values.firstWhere(
      (t) => t.name == map['type'],
      orElse: () => TaskFieldType.text,
    ),
    label: '${map['label'] ?? ''}',
    required: map['required'] == true,
    options: List<String>.from(map['options'] ?? const []),
    targetPath: List<String>.from(map['targetPath'] ?? const []),
    minWords: map['minWords'] is int ? map['minWords'] as int : null,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type.name,
    'label': label,
    'required': required,
    if (options.isNotEmpty) 'options': options,
    if (targetPath.isNotEmpty) 'targetPath': targetPath,
    if (minWords != null) 'minWords': minWords,
  };
}

/// The fields a task actually asks for. A task that has never been given a
/// field list keeps the three switches it always had, expressed as fields -
/// one mechanism in the report form, two ways of describing it.
List<TaskField> effectiveFields(TaskModel task) {
  if (task.fields.isNotEmpty) return task.fields;
  return [
    TaskField(
      id: 'text',
      type: TaskFieldType.text,
      label: 'What you did',
      required: task.requireText ?? true,
      minWords: task.minWords,
    ),
    TaskField(
      id: 'links',
      type: TaskFieldType.links,
      label: 'Proof link',
      required: task.requireLinks ?? false,
    ),
    TaskField(
      id: 'voice',
      type: TaskFieldType.text,
      label: 'Voice note link',
      required: task.requireProof ?? false,
    ),
  ];
}

/// One named group of links on a task, so the proof for a piece of work sits
/// together under a name the creator chose.
class TaskLinkGroup {
  final String name;
  final List<String> links;

  const TaskLinkGroup({required this.name, this.links = const []});

  factory TaskLinkGroup.fromMap(Map<String, dynamic> map) => TaskLinkGroup(
    name: '${map['name'] ?? ''}',
    links: List<String>.from(map['links'] ?? const []),
  );

  Map<String, dynamic> toMap() => {'name': name, 'links': links};
}

class TaskModel {
  final String id;
  final String title;
  final String description;
  final TaskType type;
  final TaskStatus status;
  final String assignedTo;
  final String createdBy;
  final String milestone;
  final List<String> channelPath;
  final DateTime dueDate;
  final bool hasBlocker;

  /// Set once a report has been handed in. The rules refuse to delete a task
  /// carrying it, whoever asks, so submitted work cannot be erased.
  final bool hasReports;
  final String? blockerNote;

  /// Who raised the current blocker, and when the task was created.
  final String? blockerBy;
  final DateTime? createdAt;

  /// The task's own settings. Null means "use the team's default", which is
  /// what a task created before these existed keeps doing.
  ///
  /// What a report on this task must hand in. Text carries the word minimum
  /// inside it, so "150 words, required" and "text not required" are one
  /// mechanism rather than two settings that can disagree.
  final bool? requireText;
  final bool? requireLinks;
  final bool? requireProof;
  final int? minWords;
  final int? reminderHours;
  final TaskAudience? audience;
  final List<TaskLinkGroup> linkGroups;

  /// What this task asks the person to hand in, in the creator's order.
  final List<TaskField> fields;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.assignedTo,
    required this.createdBy,
    required this.milestone,
    required this.channelPath,
    required this.dueDate,
    this.hasBlocker = false,
    this.hasReports = false,
    this.blockerNote,
    this.blockerBy,
    this.createdAt,
    this.requireText,
    this.requireLinks,
    this.requireProof,
    this.minWords,
    this.reminderHours,
    this.audience,
    this.linkGroups = const [],
    this.fields = const [],
  });

  bool get canSubmitReport =>
      status == TaskStatus.todo ||
      status == TaskStatus.inProgress ||
      status == TaskStatus.rejected ||
      status == TaskStatus.overdue;

  factory TaskModel.fromMap(String id, Map<String, dynamic> map) => TaskModel(
    id: id,
    title: map['title'] ?? '',
    description: map['description'] ?? '',
    type: map['type'] == 'side' ? TaskType.side : TaskType.core,
    status: TaskStatus.values.firstWhere(
      (e) => e.name == map['status'],
      orElse: () => TaskStatus.todo,
    ),
    assignedTo: map['assignedTo'] ?? '',
    createdBy: map['createdBy'] ?? '',
    milestone: map['milestone'] ?? '',
    channelPath: List<String>.from(map['channelPath'] ?? const []),
    dueDate: (map['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
    hasBlocker: map['hasBlocker'] ?? false,
    hasReports: map['hasReports'] ?? false,
    blockerNote: map['blockerNote'],
    blockerBy: map['blockerBy'],
    createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    requireText: map['requireText'] is bool ? map['requireText'] as bool : null,
    requireLinks: map['requireLinks'] is bool
        ? map['requireLinks'] as bool
        : null,
    requireProof: map['requireProof'] is bool
        ? map['requireProof'] as bool
        : null,
    minWords: map['minWords'] is int ? map['minWords'] as int : null,
    reminderHours: map['reminderHours'] is int
        ? map['reminderHours'] as int
        : null,
    audience: TaskAudience.values
        .where((a) => a.name == map['audience'])
        .firstOrNull,
    linkGroups: [
      for (final group in (map['linkGroups'] as List? ?? const []))
        if (group is Map)
          TaskLinkGroup.fromMap(Map<String, dynamic>.from(group)),
    ],
    fields: [
      for (final field in (map['fields'] as List? ?? const []))
        if (field is Map) TaskField.fromMap(Map<String, dynamic>.from(field)),
    ],
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'type': type.name,
    'status': status.name,
    'assignedTo': assignedTo,
    'createdBy': createdBy,
    'milestone': milestone,
    'channelPath': channelPath,
    'dueDate': Timestamp.fromDate(dueDate),
    'hasBlocker': hasBlocker,
    if (hasReports) 'hasReports': hasReports,
    'blockerNote': blockerNote,
    if (blockerBy != null) 'blockerBy': blockerBy,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    if (requireText != null) 'requireText': requireText,
    if (requireLinks != null) 'requireLinks': requireLinks,
    if (requireProof != null) 'requireProof': requireProof,
    if (minWords != null) 'minWords': minWords,
    if (reminderHours != null) 'reminderHours': reminderHours,
    if (audience != null) 'audience': audience!.name,
    if (linkGroups.isNotEmpty)
      'linkGroups': [for (final group in linkGroups) group.toMap()],
    if (fields.isNotEmpty) 'fields': [for (final f in fields) f.toMap()],
  };
}
