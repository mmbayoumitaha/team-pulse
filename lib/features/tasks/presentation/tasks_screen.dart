import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../../reports/presentation/submit_report_screen.dart';
import '../cubit/task_cubit.dart';
import '../data/models/task_model.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, required this.user, this.cubit});

  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final TaskCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<TaskCubit>.value(
        value: provided,
        child: TasksView(user: user),
      );
    }
    return BlocProvider(
      create: (_) => TaskCubit()..watchTasks(),
      child: TasksView(user: user),
    );
  }
}

class TasksView extends StatelessWidget {
  const TasksView({super.key, required this.user});

  final UserModel user;

  Future<void> _openCreate(BuildContext context) async {
    final created = await showDialog<TaskModel>(
      context: context,
      builder: (_) => _CreateTaskDialog(user: user),
    );
    if (created == null || !context.mounted) return;
    await context.read<TaskCubit>().createTask(
      created,
      canCreateCore: user.canManageTasks,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<TaskCubit, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const SkeletonList();
          }
          if (state is TaskError) {
            return ErrorState(
              message: state.message,
              onRetry: () => context.read<TaskCubit>().watchTasks(),
            );
          }
          final tasks = (state as TaskLoaded).tasks;
          if (tasks.isEmpty) {
            return EmptyState(
              icon: Icons.checklist_outlined,
              title: 'No tasks yet',
              message:
                  'Tasks for the whole team appear here, newest '
                  'deadline first.',
              action: AppButtons.tonal(
                'Create the first task',
                () => _openCreate(context),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              Space.lg,
              Space.lg,
              Space.lg,
              useGlassNav ? kFabClearance : Space.lg,
            ),
            itemCount: tasks.length,
            separatorBuilder: (_, _) => const SizedBox(height: Space.sm),
            itemBuilder: (context, index) =>
                _TaskCard(task: tasks[index], user: user),
          );
        },
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(
          bottom: useGlassNav ? kNavClearance - Space.xs : 0,
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _openCreate(context),
          icon: const Icon(Icons.add),
          label: const Text('New task'),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.user});

  final TaskModel task;
  final UserModel user;

  bool get _isMine => task.assignedTo == user.id;

  Future<void> _setBlocker(BuildContext context, bool blocked) async {
    if (!blocked) {
      await context.read<TaskCubit>().setBlocker(
        task: task,
        hasBlocker: false,
        audience: BlockerAudience.channelTreeAndLeader,
      );
      return;
    }
    final result = await showDialog<(BlockerAudience, String)>(
      context: context,
      builder: (_) => const _BlockerDialog(),
    );
    if (result == null || !context.mounted) return;
    await context.read<TaskCubit>().setBlocker(
      task: task,
      hasBlocker: true,
      audience: result.$1,
      note: result.$2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final members = context.watch<MembersCubit>();
    final assignee = members.nameOf(task.assignedTo);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.md,
        Space.sm,
        Space.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(task.title, style: theme.textTheme.titleSmall),
              ),
              StatusChip(status: task.status.name),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$assignee · ${task.milestone} · due '
            '${_formatDate(task.dueDate)}',
            style: TypeScale.label.copyWith(color: AppColors.textFaint),
          ),
          if (task.hasBlocker && (task.blockerNote ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.report_problem_outlined,
                  size: 16,
                  color: AppColors.clay,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    task.blockerNote!,
                    style: TypeScale.label.copyWith(color: AppColors.clay),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              if (_isMine && task.status == TaskStatus.todo)
                AppButtons.text(
                  'Start',
                  () => context.read<TaskCubit>().startTask(task),
                ),
              if (_isMine && task.canSubmitReport)
                AppButtons.text(
                  'Report',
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
                      color: AppColors.clay.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(Radii.pill),
                      border: Border.all(
                        color: AppColors.clay.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.report_problem,
                          size: 14,
                          color: AppColors.clay,
                        ),
                        const SizedBox(width: Space.xs),
                        Text(
                          'Blocked',
                          style: TypeScale.label.copyWith(
                            color: AppColors.clay,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                AppButtons.text('Blocker', () => _setBlocker(context, true)),
            ],
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

class _BlockerDialog extends StatefulWidget {
  const _BlockerDialog();

  @override
  State<_BlockerDialog> createState() => _BlockerDialogState();
}

class _BlockerDialogState extends State<_BlockerDialog> {
  final _noteController = TextEditingController();
  BlockerAudience _audience = BlockerAudience.channelTreeAndLeader;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Report a blocker'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _noteController,
            autofocus: true,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'What is blocking you?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          RadioGroup<BlockerAudience>(
            groupValue: _audience,
            onChanged: (value) =>
                setState(() => _audience = value ?? _audience),
            child: const Column(
              children: [
                RadioListTile<BlockerAudience>(
                  value: BlockerAudience.channelTreeAndLeader,
                  title: Text('Channel and leader'),
                  dense: true,
                ),
                RadioListTile<BlockerAudience>(
                  value: BlockerAudience.allTeam,
                  title: Text('Whole team'),
                  dense: true,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop((_audience, _noteController.text)),
          child: const Text('Send alert'),
        ),
      ],
    );
  }
}

class _CreateTaskDialog extends StatefulWidget {
  const _CreateTaskDialog({required this.user});

  final UserModel user;

  @override
  State<_CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<_CreateTaskDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _milestoneController = TextEditingController();
  TaskType _type = TaskType.side;
  String? _assigneeId;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));

  @override
  void initState() {
    super.initState();
    _type = widget.user.canManageTasks ? TaskType.core : TaskType.side;
    _assigneeId = widget.user.id;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _milestoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop(
      TaskModel(
        id: '',
        title: title,
        description: _descriptionController.text.trim(),
        type: _type,
        status: TaskStatus.todo,
        assignedTo: _assigneeId ?? widget.user.id,
        createdBy: widget.user.id,
        milestone: _milestoneController.text.trim(),
        channelPath: const [],
        dueDate: _dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = context.watch<MembersCubit>();
    return AlertDialog(
      title: const Text('New task'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _milestoneController,
              decoration: const InputDecoration(
                labelText: 'Milestone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _assigneeId,
              decoration: const InputDecoration(
                labelText: 'Assignee',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final member in members.state)
                  DropdownMenuItem(value: member.id, child: Text(member.name)),
              ],
              onChanged: (value) => setState(() => _assigneeId = value),
            ),
            const SizedBox(height: 12),
            SegmentedButton<TaskType>(
              segments: [
                ButtonSegment(value: TaskType.core, label: const Text('Core')),
                ButtonSegment(value: TaskType.side, label: const Text('Side')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) =>
                  setState(() => _type = selection.first),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text('Due ${_formatDate(_dueDate)}')),
                TextButton(onPressed: _pickDate, child: const Text('Change')),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Create')),
      ],
    );
  }
}
