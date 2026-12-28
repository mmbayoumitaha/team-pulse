import 'package:cloud_firestore/cloud_firestore.dart';

/// One alert raised about a task: a blocker somebody hit, or a task that went
/// past its due date. The Worker and the app both write them; this is the
/// member's view of the ones that concern their own work.
class AlertModel {
  const AlertModel({
    required this.id,
    required this.type,
    required this.taskId,
    required this.message,
    this.createdAt,
  });

  final String id;

  /// `blocker` or `overdue`.
  final String type;
  final String taskId;
  final String message;
  final DateTime? createdAt;

  factory AlertModel.fromMap(String id, Map<String, dynamic> map) => AlertModel(
    id: id,
    type: (map['type'] ?? '').toString(),
    taskId: (map['taskId'] ?? '').toString(),
    message: (map['message'] ?? '').toString(),
    createdAt: switch (map['createdAt']) {
      Timestamp t => t.toDate(),
      String s => DateTime.tryParse(s),
      _ => null,
    },
  );
}
