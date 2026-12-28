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

TaskCubit _tasks() {
  final cubit = TaskCubit();
  cubit.emit(
    TaskLoaded([
      TaskModel(
        id: 't1',
        title: 'Route the new sensor board',
        description: '',
        type: TaskType.core,
        status: TaskStatus.inProgress,
        assignedTo: _user.id,
        createdBy: _user.id,
        milestone: 'Week 4 · sensing',
        channelPath: const ['embedded'],
        dueDate: DateTime(2026, 12, 31),
      ),
      TaskModel(
        id: 't2',
        title: 'Document the PCB stack-up',
        description: '',
        type: TaskType.side,
        status: TaskStatus.pendingReview,
        assignedTo: 'mona.saeed@teampulse.app',
        createdBy: _user.id,
        milestone: 'Week 4 · sensing',
        channelPath: const ['embedded'],
        dueDate: DateTime(2027, 1, 4),
      ),
      TaskModel(
        id: 't3',
        title: 'Order the replacement connectors',
        description: '',
        type: TaskType.side,
        status: TaskStatus.overdue,
        assignedTo: 'mona.saeed@teampulse.app',
        createdBy: _user.id,
        milestone: 'Week 3 · power',
        channelPath: const ['embedded'],
        dueDate: DateTime(2026, 12, 20),
        hasBlocker: true,
        blockerNote: 'Supplier is out of stock until January.',
      ),
    ]),
  );
  return cubit;
}

Widget _screen(AppPalette palette) {
  AppColors.apply(palette);
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: AuthCubit()),
      BlocProvider<MembersCubit>.value(value: MembersCubit()..emit(_members)),
      BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
      BlocProvider<TaskCubit>.value(value: _tasks()),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(palette),
      home: Scaffold(
        body: Column(
          children: [
            AppTopBar(title: 'Tasks', subtitle: 'Ahmed Ali · leader'),
            Expanded(child: TasksView(user: _user)),
          ],
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  for (final palette in Palettes.all) {
    final mode = palette.brightness == Brightness.dark ? 'dark' : 'light';
    testWidgets('tasks ${palette.id} $mode', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(_screen(palette));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/palette_${palette.id}_$mode.png'),
      );
    });
  }
}
