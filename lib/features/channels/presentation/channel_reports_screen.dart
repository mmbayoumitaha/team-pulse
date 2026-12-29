import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/policies/policy_engine.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../../reports/cubit/report_cubit.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../cubit/channel_feed_cubit.dart';
import '../data/models/channel_model.dart';
import '../../links/presentation/links_screen.dart';
import 'channel_form_sheet.dart';
import 'report_entry_list.dart';
import '../../reports/data/models/report_model.dart';
import '../../reports/export/report_export.dart';
import '../../reports/export/save_file.dart';

/// Whether this entry carries a voice note, wherever it was recorded.
bool hasVoiceNote(Map<String, dynamic> entry) {
  if (entry['entryType'] == 'voice') return true;
  final kinds = entry['fieldKinds'];
  return kinds is Map && kinds.values.contains('voice');
}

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

  Future<void> _edit(BuildContext context, ChannelModel current) async {
    final s = context.strings;
    final members = context.read<MembersCubit>();
    final cubit = context.read<ChannelFeedCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final draft = await showChannelForm(
      context: context,
      members: members.state,
      channel: current,
    );
    if (draft == null) return;
    final saved = await cubit.saveChannel(
      channel: draft,
      actorId: user.id,
      actorName: user.name,
      isLeader: user.isLeader,
    );
    if (saved == null) return;
    messenger.showSnackBar(SnackBar(content: Text(s.channelSaved(draft.name))));
  }

  Future<void> _delete(
    BuildContext context,
    ChannelModel current,
    ChannelFeedLoaded loaded,
  ) async {
    final s = context.strings;
    final cubit = context.read<ChannelFeedCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final branches = loaded.channels
        .where((c) => c.parentId == current.id)
        .length;
    final reports = loaded.entries.length;
    final confirmed = await showConfirm(
      context: context,
      title: s.deleteChannelTitle(current.name),
      message: s.deleteChannelMessage(current.name, branches, reports),
      confirmLabel: s.deleteChannelConfirm,
    );
    if (!confirmed) return;
    final done = await cubit.deleteChannel(
      channel: current,
      all: loaded.channels,
      actorId: user.id,
      actorName: user.name,
      isLeader: user.isLeader,
    );
    if (!done) return;
    messenger.showSnackBar(
      SnackBar(content: Text(s.channelDeleted(current.name))),
    );
    navigator.pop();
  }

  /// A sub-lead's one structural act: add a branch under the channel they are
  /// looking at. The rules allow the create and refuse it if it names a lead.
  Future<void> _createSubChannel(BuildContext context, ChannelModel parent) async {
    final s = context.strings;
    final members = context.read<MembersCubit>();
    final cubit = context.read<ChannelFeedCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final draft = await showChannelForm(
      context: context,
      members: members.state,
      parent: parent,
      canSetLead:
          user.scopeOf(PermissionFlag.channelManage) != PermissionScope.ownChannel,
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

  Future<void> _manage(BuildContext context, ChannelFeedLoaded loaded) async {
    final s = context.strings;
    final members = context.read<MembersCubit>();
    final cubit = context.read<ChannelFeedCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showAppSheet<String>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.manage, style: TypeScale.title),
          const SizedBox(height: Space.md),
          AppButtons.text(
            context,
            s.newSubChannel,
            () => Navigator.of(context).pop('sub'),
          ),
          if (user.scopeOf(PermissionFlag.channelManage) !=
              PermissionScope.ownChannel) ...[
            AppButtons.text(
              context,
              s.editChannel,
              () => Navigator.of(context).pop('edit'),
            ),
            AppButtons.text(
              context,
              s.channelLeadLabel,
              () => Navigator.of(context).pop('lead'),
            ),
            AppButtons.text(
              context,
              s.deleteChannel,
              () => Navigator.of(context).pop('delete'),
            ),
          ],
        ],
      ),
    );
    if (!context.mounted || choice == null) return;
    if (choice == 'sub') {
      await _createSubChannel(context, channel);
      return;
    }
    if (choice == 'edit') {
      await _edit(context, channel);
      return;
    }
    if (choice == 'delete') {
      await _delete(context, channel, loaded);
      return;
    }
    final picked = await showAppSheet<String>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.channelLeadLabel, style: TypeScale.title),
          const SizedBox(height: Space.md),
          AppButtons.text(
            context,
            s.noLead,
            () => Navigator.of(context).pop(''),
          ),
          for (final member in members.state)
            AppButtons.text(
              context,
              member.name,
              () => Navigator.of(context).pop(member.id),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await cubit.setChannelLead(
      channel: channel,
      leadUserId: picked.isEmpty ? null : picked,
      actorId: user.id,
      actorName: user.name,
      isLeader: user.isLeader,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          picked.isEmpty
              ? s.leadCleared
              : s.leadAssigned(members.nameOf(picked)),
        ),
      ),
    );
  }

  /// Exports everything the member can see in this channel and the channels
  /// under it - the feed query is already scoped to the whole subtree - as CSV
  /// or Markdown. The file name carries the channel path and the date so two
  /// exports never look alike.
  Future<void> _export(BuildContext context, ChannelFeedLoaded loaded) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final format = await showAppSheet<ExportFormat>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.exportTitle, style: TypeScale.title),
          const SizedBox(height: Space.md),
          AppButtons.text(
            context,
            s.exportCsv,
            () => Navigator.of(context).pop(ExportFormat.csv),
          ),
          AppButtons.text(
            context,
            s.exportMarkdown,
            () => Navigator.of(context).pop(ExportFormat.markdown),
          ),
        ],
      ),
    );
    if (format == null) return;
    final reports = loaded.entries
        .map((e) => ReportModel.fromMap((e['id'] ?? '') as String, e))
        .toList();
    if (reports.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(s.exportEmpty)));
      return;
    }
    final now = DateTime.now();
    final stamp =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    // The path holds ids; the file name should read like the channel does, so
    // each id is looked up for its name and only falls back to the id.
    final names = <String>[];
    for (final id in channel.path) {
      final match = loaded.channels.where((c) => c.id == id);
      names.add(match.isEmpty ? id : match.first.name);
    }
    final slug = ReportExport.fileSlug(names);
    final extension = format == ExportFormat.csv ? 'csv' : 'md';
    try {
      final where = await saveExport(
        fileName: 'teampulse-$slug-reports-$stamp.$extension',
        contents: ReportExport.build(
          reports,
          format: format,
          title: '${channel.name} reports',
        ),
      );
      messenger.showSnackBar(SnackBar(content: Text(s.exportSaved(where))));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(s.workerFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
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
                // No sub-team line: a channel is the only grouping now, and
                // an unlabelled word under the name read as a second channel.
                showBack: true,
                actions: [
                  if (user.can(PermissionFlag.channelManage, channelPath: channel.path))
                    BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                      builder: (context, state) => state is ChannelFeedLoaded
                          ? IconButton(
                              tooltip: s.manage,
                              onPressed: () => _manage(context, state),
                              icon: const Icon(Icons.more_vert),
                              color: context.colors.textMuted,
                            )
                          : const SizedBox.shrink(),
                    ),
                  IconButton(
                    tooltip: s.links,
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => LinksScreen(user: user, channel: channel),
                      ),
                    ),
                    icon: const Icon(Icons.link),
                    color: context.colors.textMuted,
                  ),
                  BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                    builder: (context, state) => state is ChannelFeedLoaded
                        ? IconButton(
                            tooltip: s.exportTitle,
                            onPressed: () => _export(context, state),
                            icon: const Icon(Icons.download_outlined),
                            color: context.colors.textMuted,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
              Expanded(
                child: ContentWidth(
                  child: Column(
                    children: [
                      BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                        builder: (context, state) {
                          if (state is! ChannelFeedLoaded) {
                            return const SizedBox.shrink();
                          }
                          final branches = state.channels
                              .where((c) => c.parentId == channel.id)
                              .toList();
                          if (branches.isEmpty) return const SizedBox.shrink();
                          return _BranchRow(branches: branches, user: user);
                        },
                      ),
                      // The way into the channel's links, in words rather than
                      // only an icon in the corner: a link nobody can find is
                      // the same as no links at all.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Space.lg,
                          Space.sm,
                          Space.lg,
                          0,
                        ),
                        child: AppCard(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LinksScreen(user: user, channel: channel),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.link,
                                size: Sizes.iconSm,
                                color: context.colors.accent,
                              ),
                              const SizedBox(width: Space.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(s.links, style: TypeScale.title),
                                    Text(
                                      s.linksHint,
                                      style: TypeScale.bodySmall.copyWith(
                                        color: context.colors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                size: Sizes.iconSm,
                                color: context.colors.textFaint,
                              ),
                            ],
                          ),
                        ),
                      ),
                      BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                        builder: (context, feedState) {
                          final entries = feedState is ChannelFeedLoaded
                              ? feedState.entries
                              : const <Map<String, dynamic>>[];
                          // The counts make the three tabs tell themselves
                          // apart before anything is opened.
                          return TabBar(
                            indicatorColor: context.colors.accent,
                            indicatorSize: TabBarIndicatorSize.label,
                            dividerColor: context.colors.border,
                            labelColor: context.colors.text,
                            unselectedLabelColor: context.colors.textFaint,
                            labelStyle: TypeScale.label,
                            unselectedLabelStyle: TypeScale.label,
                            tabs: [
                              Tab(text: '${s.tabAll} · ${entries.length}'),
                              Tab(
                                text:
                                    '${s.tabVoice} · ${entries.where(hasVoiceNote).length}',
                              ),
                              Tab(
                                text:
                                    '${s.tabKnowledge} · ${entries.where((e) => !hasVoiceNote(e) && (e['entryType'] == 'report' || e['entryType'] == 'message')).length}',
                              ),
                            ],
                          );
                        },
                      ),
                      Expanded(
                        child: BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
                          builder: (context, state) {
                            if (state is ChannelFeedError) {
                              return ErrorState(
                                message: state.message(context.strings),
                              );
                            }
                            if (state is! ChannelFeedLoaded) {
                              return const SkeletonList(rows: 3);
                            }
                            final leads = <String, String?>{
                              for (final c in state.channels)
                                c.id: c.leadUserId,
                            };
                            final all = state.entries;
                            // A voice note recorded in a task's voice field is
                            // saved as a report with a voice answer, so the tab
                            // has to look inside the answers: filtering on the
                            // entry type alone left Voice empty for every note
                            // that was not the old free-form voice report.
                            final voice = all
                                .where(hasVoiceNote)
                                .toList();
                            // Knowledge is the written record: everything that
                            // is not a voice note. All holds everything, Voice
                            // is the listening side.
                            final knowledge = all
                                .where(
                                  (e) =>
                                      (e['entryType'] == 'report' ||
                                          e['entryType'] == 'message') &&
                                      !hasVoiceNote(e),
                                )
                                .toList();
                            return TabBarView(
                              children: [
                                ReportEntryList(
                                  entries: all,
                                  user: user,
                                  leads: leads,
                                ),
                                ReportEntryList(
                                  entries: voice,
                                  user: user,
                                  leads: leads,
                                  voiceLayout: true,
                                ),
                                ReportEntryList(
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
            ],
          ),
        ),
      ),
    );
  }
}


/// The branches under a channel, as a row of tappable names.
///
/// Without it a branch existed in the database and in the counters but had no
/// way in from the channel it belongs to.
class _BranchRow extends StatelessWidget {
  const _BranchRow({required this.branches, required this.user});

  final List<ChannelModel> branches;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.sm,
        Space.lg,
        Space.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.subChannels,
            style: TypeScale.label.copyWith(color: context.colors.textMuted),
          ),
          const SizedBox(height: Space.xs),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.xs,
            children: [
              for (final branch in branches)
                AppButtons.text(
                  context,
                  branch.name,
                  () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ChannelReportsScreen(channel: branch, user: user),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
