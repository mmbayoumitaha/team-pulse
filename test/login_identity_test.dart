import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/features/auth/data/models/login_identity.dart';

void main() {
  group('LoginIdentity.emailForName', () {
    test('normalises a name into the team domain', () {
      expect(
        LoginIdentity.emailForName('  Ahmed   Ali '),
        'ahmed.ali@teampulse.app',
      );
      expect(
        LoginIdentity.emailForName('Mona-Saeed'),
        'monasaeed@teampulse.app',
      );
      expect(LoginIdentity.emailForName('Omar'), 'omar@teampulse.app');
    });

    test('returns null when there is no latin text to build an email', () {
      expect(LoginIdentity.emailForName('محمد'), isNull);
      expect(LoginIdentity.emailForName('   '), isNull);
    });
  });
}
