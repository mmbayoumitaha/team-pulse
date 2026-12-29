import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// There was no way to make a sub-channel, so `branches` was always 0 and the
/// sub-lead's one structural act had no entry point. These pin the two halves
/// that make it work: the entry point, and the lead field the rules refuse.
void main() {
  final screen = File(
    'lib/features/channels/presentation/channel_reports_screen.dart',
  ).readAsStringSync();
  final form = File(
    'lib/features/channels/presentation/channel_form_sheet.dart',
  ).readAsStringSync();

  test('a manager can open the channel menu and add a sub-channel', () {
    expect(
      screen,
      contains('user.can(PermissionFlag.channelManage, channelPath: channel.path)'),
    );
    expect(screen, contains('s.newSubChannel'));
    expect(screen, contains('Future<void> _createSubChannel('));
    // The branch is created under the channel being looked at.
    expect(screen, contains('parent: parent'));
  });

  test('the branches of a channel are reachable from it', () {
    expect(screen, contains('class _BranchRow'));
    expect(screen, contains('c.parentId == channel.id'));
  });

  test('a sub-lead cannot name a lead on the channel they create', () {
    expect(form, contains('canSetLead'));
    expect(form, contains('leadUserId: widget.canSetLead ? _leadUserId : null'));
    expect(
      screen,
      contains('user.scopeOf(PermissionFlag.channelManage) != PermissionScope.ownChannel'),
    );
  });
}
