# Run holds advisory time and rehearsal reset

On every accepted command, compute active elapsed from the current boot’s monotonic anchor only while RUNNING. Commit CLOCK_CHECKPOINT at least once per second.

| Boundary | Contract |
| --- | --- |
| Input | Caller command, active elapsed value, controlled monotonic clock and review decisions |
| Output | Legal run/occurrence transitions and frozen or advancing show time |
| Owns | SR11, SR12, SR16 |
| Checks | SR-A05, SR-A09, SR-A03 |

```mermaid
flowchart TD
    N0["On every accepted command, compute active elapsed from the current boot’s monotonic anchor only while RUNNING. Commit CLOCK_CHECKPOINT at least once per second."] --> N1
    N1["HOLD snapshots elapsed and prevents new GO, while outcomes for already-issued work remain valid. Due/overdue advisories never issue GO."] --> N2
    N2["Resume requires reviewed dispositions for NEEDS_ATTENTION, invalidated readiness and dependency/adoption impacts. Reviewing an issue never fabricates department completion."] --> N3
    N3["A rehearsal-only reset on HOLD creates a new occurrence ID. Flag downstream occurrences whose recorded eligibility used the predecessor; resolve that review before resume."]
```

## Operation

1. On every accepted command, compute active elapsed from the current boot’s monotonic anchor only while RUNNING. Commit CLOCK_CHECKPOINT at least once per second.

2. HOLD snapshots elapsed and prevents new GO, while outcomes for already-issued work remain valid. Due/overdue advisories never issue GO.

3. Resume requires reviewed dispositions for NEEDS_ATTENTION, invalidated readiness and dependency/adoption impacts. Reviewing an issue never fabricates department completion.

4. A rehearsal-only reset on HOLD creates a new occurrence ID. Flag downstream occurrences whose recorded eligibility used the predecessor; resolve that review before resume.

## Failure and consistency

FINISHED requires every current required cue completed or skipped; unresolved work can end ABORTED. Browser wall clocks never advance the show.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A05: Race HOLD, readiness withdrawal and GO in controlled write orders. Each history must match its committed sequence, with no GO accepted against a preceding unmet condition.
- SR-A09: Use a controlled monotonic clock to verify due advisories, multiple holds and resume. Browser wall-clock changes cannot alter ordering or cause automatic GO.
- SR-A03: Exercise all allowed and forbidden run, occurrence and department transitions against an independently written transition table.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
