import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../../settings/presentation/audit_log_screen.dart';
import '../../settings/presentation/members_card.dart';
import '../../settings/presentation/team_settings_card.dart';
import '../cubit/channel_feed_cubit.dart';
import '../data/channel_path.dart';
import '../data/models/channel_model.dart';
import 'channels_screen.dart';

/// The whole team structure in one place: every channel, what it sits under,
/// who leads it and how many branches hang off it.
///
/// Until now a channel's shape was only visible by opening the channel list
/// and reading the lines under each name, and a channel whose parent was gone
/// simply did not appear anywhere. The tree here starts from the roots and
/// shows a stray channel at the top rather than hiding it.
class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key, required this.user, this.channels});

  final UserModel user;

  /// Supplied by previews and tests; the app reads the feed.
  final List<ChannelModel>? channels;

  @override
  Widget build(BuildContext context) {
    final given = channels;
    if (given != null) return _ControlBody(user: user, channels: given);
    // The screen is pushed from Settings, above the shell that owns the feed,
    // so it watches the channels itself rather than reaching for a provider
    // that is not there.
    return BlocProvider(
      create: (_) {
        final cubit = ChannelFeedCubit();
        try {
          cubit.watchChannels();
        } catch (_) {
          // A preview or a test has no Firestore behind it.
        }
        return cubit;
      },
      child: BlocBuilder<ChannelFeedCubit, ChannelFeedState>(
        builder: (context, state) {
          final list = switch (state) {
            ChannelFeedLoaded(:final channels) => channels,
            _ => const <ChannelModel>[],
          };
          return _ControlBody(user: user, channels: list);
        },
      ),
    );
  }
}

class _ControlBody extends StatelessWidget {
  const _ControlBody({required this.user, required this.channels});

  final UserModel user;
  final List<ChannelModel> channels;

  Future<void> _setLead(
    BuildContext context,
    ChannelModel channel,
    UserModel? member,
  ) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    await context.read<ChannelFeedCubit>().setChannelLead(
      channel: channel,
      leadUserId: member?.id,
      actorId: user.id,
      actorName: user.name,
      isLeader: user.isLeader,
    );
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          member == null
              ? s.leadCleared
              : s.leadChanged(channel.name, member.name),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final members = context.watch<MembersCubit>().state;
    final tree = channelTree(channels);
    final names = {for (final m in members) m.id: m.name};
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            title: s.controlScreen,
            subtitle: s.controlScreenHint,
            showBack: true,
          ),
          Expanded(
            child: ContentWidth(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  Space.lg,
                  Space.lg,
                  Space.xl,
                ),
                children: [
                  if (tree.isEmpty)
                    AppCard(
                      child: Text(
                        s.noChannelsYet,
                        style: TypeScale.bodySmall.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                  for (final entry in tree)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: entry.depth * Space.lg,
                        bottom: Space.sm,
                      ),
                      child: AppCard(
                        padding: const EdgeInsets.all(Space.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(entry.channel.name, style: TypeScale.body),
                                  const SizedBox(height: Space.xxs),
                                  Text(
                                    [
                                      entry.channel.leadUserId == null
                                          ? s.noLead
                                          : s.ledBy(
                                              names[entry.channel.leadUserId] ??
                                                  entry.channel.leadUserId!,
                                            ),
                                      if (channels
                                              .where(
                                                (c) =>
                                                    c.parentId ==
                                                    entry.channel.id,
                                              )
                                              .length >
                                          1)
                                        s.branchCount(
                                          channels
                                              .where(
                                                (c) =>
                                                    c.parentId ==
                                                    entry.channel.id,
                                              )
                                              .length,
                                        ),
                                    ].join(' · '),
                                    style: TypeScale.label.copyWith(
                                      color: context.colors.textFaint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (user.isLeader)
                              PopupMenuButton<String?>(
                                tooltip: s.setLead,
                                onSelected: (id) => _setLead(
                                  context,
                                  entry.channel,
                                  members
                                      .where((m) => m.id == id)
                                      .cast<UserModel?>()
                                      .firstOrNull,
                                ),
                                itemBuilder: (_) => [
                                  for (final m in members)
                                    PopupMenuItem<String?>(
                                      value: m.id,
                                      enabled: m.id != entry.channel.leadUserId,
                                      child: Text(m.name),
                                    ),
                                  const PopupMenuDivider(),
                                  PopupMenuItem<String?>(
                                    value: null,
                                    enabled: entry.channel.leadUserId != null,
                                    child: Text(s.clearLead),
                                  ),
                                ],
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      s.setLead,
                                      style: TypeScale.label.copyWith(
                                        color: context.colors.accent,
                                      ),
                                    ),
                                    const SizedBox(width: Space.xs),
                                    Icon(
                                      Icons.expand_more,
                                      size: 18,
                                      color: context.colors.accent,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (tree.isNotEmpty) ...[
                    const SizedBox(height: Space.lg),
                    AppCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ChannelsScreen(user: user),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SectionHeader(title: s.channels),
                                const SizedBox(height: Space.xs),
                                Text(
                                  s.channelsAddHint,
                                  style: TypeScale.bodySmall.copyWith(
                                    color: context.colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            color: context.colors.textFaint,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: Space.lg),
                  // Everything that belongs to running the team lives here,
                  // under the tree that shows what is being run.
                  MembersCard(user: user),
                  const SizedBox(height: Space.lg),
                  const TeamSettingsCard(),
                  const SizedBox(height: Space.lg),
                  AppCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuditLogScreen(),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(title: s.auditLog),
                        const SizedBox(height: Space.xs),
                        Text(
                          s.auditLogHint,
                          style: TypeScale.bodySmall.copyWith(
                            color: context.colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
