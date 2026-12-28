@Tags(['golden'])
library;

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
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
import 'package:team_pulse/features/auth/cubit/auth_cubit.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/channels/cubit/channel_feed_cubit.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/reports/cubit/task_reports_cubit.dart';
import 'package:team_pulse/features/reports/data/models/report_model.dart';
import 'package:team_pulse/features/settings/cubit/app_config_cubit.dart';
import 'package:team_pulse/features/tasks/cubit/task_cubit.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';
import 'package:team_pulse/features/tasks/presentation/task_detail_screen.dart';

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

const _leader = UserModel(
  id: 'ahmed.ali@teampulse.app',
  name: 'Ahmed Ali',
  role: UserRole.leader,
  subTeam: SubTeam.hardware,
);

const _member = UserModel(
  id: 'mona.saeed@teampulse.app',
  name: 'Mona Saeed',
  role: UserRole.member,
  subTeam: SubTeam.hardware,
);

final _members = [_leader, _member];

final _task = TaskModel(
  id: 't1',
  title: 'Order the replacement connectors',
  description:
      'Call the supplier, confirm the pin count, and place the order for the '
      'next build.',
  type: TaskType.core,
  status: TaskStatus.approved,
  assignedTo: _member.id,
  createdBy: _leader.id,
  milestone: 'Week 5 · build',
  channelPath: const ['embedded', 'power'],
  dueDate: DateTime(2026, 12, 22),
  hasBlocker: true,
  blockerNote: 'Supplier is out of stock until January.',
  blockerBy: _member.id,
  createdAt: DateTime(2026, 12, 15),
);

final _emptyTask = TaskModel(
  id: 't2',
  title: 'Calibrate the load cell',
  description: '',
  type: TaskType.side,
  status: TaskStatus.todo,
  assignedTo: _member.id,
  createdBy: _leader.id,
  milestone: 'Week 5 · build',
  channelPath: const ['embedded'],
  dueDate: DateTime(2026, 12, 23),
);

ReportModel _report() => ReportModel.fromMap('r1', {
  'taskId': 't1',
  'userId': _member.id,
  'userName': _member.name,
  'channelPath': const ['embedded', 'power'],
  'whatDone':
      'Called the supplier and confirmed the pin count, then ordered 50 '
      'connectors for the next build.',
  'whatLearned': 'The supplier wants a purchase order before the transfer.',
  'tags': const ['procurement', 'connectors'],
  'proofUrl': 'https://drive.example.com/quote.pdf',
  'voiceUrl': 'https://drive.example.com/note.m4a',
  'status': 'approved',
  'wordCount': 64,
  'reviewedBy': _leader.id,
  'reviewedAt': Timestamp.fromDate(DateTime(2026, 12, 21)),
  'submittedAt': Timestamp.fromDate(DateTime(2026, 12, 21)),
});

Widget _screen({
  required UserModel user,
  required TaskModel task,
  required List<ReportModel> reports,
  Locale locale = const Locale('en'),
}) {
  final palette = Palettes.of('forestSage', Brightness.dark);
  AppColors.apply(palette);
  final reportsCubit = TaskReportsCubit()..emit(TaskReportsLoaded(reports));
  final feed = ChannelFeedCubit();
  feed.emit(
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
      ],
      entries: const [],
    ),
  );
  final taskCubit = TaskCubit()..emit(TaskLoaded([task]));
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: AuthCubit()),
      BlocProvider<MembersCubit>.value(value: MembersCubit()..emit(_members)),
      BlocProvider<AppConfigCubit>.value(
        value: AppConfigCubit()..emit(const AppConfigModel()),
      ),
      BlocProvider<LocaleCubit>.value(value: LocaleCubit(_prefs!, locale)),
      BlocProvider<ThemeCubit>.value(
        value: ThemeCubit(
          _prefs!,
          const ThemePrefs(paletteId: 'forestSage', mode: ThemeMode.dark),
        ),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppStringsDelegate(),
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.of(palette),
      home: TaskDetailScreen(
        task: task,
        user: user,
        reportsCubit: reportsCubit,
        taskCubit: taskCubit,
        feedCubit: feed,
      ),
    ),
  );
}

SharedPreferences? _prefs;

void main() {
  setUpAll(_loadFonts);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  Future<void> shot(WidgetTester tester, Widget widget, String name) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/detail_$name.png'),
    );
  }

  testWidgets('task detail with a report', (tester) async {
    await shot(
      tester,
      _screen(user: _leader, task: _task, reports: [_report()]),
      'report',
    );
  });

  testWidgets('task detail with no report', (tester) async {
    await shot(
      tester,
      _screen(user: _member, task: _emptyTask, reports: const []),
      'empty',
    );
  });

  testWidgets('task detail in arabic', (tester) async {
    await shot(
      tester,
      _screen(
        user: _leader,
        task: _task,
        reports: [_report()],
        locale: const Locale('ar'),
      ),
      'ar',
    );
  });
}
