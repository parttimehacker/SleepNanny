# SleepNanny — Software Architecture

| Field | Value |
|---|---|
| Version | 1.1 |
| Status | Appearance revision for owner review; prior baseline accepted |
| Date | December 13, 2026 |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Baseline | PROJECT.md v1.2; PRODUCT.md v1.2; TEST-STRATEGY.md v1.2; applicable companion appearance revisions |

## 1. Architecture objective

Build a small, native, local-first iOS 26 application with a deterministic domain engine and built-in development simulation capabilities. The central domain entity is an overnight SleepSession. Apple owns the recurring sleep schedule; SleepNanny owns parking evidence, coaching, overrides and adherence reporting. Charging outside the bedroom is mandatory; zero-interaction parking is the primary experience objective. Electrical connection is evidence, not verification of room or charger identity. Successful adherence is silent by default.

This architecture records agreed direction and proposed engineering details, not verified platform capabilities. The first implementation work must resolve the Apple event-delivery risks through bounded experiments. No production implementation is authorized by this document alone.

## 2. Constraints and technology selections

| Area | Selection |
|---|---|
| Deployment target | iOS 26.0 or later; iPhone only initially |
| Language and UI | Swift and SwiftUI |
| Domain | Plain Swift value types and deterministic rules; Foundation date/value types permitted |
| Storage | SwiftData, subject to lifecycle and persistence feasibility |
| Lifecycle events | User-configured Shortcuts personal automations invoking App Intents; feasibility required |
| Charging evidence | UIKit battery state snapshots and Shortcuts charger events; feasibility required |
| Notifications | UserNotifications, subject to authorization and delivery constraints |
| Sleep outcomes | Read-only HealthKit access with consent; no promise of Apple Sleep Score access |
| Quick override | In-app controls first; App Intents / WidgetKit Control Center control candidate |
| Testing | Swift Testing; targeted XCUITest only where justified; development Test Bench |
| Toolchain | Xcode compatible with iOS 26 SDK and physical test device; record exact versions in first increment |
| Dependencies | Native Apple frameworks; no third-party packages without demonstrated need and approval |

No backend, accounts, cloud sync, telemetry service, runtime LLM, Bluetooth, custom charging hardware, Screen Time restrictions or Apple Watch companion in v1.0. Bluetooth remains deferred until v1.0 is in actual use. Avoid speculative modules, generalized frameworks and unnecessary architectural layers.

## 3. Logical architecture and dependencies

```mermaid
flowchart TD
    UI[SwiftUI features] --> C[Application coordinator]
    I[App Intents and platform callbacks] --> C
    C --> D[Deterministic domain engine]
    C --> P[Service interfaces]
    P --> A[Production Apple adapters]
    P --> S[Development simulation adapters]
    A --> OS[iOS services and local store]
    S --> V[Virtual clock and isolated test store]
```

The UI presents state and submits actions, not business rules. The coordinator normalizes inputs, invokes the domain reducer, persists changes and reconciles side effects. Domain code never imports UIKit, SwiftUI, HealthKit, SwiftData or UserNotifications. Service implementations depend on domain contracts, not the reverse. The composition root selects concrete providers. A single app target and test target are sufficient initially; introduce a widget extension only when its feature is implemented. No separate package or generalized event bus is required.

## 4. Domain and application coordination

Preserve the approved independent lifecycle, power, parking evidence, override and coaching models in DOMAIN-MODEL.md. One session normally begins at Wind Down and ends at Wake Up, crossing midnight without reset. Pre-session power evidence may be reused only with its original provenance and freshness. Missing boundaries and observation gaps remain explicit.

Conceptual reducer contract:

```swift
// Illustrative contract, not compiled implementation.
func reduce(
    state: DomainState,
    event: DomainEvent,
    now: Date,
    policy: CoachingPolicy
) -> Transition
// Transition contains updated state, effect requests and decision reasons.
```

Use explicit timestamps and event identities. Serialize state mutations through one coordinator (a Swift actor or equivalent single-writer isolation). Apply overrides and quiet-hour boundaries before reminder decisions. Reconcile duplicate and delayed events without discarding genuine rapid reconnects. Late evidence may update history but must not replay expired coaching. Separate requested notification effects from actual delivery; scheduling acceptance is not receipt. Do not fabricate missing events or continuous adherence.

Persist state and pending effect intents before performing external effects; use stable effect IDs and reconcile on relaunch. Keep this mechanism small: a persisted pending-effect record and idempotent reconciliation are sufficient initially, not a distributed event-sourcing system. If an extension or intent runs in a separate process, an actor alone does not protect shared storage. Prefer app-process execution where supported; otherwise validate a single-writer or transactional shared ingress before adopting an extension or shared database. No promise of exactly-once OS delivery.

## 5. Service boundaries and dependency injection

Introduce only interfaces needed by the current increment. Names are illustrative, not mandatory Swift signatures.

| Interface | Production | Simulation |
|---|---|---|
| TimeProvider / scheduling | System time and OS notification scheduling | Virtual clock and deterministic due-event queue |
| SleepLifecycleProvider | Normalized App Intent events | Synthetic Wind Down, Bedtime, Wake Up |
| BatteryProvider | UIKit snapshots and normalized charger events | Explicit battery percentage and connection transitions |
| NotificationService | UNUserNotificationCenter | Captured requests, cancellations and injected failures |
| SleepDataProvider | HealthKit read queries | Synthetic or unavailable sleep records |
| EventStore / SessionStore | Local SwiftData store | In-memory or isolated development store |

A lifecycle provider represents incoming signals, not a promise to query the Apple schedule. The simulated scheduler must process all due events in deterministic order when time advances, including intermediate reminder and expiry boundaries. Production must not assume a timer wakes a suspended application. Inject time zone/calendar context for boundary and reporting rules as needed. Keep business logic independent of wall-clock waits and actual battery levels.

## 6. Apple platform integration

### 6.1 Sleep lifecycle

Investigate Shortcuts personal automation triggers for Wind Down, Bedtime and Wake Up invoking small App Intents that persist normalized events without requiring the UI to open. User setup may be necessary; do not imply the app can install personal automations automatically. Do not duplicate the Apple sleep schedule. Do not infer the next bedtime from Wind Down alone. Relative coaching requires a validated timing anchor; otherwise use bounded event-relative policies only where quiet-hour behavior can be supported. If integration is unavailable, show degraded readiness and allow explicit manual lifecycle actions only as an owner-approved fallback, not a second recurring schedule.

### 6.2 Power and parking

Enable UIKit battery monitoring while appropriate and read the current state when execution is available. Investigate Shortcuts connected/disconnected triggers for both wired and wireless charging. Normalize observations with timestamps, source and quality. Treat charging and connected/full evidence as satisfying the electrical requirement; percentage alone is insufficient. Charge limits, optimized charging, heat, pad alignment and power failure require physical testing. A disconnection is not proof of physical retrieval. No continuous background polling, charger identity or room-level detection claim. Manual confirmation is a fallback, not a routine nightly obligation.

### 6.3 Notifications and overrides

Schedule bounded local reminders using stable identifiers. Reevaluate and cancel pending requests when positive parking evidence or overrides arrive. Use a validated pre-bedtime cutoff; do not queue routine overnight audible coaching. Account for cancellation races, Focus, denied permissions and delayed delivery. A scheduled notification does not execute arbitrary domain logic at its due time; reconcile on actual available events. Never assume a background task fires precisely on schedule. If safe conditional cancellation/cutoff is not demonstrated, reduce reminder scope and seek approval for the degraded behavior.

Delay, silence, skip, suspend and resume are persisted user actions. Delay expiry does not replay obsolete reminders. Silence preserves tracking where possible; skip is an authorized exception; suspension records coverage gaps. In-app controls are mandatory; Control Center is a candidate convenience feature requiring device validation, not a blocker for core feasibility. App Intents must apply the same override rules as the UI. Essential verbosity suppresses positive notifications, informative permits eligible acknowledgments, and diagnostic verbosity adds local trace detail without increasing notification cadence.

### 6.4 HealthKit

Request only necessary read permissions for sleep analysis. Associate authorized samples with the session interval, keeping source provenance and handling overlapping sources without double-counting. Missing, denied or unavailable data must not block parking or coaching. Direct Apple Sleep Score access remains unverified; omit it if unsupported, or clearly label optional user-reported values if approved. No replacement proprietary sleep score, causal claims or medical interpretation. No write access required for the initial scope.

## 7. Local persistence and recovery

Use a small SwiftData schema for preferences, parking station, current observations, sessions, events, overrides, pending effects and bounded diagnostics as needed. Keep domain value types separate from storage models. Version persisted schema and event envelopes; introduce migrations when required by real schema changes. Store occurrence time, receipt time, source and session association separately; retain UTC instants and relevant time zone context. Keep original observations distinct from derived summaries.

Persist a coherent transition and pending effects together where possible; reconcile accepted/pending OS requests and latest observable power state after launch or restart. A missing event is a coverage gap, not a violation. Use explicit errors and degraded status if storage cannot be accessed while locked; validate device data-protection behavior rather than weakening protection by default. If a shared container becomes necessary, validate transaction safety and entitlements before using it. No cloud sync.

Personal history deletion requires confirmation and removes associated derived records and applicable diagnostics; cancel affected pending notifications. Simulation reset must never touch production data. Privacy details and retention policy belong in PRIVACY.md; no personal health or behavioral records in public source control.

## 8. User interface

Use standard SwiftUI navigation and accessible native controls. Avoid a custom design system until justified.

| Feature | Responsibility |
|---|---|
| Onboarding | Explain purpose, designated charger, permissions, Apple automation setup and limitations |
| Today | Current readiness, session status, evidence freshness and concise next action |
| Pause | Delay, silence, skip, suspend and resume with explicit scope/status |
| History | Morning reflection, session summaries, weekly evidence-aware trends |
| Settings | Independent coaching persistence and verbosity, reporting switches, station and integration status |
| Diagnostics | Bounded event log, reasons for suppressed/requested reminders, reviewed sanitized export |
| Test Bench | Development-only virtual time, synthetic events, replay and reset |

Normal use requires no app opening at parking time. Unknown status is visibly different from observed disconnection. Do not report phone-free nights as verified when only electrical evidence exists. Use accessibility labels, Dynamic Type and standard interaction patterns. No extra nightly interaction solely for positive feedback.

### 8.1 Shared presentation styles (ADR-030–032)

Use one set of SwiftUI functional views, with a small presentation theme providing semantic colors, typography, symbols and optional decorative artwork. Persist the Professional (default) or Artistic selection locally, independent of coaching persistence and verbosity. Keep theme selection outside domain evaluation and notification scheduling. Use native system appearance by default; optional System/Light/Dark controls may be finalized at IP-11. Respect Dynamic Type, VoiceOver, contrast and Reduce Motion. Artistic humor is adult-oriented, subtle and decorative; it must not misrepresent charging or parking evidence. Avoid duplicate view hierarchies, unnecessary assets and third-party theme frameworks. Implement at IP-11, not during feasibility.

## 9. Simulation and diagnostic architecture

Use the same domain engine and coordination contract in both environments. Development build configuration selects simulation providers and a visibly marked Test Bench. Exclude simulation controls, fixture loading and synthetic provider implementations from release target compilation where practical; verify release isolation, not merely a hidden menu. Use separate stores and never send real notifications or write real HealthKit records from simulations. A compressed physical-device test is a separate, explicitly selected development configuration using real adapters and synthetic lifecycle signals; it must not affect personal history or actual sleep schedule.

Diagnostic records include event IDs, source, timestamps, decision reason, effect result and observation gaps. Logging verbosity must not alter domain behavior. Retention is bounded; exact duration is open. Exports require user action and review, remove device identifiers, private notes and health records by default, and may shift timestamps while preserving relative order. Public GitHub fixtures are synthetic or explicitly sanitized and approved. Reproduce reported defects with the smallest useful fixture.

## 10. Suggested source organization

```text
SleepNanny/
  App/
  Domain/          # Models, events, policies, reducer
  Application/     # Coordinator and composition
  Services/        # Lifecycle, battery, health, notifications, persistence
  Intents/
  Features/        # Onboarding, Today, History, Settings
  Diagnostics/
  Development/     # Simulation and Test Bench (development only)
SleepNannyTests/
SleepNannyUITests/  # Add only when justified
```

Create directories and files as needed; do not generate empty scaffolding or duplicate interfaces to satisfy this diagram. Keep the Xcode project small, document signing and capabilities, and avoid committing credentials, personal device logs or build products.

## 11. Feasibility gates and validation

Use F1–F4 from TEST-STRATEGY.md v1.1. These are bounded investigations, not claims that the platform works. Record device/OS version, setup, observed results, failures and limitations. Start with minimal probes and a small virtual-clock seam rather than building the full application before learning whether event ingress works.

| Gate | Minimum evidence | Decision if unsupported |
|---|---|---|
| F1 lifecycle | Actual Sleep automation invokes intent and persists relevant events under locked/background conditions; investigate changed schedule and missed boundaries | Reduce to supported events or seek owner decision on fallback |
| F2 power | Real wireless pad connect/disconnect observations including full/limited charge; validate locked, suspended, terminated and restart cases separately | Retain manual fallback and unknown status; reassess zero-interaction viability |
| F3 coaching | Notification request, cancellation and override behavior under real iOS conditions; test quiet cutoff and race limitations | Reduce reminders to safe supported behavior; no false guarantees |
| F4 sleep data | Authorized real sleep sample retrieval and explicit unavailable-data behavior; check score availability in installed SDK | Omit unsupported score; retain core functionality |

Use simulator and deterministic unit tests for rules, and compressed real-device scenarios for adapter behavior. At least some actual overnight runs are necessary for lifecycle integration. The proposed 14-night field trial remains a release validation plan, not a simulation substitute. No requirement for exhaustive physical-device combinations at every increment.

## 12. Codex cost and engineering discipline

Follow TEST-STRATEGY.md v1.1. Each increment has one bounded objective, architecture check and focused validation target. Build, run relevant new/changed tests and summarize results concisely. Reuse existing test fixtures; do not create redundant tests, repeatedly run broad suites or inspect unrelated code. Full regression is reserved for justified milestones/release gates, not every increment. Stop and request owner approval before extensive testing, unrelated defect investigation, large refactoring or speculative infrastructure. Report failures and untested behavior explicitly. Human physical-device validation is required for platform capabilities. No numeric budget cap has been approved.

## 13. Decision register and open questions

ADR-001–018 retain their meanings in the accepted baseline; domain-model acceptance establishes the cooperating state models and event-driven direction. New decisions approved in the architecture discussion:

| ID | Decision |
|---|---|
| ADR-019 | Version 1.0 is local-first with no backend or cloud infrastructure. |
| ADR-020 | Version 1.0 uses deterministic domain logic, not runtime AI. |
| ADR-021 | Prefer native Apple frameworks over third-party dependencies. |
| ADR-022 | Introduce components incrementally; avoid speculative infrastructure. |
| ADR-023 (proposed identifier) | Minimum deployment target is iOS 26.0; no earlier-version compatibility work for v1.0. |

Open questions: reliability of sleep and charging automations across execution states; App Intent process and locked storage access; reliable timing anchors and notification cutoff; evidence freshness; HealthKit Sleep Score availability; Control Center integration; diagnostic retention and precise coaching bounds. SwiftData schema, actor isolation approach and effect reconciliation details are proposed implementation choices subject to feasibility. Record significant changes in decision records and update affected baseline documents without silently changing requirements.

## 14. Next steps

Review and approve this document. Develop ROADMAP.md with bounded feasibility and implementation increments, then AGENTS.md with explicit cost constraints. Reconcile PROJECT.md optional charging language and bring ADR-013–015 into PRODUCT.md and TEST-STRATEGY.md in controlled revisions. Complete README.md and PRIVACY.md before release, with privacy safeguards applied from the first implementation. No repository or application changes are implied by this draft.

## Revision history

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-13 | Initial native iOS 26 architecture, service boundaries, event processing, simulation, platform feasibility and cost discipline. |
