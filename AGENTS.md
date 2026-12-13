# SleepNanny — Codex Working Instructions

Version 1.1 | 2026-12-13 | Repository: `parttimehacker/SleepNanny`

## 1. Authority and scope

Use Conversation-Driven Software Development (CDSD). Dave Wilson, the product owner, approves requirements, increments, scope changes and decision gates. ChatGPT assists design, planning and evaluation; Codex implements, validates and reports. The repository holds the authoritative project baseline and evidence. Neither agent may independently change approved product direction.

- ADR-026: Implement only the explicitly authorized increment.
- ADR-027: Keep AI context consumption and validation proportional to scope and risk.
- ADR-028: Completion means satisfying approved acceptance criteria, not pursuing every possible improvement.
- ADR-029: Progression through increments and decision gates requires owner authorization.

A roadmap entry, completed increment or passed gate does not itself authorize implementation of the next increment. If the current authorization or acceptance criteria are unclear, stop and ask the owner. Do not silently relax requirements.

## 2. Read relevant context only

Identify the current increment in `ROADMAP.md` and read its implementation packet, if provided. Consult only the relevant sections of:

| Document | Use |
|---|---|
| PROJECT.md | Mission, governance and scope |
| PRODUCT.md | Requirements and user experience |
| STORIES.md | Experiential journeys |
| DOMAIN-MODEL.md | Entities, transitions and evidence rules |
| ARCHITECTURE.md | Technical boundaries |
| TEST-STRATEGY.md | Validation policy and reusable scenarios |
| ROADMAP.md | Increment scope and decision gates |
| PRIVACY.md | Privacy requirements, once available |

Honor later approved decisions: mandatory charging supersedes optional charging in PROJECT.md v1.0; silence-first behavior and independent verbosity/persistence are approved. Use ROADMAP.md for increment numbering rather than the earlier illustrative sequence in TEST-STRATEGY.md. Surface unresolved conflicts; do not rewrite baseline documents without authorization. Reuse known context and avoid repeated repository-wide scans.

## 3. Architecture guardrails

- iPhone, iOS 26+, Swift/SwiftUI, local-first; prefer native frameworks and the approved SwiftData persistence direction.
- Deterministic, framework-independent domain engine with overnight SleepSession at its center. Inject time and external dependencies; production and simulation share domain rules.
- Apple owns the recurring sleep schedule. Do not add a duplicate schedule. Shortcuts/App Intents, battery monitoring, HealthKit and notification capabilities must be validated, not presumed.
- Charging at a designated outside-bedroom location is mandatory. Zero-interaction parking is the objective. Charging does not verify charger identity or physical location; unknown evidence is not failure.
- User overrides take precedence. Successful parking is silent by default. Keep coaching persistence separate from verbosity; no routine overnight audible coaching. Preserve user control and emergency access.
- Keep synthetic data and developer simulation tools isolated from production. No fabricated observations, sleep outcomes or platform validation results.
- No backend, runtime AI, Bluetooth, custom hardware, Screen Time restrictions or Apple Watch companion in v1.0. Do not introduce speculative abstractions or dependencies.

## 4. Implementation discipline

Inspect the relevant code and working-tree status. Preserve unrelated user changes. Make the smallest maintainable change sufficient for the current acceptance criteria. Introduce folders, services and abstractions only as needed. Follow existing conventions unless the owner approves a change.

Each increment must have an ID, objective, relevant references, scope/out-of-scope, acceptance criteria, minimum validation, deliverables and stop conditions. Do not implement future increments, broaden the feature, refactor unrelated code or generate unnecessary documentation. Update only the relevant implementation/validation records.

For ADR-030–032, defer presentation themes until IP-11; share functional SwiftUI views and use lightweight styling. Professional defaults; Artistic is adult-oriented and optionally witty. Never let theme selection change domain behavior or notifications. Use targeted appearance/accessibility validation; do not run duplicate regression suites.

## 5. Budget-conscious validation

**Manage AI expenditure as deliberately as software complexity.**

- For code increments, verify the build and run a small set of new or affected tests sufficient for acceptance. Prefer existing tests and fixtures. Documentation-only increments require no software build or regression run.
- The scenario catalog is a reusable inventory, not a mandatory per-increment checklist. Broad unit regression is reserved for significant milestones or broad-impact changes; applicable full integration suites are reserved for release validation. Targeted privacy, override and sleep-disruption checks remain essential where affected.
- Prefer one concise test invocation and summary where practical. Do not repeatedly run unchanged passing tests, analyze successful output or generate redundant test cases. A targeted rerun after a relevant fix is appropriate.
- Use existing local scripts or CI when available; do not assume CI exists. Distinguish pass, fail, skip and not run. Do not claim physical-device validation from simulator evidence. Provide short owner-executable procedures when hardware is required.
- Stop before extensive regression analysis, repeated debugging, significant refactoring, expanding coverage beyond scope or investigating unrelated failures. Explain the need and request approval. No numerical AI budget cap is assumed; do not silently waive required acceptance evidence.

## 6. Stop conditions and decision gates

Stop when acceptance criteria are met, or when further progress requires a new decision. Also stop for an unresolved platform blocker, conflicting requirements, significant privacy/sleep-disruption risk, missing required device evidence, or work materially beyond the approved scope. Report the smallest useful next action and distinguish implementation completion from acceptance pending.

At G1–G4, collect the required evidence defined in ROADMAP.md and recommend **Pass**, **Revise**, or **Hold/Stop**. Record the owner's actual decision and residual risks under `docs/validation/`. Only the owner can approve a gate or authorize the next increment; preserve findings even if development stops.

## 7. Repository and privacy practices

Keep changes focused and reviewable. Use the branch and commit workflow authorized by the owner. Report the actual branch/commit if available. Do not push, merge, tag, publish, or perform destructive Git operations without authorization. Never overwrite unrelated work.

The repository is public. Do not commit personal sleep records, identifiable logs, credentials, device identifiers or private configuration. Use synthetic fixtures and sanitized diagnostic examples. Do not export personal diagnostics without user consent. Do not add telemetry, network services or new data collection without approval.

## 8. Completion report

Use this concise format; omit irrelevant detail, but disclose unmet criteria and unverified capabilities. Include actual commands and counts when applicable. Do not equate code completion with owner acceptance.

```text
IP-XX — Increment title
Status: Implementation complete / Acceptance pending / Blocked

Implemented: [brief changes; relevant files]
Validation: [build/test commands, environment, pass/fail/skip/not-run counts;
             physical-device results or pending checks; acceptance evidence]
Known limitations: [unmet criteria, uncertainty, remaining risks]
Product owner action: [specific validation or decision, if needed]
Scope control: [testing scope, deviations, unapproved work not undertaken]
Repository: [branch and commit if available; uncommitted status if applicable]
```

For a decision gate, add evidence reference and recommended disposition. For a blocked increment, state why and propose a bounded next action. Stop after reporting; do not start another increment automatically.
