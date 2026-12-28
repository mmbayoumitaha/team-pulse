import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config_model.dart';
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
  final FirebaseFirestore _firestore;

  ReportCubit({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      super(ReportInitial());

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
}
