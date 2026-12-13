# SleepNanny — Experiential Journeys

| Field | Value |
|---|---|
| Version | 1.1 |
| Status | Appearance revision for owner review; prior baseline accepted |
| Date | December 13, 2026 |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Baseline | PROJECT.md v1.2; PRODUCT.md v1.2; TEST-STRATEGY.md v1.2; applicable companion appearance revisions |

## 1. Purpose

These journeys describe the intended experience before implementation. They are illustrative scenarios, not observed field results or promises of iOS capabilities. Requirement and test references point to the existing baseline; new settings requirements are proposed for incorporation in the next PRODUCT.md revision. Charging is mandatory, but a conventional charger is sufficient. Bluetooth remains deferred until v1.0 is in use. Apple owns the recurring sleep schedule. No nightly interaction should be required to park the phone when automatic evidence is available.

## 2. Journey index

| ID | Journey | Desired outcome |
|---|---|---|
| EJ-0001 | Getting started | Ready to use with minimal configuration |
| EJ-0002 | A successful zero-interaction evening | Park and walk away; silence by default |
| EJ-0003 | Ignoring reminders | Bounded, supportive coaching |
| EJ-0004 | Life interrupts the routine | Easy, respected overrides |
| EJ-0005 | Retrieving the phone at night | Quiet, evidence-aware observations |
| EJ-0006 | Understanding morning results | Honest feedback and optional reflection |
| EJ-0007 | Developing a lasting habit | Fewer reminders as adherence improves |
| EJ-0008 | Configuring and understanding behavior | Independent preferences and safe diagnostics |

## EJ-0001 — Getting started with SleepNanny

**Intent:** I want to stop taking my iPhone to bed without maintaining another sleep schedule.

**Context:** The user has an Apple sleep schedule and a wireless charging pad outside the bedroom. A wired charger is equally supported.

**Journey:**
1. I learn that SleepNanny helps me park my phone, not diagnose or treat sleep disorders.
2. I designate my existing charger outside the bedroom and understand that power events cannot identify its location.
3. I follow setup guidance for supported Apple sleep and power integrations. If personal automations are necessary, I configure them once; automatic installation is not assumed.
4. I enable notifications if desired and separately decide whether to authorize HealthKit.
5. I choose coaching persistence; essential messaging is the default. I learn how to delay, silence, skip or suspend coaching.
6. I see integration readiness, including missing permissions or unverified event paths. I may optionally record my commitment.

**Acceptance:** No duplicate recurring sleep schedule. Missing HealthKit access does not block parking assistance. Missing event integration is clearly identified rather than presented as working. No proprietary hardware required.

**References:** PR-001–002, 008, 010–014, 018, 025; TS-016, 022, 023.

## EJ-0002 — A successful zero-interaction evening

**Intent:** I want to put my phone on its charging pad and walk away.

**Illustrative sequence:** 8:30 PM charger connected; 9:00 PM Wind Down; 10:00 PM bedtime; next morning wake event. These are example Apple events, not an independent SleepNanny schedule.

I place the phone on the designated charger. SleepNanny receives available evidence, evaluates it when coaching becomes eligible and suppresses unnecessary parking reminders. I do not open the app, tap confirmation or receive a success notification in essential mode. A connected/full state is acceptable. Informative acknowledgments are optional and must respect quiet hours and overrides.

**Alternatives:** Missing or stale evidence remains unknown; a manual report is available if needed, but is not proof of power or location. A charging limit or optimized charging pause must not be treated as removal without supporting evidence. If a reminder was already scheduled, reconcile it when evidence arrives; a notification already delivered cannot be assumed retractable.

**Acceptance:** With fresh applicable power evidence and validated automatic event delivery, no nightly interaction or essential-mode parking reminder is necessary. Record the suppression reason when diagnostics are enabled. Do not claim verified location or uninterrupted overnight connection.

**References:** PR-003–005, 007–009, 011–012, 015–016; TS-001, 002, 004, 005, 024, 025, 027; ADR-013.

## EJ-0003 — When I ignore SleepNanny's reminders

**Intent:** I want encouragement that helps me act without being shamed or kept awake.

I continue reading news after Wind Down. When the coaching policy permits, SleepNanny sends a gentle reminder, then an action request and bounded follow-up if needed. If charging is unconfirmed, the wording says so rather than asserting that I am in bed with the phone. If I park it, subsequent unnecessary reminders are canceled where possible. If I do not, routine audible coaching ends by bedtime. The morning review reports what is observed and what is unknown.

**Acceptance:** Coaching persistence controls bounded action requests independently of message verbosity. No indefinite nagging, fabricated delivery confirmation or unsupported failure classification. If future bedtime timing is not available, use only validated event-relative behavior; do not invent a schedule.

**References:** PR-006–008, 011–017, 025; TS-002, 003, 020, 022–024.

## EJ-0004 — When life interrupts my sleep routine

**Intent:** I need my phone nearby tonight without changing my Apple schedule.

I am staying up late or need to remain reachable. I open SleepNanny Pause and choose an appropriate override. Delay temporarily suppresses coaching; silent tonight suppresses coaching but retains available evidence; skip tonight marks an excused session; manual suspension pauses coaching and adherence tracking until resumed. The proposed delay options are 30 or 60 minutes. I can see the current mode and resume explicitly. At expiry or resume, SleepNanny reevaluates current context without replaying stale reminders. Convenient access through Control Center or notification actions is a candidate, not a proven requirement.

**Acceptance:** Overrides take precedence over verbosity and coaching; authorized exceptions are not failures or successful parking claims. Preserve override state across restart and midnight. If expiry cannot be processed immediately, reconcile on the next supported execution opportunity without falsely claiming timely recovery. Emergency access remains unrestricted.

**References:** PR-006, 014–016; TS-008–010, 013, 020, 021, 032.

## EJ-0005 — When I retrieve my phone during the night

**Intent:** I want honest feedback about interruptions without being awakened by the app.

I remove the phone from its pad and later return it. If the relevant events arrive, SleepNanny records observed power loss and reconnection. It does not claim to know that I retrieved the phone, entered the bedroom or used an app. A pad losing power can produce similar evidence. SleepNanny remains quiet during overnight monitoring. If events are missing because of suspension or restart, it records the coverage limitation instead of inventing transitions.

**Acceptance:** Preserve observations and their provenance; distinguish positive, negative and unknown power evidence. No routine audible overnight nag. No inference of physical movement or usage solely from a power event. Resume safely after interruption.

**References:** PR-003–007, 015–017, 025; TS-006, 007, 012, 013, 018, 019, 023, 027.

## EJ-0006 — Understanding my morning results

**Intent:** I want a concise, trustworthy account of last night and how I slept.

After a supported wake event or when I open the app, I see the session's observed power events, parking inference, observation gaps, exceptions and coaching activity. Optional authorized HealthKit duration/stages appear separately. Apple Sleep Score appears only if supported access is established, or as explicitly labeled optional user report if implemented. I may report how I slept or correct context without overwriting original observations. A missing wake event produces an incomplete or explicitly estimated boundary, not a claimed wake time.

**Acceptance:** Missing health data does not block the review. No claim of causation or guaranteed sleep improvement. No unsupported verified phone-free label. Morning notification is optional; preparation of a report is not proof of notification delivery.

**References:** PR-007, 016–022, 025; TS-016, 023, 027, 028, 031.

## EJ-0007 — Developing a lasting habit

**Intent:** I want SleepNanny to become less noticeable as parking becomes routine.

Over several weeks I increasingly park before coaching is needed. In essential mode, successful evenings generate no parking notifications. I can review trends in reminders requested, available power evidence, unknown periods and authorized exceptions. Optional sleep statistics are separate. Progress is framed positively without claiming that fewer reminders necessarily mean better sleep or successful parking.

**Acceptance:** Comparable eligible nights show fewer necessary coaching requests as timely parking evidence improves, without disabling the app. Report denominators and distinguish changes in overrides, permissions and observation coverage. Weekly summary notifications are optional. A 14-night initial field trial remains proposed, not a completed experiment.

**References:** PR-007–008, 012, 017–021, 025; TS-001, 002, 028; ADR-013.

## EJ-0008 — Understanding and configuring SleepNanny's behavior

**Intent:** I want to choose how persistent and communicative SleepNanny is and understand unexpected behavior without increasing nighttime interaction.

I open Settings. Apple sleep integration status and my designated charging location are visible. I choose coaching persistence independently of message verbosity. Essential is the default; Informative permits additional acknowledgments within eligible hours; Diagnostic retains essential notifications and enables detailed local event logging. Diagnostic entries explain both requested and suppressed notifications. Neither informative nor diagnostic mode overrides Pause or quiet-hour rules. Morning and weekly summary notifications are independently configurable.

In the public app, I can inspect integration readiness, view local diagnostics, explicitly export sanitized diagnostics and delete personal history with confirmation. Export must be reviewable and exclude health records, credentials and identifying details; no automatic upload or public repository publication. A development build additionally provides the Test Bench, virtual time, simulated lifecycle and power, synthetic sleep data, replay and simulation reset. Simulation cannot alter personal history or invoke real notifications/HealthKit writes; the test controls are excluded from the public build.

I can also choose Professional or Artistic in Appearance settings. Professional is the default. Artistic may show an amusing illustration of a phone tucked into its own bed; the evidence and actions remain unchanged. I can switch styles without affecting coaching or history.

**Acceptance:** Appearance persists across launch; both styles retain accessible controls and the same status meaning. Settings persist across launch. Changing verbosity alone does not change action-request cadence. Essential mode suppresses success messages; diagnostic mode adds log detail without notification noise. Overrides dominate all notification preferences. Production and simulation data remain isolated. Reset actions are distinct and require confirmation for personal history. No external administrator account or remote management is implied.

**References:** PR-006, 012–015, 021–027; TS-009, 010, 029, 030, 032–034; ADR-013–015, 030–032.

## 3. Accepted decisions added since PRODUCT.md v1.1

| ID | Decision |
|---|---|
| ADR-013 | Silence is the default response to successful adherence. Positive reinforcement is available in morning review or optional informative messages. |
| ADR-014 | Coaching persistence and message verbosity are independently configurable. Diagnostic logging must not increase nighttime notification noise. |
| ADR-015 | Developer simulation tools are separated from normal production operation. Production diagnostics remain available with privacy safeguards. |

Carry these into PRODUCT.md, ARCHITECTURE.md, TEST-STRATEGY.md and AGENTS.md as appropriate. Formal ADR files and additional requirement/test identifiers will be assigned when those documents are revised. This document does not silently change prior identifiers.

## 4. Validation approach and cost discipline

These journeys are a reference catalog, not a requirement to execute every journey in every increment. Follow TEST-STRATEGY.md v1.1: build verification, targeted tests for new/changed behavior, concise results, and broader regression at risk-appropriate milestones or release. Obtain owner approval before extensive testing or unrelated defect investigation. Use synthetic fixtures and a shared domain engine; real-device tests remain necessary for platform behavior. Never commit personal sleep records or raw identifying logs.

Suggested targeted checks for the new decisions (not yet assigned TS identifiers): early parking suppresses essential messages; informative acknowledgment respects quiet hours; diagnostic logging does not alter notification requests; changing verbosity does not change coaching cadence; override takes precedence; public build excludes simulation controls. Reuse existing test coverage where possible.

## 5. Open questions and next steps

- Validate Apple sleep and charging event delivery, including locked, suspended, terminated and restarted states. Direct schedule and Sleep Score access remain unconfirmed.
- Define evidence freshness, late-event reconciliation, notification scheduling/cancellation and exact coaching timing without assuming future bedtime availability.
- Finalize Settings layout, diagnostic retention and sanitization policy, and optional override access surfaces.
- Reconcile PROJECT.md optional-charging language and update PRODUCT.md/TEST-STRATEGY.md with the accepted silence and verbosity decisions in controlled revisions.
- Develop DOMAIN-MODEL.md next, using the independent lifecycle, override, power evidence and coaching states implied by these journeys.

## 6. Revision history

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-13 | Initial eight experiential journeys, including silence-first coaching, settings, diagnostics and budget-conscious validation. |
