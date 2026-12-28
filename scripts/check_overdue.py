from datetime import datetime, timezone, timedelta
import json
import os
import firebase_admin
from firebase_admin import credentials, firestore, messaging

service_info = json.loads(os.environ["FIREBASE_SERVICE_ACCOUNT_JSON"])
cred = credentials.Certificate(service_info)
firebase_admin.initialize_app(cred)
db = firestore.client()

config_ref = db.collection("settings").document("app_config")
config_doc = config_ref.get()
config = config_doc.to_dict() if config_doc.exists else {}

target_hour = int(config.get("dailyAlertHour", 23))
tz_offset = int(config.get("timezoneOffsetHours", 2))
overdue_mode = config.get("overdueMode", "broadcastNames")

now_local = datetime.now(timezone.utc) + timedelta(hours=tz_offset)
today_key = now_local.strftime("%Y-%m-%d")

if os.environ.get("FORCE_RUN") != "1":
    if now_local.hour != target_hour:
        print(f"Skipping: local hour {now_local.hour} != target {target_hour}")
        raise SystemExit(0)
    if config.get("lastOverdueRunDate") == today_key:
        print(f"Skipping: already ran for {today_key}")
        raise SystemExit(0)

tasks = db.collection("tasks").where("type", "==", "core").stream()
missing_user_ids = set()

for doc in tasks:
    data = doc.to_dict()
    if data.get("status", "todo") not in ("pendingReview", "approved"):
        doc.reference.update({"status": "overdue"})
        if data.get("assignedTo"):
            missing_user_ids.add(data["assignedTo"])

users_map = {u.id: u.to_dict() for u in db.collection("users").stream()}

if missing_user_ids:
    names = [users_map.get(uid, {}).get("name", uid) for uid in missing_user_ids]
    body = f"Pending core tasks: {', '.join(names)}"

    db.collection("alerts").add(
        {
            "type": "overdue_broadcast",
            "mode": overdue_mode,
            "message": body,
            "userIds": list(missing_user_ids),
            "createdAt": firestore.SERVER_TIMESTAMP,
        }
    )

    if overdue_mode == "broadcastNames":
        messaging.send(
            messaging.Message(
                notification=messaging.Notification(
                    title="Daily Task Alert", body=body
                ),
                topic="team_alerts",
            )
        )
    else:
        for uid in missing_user_ids:
            token = users_map.get(uid, {}).get("fcmToken")
            if token:
                messaging.send(
                    messaging.Message(
                        notification=messaging.Notification(
                            title="Daily Task Alert", body=body
                        ),
                        token=token,
                    )
                )
else:
    print("No overdue core tasks.")

config_ref.update({"lastOverdueRunDate": today_key})
print(f"Done for {today_key}")
