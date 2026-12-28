import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import 'add_member_dialog.dart';

class MembersCard extends StatelessWidget {
  const MembersCard({super.key, required this.user});

  final UserModel user;

  Future<void> _addMember(BuildContext context) async {
    final s = context.strings;
    final result = await showDialog<(String, UserRole, SubTeam)>(
      context: context,
      builder: (_) => const AddMemberDialog(),
    );
    if (result == null || !context.mounted) return;
    final members = context.read<MembersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await members.addMember(
        name: result.$1,
        role: result.$2,
        subTeam: result.$3,
      );
      messenger.showSnackBar(SnackBar(content: Text(s.memberAdded(result.$1))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(s.couldNotAdd('$e'))));
    }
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
            trailing: AppButtons.text(s.addMember, () => _addMember(context)),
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
                style: TypeScale.label.copyWith(color: AppColors.textFaint),
              ),
              trailing: PopupMenuButton<UserRole>(
                tooltip: s.changeRole,
                onSelected: (role) =>
                    context.read<MembersCubit>().setRole(member.id, role),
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
            ),
        ],
      ),
    );
  }
}
