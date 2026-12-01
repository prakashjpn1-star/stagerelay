# Readiness acknowledgements and aggregate outcomes

Allow readiness changes only for the actor’s assigned desk and current run/boot-readiness epoch. Persist an increasing readiness revision.

| Boundary | Contract |
| --- | --- |
| Input | Department actor, exact run and occurrence, expected outcome revision |
| Output | One department update and transactionally recomputed aggregate |
| Owns | SR10 |
| Checks | SR-A03, SR-A06 |

```mermaid
flowchart TD
    N0["Allow readiness changes only for the actor’s assigned desk and current run/boot-readiness epoch. Persist an increasing readiness revision."] --> N1
    N1["Accept ACK, COMPLETE or ISSUE only for an issued occurrence in that run. Live sessions have one occurrence per cue; rehearsal repeat changes the occurrence ID."] --> N2
    N2["Duplicates do not duplicate effects. Store department status and recalculate across all required departments while holding the write lock."] --> N3
    N3["ISSUE dominates as NEEDS_ATTENTION. All departments completed gives COMPLETED; otherwise all acknowledged-or-completed gives ACKNOWLEDGED. Retain who still owes work."]
```

## Operation

1. Allow readiness changes only for the actor’s assigned desk and current run/boot-readiness epoch. Persist an increasing readiness revision.

2. Accept ACK, COMPLETE or ISSUE only for an issued occurrence in that run. Live sessions have one occurrence per cue; rehearsal repeat changes the occurrence ID.

3. Duplicates do not duplicate effects. Store department status and recalculate across all required departments while holding the write lock.

4. ISSUE dominates as NEEDS_ATTENTION. All departments completed gives COMPLETED; otherwise all acknowledged-or-completed gives ACKNOWLEDGED. Retain who still owes work.

## Failure and consistency

HOLD still accepts outcomes for accepted instructions. A completed department cannot silently undo completion; a later issue is an explicit event and review path.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A03: Exercise all allowed and forbidden run, occurrence and department transitions against an independently written transition table.
- SR-A06: Retry GO, acknowledge and complete commands after deliberately dropped responses. Each produces one domain effect; conflicting command reuse is rejected.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
