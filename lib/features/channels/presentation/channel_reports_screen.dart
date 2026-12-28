import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/policies/policy_engine.dart';
import '../../auth/data/models/user_model.dart';
import '../../reports/cubit/report_cubit.dart';
import '../../reports/data/models/report_model.dart';
import '../../settings/cubit/app_config_cubit.dart';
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
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ChannelFeedCubit()
            ..watchChannels()
            ..watchChannelTree(channel.id),
        ),
        BlocProvider(create: (_) => ReportCubit()),
      ],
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
              final leads = <String, String?>{
                for (final c in state.channels) c.id: c.leadUserId,
              };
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
                  _EntryList(entries: all, user: user, leads: leads),
                  _EntryList(entries: voice, user: user, leads: leads),
                  _EntryList(entries: knowledge, user: user, leads: leads),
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
  const _EntryList({
    required this.entries,
    required this.user,
    required this.leads,
  });

  final List<Map<String, dynamic>> entries;
  final UserModel user;
  final Map<String, String?> leads;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Center(child: Text('Nothing here yet.'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _EntryCard(
        report: ReportModel.fromMap(
          (entries[index]['id'] ?? '') as String,
          entries[index],
        ),
        user: user,
        leads: leads,
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.report,
    required this.user,
    required this.leads,
  });

  final ReportModel report;
  final UserModel user;
  final Map<String, String?> leads;

  Future<void> _review(BuildContext context, {required bool approve}) async {
    final cubit = context.read<ReportCubit>();
    final config = context.read<AppConfigCubit>().state;
    final messenger = ScaffoldMessenger.of(context);
    var reason = '';
    if (!approve) {
      final entered = await showDialog<String>(
        context: context,
        builder: (_) => const _RejectDialog(),
      );
      if (entered == null) return;
      reason = entered;
    }
    await cubit.reviewReport(
      report: report,
      approve: approve,
      rejectReason: reason,
      reviewer: user,
      config: config,
      channelLeadsById: leads,
    );
    final state = cubit.state;
    final text = state is ReportSuccess
        ? state.message
        : state is ReportError
        ? state.error
        : '';
    if (text.isNotEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canReview =
        report.status == ReportStatus.pendingReview &&
        PolicyEngine.canReviewChannelReport(
          userId: user.id,
          isLeader: user.isLeader,
          config: context.watch<AppConfigCubit>().state,
          channelPath: report.channelPath,
          channelLeadsById: leads,
        );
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
                    report.userName,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Chip(
                  label: Text(report.status.name),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(report.whatDone),
            if (report.whatLearned.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Learned: ${report.whatLearned}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (report.rejectReason != null) ...[
              const SizedBox(height: 8),
              Text(
                'Rejected: ${report.rejectReason}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${report.wordCount} words',
                  style: theme.textTheme.labelSmall,
                ),
                const Spacer(),
                if (canReview) ...[
                  TextButton(
                    onPressed: () => _review(context, approve: false),
                    child: const Text('Reject'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _review(context, approve: true),
                    child: const Text('Approve'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject report'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Reason',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final reason = _controller.text.trim();
            if (reason.isEmpty) return;
            Navigator.of(context).pop(reason);
          },
          child: const Text('Reject'),
        ),
      ],
    );
  }
}
