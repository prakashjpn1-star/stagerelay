# Caller lease handover and epoch fencing

Serialise acquisition inside the run write transaction. Increase a persisted epoch; bind owner and lease to the current server boot identity.

| Boundary | Contract |
| --- | --- |
| Input | Run, actor, expected revision and caller epoch |
| Output | One current owner or NOT_CALLER/STALE_EPOCH |
| Owns | SR06, SR13 |
| Checks | SR-A04, SR-A08 |

```mermaid
flowchart TD
    N0["Serialise acquisition inside the run write transaction. Increase a persisted epoch; bind owner and lease to the current server boot identity."] --> N1
    N1["Check owner, epoch and monotonic lease expiry inside every caller command transaction, immediately before applying its transition."] --> N2
    N2["An explicit handover increments the epoch atomically and records outgoing/incoming actors. Old windows remain stale even if their local countdown has time left."] --> N3
    N3["An expired-lease takeover forces HOLD, records outstanding work and invalidates readiness for review. Never permit two valid owners."]
```

## Operation

1. Serialise acquisition inside the run write transaction. Increase a persisted epoch; bind owner and lease to the current server boot identity.

2. Check owner, epoch and monotonic lease expiry inside every caller command transaction, immediately before applying its transition.

3. An explicit handover increments the epoch atomically and records outgoing/incoming actors. Old windows remain stale even if their local countdown has time left.

4. An expired-lease takeover forces HOLD, records outstanding work and invalidates readiness for review. Never permit two valid owners.

## Failure and consistency

Monotonic values are boot-local. Restart invalidates all leases and increments the fencing epoch; do not reuse a persisted monotonic expiry across boots.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A04: Race two caller acquisitions and then issue commands from both epochs. Exactly one owner is accepted; the stale owner cannot issue GO after handover.
- SR-A08: Restart after GO commit and before response delivery. Restore on HOLD with the accepted occurrence intact, and reject commands from the previous caller epoch.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
