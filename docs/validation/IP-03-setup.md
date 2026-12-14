# IP-03 — Quick iPhone check

Use the Debug build with your existing signing team. Keep exact times and personal records private.

1. **Current power.** Disconnect the Xcode cable so it cannot supply power. Open SleepNanny and compare the percentage with your iPhone. With the app visible, place it on the wireless pad once, wait for the device charging indication, then remove it. Note the displayed states and whether the observation time updates. Report unavailable or unexpected readings as observed.
2. **Manual receipts.** In Shortcuts, tap + and search for SleepNanny’s **Record Charger Event**. Set **Event** to **Connected** and save as **SN Connected**. Make a second shortcut named **SN Disconnected** with **Disconnected** selected. Run each once by hand. Under **Recent charger receipts**, check the event, App Intent source and receipt time. A UIKit reading can disagree with a manual call. Reopen after closing the app and confirm both rows and your existing **Lifecycle receipts** remain.
3. **Simulation.** Open **Test Bench**, tap **Advance 1 minute**, select **Charging** under **Synthetic power**, enable **Known battery level**, adjust it and tap **Record synthetic power**. Check the virtual time and reading. Tap **Reset simulation** and return home. **Refresh power and receipts** should show unchanged receipt history.

## One-time automatic setup

In Shortcuts → Automation → + → Charger, save two separate automations. Select **Run Immediately** or its equivalent and choose the matching shortcut (or use Run Shortcut). Use a fixed choice without prompts. Allow execution while locked if offered without changing device security.

| Charger trigger | Shortcut |
|---|---|
| Is Connected | SN Connected |
| Is Disconnected | SN Disconnected |

See Apple’s [setting triggers](https://support.apple.com/en-lamr/guide/shortcuts/apde31e9638b/ios) and [automation setup](https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios).

If convenient, open the app once without the debugger, background it and lock the phone. Place it on the pad, wait for charging, then remove it while still locked. Unlock and check for two new receipts before unlock. Compare one wired cycle if convenient. Keep manual and automatic results separate. A receipt alone cannot verify the caller, charger type, location, physical removal or uninterrupted charging.

Report pass, fail or untested for each check, including lock/app state, any prompt, missing or duplicate receipt and approximate delay. No need to drain the battery, change charge limits, interrupt power, reboot or disturb sleep. Full, limited, optimized or thermal charging, interruptions, suspension, force-quit, restart and pre-first-unlock remain unverified unless observed. Any deferral requires owner approval. One cycle cannot establish overnight reliability.
