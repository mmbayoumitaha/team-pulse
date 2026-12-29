import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/settings/presentation/add_member_dialog.dart';
import 'package:team_pulse/features/members/presentation/person_screen.dart';
import 'package:team_pulse/features/settings/presentation/members_card.dart';

const _leader = UserModel(
  id: 'ahmed.ali@teampulse.app',
  name: 'Ahmed Ali',
  role: UserRole.leader,
);

const _member = UserModel(
  id: 'mona.saeed@teampulse.app',
  name: 'Mona Saeed',
  role: UserRole.member,
);

void main() {
  testWidgets('a leader can open the add-member form from the members card', (
    tester,
  ) async {
    final members = MembersCubit()..emit([_leader, _member]);
    addTearDown(members.close);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppStringsDelegate(),
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: BlocProvider<MembersCubit>.value(
            value: members,
            child: const SingleChildScrollView(
              child: MembersCard(user: _leader),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final addButton = find.text('Add member').first;
    expect(addButton, findsOneWidget);

    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.byType(AddMemberDialog), findsOneWidget);
    // The dialog's title carries the same words as the button that opened it.
    expect(find.text(const StringsEn().addMemberTitle), findsWidgets);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('every member row opens that person page', (tester) async {
    final members = MembersCubit()..emit([_leader, _member]);
    addTearDown(members.close);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppStringsDelegate(),
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: BlocProvider<MembersCubit>.value(
            value: members,
            child: const SingleChildScrollView(
              child: MembersCard(user: _leader),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(2));
    // The row is a row: no icon buttons of its own any more.
    expect(find.byTooltip(const StringsEn().resetPin), findsNothing);

    // Tapping a row opens that person's page, with their actions on it.
    await tester.tap(find.byType(ListTile).at(1));
    await tester.pumpAndSettle();
    expect(find.byType(PersonScreen), findsOneWidget);
    // The actions sit below what the person did and what they are allowed.
    await tester.scrollUntilVisible(
      find.text(const StringsEn().resetPin),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(const StringsEn().resetPin), findsOneWidget);
  });
}
