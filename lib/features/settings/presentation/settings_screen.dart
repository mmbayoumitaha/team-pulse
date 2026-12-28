import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../cubit/app_config_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (user.isLeader) ...[
          const _TeamSettingsCard(),
          const SizedBox(height: 16),
          _MembersCard(user: user),
          const SizedBox(height: 16),
        ],
        _NotificationsCard(user: user),
      ],
    );
  }
}

class _TeamSettingsCard extends StatefulWidget {
  const _TeamSettingsCard();

  @override
  State<_TeamSettingsCard> createState() => _TeamSettingsCardState();
}

class _TeamSettingsCardState extends State<_TeamSettingsCard> {
  late AppConfigModel _draft;
  late final TextEditingController _wordsController;
  late final TextEditingController _offsetController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft = context.read<AppConfigCubit>().state;
    _wordsController = TextEditingController(
      text: _draft.minReportWords.toString(),
    );
    _offsetController = TextEditingController(
      text: _draft.timezoneOffsetHours.toString(),
    );
  }

  @override
  void dispose() {
    _wordsController.dispose();
    _offsetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final words = int.tryParse(_wordsController.text.trim());
    final offset = int.tryParse(_offsetController.text.trim());
    if (words == null || offset == null) return;
    setState(() => _saving = true);
    await context.read<AppConfigCubit>().save(
      AppConfigModel(
        dailyAlertHour: _draft.dailyAlertHour,
        timezoneOffsetHours: offset,
        minReportWords: words,
        blockerAudience: _draft.blockerAudience,
        overdueMode: _draft.overdueMode,
        allowChannelLeadReview: _draft.allowChannelLeadReview,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Team settings saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Team settings', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _wordsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minimum report words',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _offsetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Time zone offset in hours',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Daily alert hour: ${_draft.dailyAlertHour}:00',
              style: theme.textTheme.bodyMedium,
            ),
            Slider(
              value: _draft.dailyAlertHour.toDouble(),
              max: 23,
              divisions: 23,
              label: '${_draft.dailyAlertHour}:00',
              onChanged: (value) => setState(
                () => _draft = AppConfigModel(
                  dailyAlertHour: value.round(),
                  timezoneOffsetHours: _draft.timezoneOffsetHours,
                  minReportWords: _draft.minReportWords,
                  blockerAudience: _draft.blockerAudience,
                  overdueMode: _draft.overdueMode,
                  allowChannelLeadReview: _draft.allowChannelLeadReview,
                ),
              ),
            ),
            DropdownButtonFormField<BlockerAudience>(
              initialValue: _draft.blockerAudience,
              decoration: const InputDecoration(
                labelText: 'Blocker alerts go to',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: BlockerAudience.channelTreeAndLeader,
                  child: Text('Channel and leader'),
                ),
                DropdownMenuItem(
                  value: BlockerAudience.allTeam,
                  child: Text('Whole team'),
                ),
              ],
              onChanged: (value) => setState(
                () => _draft = AppConfigModel(
                  dailyAlertHour: _draft.dailyAlertHour,
                  timezoneOffsetHours: _draft.timezoneOffsetHours,
                  minReportWords: _draft.minReportWords,
                  blockerAudience: value ?? _draft.blockerAudience,
                  overdueMode: _draft.overdueMode,
                  allowChannelLeadReview: _draft.allowChannelLeadReview,
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<OverdueMode>(
              initialValue: _draft.overdueMode,
              decoration: const InputDecoration(
                labelText: 'Overdue alerts',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: OverdueMode.broadcastNames,
                  child: Text('Broadcast the names'),
                ),
                DropdownMenuItem(
                  value: OverdueMode.directAndLeader,
                  child: Text('Private message and leader summary'),
                ),
              ],
              onChanged: (value) => setState(
                () => _draft = AppConfigModel(
                  dailyAlertHour: _draft.dailyAlertHour,
                  timezoneOffsetHours: _draft.timezoneOffsetHours,
                  minReportWords: _draft.minReportWords,
                  blockerAudience: _draft.blockerAudience,
                  overdueMode: value ?? _draft.overdueMode,
                  allowChannelLeadReview: _draft.allowChannelLeadReview,
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Channel leads review their own channel'),
              value: _draft.allowChannelLeadReview,
              onChanged: (value) => setState(
                () => _draft = AppConfigModel(
                  dailyAlertHour: _draft.dailyAlertHour,
                  timezoneOffsetHours: _draft.timezoneOffsetHours,
                  minReportWords: _draft.minReportWords,
                  blockerAudience: _draft.blockerAudience,
                  overdueMode: _draft.overdueMode,
                  allowChannelLeadReview: value,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MembersCard extends StatelessWidget {
  const _MembersCard({required this.user});

  final UserModel user;

  Future<void> _addMember(BuildContext context) async {
    final result = await showDialog<(String, UserRole, SubTeam)>(
      context: context,
      builder: (_) => const _AddMemberDialog(),
    );
    if (result == null || !context.mounted) return;
    final members = context.read<MembersCubit>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await members.addMember(
        name: result.$1,
        role: result.$2,
        subTeam: result.$3,
      );
      messenger.showSnackBar(SnackBar(content: Text('${result.$1} added.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not add: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final members = context.watch<MembersCubit>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Members', style: theme.textTheme.titleMedium),
                ),
                TextButton.icon(
                  onPressed: () => _addMember(context),
                  icon: const Icon(Icons.person_add_alt),
                  label: const Text('Add'),
                ),
              ],
            ),
            if (members.state.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No members yet.'),
              ),
            for (final member in members.state)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(member.name),
                subtitle: Text('${member.role.name} · ${member.subTeam.name}'),
                trailing: PopupMenuButton<UserRole>(
                  tooltip: 'Change role',
                  onSelected: (role) =>
                      context.read<MembersCubit>().setRole(member.id, role),
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: UserRole.leader,
                      child: Text('Leader'),
                    ),
                    PopupMenuItem(
                      value: UserRole.subLead,
                      child: Text('Sub-lead'),
                    ),
                    PopupMenuItem(
                      value: UserRole.member,
                      child: Text('Member'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddMemberDialog extends StatefulWidget {
  const _AddMemberDialog();

  @override
  State<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<_AddMemberDialog> {
  final _nameController = TextEditingController();
  UserRole _role = UserRole.member;
  SubTeam _subTeam = SubTeam.software;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add member'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name in Latin letters',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<UserRole>(
            initialValue: _role,
            decoration: const InputDecoration(
              labelText: 'Role',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: UserRole.member, child: Text('Member')),
              DropdownMenuItem(
                value: UserRole.subLead,
                child: Text('Sub-lead'),
              ),
              DropdownMenuItem(value: UserRole.leader, child: Text('Leader')),
            ],
            onChanged: (value) => setState(() => _role = value ?? _role),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<SubTeam>(
            initialValue: _subTeam,
            decoration: const InputDecoration(
              labelText: 'Sub-team',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: SubTeam.software,
                child: Text('Software'),
              ),
              DropdownMenuItem(
                value: SubTeam.hardware,
                child: Text('Hardware'),
              ),
              DropdownMenuItem(
                value: SubTeam.mechanical,
                child: Text('Mechanical'),
              ),
            ],
            onChanged: (value) => setState(() => _subTeam = value ?? _subTeam),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;
            Navigator.of(context).pop((name, _role, _subTeam));
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _NotificationsCard extends StatefulWidget {
  const _NotificationsCard({required this.user});

  final UserModel user;

  @override
  State<_NotificationsCard> createState() => _NotificationsCardState();
}

class _NotificationsCardState extends State<_NotificationsCard> {
  late UserNotificationPrefs _prefs;

  @override
  void initState() {
    super.initState();
    _prefs = widget.user.notificationPrefs;
  }

  Future<void> _save() async {
    await context.read<MembersCubit>().saveNotificationPrefs(
      widget.user.id,
      _prefs,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification settings saved.')),
    );
  }

  Widget _section(
    String title,
    NotificationChannelPref pref,
    UserNotificationPrefs Function(NotificationChannelPref) update,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        Wrap(
          spacing: 12,
          children: [
            _toggle('Push', pref.push, (v) {
              setState(
                () => _prefs = update(
                  NotificationChannelPref(
                    push: v,
                    popup: pref.popup,
                    sound: pref.sound,
                  ),
                ),
              );
            }),
            _toggle('Popup', pref.popup, (v) {
              setState(
                () => _prefs = update(
                  NotificationChannelPref(
                    push: pref.push,
                    popup: v,
                    sound: pref.sound,
                  ),
                ),
              );
            }),
            _toggle('Sound', pref.sound, (v) {
              setState(
                () => _prefs = update(
                  NotificationChannelPref(
                    push: pref.push,
                    popup: pref.popup,
                    sound: v,
                  ),
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return FilterChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _section(
              'Blockers',
              _prefs.blocker,
              (p) => UserNotificationPrefs(
                blocker: p,
                overdue: _prefs.overdue,
                reportSubmitted: _prefs.reportSubmitted,
                reportRejected: _prefs.reportRejected,
              ),
            ),
            _section(
              'Overdue tasks',
              _prefs.overdue,
              (p) => UserNotificationPrefs(
                blocker: _prefs.blocker,
                overdue: p,
                reportSubmitted: _prefs.reportSubmitted,
                reportRejected: _prefs.reportRejected,
              ),
            ),
            _section(
              'Report submitted',
              _prefs.reportSubmitted,
              (p) => UserNotificationPrefs(
                blocker: _prefs.blocker,
                overdue: _prefs.overdue,
                reportSubmitted: p,
                reportRejected: _prefs.reportRejected,
              ),
            ),
            _section(
              'Report rejected',
              _prefs.reportRejected,
              (p) => UserNotificationPrefs(
                blocker: _prefs.blocker,
                overdue: _prefs.overdue,
                reportSubmitted: _prefs.reportSubmitted,
                reportRejected: p,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ],
        ),
      ),
    );
  }
}
