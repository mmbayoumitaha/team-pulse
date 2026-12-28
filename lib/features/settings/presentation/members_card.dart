import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/services/worker_api.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import 'add_member_dialog.dart';

class MembersCard extends StatelessWidget {
  const MembersCard({super.key, required this.user});

  final UserModel user;

  Future<void> _addMember(BuildContext context) async {
    final s = context.strings;
    final result = await showDialog<(String, String, UserRole, SubTeam)>(
      context: context,
      builder: (_) => const AddMemberDialog(),
    );
    if (result == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    // The Worker creates the account with the temporary PIN; the member's own
    // phone never creates one, so nobody can claim a name by signing in first.
    final reply = await const WorkerApi().addMember(
      name: result.$1,
      pin: result.$2,
      role: result.$3.name,
      subTeam: result.$4.name,
    );
    if (reply.email != null) {
      messenger.showSnackBar(SnackBar(content: Text(s.memberAdded(result.$1))));
      return;
    }
    final message = switch (reply.error) {
      'unreachable' => s.workerUnreachable,
      'not_a_leader' => s.onlyLeaderManages,
      'already_a_member' => s.alreadyMember,
      'short_pin' => s.pinTooShort,
      'bad_pin' => s.pinNotDigits,
      'bad_name' => s.memberNotAdded,
      _ => s.memberNotAdded,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _resetPin(BuildContext context, UserModel member) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final pin = await showDialog<String>(
      context: context,
      builder: (_) => const _TempPinDialog(),
    );
    if (pin == null || pin.length < AuthCubit.minPinLength) return;
    final failure = await const WorkerApi().resetPin(
      email: member.id,
      pin: pin,
    );
    final message = switch (failure) {
      '' => s.pinReset(member.name),
      'bad_pin' => s.pinNotDigits,
      'short_pin' => s.pinTooShort,
      'not_a_leader' => s.onlyLeaderManages,
      'unreachable' => s.workerUnreachable,
      _ => s.workerFailed,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setRole(
    BuildContext context,
    UserModel member,
    UserRole role,
  ) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<MembersCubit>().setRole(member.id, role);
    } on StateError {
      messenger.showSnackBar(SnackBar(content: Text(s.lastLeaderBlocked)));
    }
  }

  Future<void> _removeMember(BuildContext context, UserModel member) async {
    final s = context.strings;
    final cubit = context.read<MembersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirm(
      context: context,
      title: s.removeMemberTitle(member.name),
      message: s.removeMemberMessage(member.name),
      confirmLabel: s.removeMemberConfirm,
    );
    if (!confirmed) return;
    if (cubit.isLastLeader(member.id)) {
      messenger.showSnackBar(SnackBar(content: Text(s.lastLeaderBlocked)));
      return;
    }
    // The Worker removes the account as well, so re-adding the same name does
    // not bring the old credentials back.
    final failure = await const WorkerApi().removeMember(email: member.id);
    if (failure.isEmpty) {
      // The account is gone; hand back the channels and open tasks it held.
      try {
        await cubit.releaseWork(member.id);
      } catch (_) {
        // The removal itself succeeded; the roster refresh shows the rest.
      }
    }
    final message = switch (failure) {
      '' => s.memberRemoved(member.name),
      'last_leader' => s.lastLeaderOnServer,
      'not_a_leader' => s.onlyLeaderManages,
      'unreachable' => s.workerUnreachable,
      _ => s.workerFailed,
    };
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final members = context.watch<MembersCubit>();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: s.members,
            trailing: AppButtons.text(
              context,
              s.addMember,
              () => _addMember(context),
            ),
          ),
          if (members.state.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Text(s.noMembersYet, style: TypeScale.bodySmall),
            ),
          for (final member in members.state)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(member.name, style: TypeScale.body),
              subtitle: Text(
                s.topBarSubtitle(
                  s.role(member.role.name),
                  s.subTeam(member.subTeam.name),
                ),
                style: TypeScale.label.copyWith(
                  color: context.colors.textFaint,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PopupMenuButton<UserRole>(
                    tooltip: s.changeRole,
                    onSelected: (role) => _setRole(context, member, role),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: UserRole.leader,
                        child: Text(s.role('leader')),
                      ),
                      PopupMenuItem(
                        value: UserRole.subLead,
                        child: Text(s.role('subLead')),
                      ),
                      PopupMenuItem(
                        value: UserRole.member,
                        child: Text(s.role('member')),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: s.resetPin,
                    onPressed: () => _resetPin(context, member),
                    icon: const Icon(Icons.password_outlined),
                    color: context.colors.textFaint,
                  ),
                  IconButton(
                    tooltip: s.removeMember,
                    onPressed: () => _removeMember(context, member),
                    icon: const Icon(Icons.person_remove_outlined),
                    color: context.colors.textFaint,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One field: the temporary PIN the leader hands to the member.
class _TempPinDialog extends StatefulWidget {
  const _TempPinDialog();

  @override
  State<_TempPinDialog> createState() => _TempPinDialogState();
}

class _TempPinDialogState extends State<_TempPinDialog> {
  final _pin = TextEditingController();

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.resetPin),
      content: TextField(
        controller: _pin,
        autofocus: true,
        keyboardType: TextInputType.number,
        obscureText: true,
        decoration: InputDecoration(
          labelText: s.tempPinLabel,
          helperText: s.tempPinHelper,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () {
            final pin = _pin.text.trim();
            if (pin.length < AuthCubit.minPinLength) return;
            Navigator.of(context).pop(pin);
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}
