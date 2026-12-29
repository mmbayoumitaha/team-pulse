import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/data/models/channel_model.dart';
import '../../tasks/presentation/report_detail_card.dart' show openLink;
import '../cubit/links_cubit.dart';
import '../data/models/link_model.dart';

/// The team's links, on their own screen: every link with its name and what it
/// is for, under the group it belongs to.
///
/// A bare URL in a report is gone by the next week. This is the place a link
/// lives so it can be found again, and the groups are how a team tells the
/// design file apart from the video.
class LinksScreen extends StatelessWidget {
  const LinksScreen({
    super.key,
    required this.user,
    required this.channel,
    this.cubit,
  });

  final UserModel user;
  final ChannelModel channel;

  /// Supplied by previews and tests; the app builds its own.
  final LinksCubit? cubit;

  @override
  Widget build(BuildContext context) {
    final given = cubit;
    if (given != null) {
      return BlocProvider<LinksCubit>.value(
        value: given,
        child: LinksView(user: user, channel: channel),
      );
    }
    return BlocProvider(
      create: (_) {
        final created = LinksCubit();
        try {
          created.watch(channel.id);
        } catch (_) {
          // A preview or a test has no Firestore behind it.
        }
        return created;
      },
      child: LinksView(user: user, channel: channel),
    );
  }
}

class LinksView extends StatelessWidget {
  const LinksView({super.key, required this.user, required this.channel});

  final UserModel user;
  final ChannelModel channel;

  Future<void> _add(BuildContext context) async {
    final s = context.strings;
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<LinksCubit>();
    final result = await showDialog<LinkModel>(
      context: context,
      builder: (_) => AddLinkDialog(user: user, channel: channel),
    );
    if (result == null) return;
    try {
      await cubit.add(result);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(s.linkAddFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final links = context.watch<LinksCubit>().state;
    // Grouped in the order the cubit sorted them, so the headings read in a
    // stable order rather than in the order links happened to be added.
    final groups = <String, List<LinkModel>>{};
    for (final link in links) {
      groups.putIfAbsent(link.group.trim(), () => []).add(link);
    }
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            title: s.links,
            subtitle: channel.name,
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
                  AppButtons.primary(context, s.addLink, () => _add(context)),
                  const SizedBox(height: Space.lg),
                  if (links.isEmpty)
                    AppCard(
                      child: Text(
                        s.noLinksYet,
                        style: TypeScale.bodySmall.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                  for (final entry in groups.entries) ...[
                    SectionHeader(
                      title: entry.key.isEmpty ? s.ungrouped : entry.key,
                    ),
                    const SizedBox(height: Space.xs),
                    for (final link in entry.value)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: _LinkCard(link: link),
                      ),
                    const SizedBox(height: Space.md),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({required this.link});

  final LinkModel link;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    // The whole card opens the link: the address is what the person came for,
    // and a card that shows a URL but does nothing when tapped is a dead end.
    return AppCard(
      padding: const EdgeInsets.all(Space.md),
      onTap: () => openLink(context, link.url),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.link,
                size: Sizes.iconXs,
                color: context.colors.accent,
              ),
              const SizedBox(width: Space.xs),
              Expanded(child: Text(link.name, style: TypeScale.body)),
              IconButton(
                tooltip: s.deleteLink,
                icon: const Icon(Icons.delete_outline),
                color: context.colors.textFaint,
                onPressed: () => context.read<LinksCubit>().remove(link.id),
              ),
            ],
          ),
          if (link.description.isNotEmpty) ...[
            const SizedBox(height: Space.xxs),
            Text(
              link.description,
              style: TypeScale.bodySmall.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
          const SizedBox(height: Space.xxs),
          Text(
            link.url,
            style: TypeScale.label.copyWith(color: context.colors.accent),
          ),
        ],
      ),
    );
  }
}

/// The form behind Add link: a name, what it is for, the address, and the
/// group it belongs to.
class AddLinkDialog extends StatefulWidget {
  const AddLinkDialog({super.key, required this.user, required this.channel});

  final UserModel user;
  final ChannelModel channel;

  @override
  State<AddLinkDialog> createState() => _AddLinkDialogState();
}

class _AddLinkDialogState extends State<AddLinkDialog> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _url = TextEditingController();
  final _group = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _url.dispose();
    _group.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final url = _url.text.trim();
    if (name.isEmpty || url.isEmpty) return;
    Navigator.of(context).pop(
      LinkModel(
        id: '',
        name: name,
        description: _description.text.trim(),
        url: url,
        group: _group.text.trim(),
        channelPath: widget.channel.path,
        createdBy: widget.user.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return AlertDialog(
      title: Text(s.addLink),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(
                labelText: s.linkName,
                border: appFieldBorder(context),
              ),
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: _url,
              decoration: InputDecoration(
                labelText: s.linkUrl,
                border: appFieldBorder(context),
              ),
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: _description,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.linkDescription,
                border: appFieldBorder(context),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Space.sm),
            TextField(
              controller: _group,
              decoration: InputDecoration(
                labelText: s.linkGroup,
                helperText: s.linkGroupHelper,
                border: appFieldBorder(context),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(s.save)),
      ],
    );
  }
}
