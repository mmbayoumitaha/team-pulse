import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/policies/policy_engine.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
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
    this.feedCubit,
    this.reportCubit,
  });

  final ChannelModel channel;
  final UserModel user;

  /// Supplied by previews and tests; the app builds its own.
  final ChannelFeedCubit? feedCubit;
  final ReportCubit? reportCubit;

  @override
  Widget build(BuildContext context) {
    final feed = feedCubit;
    final reports = reportCubit;
    return MultiBlocProvider(
      providers: [
        if (feed != null)
          BlocProvider<ChannelFeedCubit>.value(value: feed)
        else
          BlocProvider(
            create: (_) => ChannelFeedCubit()
              ..watchChannels()
              ..watchChannelTree(channel.id),
          ),
        if (reports != null)
          BlocProvider<ReportCubit>.value(value: reports)
        else
          BlocProvider(create: (_) => ReportCubit()),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          body: Column(
            children: [
              AppTopBar(
                title: channel.name,
                subtitle: channel.subTeam,
                showBack: true,
                bottom: TabBar(
                  indicatorColor: AppColors.accent,
                  indicatorSize: TabBarIndicatorSize.label,
                  dividerColor: AppColors.border,
                  labelColor: AppColors.text,
                  unselectedLabelColor: AppColors.textFaint,
                  labelStyle: TypeScale.label.copyWith(fontSize: 13),
                  unselectedLabelStyle: TypeScale.label.copyWith(fontSize: 13),
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'Voice'),
                    Tab(text: 'Knowledge'),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                  builder: (context, state) {
                    if (state is ChannelFeedError) {
                      return ErrorState(message: state.message);
                    }
                    if (state is! ChannelFeedLoaded) {
                      return const SkeletonList(rows: 3);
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
                        _EntryList(
                          entries: knowledge,
                          user: user,
                          leads: leads,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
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
      return const EmptyState(
        icon: Icons.notes_outlined,
        title: 'Nothing here yet',
        message: 'Reports and messages for this channel show up here.',
      );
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(report.userName, style: theme.textTheme.titleSmall),
              ),
              StatusChip(status: report.status.name),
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
                style: TypeScale.label.copyWith(color: AppColors.textFaint),
              ),
              const Spacer(),
              if (canReview) ...[
                AppButtons.tonal(
                  'Reject',
                  () => _review(context, approve: false),
                ),
                const SizedBox(width: Space.sm),
                AppButtons.primary(
                  'Approve',
                  () => _review(context, approve: true),
                ),
              ],
            ],
          ),
        ],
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
