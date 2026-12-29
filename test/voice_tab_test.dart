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

  test('Knowledge is the written record: a voice entry stays out of it', () {
    bool written(Map<String, dynamic> e) =>
        !hasVoiceNote(e) &&
        (e['entryType'] == 'report' || e['entryType'] == 'message');
    expect(written({'entryType': 'report'}), isTrue);
    expect(written({'entryType': 'message'}), isTrue);
    expect(
      written({
        'entryType': 'report',
        'fieldKinds': {'f2': 'voice'},
      }),
      isFalse,
    );
  });
}
