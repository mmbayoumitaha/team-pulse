import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/services/update_service.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../tasks/presentation/report_detail_card.dart' show openLink;

/// The build running on this phone, and the newer one waiting for it.
///
/// The team installs the APK by hand, so a new build only reaches a phone that
/// knows about it. This is where it says so: the version now, and a way to the
/// new one when the release carries a higher build number.
class UpdateCard extends StatefulWidget {
  const UpdateCard({super.key});

  @override
  State<UpdateCard> createState() => _UpdateCardState();
}

class _UpdateCardState extends State<UpdateCard> {
  String? _version;
  int _build = 0;
  UpdateInfo? _latest;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final build = int.tryParse(info.buildNumber) ?? 0;
      final latest = await const UpdateService().latest();
      if (!mounted) return;
      setState(() {
        _version = info.version;
        _build = build;
        _latest = latest;
      });
    } catch (_) {
      // Knowing the version is a convenience; failing to read it changes
      // nothing about the app.
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final version = _version;
    if (version == null) return const SizedBox.shrink();
    final newer = UpdateService.isNewer(_latest, _build);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: s.appVersionLine),
          const SizedBox(height: Space.xs),
          Text(
            '$version ($_build)',
            style: TypeScale.body.copyWith(color: context.colors.textMuted),
          ),
          if (newer) ...[
            const SizedBox(height: Space.md),
            Text(
              s.updateAvailable('${_latest!.version} (${_latest!.buildNumber})'),
              style: TypeScale.title.copyWith(color: context.colors.accent),
            ),
            const SizedBox(height: Space.sm),
            AppButtons.tonal(
              context,
              s.updateOpenPage,
              () => openLink(context, _latest!.apkUrl),
            ),
          ],
        ],
      ),
    );
  }
}
