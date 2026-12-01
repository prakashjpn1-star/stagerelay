# Run occurrence and clock contracts

## Run state

```mermaid
stateDiagram-v2
    [*] --> PREPARED
    PREPARED --> RUNNING: explicit start by current caller
    RUNNING --> HOLD: hold takeover or restart recovery
    HOLD --> RUNNING: explicit reviewed resume
    RUNNING --> FINISHED: all required cues settled
    HOLD --> FINISHED: all required cues settled and explicit finish
    PREPARED --> ABORTED: explicit abort
    RUNNING --> ABORTED: explicit abort
    HOLD --> ABORTED: explicit abort
    FINISHED --> [*]
    ABORTED --> [*]
```

Only one PREPARED/RUNNING/HOLD live session exists per production. Rehearsals are separate sessions. A proposed baseline permits finish while RUNNING or HOLD, provided every current required cue and preserved issued occurrence is COMPLETED or SKIPPED. Any unresolved issue requires resolution or an ABORTED outcome.

## Occurrence state and department aggregation

```mermaid
stateDiagram-v2
    [*] --> PLANNED
    PLANNED --> STANDBY: caller selects cue
    PLANNED --> SKIPPED: explicit reason
    STANDBY --> SKIPPED: explicit reason
    STANDBY --> GO_ISSUED: all eligibility checks pass
    GO_ISSUED --> ACKNOWLEDGED: all departments acknowledge or complete
    GO_ISSUED --> COMPLETED: all complete
    ACKNOWLEDGED --> COMPLETED: all complete
    GO_ISSUED --> NEEDS_ATTENTION: department issue
    ACKNOWLEDGED --> NEEDS_ATTENTION: department issue
    COMPLETED --> NEEDS_ATTENTION: explicitly reported later issue
    NEEDS_ATTENTION --> GO_ISSUED: reviewed resolution with outcomes still owed
    NEEDS_ATTENTION --> ACKNOWLEDGED: reviewed resolution and all acknowledge
    NEEDS_ATTENTION --> COMPLETED: reviewed resolution and all complete
```

Department state is NOT_ACKNOWLEDGED, ACKNOWLEDGED, COMPLETED or ISSUE. A direct COMPLETE is allowed and satisfies acknowledgement. An ISSUE dominates aggregation. Resolving an issue requires the caller’s disposition and affected department confirmation; it cannot erase the original issue event or invent completion. Duplicate ACK/COMPLETE retains the same effect. Late issue after completion reopens attention explicitly and can block finish.

A live cue has one occurrence. A rehearsal reset is an explicit HOLD-only command; the baseline permits it after the previous occurrence is completed or skipped. Resolve an issued problem first. The new occurrence has a new ID and starts PLANNED; old IDs cannot accept new outcomes. Retain all earlier occurrences in the report. Reset creates review obligations for downstream eligibility that used the predecessor’s old occurrence.

## GO predicate and race order

Accept GO exactly when run is RUNNING, occurrence is STANDBY, caller owner/epoch/lease is current, all configured prerequisite statuses and guards hold, and required readiness rows are current. Compare relevant revisions inside the write transaction and report every blocker. Preflight is informational. Cue timing never grants eligibility.

```mermaid
sequenceDiagram
    actor C as Caller
    actor O as Department desk
    participant W as SQLite writer
    O->>W: Withdraw readiness
    W-->>O: Committed sequence n
    C->>W: GO with original command ID
    W->>W: Recheck readiness after n
    W-->>C: CUE_BLOCKED and current readiness
    Note over C,W: Reversing commit order permits GO first and records that earlier eligibility
```

HOLD before GO blocks GO; GO before HOLD remains accepted and may still receive outcomes. Replaying the original GO receipt is valid after HOLD and never emits another instruction.

## Active show time and lease time

Persist active_elapsed_ms at every accepted command and CLOCK_CHECKPOINT at least once per second. Within one boot, while RUNNING, elapsed = persisted base + monotonic_now - monotonic_anchor. On HOLD, elapsed stays at its committed value. UTC audit timestamps are informational; browser wall clocks have no authority.

On restart restore the latest persisted elapsed value from any committed command/checkpoint event. Do not discard a later command value just because an earlier event was named CLOCK_CHECKPOINT. The outage and unmeasured interval are explicit; no guessed wall-clock duration is added. Append recovery HOLD, fence caller epoch, invalidate readiness and require reacquisition/review.

Caller leases use boot-local monotonic time and a persisted boot ID/epoch. Proposed defaults are a ten-second lease and three-second explicit renewal. These are design defaults, not measured performance. If another actor takes over after expiry, increment epoch and force HOLD with review obligations. Old commands are rejected inside the transaction.

## Package adoption and reconnect

Adopt only on HOLD with a reviewed full diff. Unissued cue definitions may map to the new package; issued occurrences retain original definitions, departments, anchors and prerequisite occurrence IDs. Broken links block resume. A snapshot contains all package identities needed to render these mixed historical definitions.

Ordered event pages return a continuous range after last_sequence and a fixed head_sequence. If retention removed a range, return SNAPSHOT_REQUIRED. Build a snapshot and its sequence in one database read transaction, then fetch strictly later events. Apply events to the display only; reconnect cannot execute a domain command.
