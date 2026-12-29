import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/policies/policy_engine.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/meta_row.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../cubit/channel_feed_cubit.dart';
import '../data/channel_tree.dart';
import 'channel_form_sheet.dart';
import 'channel_reports_screen.dart';
import 'channel_tile.dart';

class ChannelsScreen extends StatelessWidget {
  const ChannelsScreen({super.key, required this.user, this.cubit});

  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final ChannelFeedCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final provided = cubit;
    if (provided != null) {
      return BlocProvider<ChannelFeedCubit>.value(
        value: provided,
        child: ChannelsView(user: user),
      );
    }
    return BlocProvider(
      create: (_) => ChannelFeedCubit()..watchChannels(),
      child: ChannelsView(user: user),
    );
  }
}

class ChannelsView extends StatelessWidget {
  const ChannelsView({super.key, required this.user});

  final UserModel user;

  Future<void> _createChannel(BuildContext context) async {
    final s = context.strings;
    final members = context.read<MembersCubit>();
    final cubit = context.read<ChannelFeedCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final draft = await showChannelForm(
      context: context,
      members: members.state,
    );
    if (draft == null) return;
    final saved = await cubit.saveChannel(
      channel: draft,
      actorId: user.id,
      actorName: user.name,
      isLeader: user.isLeader,
      isSubLead: user.isSubLead,
    );
    if (saved == null) return;
    messenger.showSnackBar(SnackBar(content: Text(s.channelSaved(draft.name))));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
      builder: (context, state) {
        if (state is ChannelFeedLoading) {
          return const SkeletonList();
        }
        if (state is ChannelFeedError) {
          return ErrorState(
            message: state.message(context.strings),
            onRetry: () => context.read<ChannelFeedCubit>().watchChannels(),
          );
        }
        final loaded = state as ChannelFeedLoaded;
        final roots = rootChannels(loaded.channels);
        if (roots.isEmpty) {
          return EmptyState(
            icon: Icons.account_tree_outlined,
            title: s.noChannelsTitle,
            message: s.noChannelsMessage,
            action: user.can(PermissionFlag.channelManage)
                ? AppButtons.tonal(
                    context,
                    s.newChannel,
                    () => _createChannel(context),
                  )
                : null,
          );
        }
        final branches = loaded.channels.length - roots.length;
        final leads = loaded.channels
            .where((c) => (c.leadUserId ?? '').isNotEmpty)
            .length;
        final members = context.watch<MembersCubit>();
        return ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.lg,
            Space.lg,
            kNavClearance,
          ),
          children: [
            SectionHeader(
              title: s.channelsSection,
              trailing: user.can(PermissionFlag.channelManage)
                  ? AppButtons.text(
                      context,
                      s.newChannel,
                      () => _createChannel(context),
                    )
                  : null,
            ),
            for (final channel in roots) ...[
              ChannelTile(
                channel: channel,
                branches: _branchCount(loaded, channel.id),
                lead: _leadLabel(channel.leadUserId, members, s),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ChannelReportsScreen(channel: channel, user: user),
                  ),
                ),
              ),
              const SizedBox(height: Space.sm),
            ],
            const SizedBox(height: Space.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.channels, style: TypeScale.title),
                  const SizedBox(height: Space.xs),
                  Text(
                    s.channelsExplainer,
                    style: TypeScale.bodySmall.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  Wrap(
                    spacing: Space.lg,
                    runSpacing: Space.sm,
                    children: [
                      StatColumn(
                        value: '${roots.length}',
                        label: s.statChannels,
                      ),
                      StatColumn(value: '$branches', label: s.statBranches),
                      StatColumn(value: '$leads', label: s.statLeads),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  int _branchCount(ChannelFeedLoaded loaded, String id) =>
      branchCountOf(loaded.channels, id);

  String _leadLabel(String? leadId, MembersCubit members, AppStrings s) {
    if (leadId == null || leadId.isEmpty) return s.unassigned;
    return members.nameOf(leadId);
  }
}
