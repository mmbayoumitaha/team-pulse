import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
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
                () => _prefs = update(
                  NotificationChannelPref(
                    push: !pref.push,
                    popup: pref.popup,
                    sound: pref.sound,
                  ),
                ),
              ),
            ),
            ChoicePill(
              label: s.popup,
              selected: pref.popup,
              onTap: () => setState(
                () => _prefs = update(
                  NotificationChannelPref(
                    push: pref.push,
                    popup: !pref.popup,
                    sound: pref.sound,
                  ),
                ),
              ),
            ),
            ChoicePill(
              label: s.sound,
              selected: pref.sound,
              onTap: () => setState(
                () => _prefs = update(
                  NotificationChannelPref(
                    push: pref.push,
                    popup: pref.popup,
                    sound: !pref.sound,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.sm),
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
            (p) => UserNotificationPrefs(
              blocker: p,
              overdue: _prefs.overdue,
              reportSubmitted: _prefs.reportSubmitted,
              reportRejected: _prefs.reportRejected,
            ),
          ),
          _row(
            s.eventOverdue,
            _prefs.overdue,
            (p) => UserNotificationPrefs(
              blocker: _prefs.blocker,
              overdue: p,
              reportSubmitted: _prefs.reportSubmitted,
              reportRejected: _prefs.reportRejected,
            ),
          ),
          _row(
            s.eventReportSubmitted,
            _prefs.reportSubmitted,
            (p) => UserNotificationPrefs(
              blocker: _prefs.blocker,
              overdue: _prefs.overdue,
              reportSubmitted: p,
              reportRejected: _prefs.reportRejected,
            ),
          ),
          _row(
            s.eventReportRejected,
            _prefs.reportRejected,
            (p) => UserNotificationPrefs(
              blocker: _prefs.blocker,
              overdue: _prefs.overdue,
              reportSubmitted: _prefs.reportSubmitted,
              reportRejected: p,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppButtons.primary(s.save, _save),
          ),
        ],
      ),
    );
  }
}
