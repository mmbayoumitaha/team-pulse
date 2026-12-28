import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/dates.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../data/models/task_model.dart';

class CreateTaskDialog extends StatefulWidget {
  const CreateTaskDialog({super.key, required this.user});

  final UserModel user;

  @override
  State<CreateTaskDialog> createState() => _CreateTaskDialogState();
}

class _CreateTaskDialogState extends State<CreateTaskDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _milestoneController = TextEditingController();
  late TaskType _type;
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
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Space.md),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.descriptionLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Space.md),
            TextField(
              controller: _milestoneController,
              decoration: InputDecoration(
                labelText: s.milestoneLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Space.md),
            DropdownButtonFormField<String>(
              initialValue: _assigneeId,
              decoration: InputDecoration(
                labelText: s.assigneeLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final member in members.state)
                  DropdownMenuItem(value: member.id, child: Text(member.name)),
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
