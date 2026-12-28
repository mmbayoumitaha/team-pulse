import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:team_pulse/core/config/app_config_model.dart';
import 'package:team_pulse/core/i18n/strings.dart';
import 'package:team_pulse/core/ui/in_app_alert.dart';

RemoteMessage _message(String kind, String title, String body) => RemoteMessage(
  notification: RemoteNotification(title: title, body: body),
  data: {'kind': kind},
);

Widget _app(Stream<RemoteMessage> stream, UserNotificationPrefs prefs) =>
    MaterialApp(
      localizationsDelegates: const [
        AppStringsDelegate(),
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: InAppAlertHost(
        prefs: prefs,
        stream: stream,
        child: const Scaffold(body: Text('behind')),
      ),
    );

void main() {
  testWidgets('a blocker pops up over the app while it is open', (
    tester,
  ) async {
    final stream = StreamController<RemoteMessage>.broadcast();
    addTearDown(stream.close);
    await tester.pumpWidget(_app(stream.stream, const UserNotificationPrefs()));
    await tester.pumpAndSettle();

    stream.add(_message('blocker', 'Blocker', 'The pump is stuck'));
    await tester.pumpAndSettle();

    expect(find.text('Blocker'), findsOneWidget);
    expect(find.text('The pump is stuck'), findsOneWidget);
  });

  testWidgets('a member who turned the popup off gets no dialog', (
    tester,
  ) async {
    final stream = StreamController<RemoteMessage>.broadcast();
    addTearDown(stream.close);
    const prefs = UserNotificationPrefs(
      blocker: NotificationChannelPref(popup: false),
    );
    await tester.pumpWidget(_app(stream.stream, prefs));
    await tester.pumpAndSettle();

    stream.add(_message('blocker', 'Blocker', 'The pump is stuck'));
    await tester.pumpAndSettle();

    expect(find.text('Blocker'), findsNothing);
    expect(find.text('behind'), findsOneWidget);
  });

  testWidgets('one event type can be muted without touching the others', (
    tester,
  ) async {
    const prefs = UserNotificationPrefs(
      blocker: NotificationChannelPref(sound: false, popup: false),
    );
    expect(NotificationChannelPref.soundFor(prefs, 'blocker'), isFalse);
    expect(NotificationChannelPref.popupFor(prefs, 'blocker'), isFalse);
    expect(NotificationChannelPref.soundFor(prefs, 'overdue'), isTrue);
    // reportSubmitted ships with its device notification off by default, which
    // is the existing behaviour and stays: the member hears about their own
    // submission only if they turn it on.
    expect(NotificationChannelPref.pushFor(prefs, 'report'), isFalse);
    expect(NotificationChannelPref.popupFor(prefs, 'report'), isTrue);
  });

  test('an older document without the new keys defaults them on', () {
    final prefs = UserNotificationPrefs.fromMap({
      'blocker': {'push': true},
    });
    expect(prefs.blocker.popup, isTrue);
    expect(prefs.blocker.sound, isTrue);
  });
}
