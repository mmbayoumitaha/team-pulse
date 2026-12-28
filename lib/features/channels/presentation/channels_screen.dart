import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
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
        return ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            SectionHeader(
              title: 'CHANNELS',
              trailing: Text(
                '${roots.length}',
                style: TypeScale.label.copyWith(color: AppColors.textFaint),
              ),
            ),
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
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(Radii.md),
                      ),
                      child: const Icon(
                        Icons.account_tree_outlined,
                        size: 20,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(channel.name, style: TypeScale.title),
                          const SizedBox(height: 2),
                          Text(
                            _subtitle(channel.subTeam, loaded, channel.id),
                            style: TypeScale.label.copyWith(
                              color: AppColors.textFaint,
                            ),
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
          ],
        );
      },
    );
  }

  String _subtitle(String subTeam, ChannelFeedLoaded loaded, String id) {
    final branches = loaded.channels.where((c) => c.parentId == id).length;
    final label = subTeam.isEmpty
        ? subTeam
        : subTeam[0].toUpperCase() + subTeam.substring(1);
    return branches == 0 ? label : '$label · $branches branches';
  }
}
