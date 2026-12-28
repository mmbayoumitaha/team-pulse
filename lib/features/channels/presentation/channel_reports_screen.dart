import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/models/user_model.dart';
import '../cubit/channel_feed_cubit.dart';
import '../data/models/channel_model.dart';

class ChannelReportsScreen extends StatelessWidget {
  const ChannelReportsScreen({
    super.key,
    required this.channel,
    required this.user,
  });

  final ChannelModel channel;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChannelFeedCubit()..watchChannelTree(channel.id),
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(channel.name),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'All'),
                Tab(text: 'Voice'),
                Tab(text: 'Knowledge'),
              ],
            ),
          ),
          body: BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
            builder: (context, state) {
              if (state is ChannelFeedError) {
                return Center(child: Text(state.message));
              }
              if (state is! ChannelFeedLoaded) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = state.entries;
              final voice = all
                  .where((e) => e['entryType'] == 'voice')
                  .toList();
              final knowledge = all
                  .where(
                    (e) =>
                        e['entryType'] == 'report' ||
                        e['entryType'] == 'message',
                  )
                  .toList();
              return TabBarView(
                children: [
                  _EntryList(entries: all, user: user),
                  _EntryList(entries: voice, user: user),
                  _EntryList(entries: knowledge, user: user),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({required this.entries, required this.user});

  final List<Map<String, dynamic>> entries;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(child: Text('Nothing here yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _EntryCard(entry: entries[index]),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});

  final Map<String, dynamic> entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = (entry['status'] ?? 'pendingReview') as String;
    final tags = List<String>.from(entry['tags'] ?? const []);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    (entry['userName'] ?? 'Member') as String,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Chip(label: Text(status), visualDensity: VisualDensity.compact),
              ],
            ),
            const SizedBox(height: 8),
            Text((entry['whatDone'] ?? '') as String),
            if ((entry['whatLearned'] ?? '') != '') ...[
              const SizedBox(height: 8),
              Text(
                'Learned: ${entry['whatLearned']}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  '${entry['wordCount'] ?? 0} words',
                  style: theme.textTheme.labelSmall,
                ),
                for (final tag in tags)
                  Text(tag, style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
