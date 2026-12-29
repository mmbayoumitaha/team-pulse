import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/channels/presentation/channel_reports_screen.dart'
    show hasVoiceNote;

void main() {
  test('a voice note recorded in a field counts as a voice entry', () {
    expect(
      hasVoiceNote({
        'entryType': 'report',
        'fieldKinds': {'f1': 'text', 'f2': 'voice'},
      }),
      isTrue,
    );
  });

  test('a report with no voice answer is not one', () {
    expect(hasVoiceNote({'entryType': 'report'}), isFalse);
    expect(
      hasVoiceNote({
        'entryType': 'report',
        'fieldKinds': {'f1': 'image'},
      }),
      isFalse,
    );
  });

  test('the old free-form voice entry still counts', () {
    expect(hasVoiceNote({'entryType': 'voice'}), isTrue);
  });
}
