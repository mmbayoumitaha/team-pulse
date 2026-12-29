import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../../core/ui/bidi_text.dart';
import '../../../core/ui/controls.dart';
import '../../auth/data/models/user_model.dart';
import '../data/models/channel_model.dart';

/// Creates a channel or edits one, including who leads it.
///
/// Returns the channel to save, or null when the person backed out.
Future<ChannelModel?> showChannelForm({
  required BuildContext context,
  required List<UserModel> members,
  ChannelModel? channel,
  ChannelModel? parent,
  // A sub-lead may add a sub-channel but may not name its lead: the rules
  // refuse it, because a channel that names its lead is one its creator could
  // review their own work through.
  bool canSetLead = true,
}) {
  return showAppSheet<ChannelModel>(
    context: context,
    builder: (_) => ChannelFormSheet(
      members: members,
      channel: channel,
      parent: parent,
      canSetLead: canSetLead,
    ),
  );
}

class ChannelFormSheet extends StatefulWidget {
  const ChannelFormSheet({
    super.key,
    required this.members,
    this.channel,
    this.parent,
    this.canSetLead = true,
  });

  final List<UserModel> members;
  final ChannelModel? channel;
  final ChannelModel? parent;
  final bool canSetLead;

  @override
  State<ChannelFormSheet> createState() => _ChannelFormSheetState();
}

class _ChannelFormSheetState extends State<ChannelFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.channel?.name ?? '',
  );
  late String _subTeam = widget.channel?.subTeam ?? SubTeam.hardware.name;
  late String? _leadUserId = widget.channel?.leadUserId;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final s = context.strings;
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = s.channelNameRequired);
      return;
    }
    final existing = widget.channel;
    final parentId = existing?.parentId ?? widget.parent?.id;
    final parentPath =
        widget.parent?.path ?? existing?.path ?? const <String>[];
    Navigator.of(context).pop(
      ChannelModel(
        id: existing?.id ?? '',
        name: name,
        parentId: parentId,
        path: existing == null
            ? [...parentPath, name]
            : [...parentPath.take(parentPath.length - 1), name],
        subTeam: _subTeam,
        leadUserId: widget.canSetLead ? _leadUserId : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final editing = widget.channel != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          editing
              ? s.editChannel
              : (widget.parent != null ? s.newSubChannel : s.newChannel),
          style: TypeScale.title,
        ),
        if (widget.parent != null && !editing) ...[
          const SizedBox(height: Space.xs),
          BidiText(
            widget.parent!.name,
            style: TypeScale.label.copyWith(color: context.colors.textFaint),
          ),
        ],
        const SizedBox(height: Space.lg),
        AppField(
          label: s.channelNameLabel,
          hint: s.channelNameHint,
          controller: _name,
          error: _error,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: Space.md),
        AppSelect<String>(
          label: s.subTeamLabel,
          value: _subTeam,
          items: [
            for (final team in SubTeam.values)
              DropdownMenuItem(
                value: team.name,
                child: Text(s.subTeam(team.name)),
              ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() => _subTeam = value);
          },
        ),
        if (widget.canSetLead) ...[
          const SizedBox(height: Space.md),
          AppSelect<String>(
            label: s.channelLeadLabel,
            value: _leadUserId ?? '',
            items: [
              DropdownMenuItem(value: '', child: Text(s.noLead)),
              for (final member in widget.members)
                DropdownMenuItem(value: member.id, child: Text(member.name)),
            ],
            onChanged: (value) => setState(
              () => _leadUserId = (value ?? '').isEmpty ? null : value,
            ),
          ),
        ],
        const SizedBox(height: Space.lg),
        Row(
          children: [
            AppButtons.text(
              context,
              s.cancel,
              () => Navigator.of(context).pop(),
            ),
            const Spacer(),
            AppButtons.primary(context, s.save, _save),
          ],
        ),
      ],
    );
  }
}
