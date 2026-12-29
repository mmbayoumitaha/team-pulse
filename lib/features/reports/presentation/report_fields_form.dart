import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/services/upload_service.dart';
import '../../tasks/data/models/task_model.dart';

/// The report form as the task's creator designed it: one input per field, in
/// their order, with the required ones marked.
///
/// A task that was never given a field list never reaches this widget; it
/// keeps the form it always had.
class ReportFieldsForm extends StatefulWidget {
  const ReportFieldsForm({
    super.key,
    required this.fields,
    required this.controllers,
    required this.answers,
    required this.onAnswer,
    required this.onChanged,
  });

  final List<TaskField> fields;
  final Map<String, TextEditingController> controllers;
  final Map<String, String> answers;
  final void Function(String fieldId, String value) onAnswer;
  final VoidCallback onChanged;

  @override
  State<ReportFieldsForm> createState() => _ReportFieldsFormState();
}

class _ReportFieldsFormState extends State<ReportFieldsForm> {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  String? _busyField;
  String? _recordingField;
  bool _playing = false;

  @override
  void dispose() {
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _pickImage(TaskField field) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked == null) return;
    setState(() => _busyField = field.id);
    final bytes = await picked.readAsBytes();
    final result = await const UploadService().uploadFile(
      bytes,
      filename: picked.name,
      kind: 'image',
    );
    if (!mounted) return;
    setState(() => _busyField = null);
    if (result.url == null) {
      messenger.showSnackBar(
        SnackBar(content: Text('${s.uploadFailed} ${result.error ?? ''}')),
      );
      return;
    }
    widget.onAnswer(field.id, result.url!);
    widget.onChanged();
  }

  Future<void> _toggleRecording(TaskField field) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    if (_recordingField == field.id) {
      final path = await _recorder.stop();
      setState(() => _recordingField = null);
      if (path == null) return;
      setState(() => _busyField = field.id);
      final bytes = await XFile(path).readAsBytes();
      final result = await const UploadService().uploadFile(
        bytes,
        filename: 'voice.m4a',
        kind: 'voice',
      );
      if (!mounted) return;
      setState(() => _busyField = null);
      if (result.url == null) {
        messenger.showSnackBar(
          SnackBar(content: Text('${s.uploadFailed} ${result.error ?? ''}')),
        );
        return;
      }
      widget.onAnswer(field.id, result.url!);
      widget.onChanged();
      return;
    }
    if (!await _recorder.hasPermission()) {
      messenger.showSnackBar(SnackBar(content: Text(s.uploadFailed)));
      return;
    }
    // A voice note is a note, not a podcast: two minutes is plenty.
    await _recorder.start(const RecordConfig(), path: 'teampulse-voice.m4a');
    setState(() => _recordingField = field.id);
  }

  Future<void> _play(String url) async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }
    await _player.setUrl(url);
    setState(() => _playing = true);
    await _player.play();
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final fields = widget.fields;
    final controllers = widget.controllers;
    final answers = widget.answers;
    final onAnswer = widget.onAnswer;
    final onChanged = widget.onChanged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final field in fields) ...[
          _label(context, s, field),
          const SizedBox(height: Space.xs),
          switch (field.type) {
            TaskFieldType.text => TextField(
              controller: controllers[field.id],
              maxLines: 4,
              onChanged: (value) {
                onAnswer(field.id, value);
                onChanged();
              },
              decoration: InputDecoration(
                border: appFieldBorder(context),
                hintText: field.required ? null : s.optional,
              ),
            ),
            TaskFieldType.choice => Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final option in field.options)
                  ChoicePill(
                    label: option,
                    selected: answers[field.id] == option,
                    onTap: () {
                      onAnswer(field.id, option);
                      onChanged();
                    },
                  ),
              ],
            ),
            TaskFieldType.image => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((answers[field.id] ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Radii.md),
                      child: Image.network(
                        answers[field.id]!,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                AppButtons.tonal(
                  context,
                  _busyField == field.id ? s.uploading : s.chooseImage,
                  _busyField == null ? () => _pickImage(field) : null,
                ),
              ],
            ),
            TaskFieldType.voice => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((answers[field.id] ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.sm),
                    child: AppButtons.tonal(
                      context,
                      _playing ? s.stopPlaying : s.playRecording,
                      () => _play(answers[field.id]!),
                    ),
                  ),
                AppButtons.tonal(
                  context,
                  _recordingField == field.id
                      ? s.stopRecording
                      : (_busyField == field.id ? s.uploading : s.recordVoice),
                  _busyField == null ? () => _toggleRecording(field) : null,
                ),
              ],
            ),
            TaskFieldType.links => TextField(
              controller: controllers[field.id],
              onChanged: (value) {
                onAnswer(field.id, value);
                onChanged();
              },
              decoration: InputDecoration(
                border: appFieldBorder(context),
                hintText: field.targetPath.isEmpty
                    ? s.linkUrl
                    : s.filesIntoBranch,
              ),
            ),
          },
          const SizedBox(height: Space.lg),
        ],
      ],
    );
  }

  Widget _label(BuildContext context, AppStrings s, TaskField field) {
    return Row(
      children: [
        Expanded(
          child: Text(
            field.label.isEmpty ? s.fieldUntitled : field.label,
            style: TypeScale.title,
          ),
        ),
        if (field.required)
          Text(
            s.required,
            style: TypeScale.label.copyWith(color: context.colors.rejected),
          ),
      ],
    );
  }
}
