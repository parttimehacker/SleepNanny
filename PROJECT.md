# SleepNanny — Project Definition

| Field | Value |
|---|---|
| Document version | 1.2 |
| Status | Appearance revision for owner review; prior baseline accepted |
| Date | December 13, 2026 |
| Product owner | Dave Wilson |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Target platform | Apple iPhone (iOS 26 or later) |
| Development methodology | Conversation-Driven Software Development (CDSD) |

## 1. Background and problem statement

Smartphones provide convenient access to email, news, entertainment and other activities that can interfere with a person's intended sleep routine. When a phone is within reach in the bedroom, a person may be tempted to use it before falling asleep or after awakening during the night.

SleepNanny addresses this specific behavioral problem by encouraging the user to leave their iPhone at a designated location outside the bedroom during their intended sleeping hours. It complements Apple's sleep capabilities rather than attempting to replace them.

## 2. Mission

Help people develop healthier nighttime smartphone habits by encouraging physical separation from their iPhone during designated sleeping hours, while respecting their autonomy and individual circumstances.

## 3. Vision

SleepNanny will become a trusted, unobtrusive companion that helps users honor their own commitments about nighttime smartphone use. It will provide timely reminders, evidence-aware adherence feedback and reflection on sleep outcomes without becoming another reason to interact with the phone.

**Product tagline (proposed):** Put your phone to bed before you put yourself to bed.

Adults are the primary intended audience. Artistic presentation may use clever, sophisticated visual humor that invites a smile without infantilizing users. Professional is the default. Both styles serve the same mission.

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

- **Silence first:** Successful adherence should suppress unnecessary reminders.
- **Testability by design:** Business rules must be testable without waiting for real time, changing actual battery charge or accessing personal sleep records.
- **Cost-conscious development:** Manage AI expenditure as deliberately as software complexity.

## 6. Intended user experience

### 6.1 Initial configuration

The user identifies an overnight parking location outside the bedroom, configures coaching preferences, grants only necessary permissions, and completes any required Apple Shortcuts or sleep integration setup. The parking location must be a conventional wired or wireless charging station outside the bedroom. Connection to power is required for overnight adherence, subject to authorized exceptions. Charging is not proof of physical location.

### 6.2 Evening lifecycle

Apple's sleep lifecycle provides the intended timing context, subject to supported integration capabilities. SleepNanny issues a gentle reminder, a preparation reminder and an action-required reminder according to the user's coaching policy. The exact timing and persistence are configurable and must be feasible with the available lifecycle events.

The preferred experience is zero-interaction parking: connect the phone and walk away. Infer parking from available power evidence; manual confirmation is an optional fallback and does not waive the charging requirement. Successful parking is silent by default. Coaching persistence and message verbosity are independently configurable; diagnostic logging does not increase nighttime notification noise. Pending reminders should stop when parking is sufficiently confirmed or the user overrides coaching. Routine audible coaching should end by the intended sleep period.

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
- Designated overnight charging station, zero-interaction parking objective and optional manual confirmation.
- Mandatory power connection during the planned overnight period, with evidence-aware charging-state observations where available.
- Configurable coaching policy and local notifications.
- Pause, delay, silence, skip and resume behavior.
- Evidence-aware overnight adherence history.
- Authorized HealthKit sleep statistics and morning/weekly summaries.
- Local persistence, permission management, privacy controls, settings and sanitized diagnostics.
- Developer-only Test Bench with isolated simulation data and injectable time and device dependencies.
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

Use a local-first, event-driven architecture with deterministic domain rules and separable platform integrations. The approved baseline is a small native iOS 26 application using SwiftUI, SwiftData, native Apple frameworks and no backend or runtime AI. ARCHITECTURE.md governs technical detail; platform integrations remain subject to feasibility.

- Presentation: tonight's status, override controls, history and settings.
- Application coordination: lifecycle events, notification scheduling and reconciliation.
- Domain: independent sleep lifecycle, coaching/override and parking evidence states.
- Platform adapters: sleep lifecycle provider, parking evidence provider, notifications, HealthKit and persistence.

Candidate domain concepts include `SleepLifecycleEvent`, `SleepSession`, `CoachingPolicy`, `CoachingEvent`, `ParkingStation`, `PlacementObservation`, `AdherenceEvent`, `UserOverride`, `SleepOutcome` and `MorningReflection`.

Maintain separate sleep lifecycle and operational states. Preserve evidence source, timestamp and uncertainty. A manual confirmation is a user report; charging is an observation of power status, not independently verified location.

SleepSession is the central evening-to-morning entity, beginning with Wind Down and ending with Wake Up when observed. Independent lifecycle, power, parking, override and coaching states cooperate through events. Missing boundaries remain incomplete rather than fabricated. Production and simulation share the same deterministic domain engine; external time and device dependencies are injectable. Simulation data is isolated. See DOMAIN-MODEL.md, ARCHITECTURE.md and TEST-STRATEGY.md.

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

Manage AI expenditure as deliberately as software complexity. Codex must make the smallest sufficient change, use targeted risk-based validation, avoid unrelated investigations and stop at acceptance criteria. Broad regression is reserved for justified milestones and release validation. Obtain owner approval for substantial extra work. Follow AGENTS.md for concise completion reports and stop conditions.

## 13. Approved roadmap

ROADMAP.md is authoritative for increment sequencing and gate acceptance criteria; it supersedes the preliminary v1.0 roadmap.

| Phase | Increments | Decision gate |
|---|---|---|
| Technical feasibility | IP-00–IP-04 | G1 — Platform viability |
| Core behavioral functionality | IP-05–IP-09 | G2 — Personal-use readiness |
| Complete product experience | IP-10–IP-14 | G3 — Feature completeness |
| Field validation and release | IP-15–IP-17 | G4 — Release readiness |
| Release baseline | IP-18 | Requires G4 approval |

The product owner decides pass, revise or hold/stop at each gate and separately authorizes every increment. Begin personal use when the core experience is ready. No Bluetooth implementation before v1.0 is in actual use.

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
| `TEST-STRATEGY.md` | Budget-conscious testing and simulation. |
| `LICENSE` | MIT license. |
| `docs/decisions/` | Architectural decision records. |
| `docs/research/`, `docs/increments/`, `docs/validation/` | Research, implementation plans and validation evidence. |

Use synthetic data in public test fixtures. Never commit credentials, personal sleep records or identifying diagnostic logs. The product owner has selected the MIT license and confirmed the repository license change.

## 15. Initial decisions and open questions

### Consolidated decision register

The following summarizes the accepted document baseline and subsequent owner agreements; detailed rules remain in the referenced product, domain, architecture, roadmap and agent documents.

| ID | Decision |
|---|---|
| ADR-001 | Physical separation first |
| ADR-002 | Local-first architecture |
| ADR-003 | Defer Bluetooth until v1.0 is in actual use |
| ADR-004 | Apple owns the sleep schedule |
| ADR-005 | User overrides take precedence |
| ADR-006 | Unknown adherence is not failure |
| ADR-007 | Charging is mandatory |
| ADR-008 | Zero-interaction parking is a primary objective |
| ADR-009 | Inject external time and device dependencies |
| ADR-010 | Production and simulation share domain logic |
| ADR-011 | Structured diagnostic events support reproduction |
| ADR-012 | Isolate simulation data |
| ADR-013 | Silence is the default for successful adherence |
| ADR-014 | Coaching persistence and verbosity are independent |
| ADR-015 | Separate developer simulation from production operation |
| ADR-016 | SleepSession is the central domain entity |
| ADR-017 | Independent cooperating state models |
| ADR-018 | Event-driven logic rather than continuous polling |
| ADR-019 | No backend or cloud infrastructure for v1.0 |
| ADR-020 | Deterministic logic rather than runtime AI |
| ADR-021 | Prefer native Apple frameworks |
| ADR-022 | Introduce components incrementally |
| ADR-023 | Minimum iOS 26 deployment target |
| ADR-024 | Validate critical platform capabilities first |
| ADR-025 | Begin personal use as soon as viable |
| ADR-026 | Implement only the authorized increment |
| ADR-027 | Context and validation effort proportional to scope and risk |
| ADR-028 | Completion defined by approved acceptance criteria |
| ADR-029 | Owner authorizes progression through increments and gates |
| ADR-030 | Adults are the primary intended audience (market assumption). |
| ADR-031 | Artistic and Professional are independent user-selectable presentation styles; Professional defaults. |
| ADR-032 | Both styles share functional views and domain behavior through lightweight theming. |

The 14-night field trial remains proposed; exact coaching intervals, evidence freshness and diagnostic retention remain open.

### Open technical questions

1. Which supported Apple sleep or Focus events can trigger App Intents reliably, including while the iPhone is locked?
2. Can those events provide adequate lead time for coaching without a second sleep schedule?
3. Which charging transitions are observable in foreground, background, suspended, terminated and restarted conditions?
4. What is the minimum honest parking evidence model for a software-only release?
5. Can Apple's calculated Sleep Score be accessed through a documented public API? If not, which HealthKit metrics are appropriate substitutes for reflection without claiming equivalence?
6. How do Focus, notification permissions and override expiry affect reminder delivery and cancellation?
7. Which iOS 26 device and execution conditions can be supported reliably?

## 16. Next action

Review and approve this reconciliation together with README.md and PRIVACY.md. Complete the IP-00 review and prepare IP-01 instructions for separate owner authorization. Do not begin software implementation until authorized. No platform feasibility experiment is yet recorded as complete.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.0 | 2026-12-13 | Initial proposed project definition incorporating the product vision and product owner decisions on Bluetooth, repository, sleep schedule ownership and user overrides. |
| 1.1 | 2026-12-13 | Reconcile mandatory charging, zero-interaction parking, silence, simulation, iOS 26, ADR-001–029, approved roadmap, MIT and CDSD cost governance. |
