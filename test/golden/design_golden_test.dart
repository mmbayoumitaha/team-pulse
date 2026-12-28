@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/theme/app_theme.dart';
import 'package:team_pulse/core/theme/tokens.dart';
import 'package:team_pulse/core/ui/app_ui.dart';
import 'package:team_pulse/features/auth/cubit/auth_cubit.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/auth/presentation/login_screen.dart';
import 'package:team_pulse/features/channels/cubit/channel_feed_cubit.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';
import 'package:team_pulse/features/channels/presentation/channel_reports_screen.dart';
import 'package:team_pulse/features/channels/presentation/channels_screen.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/profile/cubit/my_reports_cubit.dart';
import 'package:team_pulse/features/profile/presentation/profile_screen.dart';
import 'package:team_pulse/features/reports/cubit/report_cubit.dart';
import 'package:team_pulse/features/reports/data/models/report_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team_pulse/core/i18n/locale_cubit.dart';
import 'package:team_pulse/core/theme/theme_cubit.dart';
import 'package:team_pulse/features/settings/presentation/settings_screen.dart';
import 'package:team_pulse/features/settings/cubit/app_config_cubit.dart';
import 'package:team_pulse/features/tasks/cubit/task_cubit.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';
import 'package:team_pulse/features/tasks/presentation/tasks_screen.dart';

SharedPreferences? _prefs;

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

Widget _wrap(Widget child) => BlocProvider(
  create: (_) => AuthCubit(),
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark(),
    home: child,
  ),
);

final _user = UserModel(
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
  const UserModel(
    id: 'omar.hassan@teampulse.app',
    name: 'Omar Hassan',
    role: UserRole.subLead,
    subTeam: SubTeam.software,
  ),
];

Widget _screen(Widget child, {required String title, String? subtitle}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: AuthCubit()),
      BlocProvider<MembersCubit>.value(value: MembersCubit()..emit(_members)),
      BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
      BlocProvider<ThemeCubit>.value(
        value: ThemeCubit(_prefs!, const ThemePrefs(mode: ThemeMode.dark)),
      ),
      BlocProvider<LocaleCubit>.value(
        value: LocaleCubit(_prefs!, const Locale('ar')),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: Scaffold(
        body: Column(
          children: [
            AppTopBar(title: title, subtitle: subtitle),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}

void channelsGallery() {
  testWidgets('channels screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final cubit = ChannelFeedCubit();
    cubit.emit(
      ChannelFeedLoaded(
        channels: const [
          ChannelModel(
            id: 'embedded',
            name: 'Embedded',
            path: ['embedded'],
            subTeam: 'hardware',
          ),
          ChannelModel(
            id: 'power',
            name: 'Power',
            path: ['power'],
            subTeam: 'hardware',
          ),
          ChannelModel(
            id: 'software',
            name: 'Software',
            path: ['software'],
            subTeam: 'software',
          ),
        ],
        entries: const [],
      ),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: AuthCubit()),
          BlocProvider<MembersCubit>.value(
            value: MembersCubit()..emit(_members),
          ),
          BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
          BlocProvider<ChannelFeedCubit>.value(value: cubit),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Column(
              children: [
                const AppTopBar(
                  title: 'Channels',
                  subtitle: 'Ahmed Ali · leader',
                ),
                Expanded(child: ChannelsView(user: _user)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/channels.png'),
    );
  });
}

void profileGallery() {
  testWidgets('profile screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final cubit = MyReportsCubit();
    cubit.emit([
      ReportModel(
        id: 'r1',
        taskId: 't1',
        userId: _user.id,
        userName: _user.name,
        channelPath: const ['embedded'],
        whatDone: 'Finished the PCB layout and ran the first continuity test.',
        whatLearned: 'Reading a schematic carefully saves a re-spin.',
        tags: const ['pcb'],
        wordCount: 62,
        status: ReportStatus.approved,
        submittedAt: DateTime(2026, 12, 26),
      ),
      ReportModel(
        id: 'r2',
        taskId: 't2',
        userId: _user.id,
        userName: _user.name,
        channelPath: const ['embedded'],
        whatDone: 'Documented the stack-up and the layer order for review.',
        whatLearned: 'Keep the stack-up next to the design rules.',
        wordCount: 48,
        status: ReportStatus.rejected,
        rejectReason: 'Needs the copper weight for each layer.',
        submittedAt: DateTime(2026, 12, 27),
      ),
    ]);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: AuthCubit()),
          BlocProvider<MembersCubit>.value(
            value: MembersCubit()..emit(_members),
          ),
          BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
          BlocProvider<MyReportsCubit>.value(value: cubit),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Column(
              children: [
                const AppTopBar(
                  title: 'Profile',
                  subtitle: 'Ahmed Ali · leader',
                ),
                Expanded(child: ProfileView(user: _user)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profile.png'),
    );
  });
}

void settingsGallery() {
  testWidgets('settings screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      _screen(
        SettingsScreen(user: _user),
        title: 'Settings',
        subtitle: 'Ahmed Ali · leader',
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/settings.png'),
    );
  });
}

void channelDetailGallery() {
  testWidgets('channel reports screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final feed = ChannelFeedCubit();
    feed.emit(
      ChannelFeedLoaded(
        channels: const [
          ChannelModel(
            id: 'embedded',
            name: 'Embedded',
            path: ['embedded'],
            subTeam: 'hardware',
            leadUserId: 'omar.hassan@teampulse.app',
          ),
        ],
        entries: [
          {
            'id': 'r1',
            'userId': 'mona.saeed@teampulse.app',
            'userName': 'Mona Saeed',
            'taskId': 't1',
            'channelPath': ['embedded'],
            'entryType': 'report',
            'whatDone':
                'Finished the PCB layout and ran the first continuity test on '
                'the new board.',
            'whatLearned': 'Reading the schematic first saves a re-spin.',
            'tags': ['pcb'],
            'status': 'pendingReview',
            'wordCount': 62,
            'submittedAt': null,
          },
          {
            'id': 'r2',
            'userId': 'omar.hassan@teampulse.app',
            'userName': 'Omar Hassan',
            'taskId': 't2',
            'channelPath': ['embedded'],
            'entryType': 'voice',
            'whatDone': 'Voice note about the sensor calibration.',
            'whatLearned': 'Calibrate at the operating temperature.',
            'status': 'approved',
            'wordCount': 41,
          },
        ],
      ),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: AuthCubit()),
          BlocProvider<MembersCubit>.value(
            value: MembersCubit()..emit(_members),
          ),
          BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          home: ChannelReportsScreen(
            channel: const ChannelModel(
              id: 'embedded',
              name: 'Embedded',
              path: ['embedded'],
              subTeam: 'hardware',
            ),
            user: _user,
            feedCubit: feed,
            reportCubit: ReportCubit(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/channel_detail.png'),
    );
  });
}

void shellGallery() {
  testWidgets('shell with bottom nav on tasks', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final tasks = TaskCubit();
    tasks.emit(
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
          id: 't3',
          title: 'Order the replacement connectors',
          description: '',
          type: TaskType.side,
          status: TaskStatus.overdue,
          assignedTo: 'omar.hassan@teampulse.app',
          createdBy: _user.id,
          milestone: 'Week 3 · power',
          channelPath: const ['embedded'],
          dueDate: DateTime(2026, 12, 20),
          hasBlocker: true,
          blockerNote: 'Supplier is out of stock until January.',
        ),
      ]),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: AuthCubit()),
          BlocProvider<MembersCubit>.value(
            value: MembersCubit()..emit(_members),
          ),
          BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
          BlocProvider<TaskCubit>.value(value: tasks),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Column(
              children: [
                const AppTopBar(title: 'Tasks', subtitle: 'Ahmed Ali · leader'),
                Expanded(child: TasksView(user: _user)),
              ],
            ),
            bottomNavigationBar: AppBottomNav(
              index: 1,
              onSelected: (_) {},
              items: const [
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
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/shell_tasks.png'),
    );
  });
}

void main() {
  setUpAll(_loadFonts);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  testWidgets('login screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(_wrap(const LoginScreen()));
    for (final asset in const [
      'assets/brand/lockup_white.png',
      'assets/brand/lockup_sage.png',
    ]) {
      await tester.runAsync(() async {
        await precacheImage(
          AssetImage(asset),
          tester.element(find.byType(LoginScreen)),
        );
      });
    }
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LoginScreen),
      matchesGoldenFile('goldens/login.png'),
    );
  });

  testWidgets('design gallery', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Column(
            children: [
              const AppTopBar(
                title: 'Channels',
                subtitle: 'Ahmed Ali · leader',
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(Space.lg),
                  children: [
                    const SectionHeader(title: 'CHANNELS'),
                    Builder(
                      builder: (context) => AppCard(
                        padding: const EdgeInsets.all(Space.md),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: context.colors.accentSoft,
                                borderRadius: BorderRadius.circular(Radii.md),
                              ),
                              child: Icon(
                                Icons.account_tree_outlined,
                                size: 20,
                                color: context.colors.accent,
                              ),
                            ),
                            const SizedBox(width: Space.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Embedded', style: TypeScale.title),
                                  SizedBox(height: 2),
                                  Text(
                                    'Hardware · 4 branches',
                                    style: TypeScale.label.copyWith(
                                      color: context.colors.textFaint,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DirectionalChevron(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.lg),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: const [
                        StatusChip(status: 'todo'),
                        StatusChip(status: 'inProgress'),
                        StatusChip(status: 'pendingReview'),
                        StatusChip(status: 'approved'),
                        StatusChip(status: 'rejected'),
                      ],
                    ),
                    const SizedBox(height: Space.lg),
                    const AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Mona Saeed',
                                  style: TypeScale.title,
                                ),
                              ),
                              StatusChip(status: 'pendingReview'),
                            ],
                          ),
                          SizedBox(height: Space.sm),
                          Text(
                            'Finished the PCB layout and ran the first '
                            'continuity test on the new board.',
                            style: TypeScale.body,
                          ),
                          SizedBox(height: Space.md),
                          WordMeter(count: 38, required_: 50),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.lg),
                    Builder(
                      builder: (context) => Row(
                        children: [
                          AppButtons.primary(context, 'Approve', () {}),
                          const SizedBox(width: Space.sm),
                          AppButtons.tonal(context, 'Reject', () {}),
                          const SizedBox(width: Space.sm),
                          AppButtons.text(context, 'Later', () {}),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.lg),
                    const EmptyState(
                      icon: Icons.notes_outlined,
                      title: 'Nothing here yet',
                      message:
                          'Reports and messages for this channel show up here.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/gallery.png'),
    );
  });

  tasksGallery();
  channelsGallery();
  profileGallery();
  settingsGallery();
  channelDetailGallery();
  shellGallery();
}

void tasksGallery() {
  testWidgets('tasks screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    final cubit = TaskCubit();
    final user = UserModel(
      id: 'ahmed.ali@teampulse.app',
      name: 'Ahmed Ali',
      role: UserRole.leader,
      subTeam: SubTeam.hardware,
    );
    cubit.emit(
      TaskLoaded([
        TaskModel(
          id: 't1',
          title: 'Route the new sensor board',
          description: '',
          type: TaskType.core,
          status: TaskStatus.inProgress,
          assignedTo: user.id,
          createdBy: user.id,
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
          createdBy: user.id,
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
          assignedTo: 'omar.hassan@teampulse.app',
          createdBy: user.id,
          milestone: 'Week 3 · power',
          channelPath: const ['embedded'],
          dueDate: DateTime(2026, 12, 20),
          hasBlocker: true,
          blockerNote: 'Supplier is out of stock until January.',
        ),
      ]),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: AuthCubit()),
          BlocProvider<MembersCubit>.value(value: MembersCubit()),
          BlocProvider<AppConfigCubit>.value(value: AppConfigCubit()),
          BlocProvider<TaskCubit>.value(value: cubit),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Column(
              children: [
                const AppTopBar(title: 'Tasks', subtitle: 'Ahmed Ali · leader'),
                Expanded(child: TasksView(user: user)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tasks.png'),
    );
  });
}
