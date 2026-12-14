# SleepNanny — Development Roadmap

| Field | Value |
|---|---|
| Version | 1.2 |
| Status | Appearance revision for owner review; prior baseline accepted |
| Date | December 14, 2026 |
| Repository | https://github.com/parttimehacker/SleepNanny |
| Baseline | PROJECT.md v1.2; PRODUCT.md v1.2; TEST-STRATEGY.md v1.2; applicable companion appearance revisions |

## 1. Purpose

Deliver a small, native, local-first iOS 26 application that encourages the user to leave the iPhone charging outside the bedroom. Validate the critical Apple platform capabilities before substantial production development, then begin personal use as early as practical. Use deterministic domain logic, injectable dependencies and isolated simulation. Apple owns the sleep schedule; successful parking is silent by default; overrides take precedence; unknown evidence is not failure.

The roadmap is a managed plan, not a fixed schedule or authorization to implement all increments. The product owner approves each increment and each decision gate. No dates, AI expenditure estimates or platform capabilities are promised.

## 2. Decision gate governance

At each gate the owner reviews the evidence and chooses one disposition:

- **Pass:** required evidence and criteria are satisfied; authorize planning of the next phase.
- **Revise:** identify a bounded corrective experiment, scope change or explicit supported-state limitation. Record revised criteria and repeat only affected validation.
- **Hold/stop:** do not proceed when a critical dependency, safety/privacy issue or cost concern makes further work unjustified. Preserve findings and working code.

Codex may recommend a disposition but cannot approve it. A simulator pass is not proof of actual iOS event delivery. Unknown, not run, failed and passed are distinct outcomes. Record accepted residual risks, evidence references, owner decision and next authorized action in a short gate record under `docs/validation/`. No automatic progression or silent relaxation of product objectives.

## 3. Phase 1 — Technical feasibility

| Increment | Objective and bounded scope | Minimum acceptance evidence |
|---|---|---|
| IP-00 | Complete CDSD foundation; reconcile PROJECT.md optional charging language and early roadmap numbering; establish AGENTS.md, README.md and PRIVACY.md. | Owner approves baseline and first increment instructions; repository documents consistent or explicitly cross-referenced. No software tests required. |
| IP-01 | **[Accepted](docs/validation/IP-01.md)** · Create native iOS 26 SwiftUI project, minimal event logging, injectable time and basic isolated simulation. | Build in compatible Xcode; record toolchain/device; launch on simulator and owner device; one deterministic synthetic event advances virtual time without touching personal history. No full UI or speculative service implementations. |
| IP-02 | **[Conditionally accepted](docs/validation/IP-02.md)** · Prototype Shortcuts sleep triggers and App Intents (F1). | On actual device record Wind Down, Bedtime and Wake Up or supported alternatives; verify automatic execution, available timing context, schedule changes and persistence; record missing/late events and supported states. No second recurring schedule. |
| IP-03 | **[Conditionally accepted](docs/validation/IP-03.md)** · Prototype wireless/wired charging events and UIKit battery snapshots (F2). | Owner's wireless pad supports automatic connect/disconnect in documented conditions; compare wired; record full/charge-limit ambiguity, power loss and lifecycle limitations; no physical location claim. |
| IP-04 | **[Conditionally accepted](docs/validation/IP-04.md)** · Prototype notification scheduling, delivery and cancellation (F3). | Observe real-device reminders and cancellation after parking and overrides, including locked-device/Focus behavior; identify timing races, denied permission and overnight cutoff limits; demonstrate a compressed scenario. |

### Gate G1 — Platform viability (after IP-04)

**Disposition: [Revise — bounded progression authorized](docs/validation/G1.md), December 14, 2026. Not a technical Pass.** The owner authorized integrated prototype progression with all original G1 criteria and IP-02–04 deferred validation retained. Revisit outstanding G1 evidence during IP-09 before G2. Unresolved critical blockers require correction or an explicit owner-approved scope revision. This decision does not automatically authorize implementation.

**Question:** Can SleepNanny deliver a credible zero-interaction parking experience without duplicating Apple's sleep schedule?

Required evidence: F1–F3 reports, actual-device outcomes and limitations, automation setup instructions, one integrated compressed scenario, and real Apple sleep lifecycle observations. Use the physical-condition matrix in TEST-STRATEGY.md; its proposed initial three repetitions per feasible core condition are a bounded starting point, not a statistical reliability claim. Distinguish foreground, background, suspended, locked, force-quit and restart where safely reproducible. Record untested states explicitly. Test events and synthetic time do not replace actual sleep events.

Pass when automatic lifecycle and power events can be received and persisted, with appropriate reminder suppression/cancellation, in the owner’s normal supported overnight configuration; no nightly manual action is required in that configuration after setup. Notification limitations and evidence gaps must be honest and acceptable to the owner; no known unresolved critical sleep-disruption or privacy defect. Charging cannot verify room or charger identity.

If unavailable or unreliable, propose a bounded alternative using supported native capabilities, or an explicit revision to product scope for owner approval. Do not introduce a duplicate schedule, mandatory nightly interaction, private API or Bluetooth as an unapproved workaround. Hold production development if the central objective is not credible.

## 4. Phase 2 — Core behavioral functionality

**Execution grouping (owner approved):** IP-05 and IP-06 run together under [IP-05/06](docs/increments/IP-05-06.md). IP-07 and IP-08 run together under [IP-07/08](docs/increments/IP-07-08.md). IP-09 remains separate and includes retained G1 integrated validation. Original IDs, objectives, minimum evidence and test traceability remain intact. Each packet requires separate authorization and acceptance. No production coaching before IP-07/08.

| Increment | Objective and bounded scope | Minimum acceptance evidence |
|---|---|---|
| IP-05 | **[Conditionally accepted](docs/validation/IP-05-06.md)** · Implement deterministic engine, SleepSession and minimal persistence/recovery. | Synthetic evening-to-morning scenario across midnight; duplicate event is idempotent; missing wake does not fabricate completion; persisted state recovers. TS-017/031 and relevant TS-012. |
| IP-06 | **[Conditionally accepted](docs/validation/IP-05-06.md)** · Implement power observations, parking inference and adherence. | Distinguish connected/full, disconnected, unknown and user report; stale evidence and gaps remain unknown; no location claim; focused tests selected from TS-001/004/005/018/025–027. |
| IP-07 | **[Conditionally accepted](docs/validation/IP-07-08.md)** · Implement bounded coaching policy and notification reconciliation. | Early parking remains silent; parking after reminder cancels eligible pending reminders; no obsolete overnight routine coaching; targeted TS-001/002/024. |
| IP-08 | **[Conditionally accepted](docs/validation/IP-07-08.md)** · Implement in-app delay, silence, skip, suspend and resume. | Overrides persist and take precedence; excused nights not failures; expiry outside eligible window does not nag; targeted TS-008–010/020/021/032. |
| IP-09 | Integrate a usable Today screen and minimal setup, status and diagnostic views with validated adapters. | Owner can set up automations, designate station, observe state, override and use a compressed end-to-end scenario plus an actual evening/morning. Identify unknowns and degraded integration. |

### Gate G2 — Ready for personal use (after IP-09)

**Question:** Can the owner safely and conveniently use SleepNanny in a normal evening routine?

Pass when the actual iPhone and wireless pad support a usable end-to-end evening: Apple lifecycle drives the session; automatic parking suppresses unnecessary messages; missing evidence is visible; override and recovery work; morning status is available at least in minimal form. Demonstrate a parked and a non-parked or overridden scenario without intentionally disrupting sleep. Owner accepts supported conditions and can stop use at any time. Essential local data handling and diagnostics are in place. Perform applicable milestone unit regression according to budget policy. If a critical behavior fails, revise only that scope before starting routine use. Personal use may begin here; formal release trial comes later.

## 5. Phase 3 — Complete product experience

| Increment | Objective and bounded scope | Minimum acceptance evidence |
|---|---|---|
| IP-10 | Complete onboarding and integration readiness. | User can configure station and Apple automations, understand evidence limits, grant/deny permissions and recover from missing integration without duplicate schedule. EJ-0001; PR-025. |
| IP-11 | Implement Settings, independent coaching persistence/message verbosity and Artistic/Professional appearance. | Essential default is silent on success; informative mode optional; diagnostic mode logs details without additional routine alerts; preferences persist; Professional defaults; both styles share views and behavior; targeted accessibility and appearance checks. EJ-0008; ADR-013–015, 030–032. |
| IP-12 | Implement optional read-only HealthKit sleep outcomes (F4). | Authorized duration/stages aggregated without overlap double counting; denial/missing data leaves core usable; verify documented Sleep Score API or omit score/clearly label optional user report. TS-016; PR-018/019. |
| IP-13 | Implement morning reflection, corrections and weekly trends. | Reports distinguish observed/inferred/unknown/excused, disclose denominators and never imply causation or continuous verification; TS-028; EJ-0006/0007. |
| IP-14 | Implement quick-access override candidate and sanitized diagnostic export; finish developer-only Test Bench and public history deletion as needed. | Verify supported Control Center/App Intents behavior or seek owner approval for in-app fallback; export requires user action; production data isolated, deletion confirmed, release build excludes simulation. TS-029/030; PR-021/022/024. |

### Gate G3 — Feature complete (after IP-14)

**Question:** Does the application satisfy approved v1.0 product requirements?

Pass when PR-001–025 and accepted subsequent decisions have concise traceability to implementation and validation or explicitly approved limitations; eight experiential journeys have been reviewed against evidence, not necessarily rerun individually. Validate HealthKit on device, default silence, override precedence, diagnostic privacy and simulation isolation. Complete applicable milestone regression with focused checks for high-risk behavior. Owner accepts remaining limitations and authorizes the formal field trial. No Sleep Score claim without documented support. Do not add deferred features to compensate for gaps.

## 6. Phase 4 — Field validation and release

| Increment | Objective and bounded scope | Minimum acceptance evidence |
|---|---|---|
| IP-15 | Conduct personal field trial using normal Apple schedule and wireless pad. | Proposed 14 actual nights; record parking evidence/gaps, exceptions, unnecessary reminders, manual interactions, usefulness and optional sleep outcomes. Owner may stop anytime. Report aggregate, sanitized findings only. |
| IP-16 | Address significant field findings. | Prioritize reliability, privacy, sleep disruption and usability; owner approves bounded fixes; reproduce actionable defects and rerun affected tests. No unrelated redesign. |
| IP-17 | Complete release validation and privacy review. | Release configuration build, applicable broad unit/integration suites once with concise results, critical device checks, permissions and data deletion/export review, no simulation controls or personal data in release/repo; identify residual risks. |
| IP-18 | Establish v1.0 release baseline. | Following G4 approval, tag accepted commit, publish release notes, supported conditions, setup and privacy documentation. Public/App Store distribution is a separate owner decision; no automatic submission. |

### Gate G4 — Version 1.0 release readiness (after IP-17, before IP-18)

**Question:** Is SleepNanny reliable, useful and trustworthy enough to establish v1.0?

Pass requires owner acceptance of actual field experience; documented automatic parking and lifecycle behavior in supported conditions; functioning overrides; honest missing-data reporting; applicable tests passing or noncritical exceptions explicitly accepted; no known critical privacy, sleep-disrupting or core reliability defects; release-build isolation verified; privacy and setup documentation current. Evaluate behavioral value (less nighttime interaction, fewer unnecessary reminders, minimal manual effort) separately from sleep outcomes. No causal/clinical claims. Establish quantitative trial targets before IP-15 based on earlier findings, rather than inventing thresholds now. Record trial limitations and any missing nights. If significant issues persist, hold release or authorize a bounded IP-16 follow-up and affected revalidation. A GitHub tag does not establish App Store approval or actual adoption.

## 7. Increment instructions and budget discipline

Each approved implementation packet contains: ID/objective; relevant document sections and requirement/test IDs; scope and out-of-scope; acceptance criteria; minimum validation; expected deliverables; stop conditions. Build only the current increment. Avoid re-reading all project files or implementing every planned folder when not necessary; follow AGENTS.md and relevant approved documents.

For code increments, perform a build and a small relevant set of new/affected tests; for documentation-only increments, no build or regression run. Test IDs above are selection guidance, not a mandate to execute all listed scenarios each time. Reuse fixtures and existing tests; broad suites at significant milestones/release or justified broad-impact changes. Prefer a single concise invocation and local scripts/CI where available. Do not repeatedly analyze successful output, rerun unchanged successful tests, add unrelated coverage or investigate unrelated failures. Stop for owner approval before extensive testing, repeated debugging, broad refactoring, scope expansion or expensive investigations. No numerical AI cap is assumed. Essential physical validation and privacy/override/notification checks must not be silently waived.

Report only actionable results: branch/commit, changed files, build/test commands and pass/fail/skip/not-run counts, acceptance evidence, unresolved limitations, required owner actions and proposed next decision. Do not claim device results without actual observation. Owner conducts device tests that Codex cannot perform; provide concise repeatable instructions. Keep personal health data and identifiable logs out of the public repository.

## 8. Scope boundaries and change control

No Bluetooth until v1.0 is in actual use, no smart dock, backend, accounts, cloud sync, runtime AI, Screen Time restrictions or Apple Watch companion in v1.0. Use native Apple frameworks; no third-party dependencies without owner approval. Control Center and direct Sleep Score access are feasibility-dependent, not promised capabilities.

This roadmap supersedes preliminary increment sequences in PROJECT.md and TEST-STRATEGY.md §10 for sequencing only; it does not waive test or product requirements. Reconcile references during IP-00 without changing approved product intent. Keep IDs stable; split an increment using suffixes if necessary, preserving traceability. Changes to requirements, gates or significant scope require owner approval and an explicit document revision or decision record.

## 9. Decision register additions

| ID | Decision | Status |
|---|---|---|
| ADR-024 | Validate critical platform capabilities before substantial production development. | Owner approved roadmap direction |
| ADR-025 | Begin personal use as soon as the minimum viable behavioral experience is available. | Owner approved roadmap direction |

ADR-001–023 remain governed by accepted baseline documents. Gate mechanics, exact acceptance evidence, and increment boundaries in this document are proposed operational details for owner review.

## 10. Current status and next action

The product owner accepted IP-01 — Application Foundation on December 13, 2026. All seven acceptance criteria are satisfied. See the [validation record](docs/validation/IP-01.md).

The product owner conditionally accepted [IP-02 — Apple Sleep Lifecycle Integration](docs/validation/IP-02.md) on December 14, 2026. All seven manual physical-device checks passed. Locked-device automatic execution, genuine Apple Sleep lifecycle events and an Apple Health schedule adjustment are deferred to integrated application validation and remain unverified.

The product owner conditionally accepted [IP-03 — Wireless Charging Detection](docs/validation/IP-03.md) on December 14, 2026. Six physical iPhone checks passed, including wireless pad connection and removal. Physical Shortcuts invocation, charger receipt persistence, locked automatic charger events, wired comparison and extended charging conditions remain unverified and deferred to integrated application validation.

The product owner conditionally accepted [IP-04 — Notification Feasibility](docs/validation/IP-04.md) on December 14, 2026. All six reported iPhone checks passed. Focus behavior, authorization edge cases, overnight cutoff and integrated notification suppression after parking or overrides remain unverified and deferred to integrated application validation. All IP-02 and IP-03 deferrals remain open.

On December 14, 2026 the owner chose [G1 Revise](docs/validation/G1.md) and approved three Phase 2 packets. Following preparation and review, the owner separately authorized IP-05/06 implementation. The owner conditionally accepted [IP-05/06](docs/validation/IP-05-06.md) on December 14, 2026 after six physical iPhone checks passed. Additional physical Test Bench validation, exceptional storage failures and exceptional clock changes are deferred to integrated validation. All IP-02–04 deferrals remain open. G1 remains Revise and G2 remains pending.

The owner conditionally accepted [IP-07/08](docs/validation/IP-07-08.md) on December 14, 2026 after six physical iPhone checks passed. Remaining physical Test Bench checks, automatic follow-up execution, exceptional recovery, integrated notification cancellation and missing-event behavior remain unverified and deferred to IP-09. All IP-02 through IP-05/06 deferrals remain open. G1 remains Revise and G2 remains pending. IP-09 requires separate authorization.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.0 | 2026-12-13 | Initial roadmap: four phases, 19 increments, four owner-controlled decision gates and cost-conscious validation. |
| 1.2 | 2026-12-14 | Recorded G1 Revise and consolidated Phase 2 into three packets while retaining all original gate evidence and deferred checks. |

Appearance work is deferred to IP-11; IP-01–IP-04 use basic native controls and G1 has no visual-style acceptance requirement. IP-05–IP-09 prioritize functional UI. Both styles are included in G3 feature completeness and evaluated during field use. No new increment or gate is created.
