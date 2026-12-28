import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/i18n/strings.dart';
import '../data/models/report_model.dart';

abstract class TaskReportsState {}

class TaskReportsLoading extends TaskReportsState {}

class TaskReportsError extends TaskReportsState {
  TaskReportsError(this.message);

  final MessageText message;
}

class TaskReportsLoaded extends TaskReportsState {
  TaskReportsLoaded(this.reports);

  /// Newest first.
  final List<ReportModel> reports;

  ReportModel? get latest => reports.isEmpty ? null : reports.first;
}

/// The reports submitted for one task.
class TaskReportsCubit extends Cubit<TaskReportsState> {
  TaskReportsCubit({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore,
      super(TaskReportsLoading());

  final FirebaseFirestore? _firestoreOverride;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  void watch(String taskId) {
    _sub?.cancel();
    _sub = _firestore
        .collection('reports')
        .where('taskId', isEqualTo: taskId)
        .snapshots()
        .listen(
          (snap) {
            final reports =
                snap.docs
                    .map((d) => ReportModel.fromMap(d.id, d.data()))
                    .toList()
                  ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
            emit(TaskReportsLoaded(reports));
          },
          onError: (e) =>
              emit(TaskReportsError((s) => s.reportsSyncError('$e'))),
        );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
