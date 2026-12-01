# Script identity cue planning and anchors

Use stable ASCII block/cue IDs independently of text, label and order. Store source digest and exact Unicode code-point offsets, not browser UTF-16 offsets.

| Boundary | Contract |
| --- | --- |
| Input | Draft blocks, cues, selected ranges and immutable prior revision |
| Output | Validated script/cue revisions and explicit anchor decisions |
| Owns | SR01, SR02, SR03 |
| Checks | SR-A01, SR-A02 |

```mermaid
flowchart TD
    N0["Use stable ASCII block/cue IDs independently of text, label and order. Store source digest and exact Unicode code-point offsets, not browser UTF-16 offsets."] --> N1
    N1["For unchanged block IDs, search quote plus context. Auto-map exactly one candidate; mark repeated matches AMBIGUOUS and absent matches ORPHANED."] --> N2
    N2["A split, deleted block or changed identity needs explicit mapping; preserve the original anchor. Required unresolved anchors block publication."] --> N3
    N3["Validate department IDs, bounded guard/timing configuration and the prerequisite DAG. A dependency explicitly requires COMPLETED or accepts SKIPPED."]
```

## Operation

1. Use stable ASCII block/cue IDs independently of text, label and order. Store source digest and exact Unicode code-point offsets, not browser UTF-16 offsets.

2. For unchanged block IDs, search quote plus context. Auto-map exactly one candidate; mark repeated matches AMBIGUOUS and absent matches ORPHANED.

3. A split, deleted block or changed identity needs explicit mapping; preserve the original anchor. Required unresolved anchors block publication.

4. Validate department IDs, bounded guard/timing configuration and the prerequisite DAG. A dependency explicitly requires COMPLETED or accepts SKIPPED.

## Failure and consistency

Selecting the first text match can move a cue incorrectly. No label or screen position is a persistent identity.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A01: Import scripts, rename and reorder cues, and verify stable identity. Reject missing departments and cyclic cue dependencies with useful diagnostics.
- SR-A02: Compare revisions containing unchanged passages, repeated text, splits and deleted blocks. Required ambiguous/orphaned anchors block publication until explicitly mapped.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
