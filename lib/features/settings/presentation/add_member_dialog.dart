import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/data/models/user_model.dart';
import '../../../core/ui/controls.dart';

/// Collects a new member's name, role, sub-team and the temporary PIN they
/// sign in with. The name has to be in Latin letters because it becomes the
/// account email; the account itself is created by the Worker, not by the
/// member's phone.
class AddMemberDialog extends StatefulWidget {
  const AddMemberDialog({super.key});

  @override
  State<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<AddMemberDialog> {
  final _nameController = TextEditingController();
  final _pinController = TextEditingController();
  UserRole _role = UserRole.member;
  SubTeam _subTeam = SubTeam.software;

  @override
  void dispose() {
    _nameController.dispose();
    _pinController.dispose();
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
              border: appFieldBorder(context),
            ),
          ),
          const SizedBox(height: Space.md),
          TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            obscureText: true,
            decoration: InputDecoration(
              labelText: s.tempPinLabel,
              helperText: s.tempPinHelper,
              border: appFieldBorder(context),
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
            final pin = _pinController.text.trim();
            if (name.isEmpty) return;
            if (pin.length < AuthCubit.minPinLength) return;
            Navigator.of(context).pop((name, pin, _role, _subTeam));
          },
          child: Text(s.add),
        ),
      ],
    );
  }
}
