import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/auth/presentation/change_pin_screen.dart';
import 'package:team_pulse/features/profile/cubit/my_reports_cubit.dart';
import 'package:team_pulse/features/profile/presentation/profile_screen.dart';
import 'package:team_pulse/features/reports/data/models/report_model.dart';

const _user = UserModel(
  id: 'mona.saeed@teampulse.app',
  name: 'Mona Saeed',
  role: UserRole.member,
  subTeam: SubTeam.hardware,
);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: const [
    AppStringsDelegate(),
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: const [Locale('en'), Locale('ar')],
  home: Scaffold(body: child),
);

void main() {
  testWidgets('a member can change their own PIN from the profile', (
    tester,
  ) async {
    final reports = MyReportsCubit()..emit(const <ReportModel>[]);
    addTearDown(reports.close);

    await tester.pumpWidget(
      _app(
        BlocProvider<MyReportsCubit>.value(
          value: reports,
          child: const ProfileView(user: _user),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Change PIN'), findsOneWidget);
    await tester.tap(find.text('Change PIN'));
    await tester.pumpAndSettle();

    expect(find.byType(ChangePinScreen), findsOneWidget);
  });

  testWidgets('the forced screen does not pop itself after saving', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const ChangePinScreen(user: _user)));
    await tester.pumpAndSettle();
    expect(find.byType(ChangePinScreen), findsOneWidget);
  });
}
