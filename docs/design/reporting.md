# Run reconstruction review and immutable reports

Reduce events independently from the production command handlers using an explicit transition table and sequence continuity checks.

| Boundary | Contract |
| --- | --- |
| Input | Pinned initial package, committed events, later adoptions and notes |
| Output | Reconstructed state and digest-identified report |
| Owns | SR18 |
| Checks | SR-A13, SR-A14 |

```mermaid
flowchart TD
    N0["Reduce events independently from the production command handlers using an explicit transition table and sequence continuity checks."] --> N1
    N1["Compare reconstructed occurrences, ownership, package history, active elapsed and department outcomes with the authoritative snapshot."] --> N2
    N2["Separate planned cue order from actual GO sequence. Compute delays from persisted active elapsed values and disclose HOLD periods, crash uncertainty and skipped work."] --> N3
    N3["Store a fixed report payload and export through staged files and a checksummed manifest. Reopening a report is read-only and cannot create a run or GO."]
```

## Operation

1. Reduce events independently from the production command handlers using an explicit transition table and sequence continuity checks.

2. Compare reconstructed occurrences, ownership, package history, active elapsed and department outcomes with the authoritative snapshot.

3. Separate planned cue order from actual GO sequence. Compute delays from persisted active elapsed values and disclose HOLD periods, crash uncertainty and skipped work.

4. Store a fixed report payload and export through staged files and a checksummed manifest. Reopening a report is read-only and cannot create a run or GO.

## Failure and consistency

FINISHED and ABORTED remain different outcomes. Rehearsal repeats and unresolved notes never disappear from the report.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A13: Independently reconstruct the final run state and report from committed events. Match all cue outcomes, active elapsed time and ownership changes after restart.
- SR-A14: Finish with every cue resolved or skipped, and abort a separate run with unresolved issues. The reports must distinguish the two outcomes and retain the real unresolved records.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
