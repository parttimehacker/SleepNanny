# IP-05/06 — Quick iPhone check

Install the Debug update over the existing app with your current signing team. Keep the existing app data. Use the saved manual shortcuts during the day. No overnight wait, notification test or Apple Health schedule change is needed.

1. Open SleepNanny. Check the icon, **Sleep session**, and existing lifecycle and charger receipts. Previously recorded test receipts can already appear in session status.
2. Run **SN Wind Down** once and return to SleepNanny. Expect **Open · Wind Down**. If an earlier session lacks Wake Up, confirm a new evening only if the displayed receipt really starts a separate rehearsal. Otherwise record the ambiguity.
3. Disconnect the Xcode cable. With the app active, place the phone on the wireless pad, then remove it. Check **Current power** and the session summary for both connection and disconnection. If desired, tap **Report parked (optional)** while unplugged. The report should leave disconnection visible.
4. Run **SN Bedtime**, reopen the app and check **Open · Overnight**. Run **SN Wake Up** and look for **Latest · completed** with the same start and both observations. Close and reopen the app. Check that the summary and both receipt histories remain intact.
5. In **Test Bench**, reset, advance 23 hours, emit Wind Down, replay the last event, emit Bedtime and advance one hour. At midnight UTC the same session should remain open. Emit Wake Up for completion. To try missing Wake Up, reset, emit Wind Down and use **Next evening · Wind Down**. Expect an incomplete prior session. Reset and verify real history is unchanged.

Report each step as pass, fail or not run. Keep personal times and logs private. If a receipt was saved but the session update failed, reopen to retry before invoking the shortcut again. Stop on a storage error that persists or any missing history.

A sample supports inference only at its observation time. A receipt does not verify actual sleep, location, charger identity or continuous coverage. Manual runs do not validate locked automation. The [G1 Revise record](G1.md) and all IP-02–04 deferrals remain in effect.
