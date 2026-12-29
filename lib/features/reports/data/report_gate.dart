import '../../../core/config/app_config_model.dart';
import '../../tasks/data/models/task_model.dart';

/// What a report on this task must contain before it can be submitted.
///
/// The task's own settings win over the team's; a task that says nothing keeps
/// the old behaviour exactly, which is a written report at the team's word
/// count with links and proof optional.
class ReportGate {
  final bool needsText;
  final bool needsLinks;
  final bool needsProof;
  final int minWords;
  final bool enoughWords;
  final bool complete;

  const ReportGate({
    required this.needsText,
    required this.needsLinks,
    required this.needsProof,
    required this.minWords,
    required this.enoughWords,
    required this.complete,
  });

  factory ReportGate.of({
    required TaskModel task,
    required AppConfigModel config,
    required int words,
    required bool hasLinks,
    required bool hasProof,
  }) {
    final needsText = task.requireText ?? true;
    final needsLinks = task.requireLinks ?? false;
    final needsProof = task.requireProof ?? false;
    final minWords = task.minWords ?? config.minReportWords;
    final enough = !needsText || words >= minWords;
    return ReportGate(
      needsText: needsText,
      needsLinks: needsLinks,
      needsProof: needsProof,
      minWords: minWords,
      enoughWords: enough,
      complete: enough && (!needsLinks || hasLinks) && (!needsProof || hasProof),
    );
  }

  /// Whether a field is answered by typing in a box. A picked image, a recorded
  /// note and a choice have no box: their answer arrives through the field's
  /// own control, and a box left empty must never overwrite it.
  static bool hasTextBox(TaskField field) =>
      field.type == TaskFieldType.text || field.type == TaskFieldType.links;

  /// Whether the free-form word count applies to this task at all. A task that
  /// carries its own fields is gated by those fields instead: its answers are
  /// the report, and the boxes the word count reads are not on the form.
  static bool wordsGateApplies(TaskModel task) =>
      (task.requireText ?? true) && task.fields.isEmpty;

  /// Whether the report can be submitted. A task that carries its own fields
  /// is judged by those fields alone: the word gate belongs to the free-form
  /// report, and the boxes it counts are not shown when fields exist.
  static bool completeFor({
    required TaskModel task,
    required ReportGate gate,
    required Map<String, String> answers,
  }) {
    if (task.fields.isEmpty) return gate.complete;
    return task.fields.every(
      (f) => !f.required || (answers[f.id] ?? '').trim().isNotEmpty,
    );
  }
}
