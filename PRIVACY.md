# SleepNanny — Privacy by Design

Version 1.0 | December 13, 2026 | Proposed for product owner review

## 1. Scope and status

This document defines engineering and product privacy commitments for SleepNanny v1.0. It describes intended behavior, not verified behavior of a released application. Review actual implementation, Apple requirements and public privacy disclosures before distribution.

## 2. Principles

SleepNanny is local-first. Collect only information needed to support overnight parking, coaching and optional sleep reflection. No accounts, backend, advertising, analytics SDKs, runtime AI or remote telemetry are planned for v1.0. Do not sell personal data or use health data for advertising. Do not collect precise location, email, browsing content or message content. Charging is evidence of power state, not room location.

## 3. Data inventory

| Data | Purpose | Handling |
|---|---|---|
| Parking station description and settings | Configure behavior | Local; avoid requiring an address |
| Sleep lifecycle events and timestamps | Associate events with a SleepSession | Local; preserve provenance and uncertainty |
| Charging state and relevant battery observations | Infer parking adherence | Local; no charger or room identity claim |
| Coaching decisions and overrides | Respect preferences and explain behavior | Local |
| Authorized sleep duration and stages | Optional morning and weekly reflection | Read only necessary HealthKit types; minimize duplicated records |
| Morning reflection and derived summaries | Personal feedback | Local |
| Diagnostic events | Troubleshooting and validation | Bounded local log; sanitized export only by explicit action |
| Synthetic fixtures | Development and simulation | Separate store; never use personal HealthKit data |

Apple Sleep Score access remains unverified. Do not collect or reconstruct it by unsupported means.

## 4. Permissions and platform integration

Explain notification and HealthKit access before requesting permissions. Request only required HealthKit read types; no HealthKit writes are planned. Denial, revocation or missing data must not be treated as poor sleep or prevent core parking functionality. Do not claim to distinguish denied read access from absent data when HealthKit does not expose that distinction. Explain how users can manage permissions and Shortcuts automations in iOS. Do not use private APIs or bypass device security. Verify locked-device access and data protection during feasibility work; do not weaken protection merely to obtain background events.

## 5. Storage and retention

Use native local persistence and appropriate iOS data protection. Do not enable app-managed cloud synchronization. Review OS backup behavior and applicable Apple HealthKit restrictions before release; exclude health-derived records and other sensitive files from cloud backups where required. Local-first is not a claim that all OS-managed backups are disabled.

Retain history only for the product's reporting purpose and provide user-controlled deletion. Diagnostic retention must be bounded; the exact limit is an open implementation decision. Avoid sensitive content in system logs, notification previews and crash reports. Do not place personal data in source control, build fixtures or development screenshots.

## 6. User control

Provide settings for coaching and verbosity, temporary overrides, integration status and confirmed deletion of personal history. Deletion removes associated app-owned derived records and applicable diagnostics and reconciles affected pending notifications. It does not delete source records in Apple Health or copies already exported by the user. Clearly distinguish resetting simulation data from deleting personal data. Simulation must never alter production history or send production notifications.

## 7. Diagnostic export and public collaboration

Export requires explicit user action and review. Remove health records, device identifiers, credentials, private notes and identifying configuration by default. Minimize or shift timestamps when possible while preserving event ordering. Behavioral timestamps can still reveal routines; do not promise anonymity. Prefer synthetic reproductions for public issues and Codex tasks. Never automatically upload diagnostics. Once a user shares an export externally, SleepNanny cannot control the recipient's copy.

## 8. Release validation

Before G4, verify the actual data inventory, permissions, storage and backup behavior, deletion, export sanitization, simulation isolation and absence of unintended network transmission. Review notification privacy and current Apple HealthKit and App Store requirements. Prepare accurate public privacy disclosures and a privacy policy suitable for distribution if needed. Report unresolved privacy risks to the product owner; do not pass the release gate with material unresolved risks.

## 9. Change control

New data collection, remote services, third-party analytics or changes to health data handling require explicit product owner approval and revised documentation. Follow AGENTS.md and TEST-STRATEGY.md for proportionate validation. This document does not authorize additional implementation increments.
