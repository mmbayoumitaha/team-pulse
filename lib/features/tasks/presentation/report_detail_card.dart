import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/policies/policy_engine.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/attachment_view.dart';
import '../../../core/ui/bidi_text.dart';
import '../../../core/ui/labeled_text.dart';
import '../../../core/ui/word_count_text.dart';
import '../../../core/ui/meta_row.dart';
import '../../../core/utils/dates.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../channels/presentation/reject_report_dialog.dart';
import '../../members/cubit/members_cubit.dart';
import '../../reports/cubit/report_cubit.dart';
import '../../reports/data/models/report_model.dart';
import '../../settings/cubit/app_config_cubit.dart';
import '../data/models/task_model.dart';

/// The report that came back for a task, in full, with the review controls
/// when the person reading it is allowed to review.
/// Opens a link in whatever handles it: the browser on the web, the default
/// app on a phone. A failure is shown rather than swallowed, because a link
/// that does nothing is the bug this replaced.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.strings.linkCouldNotOpen;
  final uri = Uri.tryParse(url);
  final opened = uri != null &&
      await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}

class ReportDetailCard extends StatelessWidget {
  const ReportDetailCard({
    super.key,
    required this.report,
    required this.task,
    required this.user,
    required this.onReviewed,
  });

  final ReportModel report;
  final TaskModel task;
  final UserModel user;
  final VoidCallback onReviewed;

  Map<String, String?> _leads(ChannelFeedState feed) =>
      feed is ChannelFeedLoaded
      ? {for (final c in feed.channels) c.id: c.leadUserId}
      : <String, String?>{};

  Future<void> _review(BuildContext context, {required bool approve}) async {
    final cubit = context.read<ReportCubit>();
    final config = context.read<AppConfigCubit>().state;
    final leads = _leads(context.read<ChannelFeedCubit>().state);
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
    final text = state is ReportSuccess
        ? state.message(s)
        : state is ReportError
        ? state.error(s)
        : '';
    if (text.isNotEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
    if (state is ReportSuccess) onReviewed();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final config = context.watch<AppConfigCubit>().state;
    final feed = context.watch<ChannelFeedCubit>().state;
    final members = context.watch<MembersCubit>();
    final canReview =
        report.status == ReportStatus.pendingReview &&
        PolicyEngine.canReviewChannelReport(
          userId: user.id,
          isLeader: user.isLeader,
          config: config,
          channelPath: report.channelPath,
          channelLeadsById: _leads(feed),
          reportAuthor: report.userId,
        );
    final reviewer = report.reviewedBy == null
        ? null
        : members.nameOf(report.reviewedBy!);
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
          // A report on a task with its own fields shows the answers under the
          // labels the creator wrote, in their order.
          if (report.answers.isNotEmpty)
            for (final field in task.fields)
              if ((report.answers[field.id] ?? '').isNotEmpty) ...[
                const SizedBox(height: Space.sm),
                if (field.type == TaskFieldType.image)
                  AttachmentImage(
                    url: report.answers[field.id]!,
                    caption: report.captions[field.id],
                    height: 180,
                  )
                else if (field.type == TaskFieldType.voice)
                  AttachmentAudio(
                    url: report.answers[field.id]!,
                    caption: report.captions[field.id] ?? field.label,
                  )
                else if (field.type == TaskFieldType.links)
                  // A link is a door: every address in the answer opens.
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LabeledText(
                        label: field.label,
                        text: '',
                        style: TypeScale.body,
                      ),
                      for (final line in report.answers[field.id]!.split(
                        RegExp(r'[\n,]'),
                      ))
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
                else
                  LabeledText(
                    label: field.label,
                    text: report.answers[field.id]!,
                    style: TypeScale.body,
                  ),
              ],
          const SizedBox(height: Space.sm),
          if (report.answers.isEmpty)
            BidiText(report.whatDone, style: TypeScale.body),
          const SizedBox(height: Space.sm),
          if (report.answers.isEmpty)
            LabeledText(
              label: s.learnedLabel,
              text: report.whatLearned,
              style: TypeScale.bodySmall.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          if (report.blockersSolutions != null) ...[
            const SizedBox(height: Space.sm),
            BidiText(
              report.blockersSolutions!,
              style: TypeScale.bodySmall.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
          if (report.tags.isNotEmpty) ...[
            const SizedBox(height: Space.md),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.xs,
              children: [
                for (final tag in report.tags)
                  ChoicePill(label: tag, selected: false, onTap: () {}),
              ],
            ),
          ],
          if (report.proofUrl != null || report.voiceUrl != null) ...[
            const SizedBox(height: Space.md),
            if (report.proofUrl != null)
              MetaRow(
                icon: Icons.link,
                label: report.proofUrl!,
                onTap: () => openLink(context, report.proofUrl!),
              ),
            if (report.voiceUrl != null)
              MetaRow(icon: Icons.mic_none, label: report.voiceUrl!),
          ],
          if (report.rejectReason != null) ...[
            const SizedBox(height: Space.md),
            LabeledText(
              label: s.rejectedLabel,
              text: report.rejectReason!,
              style: TypeScale.label.copyWith(color: context.colors.rejected),
            ),
          ],
          // A task with its own fields is judged by the fields, so the word
          // count of the free-form report means nothing on its card.
          if (task.fields.isEmpty) ...[
            const SizedBox(height: Space.md),
            WordCountText(
              count: report.wordCount,
              required_: config.minReportWords,
            ),
          ],
          if (reviewer != null && report.reviewedAt != null) ...[
            const SizedBox(height: Space.xs),
            Text(
              s.reviewedBy(reviewer, formatDate(report.reviewedAt!)),
              style: TypeScale.label.copyWith(color: context.colors.textFaint),
            ),
          ],
          if (canReview) ...[
            const SizedBox(height: Space.md),
            Row(
              children: [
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
            ),
          ],
        ],
      ),
    );
  }
}
