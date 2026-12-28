import 'package:cloud_firestore/cloud_firestore.dart';

class AuditService {
  final FirebaseFirestore? _firestoreOverride;

  AuditService({FirebaseFirestore? firestore}) : _firestoreOverride = firestore;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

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
