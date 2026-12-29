import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/policies/policy_engine.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/bidi_text.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/meta_row.dart';
import '../../../core/utils/dates.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../channels/data/channel_path.dart';
import '../../channels/data/models/channel_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../../reports/cubit/report_cubit.dart';
import '../../reports/cubit/task_reports_cubit.dart';
import '../../reports/presentation/submit_report_screen.dart';
import '../cubit/task_cubit.dart';
import '../data/models/task_model.dart';
import 'blocker_actions.dart';
import 'report_detail_card.dart';

/// One task in full: what it asks for, who holds it, and the report that came
/// back for it.
class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({
    super.key,
    required this.task,
    required this.user,
    this.reportsCubit,
    this.taskCubit,
    this.feedCubit,
  });

  final TaskModel task;
  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final TaskReportsCubit? reportsCubit;
  final TaskCubit? taskCubit;
  final ChannelFeedCubit? feedCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        if (reportsCubit != null)
          BlocProvider<TaskReportsCubit>.value(value: reportsCubit!)
        else
          BlocProvider(create: (_) => TaskReportsCubit()..watch(task.id)),
        if (taskCubit != null)
          BlocProvider<TaskCubit>.value(value: taskCubit!)
        else
          BlocProvider(create: (_) => TaskCubit()..watchTasks()),
        BlocProvider(create: (_) => ReportCubit()),
        if (feedCubit != null)
          BlocProvider<ChannelFeedCubit>.value(value: feedCubit!)
        else
          BlocProvider(create: (_) => ChannelFeedCubit()..watchChannels()),
      ],
      child: _TaskDetailView(task: task, user: user),
    );
  }
}

class _TaskDetailView extends StatelessWidget {
  const _TaskDetailView({required this.task, required this.user});

  final TaskModel task;
  final UserModel user;

  bool get _isMine => task.assignedTo == user.id;

  Future<void> _setBlocker(BuildContext context, bool blocked) =>
      setBlockerFrom(context, task: task, user: user, blocked: blocked);

  /// The channel tree's leads, which is what answers "their own channel".
  Map<String, String?> _leadsOf(BuildContext context) {
    final feed = context.read<ChannelFeedCubit>().state;
    return feed is ChannelFeedLoaded
        ? {for (final c in feed.channels) c.id: c.leadUserId}
        : const {};
  }

  Future<void> _deleteTask(BuildContext context) async {
    final s = context.strings;
    final reports = context.read<TaskReportsCubit>().state;
    final count = reports is TaskReportsLoaded ? reports.reports.length : 0;
    final cubit = context.read<TaskCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final leads = _leadsOf(context);
    final confirmed = await showConfirm(
      context: context,
      title: s.deleteTaskTitle(task.title),
      message: s.deleteTaskMessage(task.title, count),
      confirmLabel: s.deleteTaskConfirm,
    );
    if (!confirmed) return;
    await cubit.deleteTask(
      task,
      allowed: user.can(
            PermissionFlag.channelManage,
            channelPath: task.channelPath,
            channelLeads: leads,
          ) ||
          user.can(
            PermissionFlag.taskDelete,
            channelPath: task.channelPath,
            channelLeads: leads,
          ),
    );
    messenger.showSnackBar(SnackBar(content: Text(s.taskDeleted(task.title))));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: task.title, showBack: true),
          Expanded(
            child: ContentWidth(
              child: BlocBuilder<TaskReportsCubit, TaskReportsState>(
                builder: (context, state) {
                  final Widget reports;
                  if (state is TaskReportsLoading) {
                    reports = const SkeletonList(rows: 2);
                  } else if (state is TaskReportsError) {
                    reports = ErrorState(
                      message: state.message(context.strings),
                      onRetry: () =>
                          context.read<TaskReportsCubit>().watch(task.id),
                    );
                  } else {
                    final latest = (state as TaskReportsLoaded).latest;
                    reports = latest == null
                        ? EmptyState(
                            icon: Icons.description_outlined,
                            title: s.noReportTitle,
                            message: s.noReportMessage,
                          )
                        : ReportDetailCard(
                            report: latest,
                            task: task,
                            user: user,
                            onReviewed: () =>
                                context.read<TaskReportsCubit>().watch(task.id),
                          );
                  }
                  // A channel manager deletes any task on their path: their
                  // own work, and work that already carries a report. Anyone
                  // else keeps the old limits, which the rules enforce too.
                  // A sub-lead leads their channel, so the leads have to be
                  // in hand: without them "own channel" resolves to nobody
                  // and the manager door would look shut to them.
                  final feed = context.watch<ChannelFeedCubit>().state;
                  final leads = feed is ChannelFeedLoaded
                      ? {
                          for (final c in feed.channels) c.id: c.leadUserId,
                        }
                      : const <String, String?>{};
                  final canManage = user.can(
                    PermissionFlag.channelManage,
                    channelPath: task.channelPath,
                    channelLeads: leads,
                  );
                  final canDelete = canManage ||
                      (user.can(
                            PermissionFlag.taskDelete,
                            channelPath: task.channelPath,
                            channelLeads: leads,
                          ) &&
                          !_isMine &&
                          !task.hasReports);
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      Space.lg,
                      Space.lg,
                      Space.lg,
                      Space.xxl,
                    ),
                    children: [
                      _TaskSummaryCard(
                        task: task,
                        user: user,
                        isMine: _isMine,
                        onSetBlocker: (blocked) =>
                            _setBlocker(context, blocked),
                        onDelete: canDelete ? () => _deleteTask(context) : null,
                      ),
                      if (_hasOwnSettings(task)) ...[
                        const SizedBox(height: Space.xl),
                        _TaskSettingsCard(task: task),
                      ],
                      const SizedBox(height: Space.xl),
                      SectionHeader(title: s.reportSection),
                      reports,
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskSummaryCard extends StatelessWidget {
  const _TaskSummaryCard({
    required this.task,
    required this.user,
    required this.isMine,
    required this.onSetBlocker,
    required this.onDelete,
  });

  final TaskModel task;
  final UserModel user;
  final bool isMine;
  final ValueChanged<bool> onSetBlocker;
  /// Null when this person may not delete this task: not a manager, and
  /// either their own work or a task that already carries a report.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    // The task document, live. A review writes the task's status, so the chip
    // and the actions follow it without leaving and reopening the screen.
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('tasks')
          .doc(task.id)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        return _card(
          context,
          data == null ? task : TaskModel.fromMap(task.id, data),
        );
      },
    );
  }

  Widget _card(BuildContext context, TaskModel task) {
    final s = context.strings;
    final members = context.watch<MembersCubit>();
    final assignee = members.nameOf(task.assignedTo);
    final raiser = task.blockerBy == null
        ? null
        : members.nameOf(task.blockerBy!);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(task.title, style: TypeScale.titleLarge)),
              StatusChip(status: task.status.name),
            ],
          ),
          const SizedBox(height: Space.sm),
          BidiText(
            task.description.isEmpty ? s.noDescription : task.description,
            style: TypeScale.body.copyWith(color: context.colors.textMuted),
          ),
          const SizedBox(height: Space.lg),
          Wrap(
            spacing: Space.lg,
            runSpacing: Space.sm,
            children: [
              MetaRow(icon: Icons.person_outline, label: assignee),
              BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                builder: (context, state) {
                  final channels = state is ChannelFeedLoaded
                      ? state.channels
                      : const <ChannelModel>[];
                  final label = channelPathLabel(task.channelPath, channels);
                  return MetaRow(
                    icon: Icons.call_split,
                    label: label.isEmpty ? s.channelLabel : label,
                  );
                },
              ),
              MetaRow(
                icon: Icons.flag_outlined,
                label: task.milestone.isEmpty
                    ? s.milestoneLabel
                    : task.milestone,
              ),
              MetaRow(
                icon: Icons.event_outlined,
                label: s.dueDate(formatDate(task.dueDate)),
              ),
              if (task.createdAt != null)
                MetaRow(
                  icon: Icons.add_circle_outline,
                  label: s.createdOn(formatDate(task.createdAt!)),
                ),
            ],
          ),
          if (task.hasBlocker && (task.blockerNote ?? '').isNotEmpty) ...[
            const SizedBox(height: Space.lg),
            Container(
              padding: const EdgeInsets.all(Space.md),
              decoration: BoxDecoration(
                color: context.colors.rejected.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(Radii.md),
                border: Border.all(
                  color: context.colors.rejected.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.report_problem_outlined,
                        size: Sizes.iconXs,
                        color: context.colors.rejected,
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: BidiText(
                          task.blockerNote!,
                          style: TypeScale.bodySmall.copyWith(
                            color: context.colors.rejected,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (raiser != null) ...[
                    const SizedBox(height: Space.xs),
                    Text(
                      s.blockerRaisedBy(raiser),
                      style: TypeScale.label.copyWith(
                        color: context.colors.textFaint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: Space.md),
          Row(
            children: [
              if (isMine && task.status == TaskStatus.todo)
                AppButtons.text(
                  context,
                  s.start,
                  () => context.read<TaskCubit>().startTask(task),
                ),
              if (isMine && task.canSubmitReport)
                AppButtons.text(
                  context,
                  s.report,
                  () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          SubmitReportScreen(task: task, user: user),
                    ),
                  ),
                ),
              const Spacer(),
              AppButtons.text(
                context,
                task.hasBlocker ? s.blocked : s.blocker,
                () => onSetBlocker(!task.hasBlocker),
              ),
              // The screen shows it exactly when the rules allow it, so the
              // button never offers a delete that can only fail.
              if (onDelete != null)
                AppButtons.danger(context, s.deleteTask, onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

/// Whether the task carries settings of its own. A task that follows the
/// team's defaults shows nothing rather than repeating them.
bool _hasOwnSettings(TaskModel task) =>
    task.minWords != null ||
    task.audience != null ||
    (task.requireLinks ?? false) ||
    (task.requireProof ?? false) ||
    (task.requireText ?? true) == false ||
    task.linkGroups.isNotEmpty;

/// What this task asks for and who its alerts reach.
class _TaskSettingsCard extends StatelessWidget {
  const _TaskSettingsCard({required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final required = <String>[
      if (task.requireText ?? true)
        task.minWords == null
            ? s.taskNeedsText
            : '${s.taskNeedsText} · ${task.minWords}',
      if (task.requireLinks ?? false) s.taskNeedsLinks,
      if (task.requireProof ?? false) s.taskNeedsProof,
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: s.taskSettings),
          const SizedBox(height: Space.xs),
          Text(
            required.isEmpty ? s.nothingRequired : required.join(' · '),
            style: TypeScale.body,
          ),
          if (task.audience != null) ...[
            const SizedBox(height: Space.xs),
            Text(
              '${s.taskAudience}: ${_audienceName(s, task.audience!)}',
              style: TypeScale.bodySmall.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
          for (final group in task.linkGroups) ...[
            const SizedBox(height: Space.sm),
            Text(group.name, style: TypeScale.label),
            for (final link in group.links)
              Text(
                link,
                style: TypeScale.bodySmall.copyWith(
                  color: context.colors.accent,
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _audienceName(AppStrings s, TaskAudience audience) =>
      switch (audience) {
        TaskAudience.assignee => s.taskAudienceAssignee,
        TaskAudience.team => s.taskAudienceTeam,
        TaskAudience.channel => s.taskAudienceChannel,
        TaskAudience.branch => s.taskAudienceBranch,
      };
}
