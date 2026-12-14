# IP-07/08 — Daytime iPhone check

Install Debug over the existing app. Keep your current data, sleep schedule and Focus settings. Use the saved SN shortcuts during the day. Disconnect the debugger and cable. In **Parking coaching**, note the mode, permission and Focus conditions. Permission is requested only through **Request Permission** under test notifications. Do not use the test reminder buttons as evidence of coaching.

1. **Prepare.** Check that prior receipts and session history remain. Finish a known open rehearsal with **SN Wake Up** if needed. If the session is ambiguous, storage is inaccessible or permission is unavailable, report that limitation. Do not override a personal pause just to test.
2. **Successful parking.** With Active mode and charging or full shown on the pad, run **SN Wind Down** once. Check for silence and the coaching reason. End with **SN Wake Up**. Clear old notices before the next check.
3. **Unplugged.** Remove the phone from the pad and confirm Unplugged. Run **SN Wind Down** once. Check separately for an accepted request in the app and one silent parking notice on the phone. Note if Focus hides or delays it. A manual invocation has the same caller uncertainty as an automation.
4. **Control and recovery.** Choose **Change coaching → Silence tonight**. Check the mode and pending status. Close and reopen the app to verify persistence. If nothing was pending, record that fact. It cannot establish physical cancellation. Run **SN Bedtime**, then **Resume**. Confirm no new request after Bedtime. End with **SN Wake Up** and clear notices.
5. **Compressed rehearsal.** In **Test Bench**, reset, select **Unplugged** under Synthetic power, then **Emit synthetic Wind Down**. Expect one simulated request. Under **Simulated coaching**, advance 10 minutes with fresh power for a second. Select Charging and record synthetic power to exercise cancellation. Advance past 20 minutes, record unplugged power and check that the budget does not increase. Try a pause or suspension in simulation and reset. Virtual controls never change real permissions or send real reminders.

Report PASS, FAIL or NOT RUN for each step, with approximate delays and sanitized conditions only. Stop and report unwanted nighttime coaching or a failure to respect a pause as a blocker.

The prototype uses only immediate requests. Permission, OS acceptance, actual presentation and cancellation are separate observations. A delivered alert cannot be recalled. Follow-ups require actual execution with fresh evidence. No background timer, Apple bedtime inference or overnight reliability is established.

[G1 Revise](G1.md) and the deferred requirements in [IP-02](IP-02.md), [IP-03](IP-03.md), [IP-04](IP-04.md) and [IP-05/06](IP-05-06.md) remain open. Integrated validation must revisit automatic follow-ups, missed or ambiguous evening signals, locked and protected storage, cancellation races and cutoff behavior before G2.
