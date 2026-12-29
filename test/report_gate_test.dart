import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/config/app_config_model.dart';
import 'package:team_pulse/features/reports/data/report_gate.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';

TaskModel _task({
  bool? requireText,
  bool? requireLinks,
  bool? requireProof,
  int? minWords,
  TaskAudience? audience,
  List<TaskLinkGroup> linkGroups = const [],
}) => TaskModel(
  id: 't1',
  title: 'Ship it',
  description: '',
  type: TaskType.side,
  status: TaskStatus.todo,
  assignedTo: 'a@x.app',
  createdBy: 'b@x.app',
  milestone: '',
  channelPath: const ['c1'],
  dueDate: DateTime(2027, 1, 1),
  requireText: requireText,
  requireLinks: requireLinks,
  requireProof: requireProof,
  minWords: minWords,
  audience: audience,
  linkGroups: linkGroups,
);

void main() {
  const config = AppConfigModel(minReportWords: 50);

  test('a task with no settings keeps the old rule: text at the team count',
      () {
    final gate = ReportGate.of(
      task: _task(),
      config: config,
      words: 60,
      hasLinks: false,
      hasProof: false,
    );
    expect(gate.needsText, isTrue);
    expect(gate.minWords, 50);
    expect(gate.complete, isTrue);
  });

  test("a task's own word count replaces the team's", () {
    final gate = ReportGate.of(
      task: _task(minWords: 150),
      config: config,
      words: 60,
      hasLinks: false,
      hasProof: false,
    );
    expect(gate.minWords, 150);
    expect(gate.complete, isFalse);
  });

  test('text not required drops the word minimum with it', () {
    final gate = ReportGate.of(
      task: _task(requireText: false, minWords: 150),
      config: config,
      words: 0,
      hasLinks: false,
      hasProof: false,
    );
    expect(gate.needsText, isFalse);
    expect(gate.complete, isTrue);
  });

  test('required links or proof hold the report back until they are there',
      () {
    final task = _task(requireLinks: true, requireProof: true);
    expect(
      ReportGate.of(
        task: task,
        config: config,
        words: 80,
        hasLinks: false,
        hasProof: true,
      ).complete,
      isFalse,
    );
    expect(
      ReportGate.of(
        task: task,
        config: config,
        words: 80,
        hasLinks: true,
        hasProof: false,
      ).complete,
      isFalse,
    );
    expect(
      ReportGate.of(
        task: task,
        config: config,
        words: 80,
        hasLinks: true,
        hasProof: true,
      ).complete,
      isTrue,
    );
  });

  test('the task settings survive a round trip through the document', () {
    final task = _task(
      minWords: 150,
      audience: TaskAudience.branch,
      requireLinks: true,
      linkGroups: const [
        TaskLinkGroup(name: 'Design', links: ['https://example.com/a']),
      ],
    );
    final back = TaskModel.fromMap('t1', task.toMap());
    expect(back.minWords, 150);
    expect(back.audience, TaskAudience.branch);
    expect(back.requireLinks, isTrue);
    expect(back.linkGroups.single.name, 'Design');
    expect(back.linkGroups.single.links.single, 'https://example.com/a');
  });
}
