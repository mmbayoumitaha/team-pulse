import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/services/worker_api.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../channels/data/models/channel_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../../members/presentation/person_screen.dart';
import 'add_member_dialog.dart';

/// What a member's row says under their name: their role, and then the
/// channels they actually lead.
///
/// It used to print the stored sub-team, which read as "Leader · Software"
/// even when no Software channel existed - a label claiming an affiliation
/// nothing in the team backed up.
String memberLabel(String role, List<String> ledChannelNames) =>
    ledChannelNames.isEmpty ? role : '$role · ${ledChannelNames.join(', ')}';

/// The roster. Each row opens that person's page, where the controls on them
/// live; the row itself stays a row.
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
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PersonScreen(
                    member: member,
                    viewer: user,
                    channels: channels,
                  ),
                ),
              ),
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
              trailing: Icon(
                Icons.chevron_right,
                color: context.colors.textFaint,
              ),
            ),
        ],
      ),
    );
  }
}
