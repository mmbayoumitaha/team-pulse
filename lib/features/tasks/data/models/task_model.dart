import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskType { core, side }

enum TaskStatus { todo, inProgress, pendingReview, approved, rejected, overdue }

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
  final String? blockerNote;

  /// Who raised the current blocker, and when the task was created.
  final String? blockerBy;
  final DateTime? createdAt;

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
    this.blockerNote,
    this.blockerBy,
    this.createdAt,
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
    blockerNote: map['blockerNote'],
    blockerBy: map['blockerBy'],
    createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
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
    'blockerNote': blockerNote,
    if (blockerBy != null) 'blockerBy': blockerBy,
    if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
  };
}
