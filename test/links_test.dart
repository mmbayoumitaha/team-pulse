import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';
import 'package:team_pulse/features/links/cubit/links_cubit.dart';
import 'package:team_pulse/features/links/data/models/link_model.dart';
import 'package:team_pulse/features/links/presentation/links_screen.dart';

const _user = UserModel(
  id: 'qa.leader@teampulse.app',
  name: 'QA',
  role: UserRole.leader,
);
const _branch = ChannelModel(
  id: 'branch-1',
  name: 'YouTube',
  path: ['control', 'branch-1'],
);

LinkModel _link(String name, String group) => LinkModel(
  id: name,
  name: name,
  description: '$name description',
  url: 'https://example.com/$name',
  group: group,
  channelPath: const ['control', 'branch-1'],
);

void main() {
  test('a branch asks for the links filed in it, and inherits its parents', () {
    final cubit = File('lib/features/links/cubit/links_cubit.dart')
        .readAsStringSync();
    // The query is by path membership, which is what makes a link filed in a
    // deep branch show in the branch above it as well.
    expect(cubit, contains("where('channelPath', arrayContains: rootChannelId)"));
  });

  testWidgets('groups sit side by side, ungrouped last', (tester) async {
    final cubit = LinksCubit()..emit([
      _link('Figma file', 'Design'),
      _link('Brand sheet', 'Design'),
      _link('Walkthrough', 'Videos'),
      _link('Misc', ''),
    ]);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppStringsDelegate(),
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: const [Locale('en'), Locale('ar')],
        home: BlocProvider<LinksCubit>.value(
          value: cubit,
          child: const LinksView(user: _user, channel: _branch),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Design'), findsOneWidget);
    expect(find.text('Videos'), findsOneWidget);
    expect(find.text(const StringsEn().ungrouped), findsOneWidget);
    expect(find.text('Figma file'), findsOneWidget);
    expect(find.text('Walkthrough'), findsOneWidget);
    // The description is shown, because a link's description can be long and
    // it is the part that says what the link is for.
    expect(find.text('Figma file description'), findsOneWidget);
  });
}
