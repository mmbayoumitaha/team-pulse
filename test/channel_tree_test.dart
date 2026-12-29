import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/channels/data/channel_tree.dart';
import 'package:team_pulse/features/channels/data/models/channel_model.dart';

ChannelModel channel(
  String id, {
  String? parent,
  List<String>? path,
  String name = '',
}) => ChannelModel(
  id: id,
  name: name.isEmpty ? id : name,
  parentId: parent,
  path: path ?? [?parent, id],
  subTeam: 'software',
);

void main() {
  test('a branch whose parent is gone still shows as a root', () {
    final channels = [
      channel('root'),
      channel('branch', parent: 'root'),
      // Its parent was deleted from somewhere else, so it has no tile above it.
      channel('orphan', parent: 'ghost'),
    ];
    final roots = rootChannels(channels);
    expect(roots.map((c) => c.id), ['root', 'orphan']);
  });

  test('the branch count only counts branches that are shown', () {
    final channels = [
      channel('root'),
      channel('branch', parent: 'root'),
      channel('orphan', parent: 'ghost'),
    ];
    expect(branchCountOf(channels, 'root'), 1);
    // The orphan is a root now, so every channel is either a row or a counted
    // branch - the totals add up to what is on screen.
    expect(
      rootChannels(channels).length + branchCountOf(channels, 'root'),
      channels.length,
    );
  });

  test('deleting a channel takes its branches and their branches', () {
    final channels = [
      channel('root'),
      channel('branch', parent: 'root', path: ['root', 'branch']),
      channel('deep', parent: 'branch', path: ['root', 'branch', 'deep']),
      channel('other'),
    ];
    expect(channelsUnder(channels, 'root').toSet(), {'root', 'branch', 'deep'});
  });

  test('a branch with no parent link still goes with its path', () {
    final channels = [
      channel('root'),
      // parentId never written, but the path still names the root.
      ChannelModel(
        id: 'lost',
        name: 'lost',
        parentId: null,
        path: const ['root', 'lost'],
        subTeam: 'software',
      ),
    ];
    expect(channelsUnder(channels, 'root').toSet(), {'root', 'lost'});
  });
}
