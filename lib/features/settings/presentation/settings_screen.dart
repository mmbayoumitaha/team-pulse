import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/theme/palette.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../members/cubit/members_cubit.dart';
import '../cubit/app_config_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.lg,
        Space.lg,
        kNavClearance,
      ),
      children: [
        const _AppearanceCard(),
        const SizedBox(height: Space.lg),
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'TEAM SETTINGS'),
          const SizedBox(height: 16),
          AppField(
            label: 'Minimum report words',
            controller: _wordsController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          AppField(
            label: 'Time zone offset in hours',
            controller: _offsetController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          Text(
            'Daily alert hour: ${_draft.dailyAlertHour}:00',
            style: TypeScale.label.copyWith(color: AppColors.textMuted),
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
          AppSelect<BlockerAudience>(
            label: 'Blocker alerts go to',
            value: _draft.blockerAudience,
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
          AppSelect<OverdueMode>(
            label: 'Overdue alerts',
            value: _draft.overdueMode,
            items: const [
              DropdownMenuItem(
                value: OverdueMode.broadcastNames,
                child: Text('Broadcast the names'),
              ),
              DropdownMenuItem(
                value: OverdueMode.directAndLeader,
                child: Text('Private message + leader'),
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
          AppSwitchRow(
            label: 'Channel leads can review their channel',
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
            alignment: AlignmentDirectional.centerEnd,
            child: AppButtons.primary(
              _saving ? 'Saving…' : 'Save',
              _saving ? null : _save,
            ),
          ),
        ],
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
    final members = context.watch<MembersCubit>();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'MEMBERS',
            trailing: AppButtons.text('Add member', () => _addMember(context)),
          ),
          if (members.state.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No members yet.'),
            ),
          for (final member in members.state)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(member.name, style: TypeScale.body),
              subtitle: Text(
                '${member.role.name} · ${member.subTeam.name}',
                style: TypeScale.label.copyWith(color: AppColors.textFaint),
              ),
              trailing: PopupMenuButton<UserRole>(
                tooltip: 'Change role',
                onSelected: (role) =>
                    context.read<MembersCubit>().setRole(member.id, role),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: UserRole.leader, child: Text('Leader')),
                  PopupMenuItem(
                    value: UserRole.subLead,
                    child: Text('Sub-lead'),
                  ),
                  PopupMenuItem(value: UserRole.member, child: Text('Member')),
                ],
              ),
            ),
        ],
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
          AppSelect<UserRole>(
            label: 'Role',
            value: _role,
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
          AppSelect<SubTeam>(
            label: 'Sub-team',
            value: _subTeam,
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
        Text(title, style: TypeScale.title),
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
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: Motion.fast,
        curve: Motion.curve,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        decoration: BoxDecoration(
          color: value ? AppColors.accentSoft : AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(
            color: value ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TypeScale.label.copyWith(
            color: value ? AppColors.accent : AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'NOTIFICATIONS'),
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
            alignment: AlignmentDirectional.centerEnd,
            child: AppButtons.primary('Save', _save),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeCubit>();
    final prefs = theme.state;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'APPEARANCE'),
          Text(
            'Mode',
            style: TypeScale.label.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            children: [
              for (final entry in const {
                ThemeMode.system: 'System',
                ThemeMode.light: 'Light',
                ThemeMode.dark: 'Dark',
              }.entries)
                _Pill(
                  label: entry.value,
                  selected: prefs.mode == entry.key,
                  onTap: () => theme.setMode(entry.key),
                ),
            ],
          ),
          const SizedBox(height: Space.lg),
          Text(
            'Palette',
            style: TypeScale.label.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final id in Palettes.ids)
                _Pill(
                  label: Palettes.labels[id] ?? id,
                  selected: prefs.paletteId == id,
                  onTap: () => theme.setPalette(id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.fast,
        curve: Motion.curve,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TypeScale.label.copyWith(
            color: selected ? AppColors.accent : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
