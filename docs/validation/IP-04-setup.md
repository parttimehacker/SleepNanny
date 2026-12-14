# IP-04 — Daytime notification check

Run Debug on your iPhone, stop the debugger, then open SleepNanny from its icon. Under **Test notifications**, note permission and Focus conditions. If permission is undetermined and you agree, tap **Request Permission** once. If denied, record the status and leave delivery checks unrun. No need to change Focus or your sleep schedule.

1. **Immediate.** Tap **Send Test Reminder** with the app open. Look for a silent banner or Notification Center entry. Record what you actually saw. Clear the notice before continuing.
2. **Locked.** Tap **Schedule Test Reminder (60 seconds)**. Check **Pending test** and note the target time privately. Background the app and lock the phone. After the target time, check the lock screen and Notification Center for a new test reminder. Record whether it appeared without interaction and the approximate delay. Clear the notice.
3. **Cancel.** Under similar conditions, schedule again. Confirm pending, then tap **Cancel Pending Test Reminder** well before the target time. Tap **Refresh Test Status** if needed. Confirm pending clears, background and lock again, and check for any new notice after the original target time.

Report PASS, FAIL or NOT RUN for each, plus permission, Focus, approximate timing and any error. Keep device IDs, logs and exact times private. To clean up, cancel any pending test and clear delivered notices manually.

## Limits

Scheduling again replaces the pending scheduled test. An immediate request is separate. iOS acceptance or an empty pending list cannot establish visible delivery. Focus, notification settings and summaries can delay or suppress presentation. Cancellation can race delivery and cannot retract a delivered notice.

**Test Bench** is isolated. Schedule a virtual reminder, choose **Simulate parking** or **Simulate override**, then advance one minute. It should remain canceled. Reset clears the simulation only.

Real parking and override suppression, near-deadline races, delayed delivery and an overnight cutoff remain unverified for integrated validation, subject to owner approval. No automatic overnight reminders are enabled. IP-02 and IP-03 deferrals remain open. A daytime check cannot establish overnight reliability or pass G1.
