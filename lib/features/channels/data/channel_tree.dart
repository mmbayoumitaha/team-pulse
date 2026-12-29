import 'models/channel_model.dart';

/// The channels that belong at the top of the list.
///
/// A channel with no parent is a root, and so is a branch whose parent is not
/// in the list any more. That second case used to be invisible: the tile was
/// filtered out because it had a parent id, while the branch total kept
/// counting it, so the counters disagreed with the rows on screen and a
/// channel could never be reached to fix or delete it.
List<ChannelModel> rootChannels(List<ChannelModel> channels) {
  final ids = {for (final channel in channels) channel.id};
  return channels
      .where(
        (c) => c.parentId == null || c.parentId!.isEmpty || !ids.contains(c.parentId),
      )
      .toList();
}

/// The branches shown under one channel: children whose parent is present.
int branchCountOf(List<ChannelModel> channels, String parentId) => channels
    .where((c) => c.parentId == parentId && channels.any((p) => p.id == parentId))
    .length;

/// A channel and everything under it.
///
/// The path is used as well as the parent id, so a branch whose parent link
/// was never written - or whose parent was removed from somewhere else - still
/// goes with the channel it sits under instead of being left behind.
List<String> channelsUnder(List<ChannelModel> all, String rootId) {
  final doomed = <String>{rootId};
  var growing = true;
  while (growing) {
    growing = false;
    for (final channel in all) {
      if (doomed.contains(channel.id)) continue;
      final parent = channel.parentId;
      final underParent = parent != null && doomed.contains(parent);
      final underPath = channel.path.any(doomed.contains);
      if (underParent || underPath) {
        doomed.add(channel.id);
        growing = true;
      }
    }
  }
  return doomed.toList();
}
