# TeamPulse

TeamPulse is planned as a team task and daily report app. The code is being assembled; this repository currently contains only the initial Flutter scaffold and empty source placeholders.

## Planned scope

- Roles: `leader`, `subLead`, and `member`.
- Task lifecycle: `todo` → `inProgress` → `pendingReview` → `approved` or `rejected`.
- Daily reports require at least 50 words combined across `whatDone` and `whatLearned`. Rejecting a report requires a reason.
- Overdue task handling.
- Firebase Cloud Messaging notifications and offline cache.
- CSV and Markdown export.
- Dark mode by default, English LTR by default, with an Arabic RTL switch.

No Firebase project or Firebase configuration is included. No business logic, cron script, or workflow has been added yet.
