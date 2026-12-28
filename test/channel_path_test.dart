import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';
import 'package:team_pulse/features/channels/data/channel_path.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';
import 'package:team_pulse/features/members/cubit/members_cubit.dart';
import 'package:team_pulse/features/tasks/data/models/task_model.dart';
import 'package:team_pulse/features/tasks/presentation/create_task_dialog.dart';

const _root = ChannelModel(
  id: 'c-root',
  name: 'Embedded',
  path: ['c-root'],
  subTeam: 'hardware',
);

const _leaf = ChannelModel(
  id: 'c-leaf',
  name: 'Connectors',
  parentId: 'c-root',
  path: ['c-root', 'c-leaf'],
  subTeam: 'hardware',
);

const _user = UserModel(
  id: 'ahmed.ali@teampulse.app',
  name: 'Ahmed Ali',
  role: UserRole.leader,
  subTeam: SubTeam.hardware,
);

void main() {
  group('a channel path is made of ids', () {
    test('a root channel is its own path', () {
      expect(channelPathFor(id: 'c-root'), ['c-root']);
    });

    test('a child carries its parent first', () {
      expect(channelPathFor(id: 'c-leaf', parent: _root), ['c-root', 'c-leaf']);
    });

    test('a rename does not touch the path', () {
      const renamed = ChannelModel(
        id: 'c-root',
        name: 'Hardware',
        path: ['c-root'],
        subTeam: 'hardware',
      );
      expect(renamed.path, _root.path);
    });
  });

  group('displaying a path', () {
    test('names replace ids, root first', () {
      expect(
        channelPathLabel(_leaf.path, [_root, _leaf]),
        'Embedded / Connectors',
      );
    });

    test('a channel that no longer exists is dropped, not shown as an id', () {
      expect(channelPathLabel(['c-gone', 'c-leaf'], [_leaf]), 'Connectors');
    });

    test('an empty path has no label', () {
      expect(channelPathLabel(const [], [_root]), '');
    });
  });

  group('the channel tree', () {
    test('parents come before their children, with a depth', () {
      final tree = channelTree([_leaf, _root]);
      expect(tree.map((e) => e.channel.id).toList(), ['c-root', 'c-leaf']);
      expect(tree.map((e) => e.depth).toList(), [0, 1]);
    });

    test('a channel whose parent is missing still appears', () {
      const orphan = ChannelModel(
        id: 'c-orphan',
        name: 'Left behind',
        parentId: 'c-missing',
        path: ['c-orphan'],
        subTeam: 'software',
      );
      final tree = channelTree([orphan]);
      expect(tree.single.channel.id, 'c-orphan');
    });
  });

  group('the new task dialog files the task under a channel', () {
    testWidgets('the chosen channel path is stored as ids', (tester) async {
      TaskModel? created;
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => MembersCubit()..emit(const [_user]),
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () async {
                      created = await showDialog<TaskModel>(
                        context: context,
                        builder: (_) => const CreateTaskDialog(
                          user: _user,
                          channels: [_root, _leaf],
                        ),
                      );
                    },
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Order pins');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(created, isNotNull);
      expect(created!.channelPath, ['c-root']);
    });

    testWidgets('a child channel stores the whole path', (tester) async {
      TaskModel? created;
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => MembersCubit()..emit(const [_user]),
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () async {
                      created = await showDialog<TaskModel>(
                        context: context,
                        builder: (_) => const CreateTaskDialog(
                          user: _user,
                          channels: [_root, _leaf],
                        ),
                      );
                    },
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Order pins');
      // Pick the child channel from the dropdown.
      await tester.tap(find.text('Embedded').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('— Connectors').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(created, isNotNull);
      expect(created!.channelPath, ['c-root', 'c-leaf']);
    });
  });
}
