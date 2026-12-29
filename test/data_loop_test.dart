import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The two cascades that keep the data honest when something is removed.
/// They are read from the source because both need Firestore to exercise, and
/// a wrong version of either leaves documents pointing at something gone.
void main() {
  final channels = File('lib/features/channels/cubit/channel_feed_cubit.dart')
      .readAsStringSync();
  final members = File('lib/features/members/cubit/members_cubit.dart')
      .readAsStringSync();
  final person = File('lib/features/members/presentation/person_screen.dart')
      .readAsStringSync();

  test('deleting a channel takes its tasks and their alerts with it', () {
    final block = channels.substring(
      channels.indexOf('Future<bool> deleteChannel'),
      channels.indexOf('Future<void> deleteReport'),
    );
    expect(block, contains("collection('tasks')"));
    expect(block, contains("collection('alerts')"));
    expect(block, contains("collection('reports')"));
  });

  test('removing a member hands back the channels they led', () {
    expect(members, contains('Future<void> releaseWork('));
    expect(members, contains("'leadUserId': null"));
    expect(members, contains("'assignedTo': ''"));
  });

  test('a successful removal runs the handback', () {
    expect(person, contains('cubit.releaseWork(member.id)'));
  });
}
