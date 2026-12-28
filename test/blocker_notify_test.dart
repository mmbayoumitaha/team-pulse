import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A blocker alert reaches the team through the notify Worker, so the write
/// that records the blocker has to land first. While the live rules were
/// rejecting a member's task update, the screen still fired the push: leaders
/// were told about a blocker Firestore had refused. This pins the order.
void main() {
  final cubit = File('lib/features/tasks/cubit/task_cubit.dart').readAsStringSync();
  final detail =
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
    final block = detail.substring(
      detail.indexOf('Future<void> _setBlocker('),
      detail.indexOf('Future<void> _deleteTask('),
    );
    final save = block.indexOf('final saved = await cubit.setBlocker(');
    final gate = block.indexOf('if (!saved) return;');
    final notify = block.indexOf('notify(');
    expect(save, greaterThan(-1), reason: 'the screen must keep the result');
    expect(gate, greaterThan(save), reason: 'the result must gate the push');
    expect(notify, greaterThan(gate), reason: 'the push must come after the gate');
  });
}
