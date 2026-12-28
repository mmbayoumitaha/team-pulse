import 'package:flutter_test/flutter_test.dart';
import 'package:team_pulse/core/services/notify_client.dart';

void main() {
  group('notify', () {
    test('does nothing without an endpoint', () async {
      var calls = 0;
      final client = NotifyClient(
        idTokenProvider: () async => 'token',
        post: (_, _, _) async => calls++,
      );
      await client.notify(
        kind: NotifyClient.reportSubmitted,
        targetId: 'task-1',
      );
      expect(calls, 0);
    });

    test('does nothing without a signed-in member', () async {
      var calls = 0;
      final client = NotifyClient(
        endpoint: 'https://notify.example/notify',
        idTokenProvider: () async => null,
        post: (_, _, _) async => calls++,
      );
      await client.notify(
        kind: NotifyClient.reportSubmitted,
        targetId: 'task-1',
      );
      expect(calls, 0);
    });

    test(
      'sends the event with the member token and no recipient list',
      () async {
        Uri? seenUrl;
        Map<String, String>? seenHeaders;
        String? seenBody;
        final client = NotifyClient(
          endpoint: 'https://notify.example/notify',
          idTokenProvider: () async => 'id-token',
          post: (url, headers, body) async {
            seenUrl = url;
            seenHeaders = headers;
            seenBody = body;
          },
        );
        await client.notify(
          kind: NotifyClient.blockerRaised,
          targetId: 'task-9',
        );
        expect(seenUrl.toString(), 'https://notify.example/notify');
        expect(seenHeaders?['Authorization'], 'Bearer id-token');
        expect(seenBody, contains('"kind":"blocker"'));
        expect(seenBody, contains('"targetId":"task-9"'));
        expect(seenBody, isNot(contains('token')));
      },
    );

    test('a failed send never reaches the caller', () async {
      final client = NotifyClient(
        endpoint: 'https://notify.example/notify',
        idTokenProvider: () async => 'id-token',
        post: (_, _, _) async => throw Exception('offline'),
      );
      await expectLater(
        client.notify(kind: NotifyClient.reviewDecided, targetId: 'report-3'),
        completes,
      );
    });
  });

  test('a build with no dart-define still has the Worker address', () {
    // The address is in the code, not only in the build command.
    expect(notifyEndpoint, isNotEmpty);
    expect(notifyEndpoint, contains('workers.dev'));
    expect(defaultNotifyEndpoint, notifyEndpoint);
    // The account endpoints hang off the same host: WorkerApi strips the
    // trailing /notify from this same address.
    expect(notifyEndpoint.endsWith('/notify'), isTrue);
  });
}
