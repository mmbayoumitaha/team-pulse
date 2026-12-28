import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/channels/cubit/channel_feed_cubit.dart';
import 'package:team_pulse/features/channels/presentation/channels_screen.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';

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
  subTeam: SubTeam.software,
);

Future<void> _pump(WidgetTester tester, UserModel user) async {
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<MembersCubit>.value(
          value: MembersCubit()..emit(const [_leader, _member]),
        ),
      ],
      child: MaterialApp(
        home: ChannelsScreen(
          user: user,
          cubit: ChannelFeedCubit()
            ..emit(ChannelFeedLoaded(channels: const [], entries: const [])),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // The empty state used to return before the leader action was built, so the
  // very first channel could not be created from the app.
  testWidgets('a leader can create the first channel from the empty state', (
    tester,
  ) async {
    await _pump(tester, _leader);
    expect(find.text('New channel'), findsOneWidget);
  });

  testWidgets('a member sees no create action', (tester) async {
    await _pump(tester, _member);
    expect(find.text('New channel'), findsNothing);
  });
}
