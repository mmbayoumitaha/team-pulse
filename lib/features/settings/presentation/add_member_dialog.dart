import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';

/// Collects a new member's name, role and sub-team. The name has to be in
/// Latin letters because it becomes the account email.
class AddMemberDialog extends StatefulWidget {
  const AddMemberDialog({super.key});

  @override
  State<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<AddMemberDialog> {
  final _nameController = TextEditingController();
  UserRole _role = UserRole.member;
  SubTeam _subTeam = SubTeam.software;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.addMemberTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: s.nameLatinLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: Space.md),
          AppSelect<UserRole>(
            label: s.roleLabel,
            value: _role,
            items: [
              DropdownMenuItem(
                value: UserRole.member,
                child: Text(s.role('member')),
              ),
              DropdownMenuItem(
                value: UserRole.subLead,
                child: Text(s.role('subLead')),
              ),
              DropdownMenuItem(
                value: UserRole.leader,
                child: Text(s.role('leader')),
              ),
            ],
            onChanged: (value) => setState(() => _role = value ?? _role),
          ),
          const SizedBox(height: Space.md),
          AppSelect<SubTeam>(
            label: s.subTeamLabel,
            value: _subTeam,
            items: [
              DropdownMenuItem(
                value: SubTeam.software,
                child: Text(s.subTeam('software')),
              ),
              DropdownMenuItem(
                value: SubTeam.hardware,
                child: Text(s.subTeam('hardware')),
              ),
              DropdownMenuItem(
                value: SubTeam.mechanical,
                child: Text(s.subTeam('mechanical')),
              ),
            ],
            onChanged: (value) => setState(() => _subTeam = value ?? _subTeam),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            Navigator.of(context).pop((name, _role, _subTeam));
          },
          child: Text(s.add),
        ),
      ],
    );
  }
}
