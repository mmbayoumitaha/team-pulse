# TeamPulse

TeamPulse is a team task and daily report app for a student team: sub-tracks (channels) with leads, core and side tasks, daily reports with a minimum word count, blockers, alerts, an audit log, and CSV/Markdown export.

It runs from one Flutter codebase with `flutter_bloc` (Cubit) for state, Firebase Firestore for data and Cloud Messaging for push, and a GitHub Actions cron for the daily overdue check.

## Status

The data layer is in place: models, cubits, the policy engine, the audit service and the export service. The screens are not built yet, so `main.dart` shows a placeholder page. Nothing here has been run on a device.

Verified in this repository:

- `flutter analyze` reports no issues.
- `flutter test` passes (policy engine tests).
- `dart format` is clean.

Not verified: an Android build (no Android SDK here), an iOS build, and anything that talks to Firebase, because no Firebase project existed when the code was written.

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

## Firebase setup

No keys are committed. To run against a project you must supply:

1. **`android/app/google-services.json`** from Firebase console > Project settings > Your apps > Android app `com.teampulse.team_pulse`. Put it in `android/app/`, then apply the Google services plugin in `android/app/build.gradle.kts`:
   - in `plugins { }` add `id("com.google.gms.google-services")`
   - in the root `android/settings.gradle.kts` `plugins { }` add `id("com.google.gms.google-services") version "4.4.2" apply false`
2. **`lib/firebase_options.dart`** from `dart pub global activate flutterfire_cli` then `flutterfire configure`. After that, `main.dart` can pass the options explicitly: `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`. On Android and iOS the platform files are enough; the explicit options are needed for web and desktop.
3. **Firestore** in production mode, and Cloud Messaging enabled.
4. **A service account JSON** for the cron, added to GitHub as the repository secret `FIREBASE_SERVICE_ACCOUNT_JSON`. Never commit it. Project settings > Service accounts > Generate new private key.
5. **Firestore security rules.** The default "production mode" rules deny every read and write, so the app cannot talk to Firestore until rules are written for `users`, `channels`, `tasks`, `reports`, `alerts`, `audit_logs` and `settings`. This is still to do.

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
