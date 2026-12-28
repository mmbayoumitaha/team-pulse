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
import 'package:team_pulse/features/tasks/cubit/task_cubit.dart';
import 'package:team_pulse/features/tasks/presentation/tasks_screen.dart';

const _leader = UserModel(
  id: 'ahmed.ali@teampulse.app',
  name: 'Ahmed Ali',
  role: UserRole.leader,
  subTeam: SubTeam.hardware,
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
  for (final brightness in Brightness.values) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      final name = '${brightness.name} ${locale.languageCode}';
      final s = locale.languageCode == 'ar'
          ? const StringsAr()
          : const StringsEn();

      testWidgets('an empty tasks list says so - $name', (tester) async {
        final tasks = TaskCubit()..emit(TaskLoaded(const []));
        addTearDown(tasks.close);
        await tester.pumpWidget(
          _app(
            BlocProvider<TaskCubit>.value(
              value: tasks,
              child: const TasksView(user: _leader),
            ),
            brightness,
            locale,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(s.noTasksTitle), findsOneWidget);
        expect(find.text(s.noTasksMessage), findsOneWidget);
      });

      testWidgets('an empty channels list says so - $name', (tester) async {
        final channels = ChannelFeedCubit()
          ..emit(ChannelFeedLoaded(channels: const [], entries: const []));
        addTearDown(channels.close);
        await tester.pumpWidget(
          _app(
            BlocProvider<ChannelFeedCubit>.value(
              value: channels,
              child: const ChannelsView(user: _leader),
            ),
            brightness,
            locale,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(s.noChannelsTitle), findsOneWidget);
        expect(find.text(s.noChannelsMessage), findsOneWidget);
      });
    }
  }
}
