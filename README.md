# TeamPulse

TeamPulse is a team task and daily report app for a student team: sub-tracks (channels) with leads, core and side tasks, daily reports with a minimum word count, blockers, alerts, an audit log, and CSV/Markdown export.

It runs from one Flutter codebase with `flutter_bloc` (Cubit) for state, Firebase Firestore for data and Cloud Messaging for push, and a GitHub Actions cron for the daily overdue check.

## Status

The data layer and the screens are in place. What runs today:

- Login with name and PIN. The app derives an email from the name (`ahmed.ali@teampulse.app`), signs in with Firebase Email/Password, and creates the account on the first sign-in. The member never sees an email field. The PIN is the account password, so it must be at least 6 characters.
- Membership is the `users/{email}` document. A signed-in user with no such document is signed out and told to ask the leader.
- Channels list, and a channel view with All / Voice / Knowledge tabs.
- Tasks: list, create (core tasks for leader and sub-lead, side tasks for anyone), start, blocker button with audience choice, and report submission.
- Reports: submit with a live word counter against `minReportWords`, approve or reject with a mandatory reason. Rejecting sends the task back to overdue.
- Profile: the member's reports, approval progress and history.
- Settings: team settings for the leader, member management with role changes, and per-member notification preferences.

Verified in this repository:

- `flutter analyze` reports no issues.
- `flutter test` passes (policy engine and login-identity tests).
- `dart format` is clean.

Not verified: no Android build, no iOS build, and no run on a device or emulator, so no screen has been seen rendering. Nothing has been exercised against the live Firebase project.

## Where the code came from

The Dart sources follow Amr's project spec (the "TeamPulse" PDF). Where the PDF cut a code block at a page break, the missing tail was completed to the Firestore schema in that document, without adding features:

- `AppConfigModel` itself was not printed, only the enums and the notification preference classes; the class was written from the `settings/app_config` fields in the spec.
- `ChannelFeedCubit.watchChannelTree` (the reports listener) and `createChannel` (which the `PolicyEngine` and `AuditService` imports in that file exist for).
- `TaskCubit.setBlocker` alert payload, `TaskModel.toMap`, `ReportModel.fromMap`/`toMap`, the end of `ReportCubit.submitReport`, and the end of `scripts/check_overdue.py`.

Everything else is as written in the PDF.

## Design system

All styling comes from `lib/core/theme/tokens.dart` (colours, spacing, radii, motion, type scale) and `lib/core/ui/app_ui.dart` (top bar, bottom nav, cards, status chips, word meter, buttons in three weights, fields, selects, empty, error and skeleton states). Screens use those and nothing else.

- Three palettes, each with a light and a dark set, in `lib/core/theme/palette.dart`: Warm Sand (charcoal / bronze-amber, paper / burnt sienna), Forest Sage (green-black / sage, paper / deep moss) and Plum Clay (aubergine-black / dusty clay, warm white / deep plum). No blue anywhere.
- The palette and the mode (System / Light / Dark) are picked in Settings, stored on the device with `shared_preferences`, and applied through `AppColors`, so every screen follows them. Mode defaults to System.
- IBM Plex Sans Arabic for both scripts, so the Arabic pass shares the Latin family.
- One motion constant (240ms, ease out) for the nav indicator, meters and chips.
- Borders and surface tints instead of shadows.
- Padding is `EdgeInsetsDirectional` throughout and the chevron flips with `Directionality`, so the RTL pass needs no layout rewrite.

`test/golden/` renders each screen to a PNG at 390x844 with the real fonts. Those tests are tagged `golden` and skipped by default, because pixel comparisons depend on the machine; run them with `flutter test --run-skipped --tags golden`.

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

1. **Firestore security rules.** `firestore.rules` is written and committed, but it is not deployed and has never been run against the database. Deploy it with `firebase deploy --only firestore:rules --project teampulse-bde39` (needs `npm i -g firebase-tools` and `firebase login`). Membership is the `users/{email}` document: no document means no access, only a leader creates members or changes roles, and a member may change only their own FCM token, streak and notification preferences.
2. **Enable Email/Password sign-in** in the Firebase console (Authentication > Sign-in method). Without it every login fails.
3. **Create the first leader by hand.** The app cannot create a member document, so add `users/ahmed.ali@teampulse.app` in the console with `name`, `role: "leader"` and `subTeam` before the first sign-in.
5. **Other platforms.** `lib/firebase_options.dart` holds the Android and web apps. iOS, macOS and Windows need their apps registered plus `flutterfire configure`. Firebase does not support Linux desktop at all, so `flutter run -d linux` cannot reach Firestore or FCM. An unofficial package such as `firebase_desktop_dart`, or calling the REST API directly, is the workaround; neither is used or tested here.
4. **The cron's service account.** Project settings > Service accounts > Generate new private key, then store the JSON as the repository secret `FIREBASE_SERVICE_ACCOUNT_JSON`. Never commit it.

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
