import 'models/channel_model.dart';

/// The path of a channel: its ancestors' ids from the root down, then its own.
///
/// Ids, never names. A name can be edited, and a path of names would then
/// point at nothing; the id survives a rename.
List<String> channelPathFor({required String id, ChannelModel? parent}) => [
  ...?parent?.path,
  id,
];

/// The channel names along [path], root first, for display only.
String channelPathLabel(List<String> path, List<ChannelModel> channels) {
  if (path.isEmpty) return '';
  final byId = {for (final channel in channels) channel.id: channel.name};
  return path
      .map((id) => byId[id] ?? '')
      .where((name) => name.isNotEmpty)
      .join(' / ');
}

/// The channels a task can be filed under, deepest last, each with its depth
/// so a picker can indent the tree.
List<({ChannelModel channel, int depth})> channelTree(
  List<ChannelModel> channels,
) {
  final byParent = <String?, List<ChannelModel>>{};
  for (final channel in channels) {
    byParent.putIfAbsent(channel.parentId, () => []).add(channel);
  }
  final out = <({ChannelModel channel, int depth})>[];
  void walk(String? parentId, int depth) {
    for (final channel in byParent[parentId] ?? const <ChannelModel>[]) {
      out.add((channel: channel, depth: depth));
      walk(channel.id, depth + 1);
    }
  }

  walk(null, 0);
  // A channel whose parent is missing still has to appear, or it would be
  // impossible to file a task under it.
  for (final channel in channels) {
    if (out.any((entry) => entry.channel.id == channel.id)) continue;
    out.add((channel: channel, depth: 0));
  }
  return out;
}
