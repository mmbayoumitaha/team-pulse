import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/services/worker_api.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../channels/data/models/channel_model.dart';
import '../../members/cubit/members_cubit.dart';
import 'add_member_dialog.dart';

/// What a member's row says under their name: their role, and then the
/// channels they actually lead.
///
/// It used to print the stored sub-team, which read as "Leader · Software"
/// even when no Software channel existed - a label claiming an affiliation
/// nothing in the team backed up.
String memberLabel(String role, List<String> ledChannelNames) =>
    ledChannelNames.isEmpty ? role : '$role · ${ledChannelNames.join(', ')}';

class MembersCard extends StatelessWidget {
  const MembersCard({super.key, required this.user});

  final UserModel user;

  Future<void> _addMember(BuildContext context) async {
    final s = context.strings;
    final result = await showDialog<(String, String, UserRole)>(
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

  /// Sets somebody else's role. A person never sets their own - the rules
  /// refuse it - so their own row carries no role menu at all.
  Future<void> _setRole(
    BuildContext context,
    UserModel member,
    UserRole role,
  ) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<MembersCubit>();
    if (role != UserRole.leader && cubit.isLastLeader(member.id)) {
      messenger.showSnackBar(SnackBar(content: Text(s.lastLeaderBlocked)));
      return;
    }
    try {
      await cubit.setRole(member.id, role);
      messenger.showSnackBar(
        SnackBar(content: Text(s.roleChanged(member.name, s.role(role.name)))),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.roleChangeFailed)));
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
    // The shell provides the channel feed so the label can name what a person
    // leads. Without one - a preview or a test - the role stands alone rather
    // than claiming a sub-team nothing backs up.
    final feed = context.watch<ChannelFeedCubit?>();
    final channels = switch (feed?.state) {
      ChannelFeedLoaded(:final channels) => channels,
      _ => const <ChannelModel>[],
    };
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
                memberLabel(s.role(member.role.name), [
                  for (final channel in channels)
                    if (channel.leadUserId == member.id) channel.name,
                ]),
                style: TypeScale.label.copyWith(
                  color: context.colors.textFaint,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (member.id != user.id)
                    PopupMenuButton<UserRole>(
                      tooltip: s.roleLabel,
                      icon: Icon(
                        Icons.badge_outlined,
                        color: context.colors.textFaint,
                      ),
                      onSelected: (role) => _setRole(context, member, role),
                      itemBuilder: (_) => [
                        for (final role in UserRole.values)
                          PopupMenuItem(
                            value: role,
                            enabled: role != member.role,
                            child: Text(s.role(role.name)),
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
          border: appFieldBorder(context),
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
