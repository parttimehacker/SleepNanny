# SleepNanny — Test Strategy

| Field | Value |
|---|---|
| Document version | 1.2 |
| Status | Appearance revision for owner review; prior baseline accepted |
| Date | December 13, 2026 |
| Product owner | Dave Wilson |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Related documents | PROJECT.md, PRODUCT.md |

## 1. Purpose

SleepNanny depends on overnight timing, charging transitions and Apple platform lifecycle behavior. Waiting for actual nights or battery charge cycles to test every software change would make iterative development impractical. Testability is a first-class architectural requirement.

**Engineering rule:** No SleepNanny business rule shall require real-world time to pass, actual charging or discharging, or personal sleep data in order to be tested. Real-device platform behavior and behavioral effectiveness are separate validation obligations.

## 2. Approved direction

- ADR-009: External time and device dependencies shall be injectable.
- ADR-010: Production and simulation shall share the same deterministic domain engine.
- ADR-011: Structured diagnostic events shall support reproducible testing.
- ADR-012: Simulation data shall be isolated from production data.

ADR identifiers are reserved for subsequent formal records. The implementation details below are proposed, not completed or experimentally verified.

## 3. Architecture for testability

Domain decisions consume explicit events and supplied time, producing state transitions and effects. A coordinator executes effects through injected services. Domain tests do not depend on UIKit, HealthKit, actual notifications or real-time waiting. Build the simulation foundation in the first implementation increment, including feasibility prototypes where applicable.

| Interface candidate | Production implementation | Simulation implementation |
|---|---|---|
| TimeProvider / scheduler | Wall clock, calendar and elapsed-time services | Virtual wall clock and deterministic scheduler |
| SleepLifecycleProvider | Supported Apple lifecycle events via adapters | Scripted lifecycle events |
| BatteryProvider / ParkingEvidenceProvider | UIKit and validated external event adapters | Scripted battery state, percentage and power events |
| NotificationService | UserNotifications | Recorded requests, cancellations and simulated outcomes |
| SleepDataProvider | Authorized HealthKit queries | Synthetic sleep records, errors and missing data |
| EventStore | Local persistent storage | In-memory or separate test-only persistent store |

Use an explicit event occurrence time, receipt time, source and identifier where available. Inject calendar/time zone separately from elapsed time for time-sensitive logic. A fake clock alone is insufficient: timers, scheduled effects and retries also need controllable execution. Advance virtual time by processing each due event in deterministic order rather than jumping directly to the end state. Establish tie-breaking, idempotency and late-event reconciliation policies in the architecture document. Test persistence using isolated temporary stores and restart the coordinator against saved state.

## 4. Execution environments

| Level | Environment | Primary validation | Cadence |
|---|---|---|---|
| L1 | Swift Testing or equivalent unit tests | Domain rules, state transitions, time and evidence logic | Targeted each code increment as applicable |
| L2 | Integration tests and Xcode Simulator | End-to-end scripted scenarios, persistence, UI and effect requests | Targeted when integration behavior changes; broad suite at milestones |
| L3 | Physical iPhone, wired charger and owner's wireless pad | Apple event delivery, permissions, actual notifications, power behavior and suspension | Platform-related increments |
| L4 | Actual nightly field use | Habit formation, reliability, burden and trust | Before version 1.0 release |

Use XCTest/XCUITest where UI automation is appropriate. Exact test targets and CI tooling will be selected with the architecture. Passing L1/L2 does not establish L3 reliability; simulator power state and HealthKit fixtures are not real sensor evidence. Passing L3 does not establish behavioral benefit.

## 5. Developer-only SleepNanny Test Bench

Provide a debug/test-build interface on simulator and physical iPhone that uses the same domain engine as production. Identify simulation prominently. Proposed controls:

- Set virtual date, time and time zone; advance by 5, 15 or 60 minutes or to morning; reset or replay a scenario.
- Emit Wind Down, Bedtime, Wake Up, duplicate, delayed or missing lifecycle events.
- Set battery percentage independently of battery state; emit connect/disconnect/full/unknown transitions.
- Activate, delay, silence, skip, suspend and resume coaching; simulate expiry.
- Supply synthetic sleep records or permission/error conditions.
- Show current session, evidence, override, pending effects and chronological diagnostic log.
- Export a sanitized synthetic scenario for regression testing.

Default simulation notifications are recorded rather than delivered. Any mixed real-notification/real-charger experiment must use an explicit isolated test configuration, short labeled test notifications and separate state. Test mode must never change the user's actual Apple sleep schedule or write synthetic HealthKit records. Production builds must exclude the Test Bench and simulation controls; verify this in release-build checks. Reset affects only test data.

## 6. Regression scenario catalog

All scenarios use synthetic data unless explicitly identified as physical validation. Expected behavior refers to the domain engine, not guaranteed platform delivery.

| ID | Scenario | Expected result |
|---|---|---|
| TS-001 | Phone parked before Wind Down | Fresh applicable evidence suppresses unnecessary parking reminders. |
| TS-002 | Park after first reminder | Cancel remaining parking reminders. |
| TS-003 | Never parked | Observed disconnected state or unknown; no invented continuous failure. |
| TS-004 | Connected and full | Positive power evidence; percentage alone is insufficient. |
| TS-005 | Charge limit or optimized pause | Retain supported connection evidence; ambiguous state remains unknown. |
| TS-006 | Overnight disconnection | Record observed power deviation, not proven retrieval; no routine audible nag. |
| TS-007 | Disconnect and reconnect | Preserve both events and their order. |
| TS-008 | Delay coaching | Cancel applicable requests; reevaluate at expiry within eligible window. |
| TS-009 | Silence tonight | No coaching; available evidence retained. |
| TS-010 | Skip tonight | Excused, not failure or verified parking. |
| TS-011 | Apple bedtime/lifecycle changes | Adapt to received events; no invented second schedule. |
| TS-012 | Application suspended/terminated | Restore known state, preserve observation gaps. |
| TS-013 | Restart overnight | Restore persisted session and override; do not invent events. |
| TS-014 | Time zone change | Use explicit session boundary policy; preserve chronology. |
| TS-015 | Daylight saving spring/fall | No duplicate session or reminders; handle ambiguous local times. |
| TS-016 | Missing or denied HealthKit data | Core operation continues; missing outcomes labeled. |
| TS-017 | Duplicate lifecycle/power events | Idempotent processing; no duplicate effects. |
| TS-018 | Wrong charger | No claim of verified station identity or room. |
| TS-019 | Pad loses power / misalignment / thermal pause | Record available power evidence without claiming physical removal. |
| TS-020 | Delay expires after bedtime | No stale reminder replay. |
| TS-021 | Manual suspension then resume | Tracking suspension explicit; re-evaluate current evidence. |
| TS-022 | Notification authorization denied or revoked | Explain degraded coaching; no false delivery status. |
| TS-023 | Missing, late or out-of-order automation | Reconcile safely; no false complete night or duplicate session. |
| TS-024 | Connect event and reminder due simultaneously | Apply documented deterministic ordering and reconcile pending effects. |
| TS-025 | Battery 100% while unplugged | No positive connection inference from percentage alone. |
| TS-026 | Manual confirmation without power evidence | User report separate; charging requirement remains unverified. |
| TS-027 | Overnight gap between positive observations | No unsupported claim of continuous connection or phone-free night. |
| TS-028 | Morning/weekly aggregates | Separate eligible, unknown and excused outcomes; explicit denominators. |
| TS-029 | Simulation reset and production build | Production history unchanged; test controls excluded from release. |
| TS-030 | Export and replay diagnostic scenario | Sanitized fixture reproduces expected state/effects without personal data. |
| TS-031 | Missing wake event | Mark incomplete/estimated session boundary rather than actual wake claim. |
| TS-032 | Override persisted across midnight and relaunch | Correct recovery condition; no premature or duplicate reminders. |
| TS-033 | Switch presentation style and relaunch | Professional defaults; preference persists; both styles show equivalent status/actions without domain or notification changes. |
| TS-034 | Targeted visual/accessibility inspection | Both styles preserve legibility, Dynamic Type, VoiceOver, contrast, light/dark and Reduce Motion; decorative humor does not obscure evidence. |

These appearance checks apply at IP-11 and when related presentation changes warrant them. Do not duplicate behavioral regression suites for each style. Prefer targeted manual visual checks and a small preference test.

Store versioned synthetic JSON fixtures under `docs/fixtures/` (or a test-resource directory agreed in architecture). Each fixture defines initial state, explicit time zone, ordered inputs, expected state/effects and linked requirement IDs. The exact schema is deferred until implementation. Include negative assertions, especially absence of reminders, duplicate sessions and unsupported parking claims.

## 7. Platform feasibility experiments

### F1 — Apple sleep lifecycle (PR-010, PR-011, PR-012, PR-025)

Investigate supported Shortcuts sleep/Focus triggers and App Intents. Configure user-owned automations and record trigger configuration, actual occurrence/receipt, invocation context and persistence outcome. Test Wind Down, Bedtime and Wake Up, schedule changes, missing events and permission changes. Verify what timing context is actually supplied. Use synthetic triggers for repeated domain tests and real sleep triggers for platform validation. No private API or duplicate recurring schedule.

### F2 — Charging and zero-interaction parking (PR-001–PR-009)

Use the owner's wireless charging pad as the reference and a wired charger for comparison. Investigate Shortcuts charger connected/disconnected automation with App Intents and UIKit battery monitoring as candidate event sources. Test whether automatic invocation can persist evidence and reconcile reminders without app launch or confirmation. Distinguish a received automation event from a queried battery snapshot. Neither source identifies the physical station.

| Physical condition | Validation |
|---|---|
| Low, medium, high battery levels | Connect/disconnect and actual reported values |
| Full battery | Connected/full vs unplugged/full percentage |
| Charge limit (e.g., 80%, if supported) | Behavior at limit; no false removal assumption |
| Optimized charging and natural thermal pause | Observe actual reports; do not deliberately overheat device |
| Wireless misalignment or pad power loss | Power transition vs known physical ground truth |
| Wired charger | Compare supported connection event behavior |

For both F1 and F2, record results separately for app foreground, background, suspended, ordinary OS termination where reproducible, user force-quit, locked screen and reboot (before/after first unlock where safe and applicable). Include automatic-execution setting, relevant permissions and Focus, OS version, hardware model, observation time, actual ground truth and event latency. Repeat each feasible core condition; record number of attempts and successes, missed/late/duplicate events and unsupported states. A proposed initial target is three repetitions per core condition, not a statistically validated reliability claim. Do not assume force-quit behavior equals OS termination.

### F3 — Notifications and overrides (PR-006, PR-013–PR-015)

Validate scheduling, cancellation, delivery observations, Focus effects, lock screen, permissions, delayed expiry and recovery. Distinguish scheduled, canceled, observed delivered and user acknowledged. Check races when parking occurs near a due reminder. Test actual iOS behavior when app execution is unavailable; document unavoidable limitations rather than claiming cancellation guarantees. Verify quiet overnight policy and no interruption of emergency access.

### F4 — HealthKit (PR-018, PR-019)

Validate permission requests, unavailable/partial data, source selection and accurate duration/stage summaries. Define overlap handling before aggregation. Verify current documented SDK support for Apple Sleep Score; if unavailable, do not substitute a fabricated equivalent. Use synthetic data for domain tests; real authorized data remains local. Do not publish personal measurements.

## 8. Compressed physical-device scenario

Use a separate test session, synthetic lifecycle inputs and real charger/notification adapters only where explicitly enabled. Do not modify the actual Apple sleep schedule.

| Elapsed | Action / expected observation |
|---|---|
| 0 min | Inject Wind Down; start test session |
| 1 min | Observe gentle test reminder |
| 2 min | Observe action-required test reminder |
| 3 min | Place phone on real pad; observe connection and cancel pending test reminders |
| 4 min | Inject Bedtime; begin quiet period |
| 5 min | Remove phone; observe disconnection if delivered |
| 6 min | Return phone; observe reconnection if delivered |
| 10 min | Inject Wake Up |
| 11 min | Inspect summary and diagnostic evidence; clean up test requests |

Repeat with override, full/limited battery and missing event variants. This compressed test validates mixed integration behavior but does not prove actual overnight background reliability. Perform real-schedule overnight validation separately.

## 9. Diagnostic events and reproducibility

A structured event record should include schema version, synthetic/session identifier, event ID/type, occurrence time when known, receipt time, source, normalized power state or lifecycle input, resulting domain state and requested effect/result. Keep real diagnostic records local and minimize data. Use monotonic elapsed time for latency where available; preserve wall-clock context for lifecycle interpretation. Never fabricate an event occurrence time from receipt time without labeling it.

Example (synthetic, illustrative):

```text
21:00:00  WindDownStarted        source=fixture
21:00:01  ReminderScheduled      effect=gentle
21:34:12  ChargerConnected       source=fixture
21:34:13  ParkingInferred        locationVerified=false
21:34:13  ReminderCancelled      effect=followup
22:00:00  BedtimeStarted         source=fixture
02:14:31  ChargerDisconnected    locationVerified=false
02:17:08  ChargerConnected       source=fixture
06:30:00  WakeUpReceived         source=fixture
06:30:01  SessionCompleted       coverage=partial
```

Export only after explicit user action, with preview and redaction. Remove personal sleep records, free text, device identifiers, credentials, actual personal schedules and other identifying details from public artifacts; use relative times or synthetic replacements. A developer may receive a sanitized reproduction, not unrestricted personal history. Keep health records separate from diagnostic export. Define retention and deletion policy with PRIVACY.md.

CDSD defect workflow: product owner observes issue → sanitized reproduction → ChatGPT maps to requirement and expected behavior → Codex writes failing regression test → implements fix → runs automated tests → product owner repeats physical validation when required → commit synthetic regression and acceptance evidence.

## 10. Increment gates and reporting

Before an increment: document objective, linked requirements, risks, architecture implications, scenario IDs and acceptance criteria. During implementation: add or update tests, run targeted existing regression tests relevant to changed behavior, record failures and limitations. After implementation: report commit/branch, build and test commands, environment, pass/fail/skip counts, unmet criteria and manual evidence still required. Distinguish not run from passed. Codex cannot substitute simulator results for physical device observation.

Suggested sequence: simulation/provider skeleton and lifecycle feasibility in Increment 1; charging feasibility in Increment 2; domain state/persistence in Increment 3; coaching and overrides in 4–5; parking/adherence in 6; HealthKit in 7; reporting in 8; integrated physical validation in 9; field trial in 10. Reconcile with ROADMAP.md when written. Select regression tests according to the risk and scope of each increment; do not defer test infrastructure to the end.

Version 1.0 release gate: passing applicable automated tests, documented physical validation of core supported automatic parking and lifecycle flows, functioning overrides, no known critical privacy or sleep-disrupting defects, honest uncertainty reporting, release-build isolation checks, and product owner acceptance. Unsupported states and residual risks must be explicitly accepted; if the automatic parking objective cannot be met, revisit scope with the owner. Bluetooth is not an escape hatch for version 1.0.

### 10.1 Budget-conscious validation (owner constraint)

Codex shall minimize AI usage spent on regression testing while retaining evidence for acceptance criteria. The scenario catalog is a reusable coverage inventory, not a requirement to implement or execute every scenario in every increment.

- For each code increment, verify the build and run a small, relevant set of new or affected tests. Reuse existing tests and fixtures rather than generating redundant coverage. Documentation-only changes do not require a software build or regression run.
- Reserve broad unit regression runs for significant milestones or changes with broad impact; run applicable full integration suites before major releases. Additional targeted checks are warranted for privacy, override, notification and sleep-disruption risks.
- Prefer a single concise test invocation and summary where practical. Do not repeatedly analyze passing output, rerun unchanged successful tests, or investigate unrelated failures without owner approval. A rerun after a relevant fix is appropriate.
- Report failures, skipped tests, and untested risks briefly. If substantial new test work, repeated debugging, or broad regression analysis is needed, stop and request owner approval before spending further AI budget. Do not silently waive acceptance criteria.
- Use local scripts or existing CI to run established suites when available; do not assume they are configured. Keep Codex focused on implementation and actionable failures. No numerical AI budget cap is assumed.

Carry this policy into AGENTS.md and increment instructions. Physical-device feasibility and release safety gates remain unchanged.

## 11. Personal field trial

Proposed duration: 14 actual nights, after integrated physical validation. Owner uses their normal Apple sleep schedule and designated wireless pad. If feasible collect a small pre-trial baseline without changing habits; no requirement to deliberately use the phone at night. Record self-reported parking, supported evidence and gaps, reminder usefulness, unexpected notifications, overrides, manual interactions, and optional subjective sleep quality and authorized sleep duration. Preserve excused and unknown nights separately. Assess whether the application reduces nighttime interaction and supports the desired ritual; no causal or clinical conclusions from this trial. Establish quantitative targets only after baseline and feasibility findings. Owner can stop or override at any time.

## 12. Repository organization

| Location | Content |
|---|---|
| TEST-STRATEGY.md | This strategy and scenario catalog |
| docs/fixtures/ | Synthetic versioned scenarios |
| docs/validation/ | Sanitized physical test reports and field trial summaries |
| docs/research/ | Supported API investigation and feasibility findings |
| docs/increments/ | Increment-specific acceptance criteria and results |
| SleepNannyTests/ (candidate) | Automated domain and integration tests |
| SleepNannyUITests/ (candidate) | UI automation |

No repository change or test run is implied by this document. Exact target layout, fixture schema, deployment target, CI workflow and performance thresholds remain open until architecture and feasibility decisions.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.0 | 2026-12-13 | Initial strategy incorporating virtual time, injected providers, shared domain engine, Test Bench, isolated data, diagnostic replay and layered validation. |
| 1.1 | 2026-12-13 | Added owner-directed risk-based, budget-conscious regression policy and clarified testing cadence. |
