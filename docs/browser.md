# Browser journeys

The workbench is an operational product for several local sessions. The caller sees which cue is eligible, department operators act on one exact occurrence, and a reviewer can reconstruct what happened without replaying commands.

| Screen | Required behaviour |
| --- | --- |
| Script and cue editor | Stable IDs, display order, dependencies, guards and departments; original script text only. |
| Anchor comparison | Quoted passage and context, candidate matches, explicit ambiguity and user mapping decision. |
| Rehearsal notebook | Original source run/cue/passage with later-revision note dispositions. |
| Caller desk | Selected cue, blockers, next eligible work, pending versus accepted GO, HOLD, caller epoch and outstanding department outcomes. |
| Department desk | Assigned cues, current readiness revision, exact occurrence, owed ACK/COMPLETE and issue reason. |
| Run review | Planned versus actual sequence, holds, department delays, reset/adoption history and unresolved notes. |

```mermaid
flowchart LR
    Screen["Visible snapshot and revision"] --> Intent["Explicit user intent"] --> Pending["Persist original command ID as pending"] --> Server["Server transaction"]
    Server --> Accepted["Stored receipt and authoritative state"] --> Screen
    Server --> Conflict["Current state and exact blocker"] --> Screen
    Pending --> Lost["Response lost or disconnected"] --> Lookup["Resolve the original receipt"] --> Accepted
```

Use labelled controls, visible focus, keyboard navigation, accessible tables and text alternatives for graph views. Loading, empty, blocked, stale and failed states have distinct explanations. Text and attachment names are escaped; no imported content becomes executable HTML.

Before issuing another mutation, preserve the pending command identity across reload. A stale screen fetches the authoritative state and shows the conflict; it cannot silently overwrite the other desk. Every aggregate count opens the backing records. Destructive or exceptional review actions show the affected records and require deliberate confirmation.

GO requires one selected focused cue and deliberate activation. Ignore shortcuts inside inputs/textareas/content-editable fields, ignore event.repeat and suppress duplicate pending GO. Confirm skip, forced takeover, rehearsal reset and package adoption. Show current caller epoch, connection freshness and pending versus accepted instruction separately.
