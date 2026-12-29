import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/presentation/control_screen.dart';
import 'appearance_card.dart';
import 'audit_log_screen.dart';
import 'members_card.dart';
import 'notifications_card.dart';
import 'team_settings_card.dart';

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
        const AppearanceCard(),
        const SizedBox(height: Space.lg),
        if (user.isLeader) ...[
          // The roster comes before the team's settings: the people are what a
          // leader opens this screen for, and a list below every setting takes
          // a screenful of scrolling to reach.
          AppCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => ControlScreen(user: user)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: context.strings.controlScreen),
                const SizedBox(height: Space.xs),
                Text(
                  context.strings.controlScreenHint,
                  style: TypeScale.bodySmall.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.lg),
          MembersCard(user: user),
          const SizedBox(height: Space.lg),
          const TeamSettingsCard(),
          const SizedBox(height: Space.lg),
          AppCard(
            // The whole card opens the log: a control that only responds on a
            // few words inside it reads as broken.
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AuditLogScreen()),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: context.strings.auditLog),
                const SizedBox(height: Space.xs),
                Text(
                  context.strings.auditLogHint,
                  style: TypeScale.bodySmall.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
                const SizedBox(height: Space.sm),
                AppButtons.text(
                  context,
                  context.strings.auditLog,
                  () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AuditLogScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.lg),
        ],
        NotificationsCard(user: user),
      ],
    );
  }
}
