# SleepNanny — Domain Model

| Field | Value |
|---|---|
| Version | 1.1 |
| Status | Appearance revision for owner review; prior baseline accepted |
| Date | December 13, 2026 |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Baseline | PROJECT.md v1.2; PRODUCT.md v1.2; TEST-STRATEGY.md v1.2; applicable companion appearance revisions |

## 1. Purpose and boundaries

Define the vocabulary, entities, independent states, events and invariants governing SleepNanny. This is a conceptual domain contract, not Swift implementation or proof of Apple platform feasibility. Apple owns the recurring sleep schedule. Charging at the designated outside-bedroom location is mandatory; zero-interaction parking is the primary objective. Charging is not proof of room or charger identity. Bluetooth and runtime AI remain deferred from v1.0.

The owner has approved the overnight SleepSession as the central entity. The detailed transition and reconciliation policies below are proposed for review. Retain ADR-001–015 from the existing baseline; ADR-016 records the approved central session, while ADR-017–018 describe the proposed cooperating state models and event-driven implementation direction.

## 2. Domain vocabulary and entities

| Entity / value | Responsibility | Representative fields (conceptual) |
|---|---|---|
| SleepSession | One evening-to-morning experience | sessionID, startBoundary, bedtimeBoundary?, endBoundary?, status, zoneAtStart, revision |
| SessionBoundary | Lifecycle boundary with provenance | kind, occurredAt?, recordedAt, source, quality: observed/estimated/unknown |
| SleepLifecycleEvent | External lifecycle signal | eventID, kind, occurrenceTime?, receiptTime, source |
| ParkingStation | User-designated location, not a hardware identity | stationID, name, outsideBedroomAttested, chargerType? |
| PowerObservation | Available evidence of electrical connection | observationID, state, batteryPercentage?, time, source, quality |
| ParkingEvidence | Derived interpretation, not a room sensor | powerObservationRef?, stationRef?, assessment, userReportRef?, freshness |
| UserParkingReport | Optional manual attestation or correction | reportID, sessionID?, time, claimedPlacement, note? |
| CoachingPolicy | Relative or event-based reminder rules | policyVersion, persistence, bounded reminder limits, relative delays |
| CoachingEvent | Auditable decision or effect result | eventID, sessionID, reason, requestID?, time, outcome |
| UserOverride | User-authorized temporary exception | overrideID, mode, effectiveFrom, expiry?, scope, endedAt? |
| AdherenceSummary | Derived evidence-aware outcome | sessionID, observedDeviations, coverage, outcome, exceptionIntervals |
| SleepOutcome | Optional authorized sleep data | sessionID, source, interval, duration?, stageDurations?, score?, availability |
| MorningReflection | Optional user assessment | reflectionID, sessionID, time, perceivedQuality?, notes? |
| Preferences | Independent user settings | persistence, verbosity, morningNotification, weeklyNotification, stationRef, presentationStyle |
| IntegrationStatus | Readiness and observation limitations | service, status, lastSuccessfulEvent?, reason |
| DomainEvent | Immutable input envelope | eventID, schemaVersion, source, occurredAt?, receivedAt, payload, environment |
| DiagnosticEntry | Bounded local trace | eventRef, decisionCode, time, sanitized context |

A session owns or references its lifecycle boundaries, associated observations, coaching history, applicable override intervals and derived results. Preferences, station, current power evidence and integration readiness live outside sessions. One override can span multiple sessions; session summaries refer to its applicable interval. A power observation before Wind Down may inform a new session without being duplicated. Historical configuration references retain the policy version and station applicable at the time. HealthKit records remain optional and separately identifiable; no medical conclusions are generated.

## 3. Session lifecycle

A session ordinarily starts with Wind Down, includes the intended bedtime and overnight period, and closes with the Wake Up event. These are routine lifecycle signals, not proof that the person is asleep or awake. Do not infer actual sleep from bedtime or actual waking from an alarm.

| Current lifecycle | Event | Result |
|---|---|---|
| Daytime / no open session | WindDownStarted | Create session; evaluate current power evidence and override |
| Wind Down | BedtimeStarted | Set bedtime boundary; enter quiet overnight operation |
| Daytime / no open session | BedtimeStarted | Create partial session; mark missing Wind Down boundary |
| Wind Down or Overnight | WakeUpReceived | Close session with received boundary; prepare available summary |
| Open session | Next distinct Wind Down with previous wake missing | Close previous session as incomplete, without fabricated wake time; start new session |
| Open session | Duplicate lifecycle event | No duplicate session or effect |
| Any | Late/out-of-order event | Reconcile historical facts where association is unambiguous; do not replay obsolete reminders |

Session status is open, completed (received end boundary), or incomplete. A completed session can still have unknown coverage. Lifecycle phase is daytime, windDown, overnight, morning or unknown; bedtime is a transition into overnight, not a separate long-lived state. Session identity uses a stable ID, not a local calendar date. Date labels are presentation metadata. Midnight does not close a session. Preserve absolute timestamps and relevant time-zone context; do not manufacture a second recurring sleep schedule. A wake event without a matching session is retained as an unmatched event rather than inventing the prior night. If lifecycle evidence is absent or stale, surface degraded readiness; no open-ended nagging. A bounded coaching lifetime independent of the sleep schedule is proposed as a safety cutoff, with exact value to be decided after feasibility testing.

## 4. Independent state models

### 4.1 Power connection

| State | Meaning |
|---|---|
| charging | Source reports charging / positive power evidence |
| full | Source reports connected/full |
| disconnected | Source reports unplugged |
| unknown | Missing, ambiguous or stale evidence |

Battery percentage is independent. A full battery percentage alone proves nothing about connection. Charge limits, optimized charging, thermal pauses and electrical interruptions require real-device validation; preserve raw observation semantics and do not guess. Power loss is not proof of physical retrieval.

### 4.2 Parking evidence

Parking is assessed on separate dimensions: power state, user-reported location, and freshness/coverage. The derived presentation may be inferred parked (applicable positive power evidence), user-reported parked (explicit attestation), observed power deviation (disconnected), or unknown. A user report can coexist with a disconnected or unknown power state; it never satisfies the mandatory power requirement by itself. Neither automatic inference nor manual attestation is sensor-verified physical location. Freshness policy is source-dependent and must be defined following platform experiments. Never extend an isolated observation into verified continuous parking.

### 4.3 User override

| Mode | Coaching | Adherence | End condition |
|---|---|---|---|
| active | Eligible per policy | Observe normally | New override |
| delayed | Suppressed | Observe normally | Explicit expiry or resume |
| silenced | Suppressed | Observe normally | Next evening or resume |
| excused | Suppressed | Applicable interval excused | Next evening or resume |
| suspended | Suppressed | Tracking suspended, gap explicit | Manual resume |

An override persists across relaunch and midnight. Scope and expiry are explicit, not inferred from the local date. A next-evening expiry depends on a distinct lifecycle event; if absent, show the override status rather than silently resuming. A delay expiry after bedtime does not replay reminders. On resume, reevaluate current evidence and eligibility. Preserve observations preceding an exception; never rewrite them as successful parking or treat authorized exceptions as failures. Proposed default: overrides replace the prior active override prospectively; retain history for audit.

### 4.4 Coaching

Coaching decisions are separate from notification service status. Decision outcomes: idle, eligible, suppressed(reason), requested(effectID), cancelled(effectID), failed(reason). Notification effects may be pending, submitted/accepted by OS, cancelled or failed; actual delivery or user receipt is unknown unless supported evidence exists. Stable effect IDs prevent duplicate requests. No generic 'delivered' assertion from scheduling success.

Evaluate at lifecycle/power/override/preference changes, reminder eligibility events and reconciliation. Essential verbosity suppresses success messages. Informative permits optional acknowledgment only in eligible hours. Diagnostic adds detail locally, not notification volume. Persistence determines action-request cadence independently of verbosity. Morning and weekly summaries have independent switches. Routine coaching is bounded and ceases by intended bedtime; no routine audible overnight nagging. Respect OS notification restrictions and do not promise exact delivery.

PresentationStyle is a locally persisted preference (`professional` default, `artistic`). It is presentation-only: changing it must not create a coaching event, alter a session, reevaluate notification eligibility or change adherence. Missing/invalid stored values fall back to Professional.

## 5. Decision engine and events

Proposed deterministic contract: reduce(previousState, event, explicitTime, policy) -> nextState + effects + decisionReasons. No direct UIKit, HealthKit, system clock, notification or storage calls in domain rules. A coordinator persists state and effect intents, executes effects through adapters and feeds results back. Production and simulation share the same reducer. No continuous polling is assumed.

| Event family | Examples | Domain response |
|---|---|---|
| Lifecycle | WindDownStarted, BedtimeStarted, WakeUpReceived | Session transitions, quiet-hour enforcement |
| Power | PowerObserved, ChargerConnected, ChargerDisconnected | Update evidence, reevaluate pending reminders |
| User | OverrideSet, OverrideCleared, ParkingReported, PreferencesChanged | Update policy or evidence, reconcile effects |
| Time | ReminderDue, OverrideExpired | Reevaluate eligibility with supplied time |
| Recovery | AppResumed, IntegrationStatusChanged | Reconcile persisted state, identify gaps |
| Outcomes | SleepDataAvailable, ReflectionSubmitted | Update summary without rewriting original observations |
| Effects | NotificationAccepted, NotificationFailed, NotificationCancelled | Record actual service result |

Every event carries a stable identity, source and receipt time; occurrence time may be absent or uncertain. Deduplicate using event identity or validated source correlation, not a blanket time-window heuristic that might discard genuine rapid reconnects. Late evidence can revise summaries but cannot trigger historical messages. Keep original observations and derive revised assessments. For simultaneous events, proposed priority: apply applicable overrides and quiet-hour boundary first, then current power evidence, then evaluate reminder eligibility; use stable ordering for remaining ties. Never assume events will arrive together: reconcile pending effects when newer evidence arrives. Cancellation may race with OS delivery; report the limitation rather than promise prevention.

## 6. Coaching decision precedence

1. Check whether session/lifecycle and observation readiness support the decision. If not, avoid repeated nagging; expose degraded status in the app.
2. Apply user override, including suppression of optional acknowledgments.
3. Enforce bedtime/quiet-hour cutoff and bounded reminder lifetime.
4. Evaluate fresh applicable connection evidence. Positive evidence suppresses action requests; essential mode remains silent.
5. If disconnected is observed, or placement is unconfirmed during an eligible window, use the bounded coaching policy. Distinguish 'not confirmed' from 'not parked'.
6. Apply independent verbosity and reporting preferences, deduplicate requests and reconcile cancellation.

Do not derive a future Apple bedtime from a Wind Down event alone. Relative reminders require a validated anchor or event-based alternative. Exact intervals, freshness and notification caps remain open design parameters. A notification requested before bedtime may still arrive late under OS control; feasibility testing must establish the limits and mitigation.

## 7. Adherence and morning review

Use evidence-aware outcomes rather than a binary success/failure flag. Proposed summary dimensions:

- Positive connection observations, inferred parking, user attestation, observed disconnections and unknown intervals.
- Coverage quality and missing lifecycle boundaries; distinguish no observed deviations from continuous verified adherence.
- Authorized exception intervals and suspended monitoring gaps.
- Counts of coaching requests (not presumed receipt), cancellations and suppressed decisions as appropriate.
- Optional authorized sleep duration/stages and self-reported sleep quality. Direct Apple Sleep Score access is unverified; omit or label user report if unavailable. Do not fabricate equivalent scores.

Weekly aggregation states denominators: recorded sessions, eligible nights, excused nights, incomplete/unknown nights and nights with positive evidence or observed deviation. Counts may overlap where explicitly labeled; do not compute a phone-free percentage from unverified location or incomplete evidence. No invented continuous duration across gaps. Summary calculation should remain reproducible as late observations or authorized sleep data arrive. Optional reflections do not mutate original events. Trends show associations, not causal or medical claims.

## 8. Persistence, diagnostics and simulation

Persist stable session/event/effect IDs, active override, current evidence with timestamps, policy references, preferences and necessary pending effect state. A crash between persisting an effect and submitting it must be recoverable using stable request IDs and reconciliation with available OS state; do not promise exactly-once external delivery. Recover unknown intervals after suspension or restart. Storage technology and transaction boundaries belong in ARCHITECTURE.md.

Production data remain local by default. Diagnostic logs explain both requested and suppressed messages, have bounded retention (duration TBD), and support explicit reviewable sanitized export. No personal health records, identifiers, credentials or raw behavioral logs in public GitHub fixtures. Confirm personal history deletion, remove associated derived data and diagnostics where applicable, and distinguish it from simulation reset. Development builds inject virtual time, synthetic events, mock notifications and isolated stores. Release builds exclude simulation controls and synthetic data access. No external administrator role is required.

## 9. Requirements and validation traceability

| Domain area | Product / story reference | Existing test references (select by risk) |
|---|---|---|
| Session boundaries and recovery | PR-010–011, 016; EJ-0002, 0006 | TS-011–015, 017, 023, 031 |
| Power and parking | PR-001–009; EJ-0002, 0005 | TS-001–007, 018–019, 025–027 |
| Coaching and override | PR-006, 012–015; EJ-0003, 0004, 0008 | TS-002, 008–010, 020–022, 024, 032 |
| Reporting and outcomes | PR-017–020; EJ-0006, 0007 | TS-016, 028 |
| Diagnostics and simulation | PR-021–025; EJ-0008 | TS-029–030 |

Additional targeted checks for ADR-013–015: essential success silence, informative acknowledgments within eligible hours, diagnostic verbosity not affecting cadence, settings persistence, overrides dominating preferences, and release exclusion of simulation. Assign new requirement/test IDs only in controlled revisions of their owning documents. No mandatory full regression on every increment. Follow TEST-STRATEGY.md v1.1: build, targeted tests for changed behavior, concise reporting, broaden at justified milestones; request owner approval before extensive testing or unrelated defect work. Physical-device validation remains essential for Apple event delivery and notification behavior.

## 10. Decisions and unresolved questions

| ID | Decision | Status |
|---|---|---|
| ADR-016 | SleepSession is the central evening-to-morning entity | Owner accepted |
| ADR-017 | Independent cooperating lifecycle, power, parking, override and coaching state models | Proposed formalization of prior design discussion |
| ADR-018 | Event-driven domain logic, not continuous polling | Proposed formalization of prior design discussion |

Open questions: supported Apple lifecycle/charging event delivery and timing; direct Sleep Score access; evidence freshness and gaps; session correlation for late/missing signals; exact coaching bounds and delay options; notification cancellation/delivery behavior; diagnostic retention; persistence implementation; precise aggregate presentation. Validate through bounded feasibility experiments rather than treating the domain model as platform evidence.

Reconcile PROJECT.md optional charging language in a controlled revision. Incorporate accepted ADR-013–015 into PRODUCT.md and TEST-STRATEGY.md without renumbering existing requirements. Carry the budget constraint into AGENTS.md and ROADMAP.md. Next document: ARCHITECTURE.md; no implementation authorized by this draft alone.

## 11. Revision history

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-13 | Initial domain model, central SleepSession, cooperating state models, event/effect contract and evidence-aware reporting. |
