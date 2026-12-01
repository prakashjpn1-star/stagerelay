# High-level design

Prepare a cue plan, call a rehearsal or live run, and preserve every accepted GO, acknowledgement and issue when a desk disconnects or the plan changes. The browser presents decisions and accepted state. The server owns validation, permissions, timing, revision checks and transactions.

```mermaid
flowchart TB
    Browser["Local browser sessions"] --> HTTP["Loopback HTTP and bounded polling"]
    HTTP --> App["Application commands and read models"]
    App --> Domain["StageRelay domain services"]
    Domain --> DB[("SQLite facts state events receipts")]
    Domain --> Files["Immutable packages evidence and reports"]
    App --> Jobs["Bounded draft/import/report jobs"]
    Jobs --> Domain
    Checker["Independent acceptance checker"] --> DB
    Checker --> Files
```

The controller uses one bounded writer queue and short SQLite write transactions. Long comparisons and report construction read a pinned snapshot outside that queue, then publish with a base-revision check. A maximum of one background heavy job is proposed initially; it cannot hold the writer while doing unbounded work.

## Domain flow

```mermaid
flowchart LR
    Script["Original script blocks"] --> Anchor["Revision and anchor review"] --> Package["Validated immutable show package"] --> Run["Pinned run and caller epoch"] --> Standby["Standby and GO eligibility"] --> GO["Committed GO occurrence"] --> Desks["Department outcomes"] --> Review["Run reconstruction and rehearsal notes"]
```

## Components and hand-offs

| Component | Input | Output |
| --- | --- | --- |
| [Script identity cue planning and anchors](design/planning.md) | Draft blocks, cues, selected ranges and immutable prior revision | Validated script/cue revisions and explicit anchor decisions |
| [Rehearsal notes and revision carry-forward](design/notes.md) | Original run, occurrence, package and anchor plus note text | Stable note and revision-specific OPEN, RESOLVED or NEEDS_REVIEW disposition |
| [Show package publication and reviewed adoption](design/packages.md) | Immutable script/cue revisions, dependency graph and review decisions | Digest-pinned package or HOLD adoption event |
| [Caller lease handover and epoch fencing](design/ownership.md) | Run, actor, expected revision and caller epoch | One current owner or NOT_CALLER/STALE_EPOCH |
| [Eligibility and exactly-once GO acceptance](design/go.md) | Run, selected occurrence, caller epoch, expected revisions and command ID | One GO event/receipt or every eligibility blocker |
| [Readiness acknowledgements and aggregate outcomes](design/departments.md) | Department actor, exact run and occurrence, expected outcome revision | One department update and transactionally recomputed aggregate |
| [Run holds advisory time and rehearsal reset](design/run-control.md) | Caller command, active elapsed value, controlled monotonic clock and review decisions | Legal run/occurrence transitions and frozen or advancing show time |
| [Ordered event polling snapshots and browser recovery](design/sync.md) | Last sequence, run ID, package digest and desk identity | Continuous bounded event page or consistent snapshot |
| [Restart clock checkpoints and consistent restore](design/recovery.md) | Database, immutable packages, attachment manifest and new boot ID | Recovered HOLD state with fenced caller and explicit time uncertainty |
| [Run reconstruction review and immutable reports](design/reporting.md) | Pinned initial package, committed events, later adoptions and notes | Reconstructed state and digest-identified report |

## One accepted mutation

```mermaid
sequenceDiagram
    actor U as Browser user
    participant A as Command service
    participant D as SQLite writer
    U->>A: command ID actor target expected revisions
    A->>D: BEGIN IMMEDIATE
    D-->>A: Matching receipt or current state
    alt Receipt already exists
        A-->>U: Original stored outcome
    else New command
        A->>A: Check role revisions and domain preconditions
        A->>D: Domain changes event and receipt
        A->>D: COMMIT
        A-->>U: Accepted identity revision and sequence
    end
```

Read models expose a sequence/watermark with every snapshot. A client rendering old state has no authority to bypass server checks. A process failure after commit can lose the HTTP response; it cannot erase the receipt.
