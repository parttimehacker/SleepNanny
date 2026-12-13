# SleepNanny

*Put your phone to bed before you put yourself to bed.*

SleepNanny is a planned native iPhone application that encourages people to leave their phones at a designated charging station outside the bedroom during sleeping hours. It complements Apple's sleep ecosystem rather than replacing it.

## Our approach

Physical separation reduces the opportunity to check email, news or other distracting content at night. SleepNanny supports a personal commitment through timely reminders, convenient overrides and honest feedback. Successful parking should require no interaction and, by default, no notification.

## Planned version 1.0

- Use Apple's existing sleep lifecycle without requiring a duplicate recurring sleep schedule.
- Support wired and wireless overnight charging, with automatic parking inference where supported.
- Provide configurable coaching, independent message verbosity, and delay, silence, skip and resume controls.
- Summarize observed charging adherence and authorized HealthKit sleep measurements.
- Provide local history, settings and privacy-conscious diagnostics.
- Offer Professional (default) and Artistic presentation styles for adults who appreciate either understated design or a touch of clever visual humor.

Charging does not prove physical location or continuous phone-free behavior. Missing observations remain unknown. SleepNanny is a behavioral support tool, not a medical device or treatment for insomnia.

## Architecture and development status

The approved design targets iOS 26 or later using Swift, SwiftUI, deterministic domain logic, native Apple frameworks and local persistence. Production and developer-only simulation share the same domain engine. No backend, runtime AI, Bluetooth accessory or proprietary charger is required for v1.0.

**Status:** Project foundation (IP-00); implementation and physical-device feasibility validation have not yet begun. Automatic sleep and charging event delivery, notification reliability and direct access to Apple's Sleep Score remain open questions. There is no released application or installation procedure yet.

## Development methodology

SleepNanny follows Conversation-Driven Software Development (CDSD): the product owner approves requirements and increments, ChatGPT supports design and planning, and Codex implements authorized changes. Decision gates control progression. We manage AI expenditure as deliberately as software complexity, using bounded scope and risk-based validation.

## Project documentation

| Document | Purpose |
|---|---|
| [PROJECT.md](PROJECT.md) | Mission, scope and governance |
| [PRODUCT.md](PRODUCT.md) | Product requirements |
| [STORIES.md](STORIES.md) | Experiential journeys |
| [DOMAIN-MODEL.md](DOMAIN-MODEL.md) | Domain entities and states |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Technical design |
| [TEST-STRATEGY.md](TEST-STRATEGY.md) | Simulation and validation |
| [ROADMAP.md](ROADMAP.md) | Increments and decision gates |
| [AGENTS.md](AGENTS.md) | Codex operating instructions |
| [PRIVACY.md](PRIVACY.md) | Privacy commitments |

Please do not include personal health records, identifying diagnostics or credentials in public issues or contributions. Proposed changes should respect the approved scope and product owner authorization.

## License

SleepNanny is licensed under the [MIT License](LICENSE).
