import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/reports/data/models/report_model.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';

TaskModel _task({List<TaskField> fields = const []}) => TaskModel(
  id: 't1',
  title: 'Ship',
  description: '',
  type: TaskType.core,
  status: TaskStatus.todo,
  assignedTo: 'a@x.app',
  createdBy: 'b@x.app',
  milestone: '',
  channelPath: const ['c1'],
  dueDate: DateTime(2027, 1, 1),
  fields: fields,
);

void main() {
  test('a task with no field list keeps the three old switches as fields', () {
    final fields = effectiveFields(_task());
    expect(fields.map((f) => f.id), ['text', 'links', 'voice']);
    expect(fields.first.required, isTrue);
    expect(fields[1].required, isFalse);
  });

  test("a task's own fields win over the old switches", () {
    final fields = effectiveFields(
      _task(
        fields: const [
          TaskField(id: 'f1', type: TaskFieldType.choice, label: 'Stack?', options: ['Flutter']),
        ],
      ),
    );
    expect(fields.single.id, 'f1');
  });

  test('a field list survives the document, options and target branch and all',
      () {
    final task = _task(
      fields: const [
        TaskField(
          id: 'f1',
          type: TaskFieldType.choice,
          label: 'Which stack?',
          required: true,
          options: ['Flutter', 'Node'],
        ),
        TaskField(
          id: 'f2',
          type: TaskFieldType.links,
          label: 'Design file',
          targetPath: ['control', 'design'],
        ),
      ],
    );
    final back = TaskModel.fromMap('t1', task.toMap());
    expect(back.fields.length, 2);
    expect(back.fields.first.type, TaskFieldType.choice);
    expect(back.fields.first.options, ['Flutter', 'Node']);
    expect(back.fields.first.required, isTrue);
    expect(back.fields.last.targetPath, ['control', 'design']);
  });

  test('answers survive on the report, keyed by field id', () {
    final report = ReportModel(
      id: 'r1',
      taskId: 't1',
      userId: 'a@x.app',
      userName: 'A',
      channelPath: const ['c1'],
      whatDone: '',
      whatLearned: '',
      answers: const {'f1': 'Flutter', 'f2': 'https://x'},
      wordCount: 0,
      submittedAt: DateTime(2027, 1, 1),
    );
    final back = ReportModel.fromMap('r1', report.toMap());
    expect(back.answers, {'f1': 'Flutter', 'f2': 'https://x'});
  });
}
