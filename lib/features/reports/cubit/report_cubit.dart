import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/policies/policy_engine.dart';
import '../../auth/data/models/user_model.dart';
import '../../tasks/data/models/task_model.dart';
import '../data/models/report_model.dart';

abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportSuccess extends ReportState {
  final String message;

  ReportSuccess(this.message);
}

class ReportError extends ReportState {
  final String error;

  ReportError(this.error);
}

class ReportCubit extends Cubit<ReportState> {
  final FirebaseFirestore? _firestoreOverride;

  ReportCubit({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore,
      super(ReportInitial());

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  int countMeaningfulWords(String whatDone, String whatLearned) {
    final combined = '$whatDone $whatLearned'
        .replaceAll(RegExp(r'https?://\S+'), ' ')
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
        .trim();
    if (combined.isEmpty) return 0;
    return combined.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }

  Future<void> submitReport({
    required TaskModel task,
    required String userId,
    required String userName,
    required AppConfigModel config,
    required String whatDone,
    required String whatLearned,
    List<String> tags = const [],
    String? blockersSolutions,
    String? proofUrl,
    String? voiceUrl,
    int? voiceDurationSec,
  }) async {
    try {
      if (!task.canSubmitReport) {
        emit(ReportError('Task is already pending review or approved.'));
        return;
      }

      final wordCount = countMeaningfulWords(whatDone, whatLearned);
      if (wordCount < config.minReportWords) {
        emit(
          ReportError(
            'Minimum ${config.minReportWords} words required '
            '(current: $wordCount).',
          ),
        );
        return;
      }

      emit(ReportLoading());
      final report = ReportModel(
        id: '',
        taskId: task.id,
        userId: userId,
        userName: userName,
        channelPath: task.channelPath,
        entryType: voiceUrl == null ? EntryType.report : EntryType.voice,
        whatDone: whatDone,
        whatLearned: whatLearned,
        tags: tags,
        blockersSolutions: blockersSolutions,
        proofUrl: proofUrl,
        voiceUrl: voiceUrl,
        voiceDurationSec: voiceDurationSec,
        wordCount: wordCount,
        submittedAt: DateTime.now(),
      );
      await _firestore.collection('reports').add(report.toMap());
      await _firestore.collection('tasks').doc(task.id).update({
        'status': TaskStatus.pendingReview.name,
      });
      emit(ReportSuccess('Report submitted for review.'));
    } catch (e) {
      emit(ReportError('Failed to submit report: $e'));
    }
  }

  /// Approving closes the task; rejecting sends it back to overdue with the
  /// reviewer's reason, as the spec requires.
  Future<void> reviewReport({
    required ReportModel report,
    required bool approve,
    required String rejectReason,
    required UserModel reviewer,
    required AppConfigModel config,
    required Map<String, String?> channelLeadsById,
  }) async {
    final allowed = PolicyEngine.canReviewChannelReport(
      userId: reviewer.id,
      isLeader: reviewer.isLeader,
      config: config,
      channelPath: report.channelPath,
      channelLeadsById: channelLeadsById,
    );
    if (!allowed) {
      emit(ReportError('You cannot review reports in this channel.'));
      return;
    }
    if (!approve && rejectReason.trim().isEmpty) {
      emit(ReportError('A rejection needs a reason.'));
      return;
    }

    emit(ReportLoading());
    try {
      final batch = _firestore.batch();
      batch.update(_firestore.collection('reports').doc(report.id), {
        'status': approve ? 'approved' : 'rejected',
        'rejectReason': approve ? null : rejectReason.trim(),
        // The reviewer and the time are written together, and the rules tie
        // reviewedBy to the caller so it cannot be forged.
        'reviewedBy': reviewer.id,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
      batch.update(_firestore.collection('tasks').doc(report.taskId), {
        'status': approve ? 'approved' : 'overdue',
      });
      await batch.commit();
      emit(ReportSuccess(approve ? 'Report approved.' : 'Report rejected.'));
    } catch (e) {
      emit(ReportError('Review failed: $e'));
    }
  }
}
