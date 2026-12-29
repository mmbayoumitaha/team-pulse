import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/services/notify_client.dart';
import '../../auth/data/models/user_model.dart';
import '../../settings/cubit/app_config_cubit.dart';
import '../../tasks/data/models/task_model.dart';
import '../../../core/services/notification_outcome.dart';
import '../cubit/report_cubit.dart';
import '../data/report_gate.dart';
import 'report_fields_form.dart';
import '../../../core/ui/controls.dart';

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

  /// One controller per text or links field the task asks for, and the answers
  /// given so far, by field id.
  final Map<String, TextEditingController> _fieldControllers = {};
  final Map<String, String> _answers = {};

  /// What the person wrote above each attachment, by field id.
  final Map<String, String> _captions = {};

  /// How long each recorded note runs, by field id.
  final Map<String, int> _durations = {};
  final _doneController = TextEditingController();
  final _learnedController = TextEditingController();
  final _blockersController = TextEditingController();
  final _tagsController = TextEditingController();
  final _proofController = TextEditingController();
  final _voiceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    for (final field in widget.task.fields) {
      if (!ReportGate.hasTextBox(field)) continue;
      _fieldControllers[field.id] = TextEditingController();
    }
    _doneController.addListener(_refreshCount);
    _learnedController.addListener(_refreshCount);
  }

  void _refreshCount() => setState(() {});

  @override
  void dispose() {
    _doneController.dispose();
    _learnedController.dispose();
    for (final controller in _fieldControllers.values) {
      controller.dispose();
    }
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
    final blockers = _blockersController.text.trim();
    final proof = _proofController.text.trim();
    final answers = {
      ..._answers,
      for (final entry in _fieldControllers.entries)
        entry.key: entry.value.text.trim(),
    };
    final captions = {..._captions};
    final durations = {..._durations};
    final textAnswers = [
      for (final field in widget.task.fields)
        if (field.type == TaskFieldType.text) (answers[field.id] ?? ''),
    ];
    await cubit.submitReport(
      task: widget.task,
      userId: widget.user.id,
      userName: widget.user.name,
      config: config,
      whatDone: widget.task.fields.isEmpty
          ? _doneController.text.trim()
          : (textAnswers.isNotEmpty ? textAnswers[0] : ''),
      whatLearned: widget.task.fields.isEmpty
          ? _learnedController.text.trim()
          : (textAnswers.length > 1 ? textAnswers[1] : ''),
      answers: answers,
      captions: captions,
      durations: durations,
      tags: tags,
      blockersSolutions: blockers.isEmpty ? null : blockers,
      proofUrl: proof.isEmpty ? null : proof,
      voiceUrl: voiceUrl.isEmpty ? null : voiceUrl,
      voiceDurationSec: voiceUrl.isEmpty ? null : 0,
    );
    if (!mounted) return;
    if (cubit.state is ReportSuccess) {
      unawaited(
        notifyOrRecord(
          kind: NotifyClient.reportSubmitted,
          task: widget.task,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final config = context.watch<AppConfigCubit>().state;
    final cubit = context.read<ReportCubit>();
    final words = cubit.countMeaningfulWords(
      _doneController.text,
      _learnedController.text,
    );
    // What this task asks for wins over the team's defaults: the task's own
    // word count, and which parts of the report it requires at all.
    final gate = ReportGate.of(
      task: widget.task,
      config: config,
      words: words,
      hasLinks: _proofController.text.trim().isNotEmpty,
      hasProof: _voiceController.text.trim().isNotEmpty,
    );
    final needsText = gate.needsText;
    final needsLinks = gate.needsLinks;
    final needsProof = gate.needsProof;
    final minWords = gate.minWords;
    final enough = gate.enoughWords;
    // A task with its own fields is complete when every required field has
    // something in it; a task without them keeps the old gate.
    final answersNow = {
      ..._answers,
      for (final entry in _fieldControllers.entries)
        entry.key: entry.value.text.trim(),
    };
    final complete = ReportGate.completeFor(
      task: widget.task,
      gate: gate,
      answers: answersNow,
    );
    return Scaffold(
      appBar: AppBar(title: Text(s.reportFor(widget.task.title))),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.lg,
            Space.lg,
            Space.huge * 2,
          ),
          children: [
            if (widget.task.fields.isNotEmpty)
              ReportFieldsForm(
                fields: widget.task.fields,
                controllers: _fieldControllers,
                answers: _answers,
                captions: _captions,
                onCaption: (id, value) => _captions[id] = value,
                onDuration: (id, seconds) => _durations[id] = seconds,
                onAnswer: (id, value) => _answers[id] = value,
                onChanged: () => setState(() {}),
              )
            else ...[
              TextFormField(
                controller: _doneController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: s.whatYouDid,
                  border: appFieldBorder(context),
                  alignLabelWithHint: true,
                ),
                validator: needsText
                    ? (value) => (value ?? '').trim().isEmpty ? s.required : null
                    : null,
              ),
              const SizedBox(height: Space.lg),
              TextFormField(
                controller: _learnedController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: s.whatYouLearned,
                  border: appFieldBorder(context),
                  alignLabelWithHint: true,
                ),
                validator: needsText
                    ? (value) => (value ?? '').trim().isEmpty ? s.required : null
                    : null,
              ),
              if (needsText) ...[
                const SizedBox(height: Space.sm),
                Text(
                  s.wordsOf(words, minWords),
                  style: TypeScale.bodySmall.copyWith(
                    color: enough
                        ? context.colors.accent
                        : context.colors.rejected,
                  ),
                ),
              ],
              const SizedBox(height: Space.lg),
              TextFormField(
                controller: _blockersController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: s.blockersOptional,
                  border: appFieldBorder(context),
                ),
              ),
              const SizedBox(height: Space.lg),
              TextFormField(
                controller: _tagsController,
                decoration: InputDecoration(
                  labelText: s.tagsOptional,
                  border: appFieldBorder(context),
                ),
              ),
              const SizedBox(height: Space.lg),
              TextFormField(
                controller: _proofController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: needsLinks ? s.proofRequired : s.proofOptional,
                  border: appFieldBorder(context),
                ),
                validator: needsLinks
                    ? (value) => (value ?? '').trim().isEmpty ? s.required : null
                    : null,
              ),
              const SizedBox(height: Space.lg),
              TextFormField(
                controller: _voiceController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: needsProof ? s.voiceRequired : s.voiceOptional,
                  border: appFieldBorder(context),
                ),
                validator: needsProof
                    ? (value) => (value ?? '').trim().isEmpty ? s.required : null
                    : null,
              ),
            ],
            const SizedBox(height: Space.xl),
            BlocBuilder<ReportCubit, ReportState>(
              builder: (context, state) {
                final busy = state is ReportLoading;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      onPressed: busy || !complete ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.md),
                        child: busy
                            ? const SizedBox(
                                height: Sizes.spinner,
                                width: Sizes.spinner,
                                child: CircularProgressIndicator(
                                  strokeWidth: Sizes.stroke,
                                ),
                              )
                            : Text(s.submitForReview),
                      ),
                    ),
                    if (state is ReportError) ...[
                      const SizedBox(height: Space.md),
                      Text(
                        state.error(s),
                        style: TypeScale.bodySmall.copyWith(
                          color: context.colors.rejected,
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
