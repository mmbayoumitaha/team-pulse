import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A blocker alert reaches the team through the notify Worker, so the write
/// that records the blocker has to land first. While the live rules were
/// rejecting a member's task update, the screen still fired the push: leaders
/// were told about a blocker Firestore had refused. This pins the order.
void main() {
  final cubit = File('lib/features/tasks/cubit/task_cubit.dart').readAsStringSync();
  // Both the list card and the task page go through this one file now.
  final detail =
      File('lib/features/tasks/presentation/blocker_actions.dart').readAsStringSync();
  final card =
      File('lib/features/tasks/presentation/task_card.dart').readAsStringSync();
  final screen =
      File('lib/features/tasks/presentation/task_detail_screen.dart').readAsStringSync();

  test('setBlocker reports whether the write landed', () {
    expect(cubit, contains('Future<bool> setBlocker('));
    final block = cubit.substring(
      cubit.indexOf('Future<bool> setBlocker('),
      cubit.indexOf('Future<void> deleteTask('),
    );
    expect(block, contains('return true;'));
    expect(block, contains('return false;'));
  });

  test('the push is sent only after the blocker is saved', () {
    final save = detail.indexOf('final saved = await cubit.setBlocker(');
    final gate = detail.indexOf('if (!saved) return;');
    final notify = detail.indexOf('notifyOrRecord(');
    expect(save, greaterThan(-1), reason: 'the shared path must keep the result');
    expect(gate, greaterThan(save), reason: 'the result must gate the push');
    expect(notify, greaterThan(gate), reason: 'the push must come after the gate');
  });

  test('the list card and the task page raise a blocker the same way', () {
    expect(card, contains('setBlockerFrom('));
    expect(screen, contains('setBlockerFrom('));
    // Neither keeps a copy of the dialog or the notify call of its own.
    expect(card, isNot(contains('BlockerDialog(')));
    expect(screen, isNot(contains('BlockerDialog(')));
  });

  test('a failed notification is recorded instead of vanishing', () {
    final outcome = File('lib/core/services/notification_outcome.dart')
        .readAsStringSync();
    expect(outcome, contains("'notificationFailed'"));
    expect(outcome, contains("collection('alerts')"));
  });
}
