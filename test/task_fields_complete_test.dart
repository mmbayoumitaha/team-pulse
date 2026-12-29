import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/config/app_config_model.dart';
import 'package:team_pulse/features/reports/data/report_gate.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';

TaskModel _formTask() => TaskModel(
  id: 't2',
  title: 'Form task',
  description: '',
  type: TaskType.core,
  status: TaskStatus.todo,
  assignedTo: 'a@x.app',
  createdBy: 'b@x.app',
  milestone: '',
  channelPath: const ['c1'],
  dueDate: DateTime(2027, 1, 1),
  fields: const [
    TaskField(
      id: 'f1',
      type: TaskFieldType.text,
      label: 'What you did',
      required: true,
    ),
    TaskField(
      id: 'f2',
      type: TaskFieldType.choice,
      label: 'Stack',
      options: ['Flutter', 'Node'],
    ),
  ],
);

void main() {
  const config = AppConfigModel(minReportWords: 50);

  test('a task with its own fields is judged by the fields, not the word gate',
      () {
    final task = _formTask();
    final gate = ReportGate.of(
      task: task,
      config: config,
      words: 0,
      hasLinks: false,
      hasProof: false,
    );
    // The word gate can never be met: its boxes are not on the form.
    expect(gate.complete, isFalse);
    expect(
      ReportGate.completeFor(task: task, gate: gate, answers: {'f1': 'done'}),
      isTrue,
    );
  });

  test('a required field left empty keeps the report incomplete', () {
    final task = _formTask();
    final gate = ReportGate.of(
      task: task,
      config: config,
      words: 90,
      hasLinks: false,
      hasProof: false,
    );
    expect(ReportGate.completeFor(task: task, gate: gate, answers: const {}),
        isFalse);
    expect(
      ReportGate.completeFor(task: task, gate: gate, answers: {'f1': '   '}),
      isFalse,
    );
    expect(
      ReportGate.completeFor(task: task, gate: gate, answers: {'f1': 'x'}),
      isTrue,
    );
  });

  test('a task without fields keeps the old gate untouched', () {
    final task = TaskModel(
      id: 't3',
      title: 'Free form',
      description: '',
      type: TaskType.side,
      status: TaskStatus.todo,
      assignedTo: 'a@x.app',
      createdBy: 'b@x.app',
      milestone: '',
      channelPath: const ['c1'],
      dueDate: DateTime(2027, 1, 1),
    );
    final short = ReportGate.of(
      task: task,
      config: config,
      words: 10,
      hasLinks: false,
      hasProof: false,
    );
    final long = ReportGate.of(
      task: task,
      config: config,
      words: 60,
      hasLinks: false,
      hasProof: false,
    );
    expect(ReportGate.completeFor(task: task, gate: short, answers: const {}),
        isFalse);
    expect(ReportGate.completeFor(task: task, gate: long, answers: const {}),
        isTrue);
  });

  test('the word gate does not apply to a task with its own fields', () {
    expect(ReportGate.wordsGateApplies(_formTask()), isFalse);
    final free = TaskModel(
      id: 't4',
      title: 'Free form',
      description: '',
      type: TaskType.side,
      status: TaskStatus.todo,
      assignedTo: 'a@x.app',
      createdBy: 'b@x.app',
      milestone: '',
      channelPath: const ['c1'],
      dueDate: DateTime(2027, 1, 1),
    );
    expect(ReportGate.wordsGateApplies(free), isTrue);
  });

  test('only text and links fields have a box that can hold an answer', () {
    TaskField of(TaskFieldType type) =>
        TaskField(id: 'x', type: type, label: 'x');
    expect(ReportGate.hasTextBox(of(TaskFieldType.text)), isTrue);
    expect(ReportGate.hasTextBox(of(TaskFieldType.links)), isTrue);
    expect(ReportGate.hasTextBox(of(TaskFieldType.image)), isFalse);
    expect(ReportGate.hasTextBox(of(TaskFieldType.voice)), isFalse);
    expect(ReportGate.hasTextBox(of(TaskFieldType.choice)), isFalse);
  });

  test('a field with target words holds the report back until it is met', () {
    final task = TaskModel(
      id: 't5',
      title: 'Targeted',
      description: '',
      type: TaskType.core,
      status: TaskStatus.todo,
      assignedTo: 'a@x.app',
      createdBy: 'b@x.app',
      milestone: '',
      channelPath: const ['c1'],
      dueDate: DateTime(2027, 1, 1),
      fields: const [
        TaskField(
          id: 'f1',
          type: TaskFieldType.text,
          label: 'What you did',
          required: true,
          minWords: 10,
        ),
      ],
    );
    final gate = ReportGate.of(
      task: task,
      config: config,
      words: 0,
      hasLinks: false,
      hasProof: false,
    );
    bool complete(Map<String, String> answers) =>
        ReportGate.completeFor(task: task, gate: gate, answers: answers);
    expect(complete(const {'f1': 'two words'}), isFalse);
    expect(
      complete(const {'f1': 'one two three four five six seven eight nine ten'}),
      isTrue,
    );
    expect(ReportGate.wordsIn('a b c'), 3);
    expect(ReportGate.wordsIn('https://example.com/only-a-link'), 0);
  });
}
