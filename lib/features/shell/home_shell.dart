import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';
import '../../core/ui/app_ui.dart';
import '../auth/cubit/auth_cubit.dart';
import '../auth/data/models/user_model.dart';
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

  static const _titles = ['Channels', 'Tasks', 'Profile', 'Settings'];

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              AppTopBar(
                title: _titles[_index],
                subtitle: '${user.name} · ${user.role.name}',
                actions: [
                  IconButton(
                    tooltip: 'Sign out',
                    icon: const Icon(Icons.logout, size: 20),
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
                items: _items,
              ),
            ),
        ],
      ),
      bottomNavigationBar: useGlassNav
          ? null
          : AppBottomNav(
              index: _index,
              onSelected: (index) => setState(() => _index = index),
              items: _items,
            ),
    );
  }

  static const List<AppNavItem> _items = [
    AppNavItem(
      icon: Icons.account_tree_outlined,
      activeIcon: Icons.account_tree,
      label: 'Channels',
    ),
    AppNavItem(
      icon: Icons.checklist_outlined,
      activeIcon: Icons.checklist,
      label: 'Tasks',
    ),
    AppNavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Profile',
    ),
    AppNavItem(
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune,
      label: 'Settings',
    ),
  ];
}
