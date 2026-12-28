import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/i18n/strings.dart';

import '../../../core/config/app_config_model.dart';
import '../data/models/task_model.dart';

abstract class TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;

  TaskLoaded(this.tasks);
}

class TaskError extends TaskState {
  final MessageText message;

  TaskError(this.message);
}

class TaskCubit extends Cubit<TaskState> {
  final FirebaseFirestore? _firestoreOverride;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  TaskCubit({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore,
      super(TaskLoading());

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  void watchTasks() {
    _sub?.cancel();
    _sub = _firestore
        .collection('tasks')
        .orderBy('dueDate')
        .snapshots()
        .listen(
          (snap) => emit(
            TaskLoaded(
              snap.docs.map((d) => TaskModel.fromMap(d.id, d.data())).toList(),
            ),
          ),
          onError: (e) => emit(TaskError((s) => s.taskSyncError('$e'))),
        );
  }

  Future<void> createTask(TaskModel task, {required bool canCreateCore}) async {
    try {
      if (task.type == TaskType.core && !canCreateCore) {
        emit(TaskError((s) => s.taskCreateNotAllowed));
        return;
      }
      await _firestore.collection('tasks').add({
        ...task.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      emit(TaskError((s) => s.taskCreateFailed('$e')));
    }
  }

  Future<void> startTask(TaskModel task) async {
    try {
      await _firestore.collection('tasks').doc(task.id).update({
        'status': TaskStatus.inProgress.name,
      });
    } catch (e) {
      emit(TaskError((s) => s.taskStartFailed('$e')));
    }
  }

  /// Raises or clears a blocker. Returns false when Firestore refused the
  /// write, so a caller never tells the team about a blocker that was not
  /// recorded - which is exactly what happened to a member while the live
  /// rules were rejecting their updates.
  Future<bool> setBlocker({
    required TaskModel task,
    required bool hasBlocker,
    required BlockerAudience audience,
    String? note,
    String? raisedBy,
  }) async {
    try {
      await _firestore.collection('tasks').doc(task.id).update({
        'hasBlocker': hasBlocker,
        'blockerNote': hasBlocker ? note?.trim() : null,
        'blockerBy': hasBlocker ? raisedBy : null,
      });
      if (hasBlocker) {
        await _firestore.collection('alerts').add({
          'type': 'blocker',
          'taskId': task.id,
          'audience': audience.name,
          'channelPath': task.channelPath,
          'message': note?.trim() ?? '',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return true;
    } catch (e) {
      emit(TaskError((s) => s.taskBlockerFailed('$e')));
      return false;
    }
  }

  /// Deletes a task together with the reports filed against it and the alerts
  /// it raised, so nothing is left hanging off it.
  Future<void> deleteTask(TaskModel task, {required bool isLeader}) async {
    if (!isLeader) {
      emit(TaskError((s) => s.taskDeleteNotAllowed));
      return;
    }
    try {
      final batch = _firestore.batch();
      final reports = await _firestore
          .collection('reports')
          .where('taskId', isEqualTo: task.id)
          .get();
      for (final doc in reports.docs) {
        batch.delete(doc.reference);
      }
      final alerts = await _firestore
          .collection('alerts')
          .where('taskId', isEqualTo: task.id)
          .get();
      for (final doc in alerts.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_firestore.collection('tasks').doc(task.id));
      await batch.commit();
    } catch (e) {
      emit(TaskError((s) => s.taskDeleteFailed('$e')));
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
