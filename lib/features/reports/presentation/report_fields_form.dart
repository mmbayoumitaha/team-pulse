import 'dart:async';

import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/services/upload_service.dart';
import '../../tasks/data/models/task_model.dart';
import '../data/report_gate.dart';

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
    required this.captions,
    required this.onCaption,
    required this.onAnswer,
    required this.onChanged,
  });

  final List<TaskField> fields;
  final Map<String, TextEditingController> controllers;
  final Map<String, String> answers;

  /// What the person wrote above an attachment, by field id.
  final Map<String, String> captions;
  final void Function(String fieldId, String value) onCaption;
  final void Function(String fieldId, String value) onAnswer;
  final VoidCallback onChanged;

  @override
  State<ReportFieldsForm> createState() => _ReportFieldsFormState();
}

class _ReportFieldsFormState extends State<ReportFieldsForm> {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  final Map<String, TextEditingController> _captionControllers = {};
  String? _busyField;
  String? _recordingField;

  /// Why the last upload on a field failed. It stays under the field until the
  /// next attempt: a snackbar that disappears leaves the person with a form
  /// that did nothing and no idea why.
  String? _errorField;
  String? _errorText;
  bool _playing = false;
  Timer? _cap;

  /// A voice note is a note, not a podcast: two minutes is the cap, and the
  /// recording stops itself rather than growing without end.
  static const _maxVoice = Duration(minutes: 2);

  @override
  void dispose() {
    for (final controller in _captionControllers.values) {
      controller.dispose();
    }
    _cap?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _pickImage(TaskField field) async {
    final s = context.strings;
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
      setState(() {
        _errorField = field.id;
        _errorText = '${s.uploadFailed} ${result.error ?? ''}';
      });
      return;
    }
    setState(() {
      _errorField = null;
      _errorText = null;
    });
    widget.onAnswer(field.id, result.url!);
    widget.onChanged();
  }

  Future<void> _toggleRecording(TaskField field) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    if (_recordingField == field.id) {
      _cap?.cancel();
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
        setState(() {
          _errorField = field.id;
          _errorText = '${s.uploadFailed} ${result.error ?? ''}';
        });
        return;
      }
      setState(() {
        _errorField = null;
        _errorText = null;
      });
      widget.onAnswer(field.id, result.url!);
      widget.onChanged();
      return;
    }
    if (!await _recorder.hasPermission()) {
      messenger.showSnackBar(SnackBar(content: Text(s.micRefused)));
      return;
    }
    // Android will not write to a bare file name: the note goes to the app's
    // own temporary folder, with a name that cannot collide with the last one.
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/teampulse-voice-${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
    if (!mounted) return;
    setState(() => _recordingField = field.id);
    _cap?.cancel();
    _cap = Timer(_maxVoice, () {
      if (mounted && _recordingField == field.id) {
        unawaited(_toggleRecording(field));
      }
    });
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
            TaskFieldType.text => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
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
                if (field.minWords != null) ...[
                  const SizedBox(height: Space.xs),
                  Builder(
                    builder: (context) {
                      final count = ReportGate.wordsIn(
                        answers[field.id] ?? '',
                      );
                      final met = count >= field.minWords!;
                      return Text(
                        s.wordsOf(count, field.minWords!),
                        style: TypeScale.bodySmall.copyWith(
                          color: met
                              ? context.colors.accent
                              : context.colors.rejected,
                        ),
                      );
                    },
                  ),
                ],
              ],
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
                _caption(context, s, field),
                const SizedBox(height: Space.xs),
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
                if (_errorField == field.id && _errorText != null) ...[
                  const SizedBox(height: Space.xxs),
                  Text(
                    _errorText!,
                    style: TypeScale.bodySmall.copyWith(
                      color: context.colors.rejected,
                    ),
                  ),
                ],
              ],
            ),
            TaskFieldType.voice => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _caption(context, s, field),
                const SizedBox(height: Space.xs),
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
                if (_errorField == field.id && _errorText != null) ...[
                  const SizedBox(height: Space.xxs),
                  Text(
                    _errorText!,
                    style: TypeScale.bodySmall.copyWith(
                      color: context.colors.rejected,
                    ),
                  ),
                ],
              ],
            ),
            TaskFieldType.links => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _caption(context, s, field),
                const SizedBox(height: Space.xs),
                TextField(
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
              ],
            ),
          },
          const SizedBox(height: Space.lg),
        ],
      ],
    );
  }

  /// The caption the uploader writes above the file: what the picture shows,
  /// what the note is about, the name the link is filed under.
  Widget _caption(BuildContext context, AppStrings s, TaskField field) {
    final key = '${field.id}:caption';
    _captionControllers.putIfAbsent(
      key,
      () => TextEditingController(text: widget.captions[field.id] ?? ''),
    );
    return TextField(
      controller: _captionControllers[key],
      onChanged: (value) => widget.onCaption(field.id, value),
      decoration: InputDecoration(
        border: appFieldBorder(context),
        labelText: field.type == TaskFieldType.links
            ? s.linkNameInLinks
            : s.captionLabel,
        hintText: field.type == TaskFieldType.image
            ? s.captionImageHint
            : (field.type == TaskFieldType.voice
                ? s.captionVoiceHint
                : s.captionLinkHint),
      ),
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
