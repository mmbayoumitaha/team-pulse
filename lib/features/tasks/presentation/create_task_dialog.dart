import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/dates.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/data/channel_path.dart';
import '../../channels/data/models/channel_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../data/models/task_model.dart';
import '../../../core/ui/controls.dart';

class CreateTaskDialog extends StatefulWidget {
  const CreateTaskDialog({
    super.key,
    required this.user,
    this.channels = const [],
  });

  final UserModel user;

  /// The channels the task can be filed under, as the channel screen sees
  /// them. Empty when the team has not made one yet.
  final List<ChannelModel> channels;

  @override
  State<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<CreateTaskDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _milestoneController = TextEditingController();
  late TaskType _type;
  String? _assigneeId;
  String? _channelId;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));

  @override
  void initState() {
    super.initState();
    _type = widget.user.canManageTasks ? TaskType.core : TaskType.side;
    _assigneeId = widget.user.id;
    _channelId = widget.channels.isEmpty ? null : widget.channels.first.id;
  }

  @override
  void didUpdateWidget(CreateTaskDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The channels arrive from a live query, often a moment after the sheet is
    // already open. Adopt the first one the moment it exists, so a task is
    // never filed with no channel just because the list was still loading.
    if (_channelId == null && widget.channels.isNotEmpty) {
      setState(() => _channelId = widget.channels.first.id);
    }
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
    if (widget.channels.isNotEmpty && _channelId == null) return;
    final channel = widget.channels
        .where((c) => c.id == _channelId)
        .cast<ChannelModel?>()
        .firstWhere((c) => true, orElse: () => null);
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
        // Ids from the root down, so a report filed here is found by the
        // channel that owns it, and a rename never breaks the link.
        channelPath: channel?.path ?? const [],
        dueDate: _dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final members = context.watch<MembersCubit>();
    return AlertDialog(
      title: Text(s.newTask),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: s.titleLabel,
                border: appFieldBorder(context),
              ),
            ),
            const SizedBox(height: Space.md),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.descriptionLabel,
                border: appFieldBorder(context),
              ),
            ),
            const SizedBox(height: Space.md),
            TextField(
              controller: _milestoneController,
              decoration: InputDecoration(
                labelText: s.milestoneLabel,
                border: appFieldBorder(context),
              ),
            ),
            const SizedBox(height: Space.md),
            if (widget.channels.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _channelId,
                decoration: InputDecoration(
                  labelText: s.channelFieldLabel,
                  border: appFieldBorder(context),
                ),
                items: [
                  for (final entry in channelTree(widget.channels))
                    DropdownMenuItem(
                      value: entry.channel.id,
                      child: Text('${'— ' * entry.depth}${entry.channel.name}'),
                    ),
                ],
                onChanged: (value) => setState(() => _channelId = value),
              )
            else
              Text(
                s.noChannelsToPick,
                style: TypeScale.bodySmall.copyWith(
                  color: context.colors.textFaint,
                ),
              ),
            // A member's side task is their own: no assignee to pick and no
            // core task to choose, which is what the rules allow them.
            if (widget.user.canManageTasks) ...[
              const SizedBox(height: Space.md),
              DropdownButtonFormField<String>(
                initialValue: _assigneeId,
                decoration: InputDecoration(
                  labelText: s.assigneeLabel,
                  border: appFieldBorder(context),
                ),
                items: [
                  for (final member in members.state)
                    DropdownMenuItem(
                      value: member.id,
                      child: Text(member.name),
                    ),
                ],
                onChanged: (value) => setState(() => _assigneeId = value),
              ),
              const SizedBox(height: Space.md),
              SegmentedButton<TaskType>(
                segments: [
                  ButtonSegment(value: TaskType.core, label: Text(s.core)),
                  ButtonSegment(value: TaskType.side, label: Text(s.side)),
                ],
                selected: {_type},
                onSelectionChanged: (selection) =>
                    setState(() => _type = selection.first),
              ),
            ],
            const SizedBox(height: Space.sm),
            Row(
              children: [
                Expanded(child: Text(s.dueDate(formatDate(_dueDate)))),
                TextButton(onPressed: _pickDate, child: Text(s.change)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(s.create)),
      ],
    );
  }
}
