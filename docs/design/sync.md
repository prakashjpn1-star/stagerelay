# Ordered event polling snapshots and browser recovery

Read sequence-ordered committed events after last_sequence. Capture a head watermark and page a continuous range with a continuation cursor.

| Boundary | Contract |
| --- | --- |
| Input | Last sequence, run ID, package digest and desk identity |
| Output | Continuous bounded event page or consistent snapshot |
| Owns | SR14 |
| Checks | SR-A07 |

```mermaid
flowchart TD
    N0["Read sequence-ordered committed events after last_sequence. Capture a head watermark and page a continuous range with a continuation cursor."] --> N1
    N1["If the retained range has a gap, return SNAPSHOT_REQUIRED instead of pretending the missing instructions never existed."] --> N2
    N2["Take snapshot state and sequence in one read transaction. Apply subsequent events strictly after that sequence, deduplicating already displayed event IDs."] --> N3
    N3["Reconnect updates the display only. Restore pending command IDs and let explicit receipt lookup settle them; never resend GO as a new command."]
```

## Operation

1. Read sequence-ordered committed events after last_sequence. Capture a head watermark and page a continuous range with a continuation cursor.

2. If the retained range has a gap, return SNAPSHOT_REQUIRED instead of pretending the missing instructions never existed.

3. Take snapshot state and sequence in one read transaction. Apply subsequent events strictly after that sequence, deduplicating already displayed event IDs.

4. Reconnect updates the display only. Restore pending command IDs and let explicit receipt lookup settle them; never resend GO as a new command.

## Failure and consistency

A slow desk cannot delay server commits. All replay is read-only display reconstruction, not equipment action.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A07: Reconnect an operator after missing at least 100 events. Its snapshot plus event stream equals a fresh authoritative read and does not repeat instructions.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
