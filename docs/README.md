# Documentation guide

Prepare a cue plan, call a rehearsal or live run, and preserve every accepted GO, acknowledgement and issue when a desk disconnects or the plan changes. This guide connects the source requirements to the decisions an implementer needs.

| Document | Purpose |
| --- | --- |
| [Requirements](requirements.md) | Scope, actors, exact requirement IDs and operating targets |
| [Source review](source-review.md) | Domain risks, interpretations and delivery boundary |
| [High-level design](high-level-design.md) | Runtime boundaries, system flow and transaction sequence |
| [Component designs](design/README.md) | Algorithms, ownership, inputs, outputs and failure paths |
| [Architecture decisions](decisions.md) | Chosen stack and domain trade-offs |
| [Data model](data-model.md) | Relationships, persistence and invariants |
| [State and time contracts](state-and-time.md) | Permitted transitions, clock and identity rules |
| [API](api.md) | Routes, command protocol, errors and revisions |
| [Browser journeys](browser.md) | Screens, concurrency and keyboard behaviour |
| [Security and roles](security-and-roles.md) | Local roles, bounded input and attachments |
| [Operations](operations.md) | Recovery, export, backup, restore and limits |
| [Acceptance plan](acceptance-plan.md) | Source checks, independent oracles and race tests |
| [Acceptance report](acceptance-report.md) | Honest execution status for every check |
| [Traceability](traceability.md) | Every requirement mapped to components and checks |
| [Delivery plan](delivery.md) | Milestones and release evidence |
| [Indian context](indian-context.md) | Fictional examples and language conventions |

Companions: [JSON Schemas](../schemas/README.md), [examples](../examples/README.md), [SQLite schema](../database/README.md), [OpenAPI](../api/README.md) and [source archive](source/README.md).

Additional algorithm contract: [events and reconstruction](event-contract.md).
