import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/services/push_service.dart';

void main() {
  test('a tap carries the kind and the document it is about', () {
    final tap = PushTap.fromMessage(
      RemoteMessage(data: const {'kind': 'report', 'targetId': 'task-1'}),
    );
    expect(tap.kind, 'report');
    expect(tap.targetId, 'task-1');
  });

  test('a message with no data is a tap that goes nowhere', () {
    final tap = PushTap.fromMessage(RemoteMessage());
    expect(tap.kind, isEmpty);
    expect(tap.targetId, isNull);
  });

  test('only task-shaped kinds open a task', () {
    expect(PushTap.taskKinds, containsAll(<String>['report', 'blocker']));
    expect(PushTap.taskKinds, isNot(contains('daily')));
  });
}
