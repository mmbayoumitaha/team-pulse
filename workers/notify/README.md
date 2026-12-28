# TeamPulse notifications Worker

One Worker on the Cloudflare free plan does two jobs:

- `POST /notify` takes one event from the app, checks the caller's Firebase ID
  token, reads the caller and their role from Firestore, works out who should
  hear about the event and what the notification says, then sends it with FCM
  HTTP v1. The app never sends a recipient list or message text, so a modified
  client cannot make the Worker message anyone.
- A Cron Trigger runs every hour. Each member gets their daily reminder in
  their own local hour, and the overdue sweep marks late core tasks as
  `overdue` once a day. Anything the app's fire-and-forget call missed is
  caught here.

## Deploy

You need a Cloudflare account (free plan is enough) and Node for `wrangler`.

```bash
npm i -g wrangler
wrangler login
cd workers/notify

# The service account JSON goes in as a secret, never in a file in the repo.
# Firebase console > Project settings > Service accounts > Generate new private key.
wrangler secret put FIREBASE_SERVICE_ACCOUNT_JSON

wrangler deploy
```

Then point the app at it:

```bash
flutter run --dart-define=NOTIFY_ENDPOINT=https://teampulse-notify.<account>.workers.dev/notify
```

`wrangler deploy` prints the Worker URL. Nothing else needs configuring: the
project id is the `FIREBASE_PROJECT_ID` var in `wrangler.toml`, and the
service account supplies both the FCM send permission and read access to
Firestore.

## What the Worker needs in Firestore

- `users/{email}` with `role` (`leader`, `subLead`, `member`) and `fcmToken`.
- `channels/{id}` with `leadUserId`, and `tasks` with `channelPath`.
- `settings/app_config` for `dailyAlertHour`, `timezoneOffsetHours` and
  `overdueMode`.

## Checks

`node --check src/index.js` passes. The Worker has not been deployed, and it
has not been run against the real Firebase project: the ID-token check, the
OAuth exchange and the FCM send all need the deployed secrets to exercise.
