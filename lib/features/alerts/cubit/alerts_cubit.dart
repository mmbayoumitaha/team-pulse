import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/alert_model.dart';

/// The alerts about the member's own tasks, newest first.
///
/// Two reads: the tasks assigned to the member, then the alerts that point at
/// them. Alerts carry a task id and no recipient, so the task is what ties an
/// alert to a person.
class AlertsCubit extends Cubit<List<AlertModel>> {
  AlertsCubit({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore,
      super(const []);

  final FirebaseFirestore? _firestoreOverride;
  StreamSubscription<List<AlertModel>>? _sub;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  void watch(String userId) {
    _sub?.cancel();
    _sub = _watch(userId).listen(emit, onError: (_) {});
  }

  Stream<List<AlertModel>> _watch(String userId) async* {
    yield const [];
    await for (final tasks
        in _firestore
            .collection('tasks')
            .where('assignedTo', isEqualTo: userId)
            .snapshots()) {
      final ids = tasks.docs.map((d) => d.id).toSet();
      if (ids.isEmpty) {
        yield const [];
        continue;
      }
      final alerts = await _firestore
          .collection('alerts')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      yield [
        for (final doc in alerts.docs)
          if (ids.contains((doc.data()['taskId'] ?? '').toString()))
            AlertModel.fromMap(doc.id, doc.data()),
      ];
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
