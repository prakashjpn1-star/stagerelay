# Product and software requirements

The caller sees which cue is eligible, department operators act on one exact occurrence, and a reviewer can reconstruct what happened without replaying commands.

## Scope

One production, multiple immutable packages, several rehearsals and one active live session. The application coordinates visual or manual instructions; equipment control, sound, messaging and real venue deployment are outside scope.

The primary example is an original fictional two-act Pune theatre production called The Last Trunk, using stage, projection and props desks. Use original generated data only. The required application has several browser sessions on one local server, not merely an editable list or a CLI algorithm demonstration.

## Functional requirements

| ID | Required behaviour |
| --- | --- |
| SR01 | Import and edit scripts with stable block IDs. Publish immutable revisions and preserve original text for earlier run reports. |
| SR02 | Maintain cue identity across renaming and reordering. Validate department references, guards, timing fields and dependency cycles. |
| SR03 | Compare script revisions and propose anchor mappings with exact reasons. Ambiguous or orphaned required anchors block package publication until resolved. |
| SR04 | Attach rehearsal notes to their original run, cue and source passage. Carry them forward as OPEN, RESOLVED or NEEDS_REVIEW without silently changing what the note originally described. |
| SR05 | Pin each run to a validated show package. Editing a draft cannot change the live calling screen's command semantics. |
| SR06 | Permit exactly one active caller owner. All caller commands require a current ownership epoch and unexpired lease; stale caller windows must be rejected. |
| SR07 | Make GO eligibility explicit: run RUNNING, occurrence STANDBY, prerequisites satisfied, guards valid and caller ownership current. Report every blocking condition before accepting GO. |
| SR08 | For readiness-gated cues, evaluate the configured departments' current readiness revisions inside the GO transaction. A readiness change racing with GO has one ordered outcome. |
| SR09 | Persist GO once with a stable occurrence ID and command receipt. A retry after a lost response returns the original event and cannot create another instruction. |
| SR10 | Accept department acknowledgements and completion against the exact GO occurrence. Recompute aggregate status transactionally and preserve which department still owes an action. |
| SR11 | HOLD prevents further GO instructions and freezes advisory show time. It still accepts acknowledgements, completions and issue reports for instructions already issued. |
| SR12 | Resume requires review of outstanding NEEDS_ATTENTION occurrences and any invalidated readiness. Record the caller's reviewed disposition rather than auto-completing a cue. |
| SR13 | Handover is explicit and atomically increments the caller epoch. Forced takeover after lease expiry puts the run on HOLD and requires an outstanding-work review. |
| SR14 | Reconnect a department desk from its last accepted event sequence. Replayed events update the display without resending domain commands or creating another cue occurrence. |
| SR15 | During package adoption on HOLD, preserve all issued occurrences and their original definitions. Unissued cues may map to the new package only after a caller reviews changes and resolves broken prerequisites. Renaming or deleting an issued cue cannot rewrite its history. |
| SR16 | TIMED_ADVISORY cues show due and overdue status from the run's active show time. Due status cannot bypass readiness, prerequisites or explicit GO. |
| SR17 | Detect server restart, expire caller ownership and restore an active run on HOLD. Preserve accepted instructions and require caller reacquisition and desk-readiness review before resuming. |
| SR18 | Produce a run report containing planned order, actual instruction sequence, department delays, holds, skips, issues, repeats, package changes and unresolved notes. Reopening a report must not rerun the session. |

## Runtime and quality

Use an installed offline Python 3.11+ standard-library stack, SQLite and bundled HTML/CSS/JavaScript as the proposed reference. Inventory the actual Linux desktop before implementation. No mandatory feature depends on cloud services, downloaded packages, Docker, a GPU or AI.

Proposed targets, not measured results: support a script of 10,000 blocks, 2,000 cues, ten department desks and 100,000 run events. On one desktop, target a median below 200 ms for accepted command commits and visibility in connected desks within one second. Record five runs, median, slowest observed result, configured polling interval and hardware. Target process memory at most 1 GiB.

Keep the live command path separate from expensive revision comparison and report generation. Cap draft operations and show progress without blocking caller commands. Limit event payloads and attachment sizes. A slow or disconnected browser cannot block committed events for other desks. Write consistent database backups with immutable package and attachment manifests; restore into an empty directory and verify digests before opening a session.

These numbers are proposed acceptance bars, not benchmark results. [State contracts](state-and-time.md), [API](api.md), [security](security-and-roles.md) and [operations](operations.md) complete the non-functional requirements. Every source acceptance item is retained in the [acceptance plan](acceptance-plan.md).
