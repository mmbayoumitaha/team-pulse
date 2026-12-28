import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every collection the app touches must have a rule. A write with no rule is
/// refused by the database and shows up in the app as a silent failure, which
/// is the hardest kind of bug to find from the phone.
void main() {
  final rules = File('firestore.rules').readAsStringSync();

  test('every collection the app uses has a rule', () {
    final used = <String>{};
    final pattern = RegExp(r"collection\('([a-z_]+)'\)");
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final match in pattern.allMatches(entity.readAsStringSync())) {
        used.add(match.group(1)!);
      }
    }
    expect(used, isNotEmpty, reason: 'the scan found no collections at all');
    final unruled = used.where((name) => !rules.contains('match /$name/'));
    expect(unruled, isEmpty, reason: 'no rule for: ${unruled.join(', ')}');
  });

  test('the alert fields the app writes are the ones the rule allows', () {
    final create = rules
        .split('\n')
        .firstWhere((line) => line.contains("['type', 'taskId', 'audience'"));
    for (final field in [
      'type',
      'taskId',
      'audience',
      'channelPath',
      'message',
      'createdAt',
    ]) {
      expect(create, contains("'$field'"));
    }
  });
}
