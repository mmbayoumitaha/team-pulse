import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/core/theme/app_theme.dart';
import 'package:team_pulse/core/theme/palette.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/channels/cubit/channel_feed_cubit.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';
import 'package:team_pulse/features/channels/presentation/channels_screen.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/tasks/cubit/task_cubit.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';
import 'package:team_pulse/features/tasks/presentation/tasks_screen.dart';

/// The five widths the audit runs at, smallest first. 320 is the narrow phone
/// that breaks first; 1440 the widest desktop.
const _widths = <double>[320, 390, 768, 1024, 1440];

const _leader = UserModel(
  id: 'ahmed.ali@teampulse.app',
  name: 'Ahmed Ali',
  role: UserRole.leader,
  subTeam: SubTeam.hardware,
);

final _task = TaskModel(
  id: 't-1',
  title: 'Replace the pump seal on the main line',
  description: 'The seal is weeping at the flange.',
  type: TaskType.core,
  status: TaskStatus.inProgress,
  assignedTo: 'ahmed.ali@teampulse.app',
  createdBy: 'ahmed.ali@teampulse.app',
  milestone: 'M2',
  channelPath: const ['Operations', 'Maintenance'],
  dueDate: DateTime.utc(2026, 12, 30),
  hasBlocker: true,
  blockerNote: 'Waiting on the seal kit, which ships from Cairo.',
);

final _channel = ChannelModel(
  id: 'Operations',
  name: 'Operations',
  path: const ['Operations'],
  subTeam: 'hardware',
);

Widget _app(Widget child, Brightness brightness, Locale locale) => MaterialApp(
  theme: AppTheme.of(Palettes.of(brightness)),
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('ar')],
  localizationsDelegates: const [
    AppStringsDelegate(),
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: Scaffold(body: child),
);

void main() {
  for (final width in _widths) {
    for (final brightness in Brightness.values) {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        final name =
            '${width.toInt()} ${brightness.name} '
            '${locale.languageCode}';

        Future<void> size(WidgetTester tester) async {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = Size(width, 900);
          addTearDown(tester.view.reset);
        }

        testWidgets('tasks fit at $name', (tester) async {
          await size(tester);
          final tasks = TaskCubit()..emit(TaskLoaded([_task]));
          addTearDown(tasks.close);
          final members = MembersCubit()..emit([_leader]);
          addTearDown(members.close);
          final feed = ChannelFeedCubit()
            ..emit(ChannelFeedLoaded(channels: [_channel], entries: const []));
          addTearDown(feed.close);
          await tester.pumpWidget(
            _app(
              MultiBlocProvider(
                providers: [
                  BlocProvider<TaskCubit>.value(value: tasks),
                  BlocProvider<MembersCubit>.value(value: members),
                  BlocProvider<ChannelFeedCubit>.value(value: feed),
                ],
                child: const TasksView(user: _leader),
              ),
              brightness,
              locale,
            ),
          );
          await tester.pumpAndSettle();
          // Any RenderFlex overflow is reported as a Flutter error and fails
          // the test; this line is the assertion that none was thrown.
          expect(tester.takeException(), isNull);
        });

        testWidgets('channels fit at $name', (tester) async {
          await size(tester);
          final channels = ChannelFeedCubit()
            ..emit(ChannelFeedLoaded(channels: [_channel], entries: const []));
          addTearDown(channels.close);
          final members = MembersCubit()..emit([_leader]);
          addTearDown(members.close);
          await tester.pumpWidget(
            _app(
              MultiBlocProvider(
                providers: [
                  BlocProvider<ChannelFeedCubit>.value(value: channels),
                  BlocProvider<MembersCubit>.value(value: members),
                ],
                child: const ChannelsView(user: _leader),
              ),
              brightness,
              locale,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
