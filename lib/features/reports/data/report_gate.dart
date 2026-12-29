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
}
