import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/meta_row.dart';
import '../data/models/channel_model.dart';

/// One channel row: name, sub-track, branch count and lead.
class ChannelTile extends StatelessWidget {
  const ChannelTile({
    super.key,
    required this.channel,
    required this.branches,
    required this.lead,
    required this.onTap,
  });

  final ChannelModel channel;
  final int branches;
  final String lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final subTeam = channel.subTeam.isEmpty
        ? channel.subTeam
        : s.subTeam(channel.subTeam);
    return AppCard(
      padding: const EdgeInsets.all(Space.md),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: Sizes.avatar,
            height: Sizes.avatar,
            decoration: BoxDecoration(
              color: context.colors.accentSoft,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(
              Icons.account_tree_outlined,
              size: Sizes.iconMd,
              color: context.colors.accent,
            ),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(channel.name, style: TypeScale.title),
                const SizedBox(height: Space.xs),
                Text(
                  s.channelSubtitle(subTeam, branches),
                  style: TypeScale.label.copyWith(
                    color: context.colors.textFaint,
                  ),
                ),
                const SizedBox(height: Space.sm),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  children: [
                    MetaRow(
                      icon: Icons.call_split,
                      label: branches == 0
                          ? s.noBranches
                          : s.branchesCount(branches),
                    ),
                    MetaRow(icon: Icons.person_outline, label: lead),
                  ],
                ),
              ],
            ),
          ),
          const DirectionalChevron(),
        ],
      ),
    );
  }
}
