import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/strings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import '../../channels/presentation/control_screen.dart';
import 'appearance_card.dart';
import 'notifications_card.dart';
import 'update_card.dart';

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
          // The team lives on Control: the tree, the roster, the team settings
          // and the audit log. Settings keeps what belongs to the person
          // holding the phone.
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
        ],
        NotificationsCard(user: user),
        const SizedBox(height: Space.lg),
        const UpdateCard(),
      ],
    );
  }
}
