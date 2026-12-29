import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../tasks/data/models/task_model.dart';

/// The report form as the task's creator designed it: one input per field, in
/// their order, with the required ones marked.
///
/// A task that was never given a field list never reaches this widget; it
/// keeps the form it always had.
class ReportFieldsForm extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final s = context.strings;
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
