# Show package publication and reviewed adoption

Publish only after anchors, references, guards and DAG validate. Canonicalise package content and store its digest.

| Boundary | Contract |
| --- | --- |
| Input | Immutable script/cue revisions, dependency graph and review decisions |
| Output | Digest-pinned package or HOLD adoption event |
| Owns | SR05, SR15 |
| Checks | SR-A10 |

```mermaid
flowchart TD
    N0["Publish only after anchors, references, guards and DAG validate. Canonicalise package content and store its digest."] --> N1
    N1["A run pins one package identity. Draft edits remain outside the run’s read model and command semantics."] --> N2
    N2["For adoption, require HOLD and a complete change review. Keep every issued occurrence linked to its original cue definition and package."] --> N3
    N3["Map only unissued cues after explicit review, retain dependency provenance and block resume while changed or missing prerequisite links remain unresolved."]
```

## Operation

1. Publish only after anchors, references, guards and DAG validate. Canonicalise package content and store its digest.

2. A run pins one package identity. Draft edits remain outside the run’s read model and command semantics.

3. For adoption, require HOLD and a complete change review. Keep every issued occurrence linked to its original cue definition and package.

4. Map only unissued cues after explicit review, retain dependency provenance and block resume while changed or missing prerequisite links remain unresolved.

## Failure and consistency

Renaming or deleting an issued cue cannot erase its GO or change the departments that owe an outcome.

Inputs identify immutable source revision or expected mutable revision. Reads never replace that identity with whatever is latest halfway through a computation. Mutations use the shared [command protocol](../api.md); records, events and receipt commit together. Bounded cancellation is supported before publication; an already committed transaction is resolved through its receipt.

## Evidence

- SR-A10: Adopt a package with a renamed issued cue, an added unissued cue and a changed prerequisite. Preserve original issued definitions and require explicit review of broken links.

The [acceptance report](../acceptance-report.md) records actual evidence separately. No runtime check has been executed in this documentation delivery.
