@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:team_pulse/core/config/app_config_model.dart';
import 'package:team_pulse/core/i18n/locale_cubit.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/core/theme/app_theme.dart';
import 'package:team_pulse/core/theme/palette.dart';
import 'package:team_pulse/core/theme/theme_cubit.dart';
import 'package:team_pulse/core/theme/tokens.dart';
import 'package:team_pulse/core/ui/app_ui.dart';
import 'package:team_pulse/features/auth/cubit/auth_cubit.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/auth/presentation/login_screen.dart';
import 'package:team_pulse/features/channels/cubit/channel_feed_cubit.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';
import 'package:team_pulse/features/channels/presentation/channels_screen.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/profile/cubit/my_reports_cubit.dart';
import 'package:team_pulse/features/profile/presentation/profile_screen.dart';
import 'package:team_pulse/features/reports/data/models/report_model.dart';
import 'package:team_pulse/features/settings/cubit/app_config_cubit.dart';
import 'package:team_pulse/features/settings/presentation/settings_screen.dart';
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
  name: 'أحمد علي',
  role: UserRole.leader,
  subTeam: SubTeam.hardware,
);

final _members = [
  _user,
  const UserModel(
    id: 'mona.saeed@teampulse.app',
    name: 'منى سعيد',
    role: UserRole.member,
    subTeam: SubTeam.hardware,
  ),
];

TaskCubit _tasks() {
  const titles = [
    'تركيب حساس الحرارة',
    'توثيق طبقات البوردة',
    'طلب الوصلات البديلة',
    'معايرة خلية الحمل',
    'كتابة ملاحظات التسليم',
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
          ][i],
          assignedTo: i.isEven ? _user.id : 'mona.saeed@teampulse.app',
          createdBy: _user.id,
          milestone: 'الأسبوع ${4 + (i ~/ 2)} · build',
          channelPath: const ['embedded'],
          dueDate: DateTime(2026, 12, 20 + i),
          hasBlocker: i == 2,
          blockerNote: i == 2 ? 'المورد مش متوفر غير في يناير.' : null,
        ),
    ]),
  );
  return cubit;
}

ChannelFeedCubit _channels() {
  const names = ['إمبدد', 'باور', 'سوفت وير', 'ميكانيكا', 'حساسات', 'PCB'];
  final cubit = ChannelFeedCubit();
  cubit.emit(
    ChannelFeedLoaded(
      channels: [
        for (final name in names)
          ChannelModel(
            id: name,
            name: name,
            path: [name],
            subTeam: 'hardware',
            leadUserId: name == 'باور' ? 'mona.saeed@teampulse.app' : null,
          ),
      ],
      entries: const [],
    ),
  );
  return cubit;
}

MyReportsCubit _reports() {
  final cubit = MyReportsCubit();
  cubit.emit([
    ReportModel.fromMap('r1', {
      'userId': _user.id,
      'userName': _user.name,
      'whatDone': 'خلصت توصيلات الحساس واختبرتها على البوردة.',
      'whatLearned': 'الحساس محتاج مقاومة سحب 10k.',
      'status': 'approved',
      'wordCount': 62,
    }),
    ReportModel.fromMap('r2', {
      'userId': _user.id,
      'userName': _user.name,
      'whatDone': 'جربت المعايرة بثلاث قيم مختلفة.',
      'whatLearned': 'أفضل قراءة كانت عند 2.5 فولت.',
      'status': 'pendingReview',
      'wordCount': 48,
    }),
  ]);
  return cubit;
}

Widget _shell({
  required Widget body,
  required String title,
  int index = 0,
  bool showNav = true,
}) {
  final palette = Palettes.of('forestSage', Brightness.dark);
  AppColors.apply(palette);
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: AuthCubit()),
      BlocProvider<MembersCubit>.value(value: MembersCubit()..emit(_members)),
      BlocProvider<AppConfigCubit>.value(
        value: AppConfigCubit()..emit(const AppConfigModel()),
      ),
      BlocProvider<LocaleCubit>.value(
        value: LocaleCubit(_prefs!, const Locale('ar')),
      ),
      BlocProvider<ThemeCubit>.value(
        value: ThemeCubit(
          _prefs!,
          const ThemePrefs(paletteId: 'forestSage', mode: ThemeMode.dark),
        ),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppStringsDelegate(),
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.of(palette),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
                AppTopBar(
                  title: title,
                  subtitle: const StringsAr().topBarSubtitle(
                    _user.name,
                    const StringsAr().role('leader'),
                  ),
                ),
                Expanded(child: body),
              ],
            ),
            if (showNav)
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

const _navItems = [
  AppNavItem(
    icon: Icons.account_tree_outlined,
    activeIcon: Icons.account_tree,
    label: 'القنوات',
  ),
  AppNavItem(
    icon: Icons.checklist_outlined,
    activeIcon: Icons.checklist,
    label: 'المهام',
  ),
  AppNavItem(
    icon: Icons.person_outline,
    activeIcon: Icons.person,
    label: 'حسابي',
  ),
  AppNavItem(
    icon: Icons.tune_outlined,
    activeIcon: Icons.tune,
    label: 'الإعدادات',
  ),
];

SharedPreferences? _prefs;

void main() {
  setUpAll(_loadFonts);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  Future<void> shot(
    WidgetTester tester,
    Widget body,
    String name, {
    String title = 'TeamPulse',
    int index = 0,
    bool showNav = true,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      _shell(body: body, title: title, index: index, showNav: showNav),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/ar_$name.png'),
    );
  }

  testWidgets('arabic channels', (tester) async {
    await shot(
      tester,
      BlocProvider<ChannelFeedCubit>.value(
        value: _channels(),
        child: ChannelsView(user: _user),
      ),
      'channels',
      title: const StringsAr().channels,
    );
  });

  testWidgets('arabic tasks', (tester) async {
    await shot(
      tester,
      BlocProvider<TaskCubit>.value(
        value: _tasks(),
        child: TasksView(user: _user),
      ),
      'tasks',
      title: const StringsAr().tasks,
      index: 1,
    );
  });

  testWidgets('arabic profile', (tester) async {
    await shot(
      tester,
      BlocProvider<MyReportsCubit>.value(
        value: _reports(),
        child: ProfileView(user: _user),
      ),
      'profile',
      title: const StringsAr().profile,
      index: 2,
    );
  });

  testWidgets('arabic settings', (tester) async {
    await shot(
      tester,
      SettingsScreen(user: _user),
      'settings',
      title: const StringsAr().settings,
      index: 3,
    );
  });

  testWidgets('arabic login', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      _shell(body: const LoginScreen(), title: 'TeamPulse', showNav: false),
    );
    for (final asset in const [
      'assets/brand/lockup_white.png',
      'assets/brand/lockup_sage.png',
    ]) {
      await tester.runAsync(() async {
        await precacheImage(
          AssetImage(asset),
          tester.element(find.byType(MaterialApp)),
        );
      });
    }
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/ar_login.png'),
    );
  });
}
