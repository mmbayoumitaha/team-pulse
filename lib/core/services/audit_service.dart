import 'package:cloud_firestore/cloud_firestore.dart';

class AuditService {
  final FirebaseFirestore _firestore;

  AuditService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> logChange({
    required String actorId,
    required String actorName,
    required String action,
    required String target,
    required Map<String, dynamic> before,
    required Map<String, dynamic> after,
  }) async {
    await _firestore.collection('audit_logs').add({
      'actorId': actorId,
      'actorName': actorName,
      'action': action,
      'target': target,
      'before': before,
      'after': after,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
