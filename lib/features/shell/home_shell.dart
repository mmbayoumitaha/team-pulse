import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/strings.dart';
import '../../core/theme/tokens.dart';
import '../../core/ui/app_ui.dart';
import '../auth/cubit/auth_cubit.dart';
import '../auth/data/models/user_model.dart';
import '../auth/presentation/change_pin_screen.dart';
import '../channels/presentation/channels_screen.dart';
import '../profile/presentation/profile_screen.dart';
import '../settings/presentation/settings_screen.dart';
import '../tasks/presentation/tasks_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.user});

  final UserModel user;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final s = context.strings;
    // Until the member has set their own PIN there is nothing else to do.
    if (user.mustChangePin) {
      return ChangePinScreen(user: user);
    }
    final titles = [s.channels, s.tasks, s.profile, s.settings];
    final items = _items(s);
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              AppTopBar(
                title: titles[_index],
                subtitle: s.topBarSubtitle(user.name, s.role(user.role.name)),
                actions: [
                  IconButton(
                    tooltip: s.signOut,
                    icon: const Icon(Icons.logout, size: Sizes.iconSm),
                    color: AppColors.textFaint,
                    onPressed: () => context.read<AuthCubit>().signOut(),
                  ),
                ],
              ),
              Expanded(
                child: IndexedStack(
                  index: _index,
                  children: [
                    ChannelsScreen(user: user),
                    TasksScreen(user: user),
                    ProfileScreen(user: user),
                    SettingsScreen(user: user),
                  ],
                ),
              ),
            ],
          ),
          if (useGlassNav)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: GlassBottomNav(
                index: _index,
                onSelected: (index) => setState(() => _index = index),
                items: items,
              ),
            ),
        ],
      ),
      bottomNavigationBar: useGlassNav
          ? null
          : AppBottomNav(
              index: _index,
              onSelected: (index) => setState(() => _index = index),
              items: items,
            ),
    );
  }

  List<AppNavItem> _items(AppStrings s) => [
    AppNavItem(
      icon: Icons.account_tree_outlined,
      activeIcon: Icons.account_tree,
      label: s.channels,
    ),
    AppNavItem(
      icon: Icons.checklist_outlined,
      activeIcon: Icons.checklist,
      label: s.tasks,
    ),
    AppNavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: s.profile,
    ),
    AppNavItem(
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune,
      label: s.settings,
    ),
  ];
}
