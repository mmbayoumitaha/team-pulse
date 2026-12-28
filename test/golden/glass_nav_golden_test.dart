@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/theme/app_theme.dart';
import 'package:team_pulse/core/theme/palette.dart';
import 'package:team_pulse/core/theme/tokens.dart';
import 'package:team_pulse/core/ui/app_ui.dart';
import 'package:team_pulse/features/auth/cubit/auth_cubit.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/channels/cubit/channel_feed_cubit.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';
import 'package:team_pulse/features/channels/presentation/channels_screen.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/settings/cubit/app_config_cubit.dart';
import 'package:team_pulse/features/tasks/cubit/task_cubit.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';
import 'package:team_pulse/features/tasks/presentation/tasks_screen.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Plex');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    final data = await File('assets/fonts/IBMPlexSansArabic-$weight.ttf')
        .readAsBytes();
    loader.addFont(Future.value(ByteData.sublistView(data)));
  }
  await loader.load();
  final icons = File(
    '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (icons.existsSync()) {
    final iconLoader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())));
    await iconLoader.load();
  }
}

const _user = UserModel(
  id: 'ahmed.ali@teampulse.app',
  name: 'Ahmed Ali',
  role: UserRole.leader,
  subTeam: SubTeam.hardware,
);

final _members = [
  _user,
  const UserModel(
    id: 'mona.saeed@teampulse.app',
    name: 'Mona Saeed',
    role: UserRole.member,
    subTeam: SubTeam.hardware,
  ),
];

const _navItems = [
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

TaskCubit _tasks() {
  const titles = [
    'Route the new sensor board',
    'Document the PCB stack-up',
    'Order the replacement connectors',
    'Calibrate the load cell',
    'Write the firmware hand-off note',
    'Review the power budget',
  ];
  final cubit = TaskCubit();
  cubit.emit(
    TaskLoaded([
      for (var i = 0; i < titles.length; i++)
        TaskModel(
          id: 't$i',
          title: titles[i],
          description: '',
          type: i.isEven ? TaskType.core : TaskType.side,
          status: [
            TaskStatus.inProgress,
            TaskStatus.pendingReview,
            TaskStatus.overdue,
            TaskStatus.todo,
            TaskStatus.approved,
            TaskStatus.todo,
          ][i],
          assignedTo: i.isEven ? _user.id : 'mona.saeed@teampulse.app',
          createdBy: _user.id,
          milestone: 'Week ${4 + (i ~/ 2)} · build',
          channelPath: const ['embedded'],
          dueDate: DateTime(2026, 12, 20 + i),
          hasBlocker: i == 2,
          blockerNote: i == 2
              ? 'Supplier is out of stock until January.'
              : null,
        ),
    ]),
  );
  return cubit;
}

ChannelFeedCubit _channels() {
  const names = [
    'Embedded',
    'Power',
    'Software',
    'Mechanical',
    'Sensors',
    'PCB',
  ];
  final cubit = ChannelFeedCubit();
  cubit.emit(
    ChannelFeedLoaded(
      channels: [
        for (final name in names)
          ChannelModel(
            id: name.toLowerCase(),
            name: name,
            path: [name.toLowerCase()],
            subTeam: 'hardware',
            leadUserId: name == 'Power' ? 'mona.saeed@teampulse.app' : null,
          ),
      ],
      entries: const [],
    ),
  );
  return cubit;
}

Widget _shell({
  required AppPalette palette,
  required Widget body,
  required int index,
}) {
  AppColors.apply(palette);
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: AuthCubit()),
      BlocProvider<MembersCubit>.value(value: MembersCubit()..emit(_members)),
      BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(palette),
      home: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  const AppTopBar(
                    title: 'TeamPulse',
                    subtitle: 'Ahmed Ali · leader',
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: GlassBottomNav(
                index: index,
                onSelected: (_) {},
                items: _navItems,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  for (final brightness in [Brightness.dark, Brightness.light]) {
    final palette = Palettes.of('forestSage', brightness);
    final mode = brightness == Brightness.dark ? 'dark' : 'light';

    testWidgets('glass nav on tasks $mode', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(
        _shell(
          palette: palette,
          index: 1,
          body: MultiBlocProvider(
            providers: [BlocProvider<TaskCubit>.value(value: _tasks())],
            child: TasksView(user: _user),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/glass_tasks_$mode.png'),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/glass_tasks_${mode}_bottom.png'),
      );
    });

    testWidgets('glass nav on channels $mode', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(
        _shell(
          palette: palette,
          index: 0,
          body: BlocProvider<ChannelFeedCubit>.value(
            value: _channels(),
            child: ChannelsView(user: _user),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/glass_channels_$mode.png'),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/glass_channels_${mode}_bottom.png'),
      );
    });
  }
}
