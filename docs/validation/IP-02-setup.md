# IP-02 — Owner validation on iPhone

Use the Debug build on your iPhone. Keep personal times, logs, screenshots and device identifiers private. Record only conditions, results and rounded offsets for review. The steps below are pending until observed.

## 1. Install and check discovery

1. Open SleepNanny.xcodeproj, select SleepNanny and your iPhone using your existing signing team, then Run. Unlock normally after any restart. Confirm **Lifecycle receipts** is readable. Pull down to refresh if needed.
2. In Shortcuts, create a shortcut (+). Search actions for **Record Sleep Lifecycle Event** under SleepNanny. Tap the Event parameter. Confirm **Wind Down**, **Bedtime** and **Wake Up** appear. Select a fixed choice for each shortcut, never Ask Each Time.
3. Save three one-action shortcuts named **SN Wind Down**, **SN Bedtime** and **SN Wake Up**, each with its matching choice. If the editor displays “Record [Event] in SleepNanny”, check the selected value. If discovery or a choice fails, record the missing item and stop that check.

## 2. Manual path and persistence (test evidence only)

Run each shortcut once by hand while unlocked. Resolve normal first-use prompts while awake. After each run, return to SleepNanny. Expect one new matching row, local receipt time near invocation, App Intent provenance and unknown trigger time. A Shortcuts error, missing row, duplicate or unexpected kind is a finding. Do not treat an old row as success.

Stop the Debug session in Xcode and reopen the app from its icon without reinstalling. Check that the rows remain. Leave the debugger disconnected for automation checks. Optionally compare the home log before and after using Test Bench → Advance 1 minute → each synthetic lifecycle button → Reset simulation. Only the virtual log should change.

## 3. Locked automatic path (test evidence only)

1. While awake, open Shortcuts → Automation → + → Time of Day. Pick a time a few minutes ahead. Select **Run Immediately** or the equivalent automatic option. Choose **SN Bedtime** or use Run Shortcut with that fixed shortcut. Save. Do not add prompts or Open App. Leave device security intact.
2. Note the current newest receipt. Background SleepNanny without swiping it away. Lock the phone after normal unlock, leave it locked through the trigger and allow a short margin. Do not interact to make the action run.
3. Unlock, return to SleepNanny and check for one new Bedtime receipt. Compare receipt time against the trigger and unlock times privately. Record any prompt, app opening, error, duplicate, delay or missing receipt. A receipt only after unlocking does not establish locked delivery. Check that the row survives relaunch.
4. **Delete or disable the temporary automation**, including after a failure. Keep the shortcut for the real Sleep automation. This exercise cannot establish Apple Sleep delivery.

## 4. Actual Apple Sleep automations

Check the active sleep schedule, Wind Down interval and Wake Up alarm in Apple Health. If the alarm is disabled or a trigger is unavailable, document it and ask for an owner decision. Do not substitute a time-based trigger or add an alarm just for testing.

In Shortcuts → Automation → + → Sleep, create each automation separately. Select the trigger, choose automatic execution as above, select the matching saved shortcut and save. Disable optional run notifications where offered to avoid disturbing sleep. Do not weaken lock settings. If confirmation is required, record that limitation.

| Apple Sleep trigger | Shortcut | Event |
|---|---|---|
| Wind Down Begins | SN Wind Down | Wind Down |
| Bedtime Begins | SN Bedtime | Bedtime |
| Waking Up | SN Wake Up | Wake Up |

Observe a normal evening through morning without waking to check the phone. Avoid manual runs during this window. Compare receipts with expected Apple Health times the next morning. Waking Up refers to the Wake Up alarm and cannot establish actual waking. The action receives only the chosen event. It cannot verify the caller, planned schedule or trigger instant. Offsets from expected times are not measured delivery latency.

With your consent, adjust one convenient upcoming sleep in Apple Health only, using a next-sleep-only edit if available. Check which expected times actually changed. Observe the affected real trigger(s) against the revised times without editing SleepNanny or Shortcuts. Note missing or extra events at the old and new times. Restore the schedule if needed. If inconvenient, leave this check pending.

## 5. Report back

Use one row per manual choice, temporary automation, real trigger and affected adjusted trigger. Use unknown for unobserved states. Do not infer suspension from a locked screen.

| Evidence type / event | Locked? | App state | Automatic without interaction? | Receipt count / offset in minutes | Survived relaunch? | Pass, fail or pending / gap |
|---|---|---|---|---|---|---|
| | | | | | | |

Include iOS version, discovery result, any protection or save error and whether the temporary automation was removed. Record force-quit delivery, restart and pre-first-unlock as untested unless actually observed. Only repeat a failed or ambiguous essential check. No need to share raw records.

Apple references: [Automation setup](https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios) and [event triggers](https://support.apple.com/guide/shortcuts/event-triggers-apd932ff833f/ios).
