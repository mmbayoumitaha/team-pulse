import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../cubit/app_config_cubit.dart';

class TeamSettingsCard extends StatefulWidget {
  const TeamSettingsCard({super.key});

  @override
  State<TeamSettingsCard> createState() => _TeamSettingsCardState();
}

class _TeamSettingsCardState extends State<TeamSettingsCard> {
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
      _draft.copyWith(minReportWords: words, timezoneOffsetHours: offset),
    );
    if (!mounted) return;
    final saved = context.strings.teamSettingsSaved;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved)));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: s.teamSettings),
          const SizedBox(height: Space.lg),
          AppField(
            label: s.minWordsLabel,
            controller: _wordsController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: Space.md),
          AppField(
            label: s.timezoneLabel,
            controller: _offsetController,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: Space.lg),
          Text(
            s.alertHour(_draft.dailyAlertHour),
            style: TypeScale.label.copyWith(color: context.colors.textMuted),
          ),
          Slider(
            value: _draft.dailyAlertHour.toDouble(),
            max: 23,
            divisions: 23,
            label: s.alertHour(_draft.dailyAlertHour),
            onChanged: (value) => setState(
              () => _draft = _draft.copyWith(dailyAlertHour: value.round()),
            ),
          ),
          AppSelect<BlockerAudience>(
            label: s.blockerAudienceLabel,
            value: _draft.blockerAudience,
            items: [
              DropdownMenuItem(
                value: BlockerAudience.channelTreeAndLeader,
                child: Text(s.audienceChannelAndLeader),
              ),
              DropdownMenuItem(
                value: BlockerAudience.allTeam,
                child: Text(s.audienceWholeTeam),
              ),
            ],
            onChanged: (value) => setState(
              () => _draft = _draft.copyWith(
                blockerAudience: value ?? _draft.blockerAudience,
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          AppSelect<OverdueMode>(
            label: s.overdueModeLabel,
            value: _draft.overdueMode,
            items: [
              DropdownMenuItem(
                value: OverdueMode.broadcastNames,
                child: Text(s.overdueBroadcast),
              ),
              DropdownMenuItem(
                value: OverdueMode.directAndLeader,
                child: Text(s.overdueDirect),
              ),
            ],
            onChanged: (value) => setState(
              () => _draft = _draft.copyWith(
                overdueMode: value ?? _draft.overdueMode,
              ),
            ),
          ),
          AppSwitchRow(
            label: s.channelLeadReview,
            value: _draft.allowChannelLeadReview,
            onChanged: (value) => setState(
              () => _draft = _draft.copyWith(allowChannelLeadReview: value),
            ),
          ),
          const SizedBox(height: Space.sm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppButtons.primary(
              context,
              _saving ? s.saving : s.save,
              _saving ? null : _save,
            ),
          ),
        ],
      ),
    );
  }
}
