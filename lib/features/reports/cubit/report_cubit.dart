import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/i18n/strings.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/policies/policy_engine.dart';
import '../../auth/data/models/user_model.dart';
import '../../tasks/data/models/task_model.dart';
import '../data/models/report_model.dart';
import '../data/report_gate.dart';

abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportSuccess extends ReportState {
  final MessageText message;

  ReportSuccess(this.message);
}

class ReportError extends ReportState {
  final MessageText error;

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
    Map<String, String> answers = const {},
  }) async {
    try {
      if (!task.canSubmitReport) {
        emit(ReportError((s) => s.reportTaskAlreadyPending));
        return;
      }

      final wordCount = countMeaningfulWords(whatDone, whatLearned);
      // The task decides: its own word count, and whether it wants written
      // text, links or proof at all.
      final needsText = ReportGate.wordsGateApplies(task);
      final minWords = task.minWords ?? config.minReportWords;
      if (needsText && wordCount < minWords) {
        emit(ReportError((s) => s.reportTooShort(minWords, wordCount)));
        return;
      }
      if (task.fields.isNotEmpty) {
        final missing = task.fields.where(
          (f) => f.required && (answers[f.id] ?? '').trim().isEmpty,
        );
        if (missing.isNotEmpty) {
          emit(ReportError((s) => s.reportMissingField(missing.first.label)));
          return;
        }
      }
      if ((task.requireLinks ?? false) && (proofUrl ?? '').trim().isEmpty) {
        emit(ReportError((s) => s.reportNeedsLink));
        return;
      }
      if ((task.requireProof ?? false) && (voiceUrl ?? '').trim().isEmpty) {
        emit(ReportError((s) => s.reportNeedsProof));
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
        answers: answers,
        wordCount: wordCount,
        submittedAt: DateTime.now(),
      );
      await _firestore.collection('reports').add(report.toMap());
      await _firestore.collection('tasks').doc(task.id).update({
        'status': TaskStatus.pendingReview.name,
      });
      // Work has been handed in, so the task is locked: the rules refuse to
      // delete a task carrying this flag, whoever asks.
      await _firestore.collection('tasks').doc(task.id).update({
        'hasReports': true,
      });
      emit(ReportSuccess((s) => s.reportSubmitted));
    } catch (e) {
      emit(ReportError((s) => s.reportSubmitFailed('$e')));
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
      emit(ReportError((s) => s.reportReviewNotAllowed));
      return;
    }
    if (!approve && rejectReason.trim().isEmpty) {
      emit(ReportError((s) => s.reportRejectNeedsReason));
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
      emit(ReportSuccess((s) => approve ? s.reportApproved : s.reportRejected));
    } catch (e) {
      emit(ReportError((s) => s.reportReviewFailed('$e')));
    }
  }
}
