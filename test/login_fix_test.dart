import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_pulse/core/services/worker_api.dart';
import 'package:team_pulse/features/auth/cubit/auth_cubit.dart';
import 'package:team_pulse/features/auth/presentation/change_pin_screen.dart';
import 'package:team_pulse/features/auth/data/models/user_model.dart';

const _user = UserModel(
  id: 'ahmed.ali@teampulse.app',
  name: 'Ahmed Ali',
  role: UserRole.leader,
  subTeam: SubTeam.hardware,
  mustChangePin: true,
);

/// A Worker that answers with a fixed reply and records the request.
class _FakeWorker {
  _FakeWorker(this.status, this.body);

  final int status;
  final String body;
  Uri? url;
  String? sent;

  WorkerApi get api => WorkerApi(
    baseUrl: 'https://worker.example',
    idTokenProvider: () async => 'id-token',
    send: (url, headers, body) async {
      this.url = url;
      sent = body;
      return WorkerReply(status, this.body);
    },
  );
}

void main() {
  // The hole: the app created the Auth account when sign-in failed, so anyone
  // who knew a member's name could claim it with a PIN of their choosing.
  test('the app never creates an Auth account', () {
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    expect(sources, isNot(contains('createUserWithEmailAndPassword')));
    expect(sources, isNot(contains('updatePassword(')));
  });

  group('the change-PIN screen', () {
    testWidgets('sends the new PIN to the Worker, never to Auth', (
      tester,
    ) async {
      final worker = _FakeWorker(200, '{"ok":true}');
      await tester.pumpWidget(
        BlocProvider<AuthCubit>.value(
          value: AuthCubit(),
          child: MaterialApp(
            home: ChangePinScreen(user: _user, api: worker.api),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).at(0), '482913');
      await tester.enterText(find.byType(TextField).at(1), '482913');
      await tester.tap(find.text('Save PIN'));
      await tester.pumpAndSettle();
      expect(worker.url.toString(), 'https://worker.example/pin');
      expect(worker.sent, contains('482913'));
    });

    testWidgets('two different PINs never leave the screen', (tester) async {
      final worker = _FakeWorker(200, '{"ok":true}');
      await tester.pumpWidget(
        BlocProvider<AuthCubit>.value(
          value: AuthCubit(),
          child: MaterialApp(
            home: ChangePinScreen(user: _user, api: worker.api),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).at(0), '482913');
      await tester.enterText(find.byType(TextField).at(1), '111111');
      await tester.tap(find.text('Save PIN'));
      await tester.pumpAndSettle();
      expect(worker.url, isNull);
      expect(find.text('The two PINs do not match.'), findsOneWidget);
    });

    testWidgets('a refused PIN is reported, not swallowed', (tester) async {
      final worker = _FakeWorker(400, '{"error":"short_pin"}');
      await tester.pumpWidget(
        BlocProvider<AuthCubit>.value(
          value: AuthCubit(),
          child: MaterialApp(
            home: ChangePinScreen(user: _user, api: worker.api),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).at(0), '482913');
      await tester.enterText(find.byType(TextField).at(1), '482913');
      await tester.tap(find.text('Save PIN'));
      await tester.pumpAndSettle();
      expect(find.textContaining('at least'), findsOneWidget);
    });
  });

  group('the member document', () {
    test('carries the change-PIN flag', () {
      expect(_user.mustChangePin, isTrue);
      expect(
        UserModel.fromMap('a@b.app', {'mustChangePin': true}).mustChangePin,
        isTrue,
      );
      expect(UserModel.fromMap('a@b.app', const {}).mustChangePin, isFalse);
    });
  });
}
