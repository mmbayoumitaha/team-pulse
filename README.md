# TeamPulse

TeamPulse is a team task and daily report app for a student team: sub-tracks (channels) with leads, core and side tasks, daily reports with a minimum word count, blockers, alerts, an audit log, and CSV/Markdown export.

It runs from one Flutter codebase with `flutter_bloc` (Cubit) for state, Firebase Firestore for data and Cloud Messaging for push, and a GitHub Actions cron for the daily overdue check.

## Status

The data layer is in place: models, cubits, the policy engine, the audit service and the export service. The screens are not built yet, so `main.dart` shows a placeholder page. Nothing here has been run on a device.

Verified in this repository:

- `flutter analyze` reports no issues.
- `flutter test` passes (policy engine tests).
- `dart format` is clean.

Not verified: an Android build (no Android SDK here), an iOS build, and anything that talks to Firebase at runtime. No screen exists yet, so the app shows a placeholder page even when Firebase starts.

## Where the code came from

The Dart sources follow Amr's project spec (the "TeamPulse" PDF). Where the PDF cut a code block at a page break, the missing tail was completed to the Firestore schema in that document, without adding features:

- `AppConfigModel` itself was not printed, only the enums and the notification preference classes; the class was written from the `settings/app_config` fields in the spec.
- `ChannelFeedCubit.watchChannelTree` (the reports listener) and `createChannel` (which the `PolicyEngine` and `AuditService` imports in that file exist for).
- `TaskCubit.setBlocker` alert payload, `TaskModel.toMap`, `ReportModel.fromMap`/`toMap`, the end of `ReportCubit.submitReport`, and the end of `scripts/check_overdue.py`.

Everything else is as written in the PDF.

## Layout

```
lib/
  core/
    config/app_config_model.dart      app settings + notification preferences
    policies/policy_engine.dart       who may review a channel report, who may create channels
    services/audit_service.dart       writes audit_logs entries
    services/export_service.dart      reports to Markdown and CSV
  features/
    auth/      UserModel, AuthCubit (PIN login by SHA-256 hash, FCM token update)
    channels/  ChannelModel, ChannelFeedCubit (channel tree, report feed, create channel)
    tasks/     TaskModel, TaskCubit (watch, create, set blocker)
    reports/   ReportModel, ReportCubit (word count gate, submit for review)
  main.dart
scripts/check_overdue.py
.github/workflows/daily_overdue_check.yml
```

## Run it

```bash
flutter pub get
flutter run -d linux      # or: -d chrome, or a connected Android device
```

The app needs Firebase before it can start: `main.dart` calls `Firebase.initializeApp()`, which reads the platform config.

## Firebase

The project is created and its client config is committed.

| | |
| --- | --- |
| Project | `teampulse-bde39` (display name TeamPulse) |
| Plan | Spark, no billing |
| Project number | `149696955641` |
| Firestore | database `(default)`, Standard edition, production mode, location `me-central1` (Doha). The location cannot be changed later |
| Cloud Messaging | Firebase Cloud Messaging API (V1) enabled |
| Android app | `com.teampulse.team_pulse`, app id `1:149696955641:android:ed9aa390da5cf23fbb0e28` |
| Web app | `TeamPulse Web`, app id `1:149696955641:web:ed4f17289d45eb39bb0e28` |

Committed: `android/app/google-services.json` and `lib/firebase_options.dart` with the Android and web entries (client config, not secrets). The Google services Gradle plugin is applied in `android/settings.gradle.kts` and `android/app/build.gradle.kts`.

Still to do before real use:

1. **Firestore security rules.** `firestore.rules` is written and committed, but it is not deployed and has never been run against the database. Deploy it with `firebase deploy --only firestore:rules --project teampulse-bde39` (needs `npm i -g firebase-tools` and `firebase login`). Read the note at the top of the file first: it assumes a Firebase Auth identity, which the app does not have yet, so as written it denies everything.
2. **Other platforms.** `lib/firebase_options.dart` holds the Android and web apps. iOS, macOS and Windows need their apps registered plus `flutterfire configure`. Firebase does not support Linux desktop at all, so `flutter run -d linux` cannot reach Firestore or FCM.
3. **The cron's service account.** Project settings > Service accounts > Generate new private key, then store the JSON as the repository secret `FIREBASE_SERVICE_ACCOUNT_JSON`. Never commit it.

## Firestore data

| Collection | Key fields |
| --- | --- |
| `settings/app_config` | `dailyAlertHour`, `timezoneOffsetHours`, `minReportWords`, `blockerAudience`, `overdueMode`, `allowChannelLeadReview`, `lastOverdueRunDate` |
| `users/{userId}` | `name`, `pinHash` (SHA-256), `role`, `subTeam`, `fcmToken`, `streakDays`, `rejectRate` |
| `channels/{channelId}` | `name`, `parentId`, `path`, `subTeam`, `leadUserId` |
| `tasks/{taskId}` | `title`, `type`, `status`, `assignedTo`, `milestone`, `channelPath`, `dueDate`, `hasBlocker` |
| `reports/{reportId}` | `taskId`, `userId`, `channelPath`, `entryType`, `whatDone`, `whatLearned`, `tags`, `voiceUrl`, `status`, `rejectReason`, `wordCount` |
| `alerts/{alertId}` | `type`, `mode`, `audience`, `channelPath`, `message`, `createdAt` |
| `audit_logs/{logId}` | `actorId`, `actorName`, `action`, `target`, `before`, `after`, `createdAt` |

`AppConfigModel` defaults: 50 words minimum, alert hour 23, UTC offset +2, channel lead review off.

## Daily overdue check

`.github/workflows/daily_overdue_check.yml` runs `scripts/check_overdue.py` every hour on GitHub Actions. The script only acts when the local hour matches `settings/app_config.dailyAlertHour`, and only once per day (it writes `lastOverdueRunDate`). It marks core tasks that are not `pendingReview` or `approved` as `overdue`, writes an `alerts` entry, and sends an FCM notification: to the `team_alerts` topic in `broadcastNames` mode, or to each assignee's `fcmToken` in `directAndLeader` mode.

To run it by hand:

```bash
FIREBASE_SERVICE_ACCOUNT_JSON="$(cat service-account.json)" FORCE_RUN=1 python scripts/check_overdue.py
```
