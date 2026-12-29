import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../channels/data/models/channel_model.dart';
import '../../members/cubit/members_cubit.dart';

class NotificationsCard extends StatefulWidget {
  const NotificationsCard({super.key, required this.user});

  final UserModel user;

  @override
  State<NotificationsCard> createState() => _NotificationsCardState();
}

class _NotificationsCardState extends State<NotificationsCard> {
  late UserNotificationPrefs _prefs;

  @override
  void initState() {
    super.initState();
    _prefs = widget.user.notificationPrefs;
  }

  Future<void> _save() async {
    final saved = context.strings.notificationsSaved;
    await context.read<MembersCubit>().saveNotificationPrefs(
      widget.user.id,
      _prefs,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved)));
  }

  Widget _row(
    String title,
    NotificationChannelPref pref,
    UserNotificationPrefs Function(NotificationChannelPref) update,
  ) {
    final s = context.strings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TypeScale.title),
        Wrap(
          spacing: Space.md,
          children: [
            ChoicePill(
              label: s.push,
              selected: pref.push,
              onTap: () => setState(
                () => _prefs = update(pref.copyWith(push: !pref.push)),
              ),
            ),
            ChoicePill(
              label: s.popup,
              selected: pref.popup,
              onTap: () => setState(
                () => _prefs = update(pref.copyWith(popup: !pref.popup)),
              ),
            ),
            ChoicePill(
              label: s.sound,
              selected: pref.sound,
              onTap: () => setState(
                () => _prefs = update(pref.copyWith(sound: !pref.sound)),
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.sm),
      ],
    );
  }

  List<ChannelModel> _channels(BuildContext context) => switch (
    context.watch<ChannelFeedCubit?>()?.state
  ) {
    ChannelFeedLoaded(:final channels) => channels,
    _ => const <ChannelModel>[],
  };

  List<UserModel> _members(BuildContext context) =>
      context.watch<MembersCubit>().state;

  /// One list of things that may reach this person, each with its own switch.
  Widget _filterRow(
    String title,
    List<({String id, String name, bool on})> items,
    void Function(String id, bool on) onChanged,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: Space.sm),
        Text(title, style: TypeScale.title),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final item in items)
              ChoicePill(
                label: item.name,
                selected: item.on,
                onTap: () => onChanged(item.id, !item.on),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: s.notifications),
          _row(
            s.eventBlockers,
            _prefs.blocker,
            (p) => _prefs.copyWith(blocker: p),
          ),
          _row(
            s.eventOverdue,
            _prefs.overdue,
            (p) => _prefs.copyWith(overdue: p),
          ),
          _row(
            s.eventReportSubmitted,
            _prefs.reportSubmitted,
            (p) => _prefs.copyWith(reportSubmitted: p),
          ),
          _row(
            s.eventReportRejected,
            _prefs.reportRejected,
            (p) => _prefs.copyWith(reportRejected: p),
          ),
          _filterRow(
            s.notifyChannelsTitle,
            [
              for (final channel in _channels(context))
                (
                  id: channel.id,
                  name: channel.name,
                  on: _prefs.wantsChannel(channel.id),
                ),
            ],
            (id, on) => setState(
              () => _prefs = _prefs.copyWith(
                channels: {..._prefs.channels, id: on},
              ),
            ),
          ),
          _filterRow(
            s.notifyPeopleTitle,
            [
              for (final member in _members(context))
                (
                  id: member.id,
                  name: member.name,
                  on: _prefs.wantsPerson(member.id),
                ),
            ],
            (id, on) => setState(
              () => _prefs = _prefs.copyWith(people: {..._prefs.people, id: on}),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppButtons.primary(context, s.save, _save),
          ),
        ],
      ),
    );
  }
}
