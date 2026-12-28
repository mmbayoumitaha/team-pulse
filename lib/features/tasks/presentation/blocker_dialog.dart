import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config_model.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/controls.dart';

class BlockerDialog extends StatefulWidget {
  const BlockerDialog({super.key});

  @override
  State<BlockerDialog> createState() => _BlockerDialogState();
}

class _BlockerDialogState extends State<BlockerDialog> {
  final _noteController = TextEditingController();
  BlockerAudience _audience = BlockerAudience.channelTreeAndLeader;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.reportBlockerTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _noteController,
            autofocus: true,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: s.blockerQuestion,
              border: appFieldBorder(context),
            ),
          ),
          const SizedBox(height: Space.sm),
          RadioGroup<BlockerAudience>(
            groupValue: _audience,
            onChanged: (value) =>
                setState(() => _audience = value ?? _audience),
            child: Column(
              children: [
                RadioListTile<BlockerAudience>(
                  value: BlockerAudience.channelTreeAndLeader,
                  title: Text(s.audienceChannelAndLeader),
                  dense: true,
                ),
                RadioListTile<BlockerAudience>(
                  value: BlockerAudience.allTeam,
                  title: Text(s.audienceWholeTeam),
                  dense: true,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop((_audience, _noteController.text)),
          child: Text(s.sendAlert),
        ),
      ],
    );
  }
}
