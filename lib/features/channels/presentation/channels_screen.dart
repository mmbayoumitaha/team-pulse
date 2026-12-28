import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/models/user_model.dart';
import '../cubit/channel_feed_cubit.dart';
import 'channel_reports_screen.dart';

class ChannelsScreen extends StatelessWidget {
  const ChannelsScreen({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChannelFeedCubit()..watchChannels(),
      child: _ChannelsView(user: user),
    );
  }
}

class _ChannelsView extends StatelessWidget {
  const _ChannelsView({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
      builder: (context, state) {
        if (state is ChannelFeedLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ChannelFeedError) {
          return _Message(
            icon: Icons.error_outline,
            title: 'Channels did not load',
            detail: state.message,
          );
        }
        final loaded = state as ChannelFeedLoaded;
        if (loaded.channels.isEmpty) {
          return const _Message(
            icon: Icons.account_tree_outlined,
            title: 'No channels yet',
            detail: 'Channels appear here once the team leader creates them.',
          );
        }
        final roots = loaded.channels
            .where((c) => c.parentId == null || c.parentId!.isEmpty)
            .toList();
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: roots.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final channel = roots[index];
            final children = loaded.channels
                .where((c) => c.parentId == channel.id)
                .toList();
            return Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.account_tree_outlined),
                title: Text(channel.name),
                subtitle: Text(
                  children.isEmpty
                      ? channel.subTeam
                      : '${channel.subTeam} · ${children.length} branches',
                  style: theme.textTheme.bodySmall,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ChannelReportsScreen(channel: channel, user: user),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
