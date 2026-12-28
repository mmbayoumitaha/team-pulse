import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/models/user_model.dart';
import '../../settings/cubit/app_config_cubit.dart';
import '../../tasks/data/models/task_model.dart';
import '../cubit/report_cubit.dart';

class SubmitReportScreen extends StatelessWidget {
  const SubmitReportScreen({super.key, required this.task, required this.user});

  final TaskModel task;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportCubit(),
      child: _SubmitReportView(task: task, user: user),
    );
  }
}

class _SubmitReportView extends StatefulWidget {
  const _SubmitReportView({required this.task, required this.user});

  final TaskModel task;
  final UserModel user;

  @override
  State<_SubmitReportView> createState() => _SubmitReportViewState();
}

class _SubmitReportViewState extends State<_SubmitReportView> {
  final _formKey = GlobalKey<FormState>();
  final _doneController = TextEditingController();
  final _learnedController = TextEditingController();
  final _blockersController = TextEditingController();
  final _tagsController = TextEditingController();
  final _proofController = TextEditingController();
  final _voiceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _doneController.addListener(_refreshCount);
    _learnedController.addListener(_refreshCount);
  }

  void _refreshCount() => setState(() {});

  @override
  void dispose() {
    _doneController.dispose();
    _learnedController.dispose();
    _blockersController.dispose();
    _tagsController.dispose();
    _proofController.dispose();
    _voiceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<ReportCubit>();
    final config = context.read<AppConfigCubit>().state;
    final tags = _tagsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    final voiceUrl = _voiceController.text.trim();
    await cubit.submitReport(
      task: widget.task,
      userId: widget.user.id,
      userName: widget.user.name,
      config: config,
      whatDone: _doneController.text.trim(),
      whatLearned: _learnedController.text.trim(),
      tags: tags,
      blockersSolutions: _blockersController.text.trim().isEmpty
          ? null
          : _blockersController.text.trim(),
      proofUrl: _proofController.text.trim().isEmpty
          ? null
          : _proofController.text.trim(),
      voiceUrl: voiceUrl.isEmpty ? null : voiceUrl,
      voiceDurationSec: voiceUrl.isEmpty ? null : 0,
    );
    if (!mounted) return;
    final state = cubit.state;
    if (state is ReportSuccess) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = context.watch<AppConfigCubit>().state;
    final cubit = context.read<ReportCubit>();
    final words = cubit.countMeaningfulWords(
      _doneController.text,
      _learnedController.text,
    );
    final enough = words >= config.minReportWords;
    return Scaffold(
      appBar: AppBar(title: Text('Report · ${widget.task.title}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            TextFormField(
              controller: _doneController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'What you did',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Required.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _learnedController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'What you learned',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Required.' : null,
            ),
            const SizedBox(height: 8),
            Text(
              '$words of ${config.minReportWords} words',
              style: theme.textTheme.bodySmall?.copyWith(
                color: enough
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _blockersController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Blockers and solutions (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags, separated by commas (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _proofController,
              decoration: const InputDecoration(
                labelText: 'Proof link (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _voiceController,
              decoration: const InputDecoration(
                labelText: 'Voice note link (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            BlocBuilder<ReportCubit, ReportState>(
              builder: (context, state) {
                final busy = state is ReportLoading;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      onPressed: busy || !enough ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Submit for review'),
                      ),
                    ),
                    if (state is ReportError) ...[
                      const SizedBox(height: 12),
                      Text(
                        state.error,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
