import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/services/notify_client.dart';
import '../../../core/services/push_service.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/cubit/channel_feed_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';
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

  /// Whether this device has registered for push at all. A person whose phone
  /// never registered gets nothing, and until now nothing said so: the screen
  /// looked the same either way.
  bool? _registered;

  /// What the Worker answered the last time this device was tested.
  String? _testResult;

  @override
  void initState() {
    super.initState();
    _prefs = widget.user.notificationPrefs;
    _readRegistration();
  }

  Future<void> _readRegistration() async {
    try {
      final registered = await context.read<AuthCubit>().hasPushToken();
      if (mounted) setState(() => _registered = registered);
    } catch (_) {
      if (mounted) setState(() => _registered = null);
    }
  }

  /// Sends one alert to this device and shows what the Worker said, so a
  /// person can check their own phone without disturbing the team.
  Future<void> _sendTest() async {
    final s = context.strings;
    setState(() => _testResult = null);
    final result = await defaultNotifyClient().sendAndExplain(
      kind: 'test',
      targetId: widget.user.id,
    );
    if (!mounted) return;
    setState(() {
      _testResult = result.ok
          ? s.testAlertSent(result.sent)
          : s.testAlertFailed(result.detail);
    });
  }

  /// Asks the device for its push token and writes it where the Worker reads
  /// it. A phone that never did this is the commonest reason for silence.
  Future<void> _registerDevice() async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthCubit>();
    final token = await PushService.token();
    if (token == null || token.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(s.deviceRegisterFailed)));
      return;
    }
    try {
      // One writer for the private document: the auth cubit owns it.
      await auth.updateFcmToken(token);
      messenger.showSnackBar(SnackBar(content: Text(s.deviceRegisteredNow)));
      await _readRegistration();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.deviceRegisterFailed)));
    }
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
          const SizedBox(height: Space.xs),
          Row(
            children: [
              Icon(
                _registered == true
                    ? Icons.phone_android
                    : Icons.phonelink_erase_outlined,
                size: Sizes.iconXs,
                color: _registered == true
                    ? context.colors.accent
                    : context.colors.rejected,
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  _registered == true
                      ? s.deviceRegistered
                      : s.deviceNotRegistered,
                  style: TypeScale.bodySmall.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ),
              if (_registered != true)
                AppButtons.text(context, s.registerDevice, _registerDevice),
            ],
          ),
          const SizedBox(height: Space.xs),
          Row(
            children: [
              AppButtons.text(context, s.sendTestAlert, _sendTest),
              if (_testResult != null) ...[
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(
                    _testResult!,
                    style: TypeScale.bodySmall.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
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
