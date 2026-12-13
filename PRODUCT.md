# SleepNanny — Product Definition

| Field | Value |
|---|---|
| Document version | 1.2 |
| Status | Appearance revision for owner review; prior baseline accepted |
| Date | December 13, 2026 |
| Product owner | Dave Wilson |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Parent document | PROJECT.md v1.2 (companion appearance revision) |
| Companion document | TEST-STRATEGY.md v1.1 |

## 1. Purpose and baseline

SleepNanny helps people honor their commitment to leave their iPhone outside the bedroom during sleeping hours. It complements Apple’s sleep ecosystem through parking reminders, evidence-aware adherence feedback and morning reflection. Its success is reduced nighttime phone interaction, not increased application engagement.

**Tagline:** Put your phone to bed before you put yourself to bed.

This document captures subsequent product owner decisions: charging is mandatory, zero-interaction parking is a primary design objective, and testability must be designed in from the beginning. These decisions supersede the optional-charging language in PROJECT.md sections 6.1 and 9 and refine its hardware-optional principle: a conventional charger is required, but no proprietary accessory is required. PROJECT.md remains unchanged pending a controlled revision.

“Shall” identifies a proposed baseline requirement; “objective” identifies a desired outcome whose platform feasibility remains to be established. Acceptance of this document does not establish that an iOS capability works.

## 2. Product scope and boundaries

Version 1.0 is an iPhone-only, local-first parking assistant with deterministic coaching, Apple sleep lifecycle integration, charging evidence, overrides, local history and authorized HealthKit sleep statistics. Support conventional wired and wireless chargers. The product owner's wireless charging pad outside the bedroom is the initial physical reference environment.

Bluetooth shall not be introduced until version 1.0 is in actual use. Dedicated smart docks, NFC/UWB verification, Screen Time monitoring/restrictions, Apple Watch companion app, cloud services and runtime AI remain deferred. SleepNanny is not a medical product, cannot guarantee improved sleep, cannot identify a room or charger from battery state alone, and cannot promise continuous observation under iOS suspension.

## 3. User experience

### 3.1 Onboarding

Explain the purpose, the limits of charging evidence, and the difference between the Apple sleep schedule and SleepNanny coaching. Ask the user to designate a charging location outside the bedroom, set coaching preferences, configure required Apple integrations and grant notifications. Request HealthKit access separately and optionally. Explain overrides and show an integration readiness status. Aim for a short setup; a five-minute target is provisional and depends on automation setup burden.

Suggested commitment (optional, wording for review): “I intend to leave my iPhone charging outside my bedroom during my sleeping hours. SleepNanny may remind me, and I remain free to make exceptions.”

### 3.2 Normal evening

Apple supplies the sleep lifecycle context. Gentle preparation and action-required reminders follow the configured policy, within supported timing capabilities. The user finishes their activities, places the phone on the designated charger and walks away. No nightly confirmation, app launch or button press should be necessary when automatic evidence arrives. Cancel remaining parking reminders when sufficient evidence is received. Manual confirmation is a fallback, not the preferred workflow.

### 3.3 Deviations and overnight

Before bedtime, bounded reminders encourage parking if charging evidence is absent or disconnection is observed. Use uncertainty-aware wording. During the planned sleep period, routine coaching is quiet: record supported observations without generating routine audible nagging. A disconnected charger is evidence of loss of power, not proof of phone retrieval. Reconnection is recorded when observed. Missing events remain unknown. Emergency access is always available.

### 3.4 Morning and weekly reflection

Present the previous night's observations, evidence coverage, exceptions, reminders and optional authorized sleep statistics. Allow correction or self-report without rewriting the original observation. Encourage progress without shame. Show weekly trends and denominators, not an unsupported claim of verified phone-free nights.

## 4. Functional requirements

| ID | Requirement | Acceptance intent |
|---|---|---|
| PR-001 | Designate an overnight charging location outside the bedroom. | User can name a location and confirm it is outside the bedroom. |
| PR-002 | Support wired and wireless charging. | Both are tested on physical hardware. |
| PR-003 | Charging connection is required throughout the intended overnight period, except authorized exceptions. | Distinguish observed connection, disconnection and unknown; do not require continuous battery energy flow. |
| PR-004 | Use available power-state events as parking evidence. | Evidence retains source and timestamp. |
| PR-005 | Recognize connected/full as satisfying the power requirement. | Full battery is not automatically classified as disconnected. |
| PR-006 | Authorized overrides take precedence over coaching. | Suppress/reconcile applicable pending reminders. |
| PR-007 | Distinguish observed, inferred, user-reported and unknown evidence. | No unsupported claim of verified physical location or continuous parking. |
| PR-008 | Zero-interaction parking is a primary design objective. | After setup, placing phone on charger triggers parking inference and reminder cancellation without nightly user interaction in validated supported states. |
| PR-009 | Provide manual parking confirmation as fallback. | User report is labeled and never fabricates charging evidence. |
| PR-010 | Apple owns the recurring sleep schedule. | No second recurring bedtime/wake schedule required. |
| PR-011 | Consume supported sleep lifecycle events. | Wind Down, Bedtime and Wake Up (or validated alternatives) drive session transitions. |
| PR-012 | Configure coaching policy, not a duplicate schedule. | Relative timing or event-based timing, bounded repetition and persistence preferences. |
| PR-013 | Provide notification readiness and permission status. | Explain unavailable or restricted delivery without claiming receipt. |
| PR-014 | Provide SleepNanny Pause with delay, silence, skip and resume. | Persist overrides and reconcile reminders on change or expiry. |
| PR-015 | End routine audible coaching by the intended sleep period. | No stale or overnight routine audible reminder generated by the policy. |
| PR-016 | Maintain overnight session and evidence history. | Recover state across launches; mark observation gaps. |
| PR-017 | Present morning and weekly adherence summaries. | Separate observations, inferred parking, unknowns and exceptions. |
| PR-018 | Read authorized available HealthKit sleep duration and stages. | Denial or missing data does not prevent core operation. |
| PR-019 | Investigate direct access to Apple Sleep Score. | Use only documented supported API if established; otherwise omit or offer clearly labeled user report, not a fabricated equivalent. |
| PR-020 | Support optional morning reflection and correction. | Original observations remain distinguishable from user reports. |
| PR-021 | Keep personal behavioral and health data local by default. | No cloud dependency; user can delete local history. |
| PR-022 | Support sanitized diagnostic export with explicit user action. | No health records, credentials or identifying data in public fixtures. |
| PR-023 | Design for simulation and reproducible testing from first implementation increment. | Same production domain engine works with injectable time, lifecycle, power, notification, sleep and persistence services. |
| PR-024 | Provide a developer-only Test Bench with isolated data. | No test controls or synthetic history in public production build. |
| PR-025 | Expose integration failures and degraded operation. | Missing automations, denied permissions or observation gaps are explained without false success. |
| PR-026 | Offer Professional (default) and Artistic presentation styles in normal Settings. | Selection persists locally; both styles offer identical actions, status meaning and behavior. |
| PR-027 | Support accessible, adult-oriented presentation in both styles. | Respect Dynamic Type, VoiceOver, contrast, light/dark and Reduce Motion; optional visual humor is nonjudgmental and never obscures evidence or adds notifications. |

## 5. Sleep lifecycle integration

Apple Health remains authoritative. HealthKit access to historical sleep measurements is distinct from access to the configured sleep schedule. Direct public schedule access and direct Sleep Score access have not been established for this project.

Investigate user-configured Shortcuts personal automations invoking SleepNanny App Intents for Wind Down, Bedtime, Wake Up, charger connection and disconnection. This is a candidate implementation, not a proven contract. Test locked, suspended, terminated and restarted conditions and automatic execution. Do not assume the app can install personal automations itself or that all events arrive.

If an event does not carry a future bedtime, do not invent one. Use validated event-relative coaching or explicitly initiated coaching. A second recurring schedule requires product owner approval. Missing wake events must not be silently replaced with a claimed actual wake time. Session reconciliation may mark incomplete or estimated boundaries explicitly.

## 6. Coaching and overrides

Suggested policy: gentle reminder, preparation, action required, then a bounded follow-up before bedtime if appropriate. Exact intervals are not approved defaults and depend on available lifecycle timing. Example: bedtime minus 60, 30 and 15 minutes, only if the bedtime is known in advance. Cancel remaining parking reminders upon sufficient parking inference or authorized override. Do not claim notification delivery merely because a request was scheduled.

| Mode | Coaching | Evidence | Recovery |
|---|---|---|---|
| Active | Enabled within window | Record available evidence | Normal lifecycle |
| Delay 30 minutes | Suppressed until expiry | Record available evidence | Reevaluate at expiry; never replay stale reminders |
| Delay one hour | Suppressed until expiry | Record available evidence | Same as above |
| Silent tonight | Disabled | Record available evidence | Next eligible evening |
| Skip tonight | Disabled | Excused session; retain prior observations | Next eligible evening |
| Manual suspension | Disabled | Adherence tracking suspended | Explicit resume |

These are proposed concrete modes implementing the approved autonomy requirement. Provide visible state and resume control. Investigate Control Center/App Intents and notification actions for convenient access; in-app control is required. An override is not failure and is not proof of parking. On resume, re-evaluate current evidence and session rather than replaying missed notifications. Automatic expiry requires validation under iOS execution constraints.

## 7. Evidence model and reporting

Keep sleep lifecycle, override state and parking evidence independent. Track battery percentage separately from reported battery state and power observations. Treat charging and full states as positive power evidence; unplugged as observed lack of connection; unknown as insufficient evidence. Charging limits, optimized charging, thermal pauses, loss of pad power and misalignment require real-device validation. Do not infer location or physical removal from a power transition.

Distinguish observed power state, inferred parking under the user's designated-station commitment, manual report, unknown observation coverage and excused intervals. A positive observation establishes a point-in-time fact, not the entire intervening interval. Later observations must not erase earlier gaps. Report a wrong charger as indistinguishable unless the user supplies additional evidence. No claim that the phone was unused solely because charging continued.

Suggested weekly metrics: eligible nights, nights with positive parking evidence, user-reported nights, observed power deviations, unknown coverage, excused nights, reminders scheduled and sleep duration where available. Denominators and missing data must be explicit. Do not classify unknowns or excused nights as failures, or imply that observed charging establishes sleep improvement. Specific score formula and coverage thresholds are open decisions.

## 8. Quality, privacy and acceptance

Local-first storage; minimal permissions; no personal records or identifying logs in the public repository. No private APIs or unsupported background execution techniques. Preserve event provenance, distinguish scheduling from actual notification delivery, and offer history deletion and sanitized export. Accessibility and low-interaction design should be tested, including VoiceOver and Dynamic Type.

The companion TEST-STRATEGY.md defines engineering and validation requirements. Testing shall be proportional to risk and increment scope, minimizing Codex AI usage for regression work; broad testing is reserved for justified milestones and releases. Significant unrelated testing or investigation requires product owner approval. A simulated pass cannot establish a physical platform capability. Version 1.0 acceptance requires documented feasibility for the core automatic parking flow, one-schedule integration, effective overrides, honest evidence, local privacy and authorized sleep statistics. If a core objective is not achievable, present alternatives to the product owner rather than silently weakening it.

A 14-night personal field trial is proposed, with baseline comparison where available. Track reliability, interaction burden, reminder usefulness, parking habit and subjective sleep outcomes. Do not infer medical efficacy. The product owner approves release and any residual limitations. Bluetooth stays deferred until version 1.0 is in actual use.

## 9. Decision register and next steps

| Decision | Status |
|---|---|
| ADR-001 Physical separation first | Accepted project baseline |
| ADR-002 Local-first architecture | Accepted project baseline |
| ADR-003 Defer Bluetooth | Explicitly approved |
| ADR-004 Apple owns schedule | Explicitly approved |
| ADR-005 User overrides take precedence | Explicitly approved |
| ADR-006 Unknown is not failure | Accepted project baseline |
| ADR-007 Charging mandatory | Explicitly approved; supersedes optional-charging wording |
| ADR-008 Zero-interaction parking objective | Explicitly approved |
| ADR-009 Injectable time and device dependencies | Approved testing direction |
| ADR-010 Shared production/simulation domain engine | Approved testing direction |
| ADR-011 Structured diagnostic events | Approved testing direction |
| ADR-012 Isolated simulation data | Approved testing direction |

These identifiers are reserved for future individual ADR files, not claims that those files already exist. Open details: supported iOS version, automation onboarding burden, precise coaching defaults, evidence coverage rules, notification behavior under Focus, direct Sleep Score availability, field trial protocol and Control Center feasibility.

Next: reconcile PROJECT.md in a controlled revision, elaborate STORIES.md, DOMAIN-MODEL.md and ARCHITECTURE.md, and establish feasibility increments with acceptance tests before production code. See TEST-STRATEGY.md for the validation approach.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.0 | 2026-12-13 | Initial product definition incorporating accepted project baseline, mandatory charging, zero-interaction objective and testability decisions. |
| 1.1 | 2026-12-13 | Incorporated owner constraint on Codex regression-testing expenditure; functional requirements unchanged. |
