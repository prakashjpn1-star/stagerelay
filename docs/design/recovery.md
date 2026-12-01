# Restart clock checkpoints and consistent restore

Open and verify a consistent SQLite snapshot and every referenced immutable digest before admitting sessions.

| Boundary | Contract |
| --- | --- |
| Input | Database, immutable packages, attachment manifest and new boot ID |
| Output | Recovered HOLD state with fenced caller and explicit time uncertainty |
| Owns | SR17 |
| Checks | SR-A08, SR-A13 |

```mermaid
flowchart TD
    N0["Open and verify a consistent SQLite snapshot and every referenced immutable digest before admitting sessions."] --> N1
    N1["On a new server boot, recover active runs as HOLD and invalidate old caller leases/epochs. Retain all accepted occurrences, outcomes and events."] --> N2
    N2["Restore the last committed active elapsed value. Record the unmeasured interval and outage; never add guessed wall-clock time to show time."] --> N3
    N3["Require caller reacquisition, readiness review and outstanding-work review before resume. Append recovery events so independent reconstruction agrees with the recovered state."]
```

## Operation

1. Open and verify a consistent SQLite snapshot and every referenced immutable digest before admitting sessions.

2. On a new server boot, recover active runs as HOLD and invalidate old caller leases/epochs. Retain all accepted occurrences, outcomes and events.

3. Restore the last committed active elapsed value. Record the unmeasured interval and outage; never add guessed wall-clock time to show time.

4. Require caller reacquisition, readiness review and outstanding-work review before resume. Append recovery events so independent reconstruction agrees with the recovered state.

## Failure and consistency

A crash after GO commit but before response retains the occurrence. A restart is not permission to resend the instruction.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A08: Restart after GO commit and before response delivery. Restore on HOLD with the accepted occurrence intact, and reject commands from the previous caller epoch.
- SR-A13: Independently reconstruct the final run state and report from committed events. Match all cue outcomes, active elapsed time and ownership changes after restart.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
