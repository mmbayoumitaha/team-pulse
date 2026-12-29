import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/policies/policy_engine.dart';
import '../../../core/services/notify_client.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/attachment_view.dart';
import '../../../core/ui/bidi_text.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/labeled_text.dart';
import '../../../core/ui/meta_row.dart';
import '../../auth/data/models/user_model.dart';
import '../../reports/cubit/report_cubit.dart';
import '../../reports/data/models/report_model.dart';
import '../../tasks/data/models/task_model.dart';
import '../../tasks/presentation/task_detail_screen.dart';
import '../../settings/cubit/app_config_cubit.dart';
import '../../tasks/presentation/report_detail_card.dart' show openLink;
import '../cubit/channel_feed_cubit.dart';
import 'reject_report_dialog.dart';

/// Opens the task a report answers, by its id: the row knows the task's name
/// and the id, and the task screen needs the document.
Future<void> openTaskById(
  BuildContext context,
  String taskId,
  UserModel user,
) async {
  if (taskId.isEmpty) return;
  final navigator = Navigator.of(context);
  try {
    final doc = await FirebaseFirestore.instance
        .collection('tasks')
        .doc(taskId)
        .get();
    final data = doc.data();
    if (!doc.exists || data == null) return;
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => TaskDetailScreen(
          task: TaskModel.fromMap(doc.id, data),
          user: user,
        ),
      ),
    );
  } catch (_) {
    // A missing document or a rules refusal: the app stays where it is.
  }
}

class ReportEntryCard extends StatelessWidget {
  const ReportEntryCard({
    super.key,
    required this.report,
    required this.user,
    required this.leads,
    this.voiceLayout = false,
  });

  final ReportModel report;
  final UserModel user;
  final Map<String, String?> leads;

  /// In the Voice tab a report is read as a note: caption first, then who and
  /// when, then the task it belongs to.
  final bool voiceLayout;

  Future<void> _review(BuildContext context, {required bool approve}) async {
    final cubit = context.read<ReportCubit>();
    final config = context.read<AppConfigCubit>().state;
    final messenger = ScaffoldMessenger.of(context);
    final s = context.strings;
    var reason = '';
    if (!approve) {
      final entered = await showDialog<String>(
        context: context,
        builder: (_) => const RejectReportDialog(),
      );
      if (entered == null) return;
      reason = entered;
    }
    await cubit.reviewReport(
      report: report,
      approve: approve,
      rejectReason: reason,
      reviewer: user,
      config: config,
      channelLeadsById: leads,
    );
    final state = cubit.state;
    if (state is ReportSuccess) {
      unawaited(
        defaultNotifyClient().notify(
          kind: NotifyClient.reviewDecided,
          targetId: report.id,
        ),
      );
    }
    final text = state is ReportSuccess
        ? state.message(s)
        : state is ReportError
        ? state.error(s)
        : '';
    if (text.isNotEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final s = context.strings;
    final cubit = context.read<ChannelFeedCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirm(
      context: context,
      title: s.deleteReportTitle,
      message: s.deleteReportMessage,
      confirmLabel: s.deleteReportConfirm,
    );
    if (!confirmed) return;
    await cubit.deleteReport(
      reportId: report.id,
      actorId: user.id,
      actorName: user.name,
      isLeader: user.isLeader,
    );
    messenger.showSnackBar(SnackBar(content: Text(s.reportDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final canReview =
        report.status == ReportStatus.pendingReview &&
        PolicyEngine.canReviewChannelReport(
          userId: user.id,
          isLeader: user.isLeader,
          config: context.watch<AppConfigCubit>().state,
          channelPath: report.channelPath,
          channelLeadsById: leads,
          reportAuthor: report.userId,
        );
    if (voiceLayout) {
      final voice = _voiceAnswer();
      if (voice != null) return _voiceCard(context, voice);
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(report.userName, style: TypeScale.title)),
              StatusChip(status: report.status.name),
            ],
          ),
          const SizedBox(height: Space.sm),
          // A report on a task with its own fields shows what was answered, in
          // the creator's order, and says when an answer is an image or a note
          // rather than leaving the reader with an empty word count.
          if (report.answers.isNotEmpty)
            for (final entry in report.answers.entries)
              if (entry.value.trim().isNotEmpty) ...[
                const SizedBox(height: Space.xs),
                if (report.fieldKinds[entry.key] == 'image')
                  AttachmentImage(
                    url: entry.value,
                    caption: (report.captions[entry.key] ?? '').isNotEmpty
                        ? report.captions[entry.key]!
                        : (report.fieldLabels[entry.key] ?? ''),
                    height: 140,
                  )
                else if (report.fieldKinds[entry.key] == 'voice')
                  AttachmentAudio(
                    url: entry.value,
                    caption: (report.captions[entry.key] ?? '').isNotEmpty
                        ? report.captions[entry.key]!
                        : (report.fieldLabels[entry.key] ?? ''),
                  )
                else if (report.fieldKinds[entry.key] == 'links')
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabeledText(
                        label: report.fieldLabels[entry.key] ?? '',
                        text: '',
                        style: TypeScale.body,
                      ),
                      for (final line in entry.value.split(RegExp(r'[\n,]')))
                        if (line.trim().isNotEmpty)
                          MetaRow(
                            icon: Icons.link,
                            label: line.trim(),
                            onTap: () {
                              final match = RegExp(
                                r'https?://\S+',
                              ).firstMatch(line);
                              if (match != null) {
                                openLink(context, match.group(0)!);
                              }
                            },
                          ),
                    ],
                  )
                else ...[
                  _eyebrow(context, report.fieldLabels[entry.key] ?? ''),
                  Text(entry.value, style: TypeScale.body),
                ],
              ],
          if (report.answers.isEmpty)
            BidiText(report.whatDone, style: TypeScale.body),
          if (report.answers.isEmpty && report.whatLearned.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            LabeledText(
              label: s.learnedLabel,
              text: report.whatLearned,
              style: TypeScale.bodySmall.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
          if (report.rejectReason != null) ...[
            const SizedBox(height: Space.sm),
            LabeledText(
              label: s.rejectedLabel,
              text: report.rejectReason!,
              style: TypeScale.bodySmall.copyWith(
                color: context.colors.rejected,
              ),
            ),
          ],
          const SizedBox(height: Space.md),
          Row(
            children: [
              // The word count belongs to the free-form report; a report made
              // of fields is judged by its fields, so it says what it carries.
              BidiText(
                report.answers.isEmpty
                    ? s.wordsCount(report.wordCount)
                    : s.answersGiven(report.answers.length),
                style: TypeScale.label.copyWith(
                  color: context.colors.textFaint,
                ),
              ),
              const Spacer(),
              if (user.isLeader)
                IconButton(
                  tooltip: s.deleteReport,
                  onPressed: () => _delete(context),
                  icon: const Icon(Icons.delete_outline),
                  color: context.colors.textFaint,
                ),
              if (canReview) ...[
                AppButtons.tonal(
                  context,
                  s.reject,
                  () => _review(context, approve: false),
                ),
                const SizedBox(width: Space.sm),
                AppButtons.primary(
                  context,
                  s.approve,
                  () => _review(context, approve: true),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// The field id and the file of the first voice answer, when there is one.
  (String, String)? _voiceAnswer() {
    for (final entry in report.answers.entries) {
      if (report.fieldKinds[entry.key] == 'voice' &&
          entry.value.trim().isNotEmpty) {
        return (entry.key, entry.value);
      }
    }
    return null;
  }

  /// One note, as the Voice tab reads it: a play button, the caption as the
  /// title, who filed it and when as one quiet line, and the task it belongs
  /// to as the only way back.
  Widget _voiceCard(BuildContext context, (String, String) voice) {
    final s = context.strings;
    final id = voice.$1;
    final caption = (report.captions[id] ?? '').trim();
    final seconds = report.durations[id] ?? 0;
    final length = seconds <= 0
        ? ''
        : ' · ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AttachmentAudio(
            url: voice.$2,
            caption: null,
            compact: true,
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption.isEmpty ? s.voiceAttached : caption,
                  style: TypeScale.title,
                ),
                const SizedBox(height: Space.xxs),
                Text(
                  '${report.userName}$length',
                  style: TypeScale.bodySmall.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
                if (report.taskTitle.isNotEmpty) ...[
                  const SizedBox(height: Space.xs),
                  MetaRow(
                    icon: Icons.chevron_right,
                    label: '${s.onTask} ${report.taskTitle}',
                    onTap: () => openTaskById(context, report.taskId, user),
                  ),
                ],
              ],
            ),
          ),
          StatusChip(status: report.status.name),
        ],
      ),
    );
  }

  Widget _eyebrow(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: Space.xxs),
    child: Text(
      text.toUpperCase(),
      style: TypeScale.label.copyWith(
        color: context.colors.textFaint,
        letterSpacing: 0.4,
      ),
    ),
  );
}
