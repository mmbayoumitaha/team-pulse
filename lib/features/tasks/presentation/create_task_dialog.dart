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
  final _minWordsController = TextEditingController();
  final _groupNameController = TextEditingController();
  final _groupLinksController = TextEditingController();
  TaskAudience? _audience;
  bool _requireText = true;
  bool _requireLinks = false;
  bool _requireProof = false;
  final List<TaskLinkGroup> _groups = [];
  final List<TaskField> _fields = [];
  final _fieldLabel = TextEditingController();
  final _fieldOptions = TextEditingController();
  final _fieldWords = TextEditingController();
  TaskFieldType _fieldType = TaskFieldType.text;
  bool _fieldRequired = false;
  String? _fieldBranchId;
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
    _minWordsController.dispose();
    _groupNameController.dispose();
    _groupLinksController.dispose();
    _fieldLabel.dispose();
    _fieldOptions.dispose();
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
        // Only what the creator set; anything left alone stays null and the
        // task follows the team's settings.
        // A task that follows the team's defaults writes none of these, so a
        // plain task stays exactly what it was before these settings existed.
        requireText: _requireText ? null : false,
        requireLinks: _requireLinks ? true : null,
        requireProof: _requireProof ? true : null,
        minWords: int.tryParse(_minWordsController.text.trim()),
        audience: _audience,
        linkGroups: List.unmodifiable(_groups),
        fields: List.unmodifiable(_fields),
      ),
    );
  }

  String _fieldTypeName(AppStrings s, TaskFieldType type) => switch (type) {
    TaskFieldType.text => s.fieldTypeText,
    TaskFieldType.choice => s.fieldTypeChoice,
    TaskFieldType.links => s.fieldTypeLinks,
    TaskFieldType.image => s.fieldTypeImage,
    TaskFieldType.voice => s.fieldTypeVoice,
  };

  String _audienceName(AppStrings s, TaskAudience audience) =>
      switch (audience) {
        TaskAudience.assignee => s.taskAudienceAssignee,
        TaskAudience.team => s.taskAudienceTeam,
        TaskAudience.channel => s.taskAudienceChannel,
        TaskAudience.branch => s.taskAudienceBranch,
      };

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final members = context.watch<MembersCubit>();
    return AlertDialog(
      title: Text(s.newTask),
      content: SizedBox(
        // A bounded box, so the form scrolls inside the sheet instead of
        // running under the pinned Cancel and Create row.
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.6,
        child: SingleChildScrollView(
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
            const SizedBox(height: Space.md),
            Text(s.taskSettings, style: TypeScale.title),
            const SizedBox(height: Space.xs),
            TextField(
              controller: _minWordsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: s.taskMinWords,
                helperText: s.taskMinWordsHelper,
                border: appFieldBorder(context),
              ),
            ),
            const SizedBox(height: Space.sm),
            DropdownButtonFormField<TaskAudience?>(
              initialValue: _audience,
              decoration: InputDecoration(
                labelText: s.taskAudience,
                border: appFieldBorder(context),
              ),
              items: [
                DropdownMenuItem<TaskAudience?>(
                  value: null,
                  child: Text(s.taskAudienceDefault),
                ),
                for (final audience in TaskAudience.values)
                  DropdownMenuItem<TaskAudience?>(
                    value: audience,
                    child: Text(_audienceName(s, audience)),
                  ),
              ],
              onChanged: (value) => setState(() => _audience = value),
            ),
            const SizedBox(height: Space.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.taskNeedsText),
              value: _requireText,
              onChanged: (value) => setState(() => _requireText = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.taskNeedsLinks),
              value: _requireLinks,
              onChanged: (value) => setState(() => _requireLinks = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.taskNeedsProof),
              value: _requireProof,
              onChanged: (value) => setState(() => _requireProof = value),
            ),
            // A section heading needs its own air: without it the heading sat
            // on the bottom of the Proof row and read as covering it.
            const SizedBox(height: Space.lg),
            Text(s.taskFields, style: TypeScale.title),
            const SizedBox(height: Space.xs),
            for (final field in _fields)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${field.label} · ${_fieldTypeName(s, field.type)}'
                      '${field.required ? ' · ${s.required}' : ''}'
                      '${field.minWords == null ? '' : ' · ${s.fieldNeedsWords(field.minWords!)}'}',
                      style: TypeScale.bodySmall,
                    ),
                  ),
                  IconButton(
                    tooltip: s.moveUp,
                    onPressed: () => setState(() {
                      final at = _fields.indexOf(field);
                      if (at > 0) {
                        _fields.insert(at - 1, _fields.removeAt(at));
                      }
                    }),
                    icon: const Icon(Icons.arrow_upward, size: 16),
                  ),
                  IconButton(
                    tooltip: s.moveDown,
                    onPressed: () => setState(() {
                      final at = _fields.indexOf(field);
                      if (at < _fields.length - 1) {
                        _fields.insert(at + 1, _fields.removeAt(at));
                      }
                    }),
                    icon: const Icon(Icons.arrow_downward, size: 16),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _fields.remove(field)),
                    child: Text(s.remove),
                  ),
                ],
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fieldLabel,
                    decoration: InputDecoration(
                      labelText: s.fieldLabel,
                      border: appFieldBorder(context),
                    ),
                  ),
                ),
                const SizedBox(width: Space.sm),
                DropdownButton<TaskFieldType>(
                  value: _fieldType,
                  onChanged: (value) =>
                      setState(() => _fieldType = value ?? TaskFieldType.text),
                  items: [
                    for (final type in TaskFieldType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Text(_fieldTypeName(s, type)),
                      ),
                  ],
                ),
              ],
            ),
            if (_fieldType == TaskFieldType.choice)
              TextField(
                controller: _fieldOptions,
                decoration: InputDecoration(
                  labelText: s.fieldOptions,
                  helperText: s.fieldOptionsHelper,
                  border: appFieldBorder(context),
                ),
              ),
            if (_fieldType == TaskFieldType.links)
              DropdownButtonFormField<String>(
                initialValue: _fieldBranchId,
                decoration: InputDecoration(
                  labelText: s.fieldBranch,
                  border: appFieldBorder(context),
                ),
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(s.fieldBranchAny),
                  ),
                  for (final channel in widget.channels)
                    DropdownMenuItem<String>(
                      value: channel.id,
                      child: Text(channel.name),
                    ),
                ],
                onChanged: (value) => setState(() => _fieldBranchId = value),
              ),
            if (_fieldType == TaskFieldType.text)
              TextField(
                controller: _fieldWords,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: s.fieldTargetWords,
                  helperText: s.fieldTargetWordsHelper,
                  border: appFieldBorder(context),
                ),
              ),
            Row(
              children: [
                Checkbox(
                  value: _fieldRequired,
                  onChanged: (value) =>
                      setState(() => _fieldRequired = value ?? false),
                ),
                Text(s.required, style: TypeScale.bodySmall),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final label = _fieldLabel.text.trim();
                    if (label.isEmpty) return;
                    final branch = widget.channels
                        .where((c) => c.id == _fieldBranchId)
                        .cast<ChannelModel?>()
                        .firstWhere((c) => true, orElse: () => null);
                    setState(() {
                      _fields.add(
                        TaskField(
                          id: 'f${DateTime.now().microsecondsSinceEpoch}',
                          type: _fieldType,
                          label: label,
                          required: _fieldRequired,
                          minWords: _fieldType == TaskFieldType.text
                              ? int.tryParse(_fieldWords.text.trim())
                              : null,
                          options: _fieldType == TaskFieldType.choice
                              ? _fieldOptions.text
                                  .split(',')
                                  .map((o) => o.trim())
                                  .where((o) => o.isNotEmpty)
                                  .toList()
                              : const [],
                          targetPath: _fieldType == TaskFieldType.links
                              ? (branch?.path ?? const [])
                              : const [],
                        ),
                      );
                      _fieldLabel.clear();
                      _fieldOptions.clear();
                      _fieldWords.clear();
                      _fieldRequired = false;
                    });
                  },
                  child: Text(s.addField),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            Text(s.taskLinkGroups, style: TypeScale.title),
            const SizedBox(height: Space.xs),
            for (final group in _groups)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${group.name} (${group.links.length})',
                      style: TypeScale.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _groups.remove(group)),
                    child: Text(s.remove),
                  ),
                ],
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _groupNameController,
                    decoration: InputDecoration(
                      labelText: s.taskLinkGroupName,
                      border: appFieldBorder(context),
                    ),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: TextField(
                    controller: _groupLinksController,
                    decoration: InputDecoration(
                      labelText: s.taskLinkGroupLinks,
                      border: appFieldBorder(context),
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () {
                  final name = _groupNameController.text.trim();
                  final links = _groupLinksController.text
                      .split(RegExp(r'[\s,]+'))
                      .where((l) => l.startsWith('http'))
                      .toList();
                  if (name.isEmpty || links.isEmpty) return;
                  setState(() {
                    _groups.add(TaskLinkGroup(name: name, links: links));
                    _groupNameController.clear();
                    _groupLinksController.clear();
                  });
                },
                child: Text(s.addGroup),
              ),
            ),
            const SizedBox(height: Space.sm),
            Row(
              children: [
                Expanded(child: Text(s.dueDate(formatDate(_dueDate)))),
                TextButton(onPressed: _pickDate, child: Text(s.change)),
              ],
            ),
              const SizedBox(height: Space.lg),
            ],
          ),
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
