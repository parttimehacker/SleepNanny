# SleepNanny — Project Definition

| Field | Value |
|---|---|
| Document version | 1.0 |
| Status | Proposed for product owner review |
| Date | December 13, 2026 |
| Product owner | Dave Wilson |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Target platform | Apple iPhone (iOS) |
| Development methodology | Conversation-Driven Software Development (CDSD) |

## 1. Background and problem statement

Smartphones provide convenient access to email, news, entertainment and other activities that can interfere with a person's intended sleep routine. When a phone is within reach in the bedroom, a person may be tempted to use it before falling asleep or after awakening during the night.

SleepNanny addresses this specific behavioral problem by encouraging the user to leave their iPhone at a designated location outside the bedroom during their intended sleeping hours. It complements Apple's sleep capabilities rather than attempting to replace them.

## 2. Mission

Help people develop healthier nighttime smartphone habits by encouraging physical separation from their iPhone during designated sleeping hours, while respecting their autonomy and individual circumstances.

## 3. Vision

SleepNanny will become a trusted, unobtrusive companion that helps users honor their own commitments about nighttime smartphone use. It will provide timely reminders, evidence-aware adherence feedback and reflection on sleep outcomes without becoming another reason to interact with the phone.

**Product tagline (proposed):** Put your phone to bed before you put yourself to bed.

## 4. Product objectives

1. Encourage users to park their iPhone outside the bedroom before bedtime.
2. Integrate with the existing Apple sleep lifecycle without requiring a duplicate sleep schedule.
3. Provide configurable, progressively persistent coaching before bedtime.
4. Establish available evidence of phone parking and removal, explicitly distinguishing confirmed, inferred and unknown observations.
5. Provide convenient temporary overrides, including delaying, silencing or suspending coaching.
6. Present morning and weekly reflections relating smartphone parking behavior to available sleep measurements.
7. Deliver a useful software-only version 1.0 before introducing Bluetooth or dedicated hardware.

## 5. Guiding principles

- **Physical separation first:** Removing the temptation is the primary intervention; digital restrictions are not required for version 1.0.
- **One sleep schedule:** Apple owns the intended sleep schedule. SleepNanny owns coaching policies, not a parallel bedtime calendar.
- **User autonomy:** The user's explicit override takes precedence over coaching. Emergency access must remain available.
- **Supportive persistence:** Encourage rather than shame or punish. Avoid notification fatigue and sleep disruption.
- **Evidence over assumptions:** Charging is not proof of location; missing observations are not evidence of noncompliance.
- **Minimal interaction:** Successful use should reduce, not increase, nighttime screen engagement.
- **Local-first privacy:** Store personal behavioral and authorized health data locally by default; do not publish or transmit it unnecessarily.
- **Hardware optional:** Version 1.0 must not depend on a Bluetooth accessory or proprietary charging station.
- **No medical claims:** SleepNanny is a behavioral support application, not a diagnostic or treatment tool.
- **Incremental validation:** Test uncertain platform capabilities on physical devices before making product promises.

## 6. Intended user experience

### 6.1 Initial configuration

The user identifies an overnight parking location outside the bedroom, configures coaching preferences, grants only necessary permissions, and completes any required Apple Shortcuts or sleep integration setup. The parking location may be a conventional wired or wireless charging station. Charging is helpful but is not mandatory proof of parking.

### 6.2 Evening lifecycle

Apple's sleep lifecycle provides the intended timing context, subject to supported integration capabilities. SleepNanny issues a gentle reminder, a preparation reminder and an action-required reminder according to the user's coaching policy. The exact timing and persistence are configurable and must be feasible with the available lifecycle events.

The user parks the phone and may explicitly confirm its placement. Available charging observations can supplement that confirmation. Pending reminders should stop when parking is sufficiently confirmed or the user overrides coaching. Routine audible coaching should end by the intended sleep period.

### 6.3 Overnight lifecycle

SleepNanny records available placement, removal or other adherence observations when iOS permits execution. It must not assume continuous background monitoring, infer room location from charging alone, or describe an unobserved interval as a verified phone-free period.

### 6.4 Morning and weekly reflection

SleepNanny summarizes confirmed and inferred observations, unknown intervals and authorized exceptions. Where permission and data availability permit, it presents sleep duration and stages from HealthKit alongside behavioral observations. Optional user reflection may capture perceived sleep quality. Associations must not be presented as proof of causation.

## 7. Sleep schedule integration

Apple Health's sleep schedule is the intended authoritative schedule. SleepNanny shall not require users to maintain a second recurring bedtime or wake-up schedule.

A documented public API for reading the configured Apple sleep schedule or Apple's calculated Sleep Score has not yet been established for this project. These are technical feasibility questions, not confirmed capabilities.

Investigate Apple Shortcuts sleep and Focus automations, App Intents and other supported integration mechanisms. Prefer event-driven lifecycle integration over polling. Determine which events are available, when they execute, whether they run while locked, and whether they support the proposed coaching timing.

If the available events cannot support reminders at specified offsets before bedtime, revise the coaching policy around supported events or offer user-initiated coaching. Any departure from the single-schedule principle requires explicit product owner approval. Do not use private APIs.

## 8. User overrides — SleepNanny Pause

Inspired by Apple Watch Theater Mode, SleepNanny must provide a simple and accessible way to temporarily override its coaching without altering the Apple sleep schedule.

The following modes are the proposed version 1.0 design:

| Mode | Coaching | Adherence | Recovery |
|---|---|---|---|
| Active | Enabled | Record available evidence | Normal lifecycle |
| Delay 30 minutes | Paused | Record available evidence | At expiry |
| Delay one hour | Paused | Record available evidence | At expiry |
| Silent tonight | Disabled | Record available evidence | Next evening |
| Skip tonight | Disabled | Excused | Next evening |
| Manual suspension | Disabled | Suspended | Explicit resume |

An authorized override is not a behavioral failure. An override also does not establish that the phone was parked. Persist override state across app launches; cancel or reconcile pending notifications when state changes. Do not deliver stale bedtime reminders after the applicable coaching window closes. Provide an explicit resume action and display the current state and expected recovery condition.

Investigate notification actions, App Intents and Control Center controls as convenient access mechanisms. Their inclusion in version 1.0 depends on feasibility; the in-app override is required.

## 9. Version 1.0 scope

### In scope

- iPhone application with a minimal SwiftUI interface.
- Apple sleep lifecycle integration using supported mechanisms, subject to feasibility.
- Designated overnight parking location and manual parking confirmation.
- Charging-state observations where available.
- Configurable coaching policy and local notifications.
- Pause, delay, silence, skip and resume behavior.
- Evidence-aware overnight adherence history.
- Authorized HealthKit sleep statistics and morning/weekly summaries.
- Local persistence, permission management and privacy controls.
- Physical-device validation and a personal field trial.

### Deferred until after version 1.0 is in actual use

- Bluetooth LE parking station integration.
- Dedicated smart charging hardware, NFC or UWB-based verification.
- Screen Time monitoring and application restrictions.
- Apple Watch companion application.
- Cloud accounts, synchronization and remote services.
- Runtime AI coaching or language model integration.

Deferred features are candidates for later evaluation, not commitments to implementation.

### Non-goals

SleepNanny will not replace Apple Health, maintain a duplicate sleep schedule, diagnose sleep disorders, guarantee improved sleep, enforce physical separation, or guarantee continuous overnight observation. It will not inspect the content of email, messages or browsing activities.

## 10. Preliminary architecture direction

Use a local-first, event-driven architecture with deterministic domain rules and separable platform integrations. SwiftUI is the proposed presentation technology; SwiftData is a candidate for persistence, pending deployment target and architecture decisions.

- Presentation: tonight's status, override controls, history and settings.
- Application coordination: lifecycle events, notification scheduling and reconciliation.
- Domain: independent sleep lifecycle, coaching/override and parking evidence states.
- Platform adapters: sleep lifecycle provider, parking evidence provider, notifications, HealthKit and persistence.

Candidate domain concepts include `SleepLifecycleEvent`, `SleepSession`, `CoachingPolicy`, `CoachingEvent`, `ParkingStation`, `PlacementObservation`, `AdherenceEvent`, `UserOverride`, `SleepOutcome` and `MorningReflection`.

Maintain separate sleep lifecycle and operational states. Preserve evidence source, timestamp and uncertainty. A manual confirmation is a user report; charging is an observation of power status, not independently verified location.

Detailed architecture, deployment target, interfaces, data schemas and state transitions belong in subsequent documents and increments.

## 11. Success criteria and product validation

Version 1.0 should demonstrate that SleepNanny is usable, trustworthy and useful without additional hardware.

| Area | Proposed acceptance criterion |
|---|---|
| Scheduling | Supported Apple lifecycle events drive coaching without a duplicate recurring sleep schedule. |
| Coaching | Notifications follow the configured policy and respect permission settings and the coaching window. |
| Overrides | Each supported override suppresses applicable reminders, persists across launches and recovers correctly. |
| Evidence | Charging, manual confirmation and unknown periods are represented accurately without false claims of room-level detection. |
| Health integration | Available authorized sleep measurements appear correctly; missing or denied data does not prevent core use. |
| Privacy | Personal sleep records and identifiers remain out of the public repository; core operation requires no cloud service. |
| Usability | Parking confirmation and overriding coaching require minimal interaction. |
| Field trial | Complete a proposed 14-night personal trial, document limitations and assess whether the app encourages phone separation. |

Track eligible nights, self-reported parking, observed deviations, unknown nights, overrides and reminder delivery where observable. Report denominators explicitly and separate excused or unobserved nights from failures. Compare available sleep duration and subjective quality descriptively; do not infer causality from a small personal trial. Quantitative behavioral improvement targets will be established after baseline observation rather than invented in advance.

## 12. Development methodology and responsibilities

Follow Conversation-Driven Software Development (CDSD). Product understanding emerges through collaborative discussion, is captured in version-controlled documents, and guides implementation through manageable increments.

| Participant | Responsibility |
|---|---|
| Product owner (Dave Wilson) | Establish vision, make product decisions, approve scope, perform personal field testing and accept increments. |
| ChatGPT | Collaborate on product definition, research, architecture, documentation, implementation proposals and review. |
| Codex | Implement approved increments, maintain repository artifacts, run available tests and report results and limitations. |

GitHub is the authoritative record of accepted project decisions and implementation. Conversation history supports collaboration but does not replace repository documentation. Each increment should define an objective, scope, architecture considerations, acceptance tests and validation evidence. Distinguish implemented behavior, automated test results, physical-device observations and unresolved limitations. Changes to approved scope require product owner review.

## 13. Preliminary roadmap

| Increment | Objective |
|---|---|
| 0 | Establish CDSD project foundation and documentation. |
| 1 | Validate Apple sleep lifecycle integration and reminder timing. |
| 2 | Validate charging observations and iOS background execution. |
| 3 | Implement domain state machines and local persistence. |
| 4 | Implement notification scheduling and coaching policy. |
| 5 | Implement user overrides and notification reconciliation. |
| 6 | Implement parking confirmation and adherence history. |
| 7 | Integrate authorized HealthKit sleep measurements. |
| 8 | Implement morning reflection and weekly trends. |
| 9 | Integrate and validate the application on physical devices. |
| 10 | Conduct personal field trial, resolve release blockers and prepare version 1.0. |

This roadmap is provisional. Feasibility results may reorder or reshape increments. Bluetooth remains outside the version 1.0 scope regardless of the feasibility results unless the product owner explicitly revises that decision.

## 14. Repository documentation

The public repository is `parttimehacker/SleepNanny`. The proposed documentation set includes:

| Artifact | Purpose |
|---|---|
| `PROJECT.md` | Mission, scope, principles and governance. |
| `README.md` | Public project introduction and usage information. |
| `PRODUCT.md` | Functional requirements and user experience. |
| `STORIES.md` | User stories and experiential journeys. |
| `DOMAIN-MODEL.md` | Domain concepts, states and relationships. |
| `ARCHITECTURE.md` | Technical design, interfaces and platform integrations. |
| `ROADMAP.md` | Increment definitions and acceptance criteria. |
| `AGENTS.md` | Codex implementation and collaboration instructions. |
| `PRIVACY.md` | Personal data handling and privacy commitments. |
| `docs/decisions/` | Architectural decision records. |
| `docs/research/`, `docs/increments/`, `docs/validation/` | Research, implementation plans and validation evidence. |

Use synthetic data in public test fixtures. Never commit credentials, personal sleep records or identifying diagnostic logs. A license and contribution policy require separate product owner decisions.

## 15. Initial decisions and open questions

### Established product owner decisions

- Build SleepNanny as an iPhone application focused on removing the phone from the bedroom.
- Use the existing `parttimehacker/SleepNanny` repository.
- Defer Bluetooth integration until version 1.0 is in actual use.
- Do not duplicate Apple's sleep schedule.
- Provide a user-controlled mechanism to silence or delay coaching.

### Proposed baseline decisions for review

- Adopt smartphone parking as the MVP identity and local-first deterministic architecture.
- Treat unknown adherence as unknown, not failure.
- Use independent lifecycle and override states and the proposed override modes.
- Defer Screen Time, cloud services, runtime AI and other optional integrations.
- Conduct a 14-night personal field trial before version 1.0 acceptance.

### Open technical questions

1. Which supported Apple sleep or Focus events can trigger App Intents reliably, including while the iPhone is locked?
2. Can those events provide adequate lead time for coaching without a second sleep schedule?
3. Which charging transitions are observable in foreground, background, suspended, terminated and restarted conditions?
4. What is the minimum honest parking evidence model for a software-only release?
5. Can Apple's calculated Sleep Score be accessed through a documented public API? If not, which HealthKit metrics are appropriate substitutes for reflection without claiming equivalence?
6. How do Focus, notification permissions and override expiry affect reminder delivery and cancellation?
7. What minimum iOS version and device coverage should version 1.0 support?

## 16. Next action

Review and approve this project definition, commit it to the existing repository, then develop the initial product requirements and Increment 1 feasibility plan. Do not begin production implementation before the major platform uncertainties have been investigated and the relevant increment is approved.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.0 | 2026-12-13 | Initial proposed project definition incorporating the product vision and product owner decisions on Bluetooth, repository, sleep schedule ownership and user overrides. |
