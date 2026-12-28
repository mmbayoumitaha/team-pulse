import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../cubit/channel_feed_cubit.dart';
import 'channel_reports_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
      builder: (context, state) {
        if (state is ChannelFeedLoading) {
          return const SkeletonList();
        }
        if (state is ChannelFeedError) {
          return ErrorState(
            message: state.message,
            onRetry: () => context.read<ChannelFeedCubit>().watchChannels(),
          );
        }
        final loaded = state as ChannelFeedLoaded;
        final roots = loaded.channels
            .where((c) => c.parentId == null || c.parentId!.isEmpty)
            .toList();
        if (roots.isEmpty) {
          return const EmptyState(
            icon: Icons.account_tree_outlined,
            title: 'No channels yet',
            message:
                'Channels appear here once the team leader creates them. '
                'Each channel holds the reports of one sub-track.',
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
            const SectionHeader(title: 'CHANNELS'),
            for (final channel in roots) ...[
              AppCard(
                padding: const EdgeInsets.all(Space.md),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ChannelReportsScreen(channel: channel, user: user),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(Radii.md),
                      ),
                      child: Icon(
                        Icons.account_tree_outlined,
                        size: 22,
                        color: AppColors.accent,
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
                            _subtitle(channel.subTeam, loaded, channel.id),
                            style: TypeScale.label.copyWith(
                              color: AppColors.textFaint,
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          Wrap(
                            spacing: Space.sm,
                            runSpacing: Space.xs,
                            children: [
                              _Meta(
                                icon: Icons.call_split,
                                label: _branchLabel(loaded, channel.id),
                              ),
                              _Meta(
                                icon: Icons.person_outline,
                                label: _leadLabel(channel.leadUserId, members),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const DirectionalChevron(),
                  ],
                ),
              ),
              const SizedBox(height: Space.sm),
            ],
            const SizedBox(height: Space.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Channels', style: TypeScale.title),
                  const SizedBox(height: Space.xs),
                  Text(
                    'Each channel holds the reports of one sub-track. Opening '
                    'one shows every report and voice note underneath it, '
                    'with All, Voice and Knowledge tabs.',
                    style: TypeScale.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  Wrap(
                    spacing: Space.lg,
                    runSpacing: Space.sm,
                    children: [
                      _Stat(value: '${roots.length}', label: 'channels'),
                      _Stat(value: '$branches', label: 'branches'),
                      _Stat(value: '$leads', label: 'leads'),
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

  String _branchLabel(ChannelFeedLoaded loaded, String id) {
    final count = loaded.channels.where((c) => c.parentId == id).length;
    return count == 0 ? 'No branches' : '$count branches';
  }

  String _leadLabel(String? leadId, MembersCubit members) {
    if (leadId == null || leadId.isEmpty) return 'Unassigned';
    return members.nameOf(leadId);
  }

  String _subtitle(String subTeam, ChannelFeedLoaded loaded, String id) {
    final branches = loaded.channels.where((c) => c.parentId == id).length;
    final label = subTeam.isEmpty
        ? subTeam
        : subTeam[0].toUpperCase() + subTeam.substring(1);
    return branches == 0 ? label : '$label · $branches branches';
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textFaint),
        const SizedBox(width: Space.xs),
        Text(
          label,
          style: TypeScale.label.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TypeScale.titleLarge.copyWith(color: AppColors.accent),
        ),
        Text(
          label,
          style: TypeScale.label.copyWith(color: AppColors.textFaint),
        ),
      ],
    );
  }
}
