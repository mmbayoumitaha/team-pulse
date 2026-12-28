# TeamPulse

TeamPulse is a team task and daily report app for a student team: sub-tracks (channels) with leads, core and side tasks, daily reports with a minimum word count, blockers, alerts, and an audit log. Channel and member management is a leader's job, and notifications go out through a Cloudflare Worker.

It runs from one Flutter codebase with `flutter_bloc` (Cubit) for state, Firebase Firestore for data and Cloud Messaging for push, and a Cloudflare Worker (free plan) for notifications and the daily overdue sweep.

## Status

The data layer and the screens are in place. What runs today:

- A PIN is six digits or more, digits only, checked by the Worker on account creation and on a PIN change, because the app's field is a numeric keypad and a letter PIN could never be typed on a phone.
- Login with name and PIN. The app derives an email from the name (the rule in `workers/notify/src/name_to_email.js`) and signs in with Firebase Email/Password. The member never sees an email field, and the app never creates an account: a leader does, through the Worker. A sign-in with no account says so and stops.
- Membership is the `users/{email}` document. A signed-in user with no such document is signed out and told to ask the leader.
- First sign-in with a leader-set PIN lands on a change-PIN screen that cannot be skipped; the Worker changes the password and clears the flag. A missing `mustChangePin` means false, so an older member document needs no migration.
- Channels list with create / edit / hand to another lead / delete for a leader, and a channel view with All / Voice / Knowledge tabs.
- Tasks: list, create (core tasks for leader and sub-lead, side tasks for anyone), start, blocker button with audience choice, and report submission.
- Reports: submit with a live word counter against `minReportWords`, approve or reject with a mandatory reason. Rejecting sends the task back to overdue.
- Profile: the member's reports, approval progress and history.
- Settings: team settings for the leader, member management (add with a temporary PIN, reset a PIN, remove, change role), and per-member notification preferences. Removing a member hands back what they held: the channels they led go to the team and their open tasks are left unassigned, while their reports stay as history.
- Only a leader creates, renames or deletes a channel. A sub-lead works inside a channel with tasks and reports. Deleting a channel takes its branches, tasks, the reports filed under them and the alerts those tasks raised with it.
- A tap on a push opens the task it is about, for report, blocker and overdue events, and the report's task for a review.

Verified in this repository:

- `flutter analyze --fatal-infos` reports no issues.
- `flutter test` passes: 100 tests over the rules text, the rules' coverage of every collection the app uses, the name-to-email table, the Worker source, the channel path, the nav indicator, the policy engine, the push token's home, the notify client and the screens that can run headless.
- `flutter test test/golden --run-skipped` renders every screen to a PNG at 390x844 with the real fonts and passes.
- `node --check workers/notify/src/index.js` and `node --test workers/notify/test/*.test.mjs` pass. (Node 22 will not take the bare directory.)

Deployed and outside this repository's checks: the Firestore rules were published from a Cloud Shell session with the Rules API, the notification Worker is live, and an Android debug APK was built on a machine with the Android SDK. Republishing is needed after any change to `firestore.rules` or `workers/notify`.

The Worker address is written into `lib/core/services/notify_client.dart` as the default, so a plain `flutter build apk --release` still sends notifications and can call the member endpoints; `--dart-define=NOTIFY_ENDPOINT=...` overrides it for a different deployment. The account endpoints hang off the same address with `/notify` stripped.

Release signing: `android/app/build.gradle.kts` reads `android/key.properties` (gitignored) and signs the release build with the keystore it names; with no such file it falls back to the debug key, so a fresh clone still builds.

Not verified: no iOS build, and no run on a device or emulator from here, so the APK's screens have not been exercised by this repository. The Worker's endpoints have not been called against the live project.

## Where the code came from

The Dart sources follow Amr's project spec (the "TeamPulse" PDF). Where the PDF cut a code block at a page break, the missing tail was completed to the Firestore schema in that document, without adding features:

- `AppConfigModel` itself was not printed, only the enums and the notification preference classes; the class was written from the `settings/app_config` fields in the spec.
- `ChannelFeedCubit.watchChannelTree` (the reports listener) and `createChannel` (which the `PolicyEngine` and `AuditService` imports in that file exist for).
- `TaskCubit.setBlocker` alert payload, `TaskModel.toMap`, `ReportModel.fromMap`/`toMap`, and the end of `ReportCubit.submitReport`.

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
    services/notify_client.dart       fire-and-forget event to the Worker
    services/worker_api.dart          account calls: add, reset PIN, remove, change PIN
    services/push_service.dart        Android channel, permission, token, foreground message
  features/
    auth/      UserModel, AuthCubit (Firebase Email/Password behind name + PIN,
               push token in users/{id}/private/push, change-PIN screen)
    channels/  ChannelModel, ChannelFeedCubit (channel tree, report feed, create channel)
    tasks/     TaskModel, TaskCubit (watch, create, set blocker)
    reports/   ReportModel, ReportCubit (word count gate, submit for review)
  main.dart
workers/notify/src/index.js          notify, member accounts, hourly sweep
workers/notify/src/name_to_email.js  the one name-to-email rule
workers/notify/test/                 node --test for that rule
workers/notify/wrangler.toml
workers/notify/README.md             deploy steps and the secret to set
shared/name_to_email_cases.json      the table both sides are tested against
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

Where the project stands:

1. **Firestore security rules.** `firestore.rules` is committed and deployed. It is not executed by any test here: there is no emulator, so `test/rules_test.dart` checks its shape statically. Republish after any change.
2. **Email/Password sign-in** must be on in the console (Authentication > Sign-in method). Without it every login fails.
3. **The first leader.** Their Auth account is created once with the Admin API, with a temporary PIN, because no leader exists yet to create it through the Worker. The member document for them is `users/mohamed.bayoumi@teampulse.app`, name "Mohamed Bayoumi", role `leader`, subTeam `software`. They change the PIN on first sign-in like everyone else.
4. **Other platforms.** `lib/firebase_options.dart` holds the Android and web apps. iOS, macOS and Windows need their apps registered plus `flutterfire configure`. Firebase does not support Linux desktop at all, so `flutter run -d linux` cannot reach Firestore or FCM. An unofficial package such as `firebase_desktop_dart`, or calling the REST API directly, is the workaround; neither is used or tested here.

## Firestore data

| Collection | Key fields |
| --- | --- |
| `settings/app_config` | `dailyAlertHour`, `timezoneOffsetHours`, `minReportWords`, `blockerAudience`, `overdueMode`, `allowChannelLeadReview`, `lastOverdueRunDate` |
| `users/{userId}` | `name`, `role`, `subTeam`, `streakDays`, `rejectRate`, `mustChangePin`, `notificationPrefs` |
| `users/{userId}/private/push` | `fcmToken`, `updatedAt` — only its owner and the Admin SDK can read it |
| `channels/{channelId}` | `name`, `parentId`, `path`, `subTeam`, `leadUserId` |
| `tasks/{taskId}` | `title`, `type`, `status`, `assignedTo`, `milestone`, `channelPath` (channel **ids**, root first), `dueDate`, `hasBlocker`, `blockerNote`, `blockerBy` |
| `reports/{reportId}` | `taskId`, `userId`, `channelPath`, `entryType`, `whatDone`, `whatLearned`, `tags`, `voiceUrl`, `status`, `rejectReason`, `wordCount` |
| `alerts/{alertId}` | `type`, `taskId`, `audience`, `channelPath`, `message`, `createdAt` |
| `audit_logs/{logId}` | `actorId`, `actorName`, `action`, `target`, `before`, `after`, `createdAt` |

`AppConfigModel` defaults: 50 words minimum, alert hour 23, UTC offset +2, channel lead review off.

## Notifications and the daily check

`workers/notify` is a Cloudflare Worker with two jobs.

- `POST /notify` takes one event from the app (`report`, `blocker` or `review` with the task or report id), checks the caller's Firebase ID token against Google's signing keys, reads the caller and their role from Firestore, works out the recipients and the wording itself, and sends with FCM HTTP v1. The app never sends a recipient list or message text, so a modified client cannot make the Worker message anyone.
- A Cron Trigger runs every hour. Each member gets their daily reminder in their own local hour (from `dailyAlertHour` and `timezoneOffsetHours`), and once a day the sweep marks late core tasks `overdue`, writes an `alerts` entry and notifies the assignee, plus the leaders in `broadcastNames` mode.

The app's call is fire and forget: it never blocks or fails the write that triggered it, and the hourly sweep catches anything a missed call left behind. `settings/app_config.lastOverdueRunDate` keeps the sweep to once a day.

Deploy and secret steps: `workers/notify/README.md`.

## Accounts and the first sign-in

The app never creates an Auth account. A member's account is made by the
Worker, by a leader, so nobody can claim a member's name by signing in first.

| Endpoint | Who calls it | What it does |
| --- | --- | --- |
| `POST /members` | a leader | derives the email from the name, creates the Auth user with the temporary PIN the leader typed, creates `users/{email}` with `mustChangePin: true` |
| `POST /members/pin` | a leader | sets a new temporary PIN and raises `mustChangePin` again |
| `POST /members/delete` | a leader | deletes the Auth user and the member document, so re-adding a name cannot resurrect old credentials |
| `POST /pin` | the member | sets their own PIN and clears `mustChangePin`; the app never calls Auth for a password change |

`mustChangePin` is not writable from the app at all: the rules refuse any update
that touches it, and only the Worker (Admin SDK) raises or clears it. A member
who signs in with the flag set lands on the change-PIN screen and cannot leave
it until the Worker accepts a new PIN.

The name-to-email rule lives in `workers/notify/src/name_to_email.js` and is
tested on both sides against the same table, `shared/name_to_email_cases.json`:
`flutter test test/name_to_email_test.dart` and
`node --test workers/notify/test/name_to_email.test.mjs`.

The first leader has no way to sign in until an account exists for them, so
their Auth user is created once by hand with the Admin API, with a temporary
PIN they change on first sign-in like everyone else.

### What has not been run

The Worker passes `node --check` and has no tests of its own. It has never been deployed, so the ID-token check, the OAuth exchange with the service account and the FCM send are unexercised against the real project. The app-side client has unit tests for its fire-and-forget behaviour, but no notification has been delivered to a device from this repository.
