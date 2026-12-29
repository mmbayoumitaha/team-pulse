import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/settings/presentation/members_card.dart';

/// The label under a member's name must not claim a sub-team nothing backs up.
/// Amr, a leader, showed as "Leader · Software" while the team had no Software
/// channel at all.
void main() {
  test('a leader who leads nothing shows their role alone', () {
    expect(memberLabel('Leader', const []), 'Leader');
  });

  test('a leader shows the channels they lead', () {
    expect(memberLabel('Leader', const ['Control']), 'Leader · Control');
  });

  test('several channels read as a list', () {
    expect(
      memberLabel('Sub-lead', const ['Control', 'Operations']),
      'Sub-lead · Control, Operations',
    );
  });
}
