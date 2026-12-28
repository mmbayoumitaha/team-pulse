import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../reports/data/models/report_model.dart';

/// The signed-in member's own reports, newest first.
class MyReportsCubit extends Cubit<List<ReportModel>> {
  final FirebaseFirestore _firestore;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  MyReportsCubit({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      super(const []);

  void watch(String userId) {
    _sub?.cancel();
    _sub = _firestore
        .collection('reports')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snap) {
          final reports =
              snap.docs.map((d) => ReportModel.fromMap(d.id, d.data())).toList()
                ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
          emit(reports);
        }, onError: (_) {});
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
