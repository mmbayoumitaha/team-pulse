import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_ui.dart';
import '../../auth/data/models/user_model.dart';
import 'appearance_card.dart';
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
          const TeamSettingsCard(),
          const SizedBox(height: Space.lg),
          MembersCard(user: user),
          const SizedBox(height: Space.lg),
        ],
        NotificationsCard(user: user),
      ],
    );
  }
}
