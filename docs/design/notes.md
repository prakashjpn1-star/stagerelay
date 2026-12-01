# Rehearsal notes and revision carry-forward

Create a note with immutable source run, cue occurrence, package and passage identity.

| Boundary | Contract |
| --- | --- |
| Input | Original run, occurrence, package and anchor plus note text |
| Output | Stable note and revision-specific OPEN, RESOLVED or NEEDS_REVIEW disposition |
| Owns | SR04 |
| Checks | SR-A02, SR-A13 |

```mermaid
flowchart TD
    N0["Create a note with immutable source run, cue occurrence, package and passage identity."] --> N1
    N1["When a new package is proposed, compute a separate carry-forward mapping; never rewrite the note’s original target."] --> N2
    N2["Require explicit review when the source anchor or cue cannot be mapped uniquely. Retain reviewer and reason for resolution."] --> N3
    N3["Reports distinguish original note content from each later revision’s disposition and show unresolved notes."]
```

## Operation

1. Create a note with immutable source run, cue occurrence, package and passage identity.

2. When a new package is proposed, compute a separate carry-forward mapping; never rewrite the note’s original target.

3. Require explicit review when the source anchor or cue cannot be mapped uniquely. Retain reviewer and reason for resolution.

4. Reports distinguish original note content from each later revision’s disposition and show unresolved notes.

## Failure and consistency

Resolving a note for a later draft does not alter what the original rehearsal report recorded.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A02: Compare revisions containing unchanged passages, repeated text, splits and deleted blocks. Required ambiguous/orphaned anchors block publication until explicitly mapped.
- SR-A13: Independently reconstruct the final run state and report from committed events. Match all cue outcomes, active elapsed time and ownership changes after restart.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
