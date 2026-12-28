import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/bidi_text.dart';
import '../../../core/utils/dates.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../members/cubit/members_cubit.dart';
import '../../reports/presentation/submit_report_screen.dart';
import '../cubit/task_cubit.dart';
import '../data/models/task_model.dart';
import 'blocker_dialog.dart';
import 'task_detail_screen.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, required this.user});

  final TaskModel task;
  final UserModel user;

  bool get _isMine => task.assignedTo == user.id;

  Future<void> _setBlocker(BuildContext context, bool blocked) async {
    final cubit = context.read<TaskCubit>();
    if (!blocked) {
      await cubit.setBlocker(
        task: task,
        hasBlocker: false,
        audience: BlockerAudience.channelTreeAndLeader,
      );
      return;
    }
    final result = await showDialog<(BlockerAudience, String)>(
      context: context,
      builder: (_) => const BlockerDialog(),
    );
    if (result == null) return;
    await cubit.setBlocker(
      task: task,
      hasBlocker: true,
      audience: result.$1,
      note: result.$2,
      raisedBy: user.id,
    );
  }

  /// The channel this task is filed under, by name. A task with no channel -
  /// one made before the picker existed - simply leaves the slot out.
  String _channelName(BuildContext context, TaskModel task) {
    if (task.channelPath.isEmpty) return '';
    final id = task.channelPath.last;
    final state = context.watch<ChannelFeedCubit>().state;
    if (state is! ChannelFeedLoaded) return '';
    for (final channel in state.channels) {
      if (channel.id == id) return channel.name;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final members = context.watch<MembersCubit>();
    final assignee = members.nameOf(task.assignedTo);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.md,
        Space.sm,
        Space.sm,
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TaskDetailScreen(task: task, user: user),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(task.title, style: TypeScale.title)),
              StatusChip(status: task.status.name),
            ],
          ),
          const SizedBox(height: Space.xs),
          // The meta line mixes a name, a milestone and a date. Left to the
          // paragraph direction alone, the separators wrap to the wrong side
          // in Arabic, so the line follows its own content instead.
          BidiText(
            s.taskMeta(
              assignee,
              _channelName(context, task),
              task.milestone,
              formatDate(task.dueDate),
            ),
            style: TypeScale.label.copyWith(color: context.colors.textFaint),
          ),
          if (task.hasBlocker && (task.blockerNote ?? '').isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            Row(
              children: [
                Icon(
                  Icons.report_problem_outlined,
                  size: Sizes.iconXs,
                  color: context.colors.rejected,
                ),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: Text(
                    task.blockerNote!,
                    style: TypeScale.label.copyWith(
                      color: context.colors.rejected,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: Space.xs),
          Row(
            children: [
              if (_isMine && task.status == TaskStatus.todo)
                AppButtons.text(
                  context,
                  s.start,
                  () => context.read<TaskCubit>().startTask(task),
                ),
              if (_isMine && task.canSubmitReport)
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
              if (task.hasBlocker)
                GestureDetector(
                  onTap: () => _setBlocker(context, false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.sm,
                      vertical: Space.xs,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.rejected.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(Radii.pill),
                      border: Border.all(
                        color: context.colors.rejected.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.report_problem,
                          size: Sizes.iconXs,
                          color: context.colors.rejected,
                        ),
                        const SizedBox(width: Space.xs),
                        Text(
                          s.blocked,
                          style: TypeScale.label.copyWith(
                            color: context.colors.rejected,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                AppButtons.text(
                  context,
                  s.blocker,
                  () => _setBlocker(context, true),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
