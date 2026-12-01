# Eligibility and exactly-once GO acceptance

Look up the immutable command receipt. A matching retry returns the accepted occurrence before fresh state/lease checks; a changed payload conflicts.

| Boundary | Contract |
| --- | --- |
| Input | Run, selected occurrence, caller epoch, expected revisions and command ID |
| Output | One GO event/receipt or every eligibility blocker |
| Owns | SR07, SR08, SR09 |
| Checks | SR-A03, SR-A05, SR-A06, SR-A08 |

```mermaid
flowchart TD
    N0["Look up the immutable command receipt. A matching retry returns the accepted occurrence before fresh state/lease checks; a changed payload conflicts."] --> N1
    N1["Under BEGIN IMMEDIATE recheck RUNNING, STANDBY, current owner/epoch/lease, prerequisite occurrence evidence and declarative guards."] --> N2
    N2["For READINESS_GATED cues, read current readiness rows inside the same transaction and compare any previewed readiness revisions. A race is resolved by commit order."] --> N3
    N3["Transition to GO_ISSUED, persist eligibility evidence, allocate run sequence and store event plus receipt in one commit. A browser pending indicator is not acceptance."]
```

## Operation

1. Look up the immutable command receipt. A matching retry returns the accepted occurrence before fresh state/lease checks; a changed payload conflicts.

2. Under BEGIN IMMEDIATE recheck RUNNING, STANDBY, current owner/epoch/lease, prerequisite occurrence evidence and declarative guards.

3. For READINESS_GATED cues, read current readiness rows inside the same transaction and compare any previewed readiness revisions. A race is resolved by commit order.

4. Transition to GO_ISSUED, persist eligibility evidence, allocate run sequence and store event plus receipt in one commit. A browser pending indicator is not acceptance.

## Failure and consistency

A preflight result never authorises a later transaction. No event polling, timed advisory, key repeat or rejected request can issue an automatic replacement GO.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A03: Exercise all allowed and forbidden run, occurrence and department transitions against an independently written transition table.
- SR-A05: Race HOLD, readiness withdrawal and GO in controlled write orders. Each history must match its committed sequence, with no GO accepted against a preceding unmet condition.
- SR-A06: Retry GO, acknowledge and complete commands after deliberately dropped responses. Each produces one domain effect; conflicting command reuse is rejected.
- SR-A08: Restart after GO commit and before response delivery. Restore on HOLD with the accepted occurrence intact, and reject commands from the previous caller epoch.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
