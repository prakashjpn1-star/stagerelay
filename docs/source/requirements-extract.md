# StageRelay Requirements

## Product description

StageRelay is a theatre production and live show-calling workspace for stage managers, department operators and rehearsal teams. It connects the script, cue plan, department readiness, rehearsal notes and the actual record of a performance. A caller should be able to see what is ready, place a cue on standby, issue a GO instruction and know which departments have acknowledged it.

The interesting problem is keeping a live performance understandable when the plan changes or a browser disconnects. A rehearsal note may refer to an older script passage, a caller may need to hand over control, or a department may acknowledge an instruction just as the show is put on hold. The product must preserve what actually happened and help the team continue without accidentally repeating a cue. Its main parts are script revisions, cue planning, readiness, live calling, operator acknowledgement, rehearsal review and recovery.

## Intended users and complete example

Use a fictional two-act production with stage, projection and props departments. A cue can ask a department to perform a visual or manual action. StageRelay records and coordinates those instructions; it does not control equipment or play sound.

The stage manager prepares the running order. Department operators review their assigned cues and confirm readiness. A rehearsal caller records timing and notes. During a live run, one caller issues instructions while other sessions acknowledge, complete or report an issue. A production reviewer compares the planned run with the actual history and carries relevant notes into the next revision.

## Product boundary

Build a local browser application supporting one production, multiple immutable script/cue revisions, several rehearsals and one active live session per production. It must provide an integrated planning workspace, department desks, a live calling screen and a post-run report. Several browser windows connect to the same local server and represent fictional actors.

Required cue types are MANUAL, READINESS_GATED and TIMED_ADVISORY. All require an explicit caller GO. Time-based features recommend a due cue; they never fire it automatically. Exclude real audio, lighting or stage-hardware interfaces, external messaging, video processing, cloud collaboration and real venue deployment from the mandatory release.

## Runtime and data requirements

The application must run offline on a Linux desktop without GPU, Docker, sound or external services. Use an installed Python runtime, SQLite and local HTML/CSS/JavaScript, or another fully installed stack confirmed before implementation. Use polling or local server events; the system cannot depend on a remote collaboration service or downloadable framework.

Scripts, actors, cues and assets must be original fictional material. Do not upload commercial scripts, recorded performances, employer/client materials, private personal data or real credentials. No AI models, model evaluation, biology or security research form part of this project.

## Core records and identity

| Record | Required fields and meaning |
| --- | --- |
| Script revision | Immutable revision ID, ordered blocks and source digest |
| Script block | Stable block ID, text and revision-specific ordering |
| Cue revision | Stable cue ID, label, anchor, departments, guards, type and parameters |
| Anchor | Block ID, selected text range, quoted text and matching context |
| Show package | Selected script revision, cue revision, dependency graph and package digest |
| Run session | Rehearsal or live mode, pinned package, state and ordered event sequence |
| Cue occurrence | Session, cue ID, occurrence ID, state and department outcomes |
| Caller ownership | Current owner, lease expiry and increasing ownership epoch |
| Operator readiness | Department, operator, readiness revision and session epoch |
| Run event | Sequence, effective show time, actor, command ID, event type and payload |
| Rehearsal note | Stable note ID, source run/cue/anchor, status and later-revision disposition |

Display labels such as LX12 are editable names, not identities. Cue IDs and block IDs never depend on position. Every accepted command receives a strictly increasing sequence within its run. Use integer milliseconds and decimal-string serialization for large counters.

## Planning and script revision contracts

The authoring workspace edits a draft and publishes an immutable show package only after validation. A cue anchor contains a stable block reference, selected text and surrounding context. For a new script revision, an unchanged block ID with a unique matching quote/context can be mapped automatically. Repeated or missing matches become AMBIGUOUS or ORPHANED and require a user decision. The application must not guess an anchor from the first matching text.

Cues have an explicit display order and optional prerequisite edges. Dependencies form a directed acyclic graph. A dependency specifies whether the predecessor must be COMPLETED or whether SKIPPED is also acceptable. Validate cycles and missing cue IDs before publication. Script position is a visual aid and does not replace dependency rules.

Changes to cue ownership, guards, timing or dependencies create a new package revision. A running session continues against its pinned package. It can adopt another revision only while on HOLD through a reviewed adoption command that shows every changed cue and anchor.

## Main user workflow

- Create an original script, define departments and add cues anchored to passages. Validate dependencies and publish a show package.

- Open department desks in separate browser windows. Operators inspect their cues and set readiness.

- Start a rehearsal. Place cues on standby, issue GO instructions, collect acknowledgements and record notes or timing exceptions.

- Edit the script and cue plan. Review anchor matches and unresolved notes, then publish another package revision.

- Start a live session using one pinned package. The caller controls GO, HOLD, resume, skip and handover through explicit commands.

- Recover a disconnected desk or restart the server without repeating accepted instructions. Finish the run and review planned versus actual cue handling.

## Run and cue state contracts

A run moves from PREPARED to RUNNING, then optionally HOLD and back to RUNNING. It ends as FINISHED or ABORTED. FINISHED requires every cue to be COMPLETED or SKIPPED; an unresolved problem must be settled or the run ends ABORTED with its actual state preserved. Starting and finishing are explicit caller commands.

A cue occurrence moves from PLANNED to STANDBY, then GO_ISSUED, ACKNOWLEDGED and COMPLETED. A caller may SKIP a PLANNED or STANDBY occurrence with a reason. After GO, an operator may report a problem; the occurrence becomes NEEDS_ATTENTION until the caller and required departments record a resolution. Cancellation after GO must not pretend the instruction was never issued.

Each required department records NOT_ACKNOWLEDGED, ACKNOWLEDGED, COMPLETED or ISSUE for the same occurrence. The aggregate becomes ACKNOWLEDGED only when all required departments acknowledge or complete, and COMPLETED only when all complete. An ISSUE makes the aggregate NEEDS_ATTENTION. Duplicate acknowledgements are idempotent. An operator cannot acknowledge an occurrence from another run or an obsolete occurrence ID.

The mandatory release permits one occurrence per cue in a live session. A rehearsal repeat creates a new occurrence ID through an explicit reset command while on HOLD. Earlier occurrences remain in the report. Resetting a predecessor also flags any downstream occurrence whose recorded eligibility depended on that predecessor; the caller must review the dependency impact before resuming.

## Functional requirements

- SR01 Import and edit scripts with stable block IDs. Publish immutable revisions and preserve original text for earlier run reports.

- SR02 Maintain cue identity across renaming and reordering. Validate department references, guards, timing fields and dependency cycles.

- SR03 Compare script revisions and propose anchor mappings with exact reasons. Ambiguous or orphaned required anchors block package publication until resolved.

- SR04 Attach rehearsal notes to their original run, cue and source passage. Carry them forward as OPEN, RESOLVED or NEEDS_REVIEW without silently changing what the note originally described.

- SR05 Pin each run to a validated show package. Editing a draft cannot change the live calling screen's command semantics.

- SR06 Permit exactly one active caller owner. All caller commands require a current ownership epoch and unexpired lease; stale caller windows must be rejected.

- SR07 Make GO eligibility explicit: run RUNNING, occurrence STANDBY, prerequisites satisfied, guards valid and caller ownership current. Report every blocking condition before accepting GO.

- SR08 For readiness-gated cues, evaluate the configured departments' current readiness revisions inside the GO transaction. A readiness change racing with GO has one ordered outcome.

- SR09 Persist GO once with a stable occurrence ID and command receipt. A retry after a lost response returns the original event and cannot create another instruction.

- SR10 Accept department acknowledgements and completion against the exact GO occurrence. Recompute aggregate status transactionally and preserve which department still owes an action.

- SR11 HOLD prevents further GO instructions and freezes advisory show time. It still accepts acknowledgements, completions and issue reports for instructions already issued.

- SR12 Resume requires review of outstanding NEEDS_ATTENTION occurrences and any invalidated readiness. Record the caller's reviewed disposition rather than auto-completing a cue.

- SR13 Handover is explicit and atomically increments the caller epoch. Forced takeover after lease expiry puts the run on HOLD and requires an outstanding-work review.

- SR14 Reconnect a department desk from its last accepted event sequence. Replayed events update the display without resending domain commands or creating another cue occurrence.

- SR15 During package adoption on HOLD, preserve all issued occurrences and their original definitions. Unissued cues may map to the new package only after a caller reviews changes and resolves broken prerequisites. Renaming or deleting an issued cue cannot rewrite its history.

- SR16 TIMED_ADVISORY cues show due and overdue status from the run's active show time. Due status cannot bypass readiness, prerequisites or explicit GO.

- SR17 Detect server restart, expire caller ownership and restore an active run on HOLD. Preserve accepted instructions and require caller reacquisition and desk-readiness review before resuming.

- SR18 Produce a run report containing planned order, actual instruction sequence, department delays, holds, skips, issues, repeats, package changes and unresolved notes. Reopening a report must not rerun the session.

## Time and command protocol

The active show clock advances from server monotonic time while RUNNING and stops on HOLD. Browser wall clocks do not determine cue timing. Persist the active elapsed value at each command and at least once per second as an ordered CLOCK_CHECKPOINT run event. After a process crash, restore the last persisted elapsed value and identify the unmeasured interval; do not guess elapsed show time from a changed wall clock. Adoption, reset and handover actions are recorded even while time is frozen.

Each mutation carries command_id, actor_id, run_id, expected record revision and caller_epoch where relevant. Commit the state change, event and receipt together. Same command ID with the same payload returns the original result; changed payload returns COMMAND_CONFLICT. A command checked before HOLD must recheck eligibility when its write transaction executes.

Operator screens request ordered events after last_sequence. Return a continuous range or SNAPSHOT_REQUIRED if the retained range is unavailable. A snapshot includes the package digest, current sequence, run state, occurrences and department outcomes. The caller screen distinguishes a locally pending command from a server-accepted instruction.

Supported errors include NOT_CALLER, STALE_EPOCH, VERSION_CONFLICT, RUN_ON_HOLD, CUE_BLOCKED, WRONG_OCCURRENCE, ANCHOR_UNRESOLVED and COMMAND_CONFLICT. Error responses include current state, revision and blocking record IDs. No UI action may silently retry a rejected GO as a new command.

## Browser experience

Provide a script and cue editor, department assignment view, anchor comparison screen, rehearsal notebook, caller desk, operator desk and run review. The caller desk keeps the next eligible cues, outstanding acknowledgements, HOLD state and ownership visible. A clear connection indicator distinguishes current server state from stale information.

Keyboard shortcuts must ignore text-entry fields. GO requires a focused selected cue and one deliberate activation; holding a key or browser key repeat cannot issue multiple commands. Show a confirmation before skip, forced takeover, rehearsal reset and package adoption. Basic cue navigation remains usable without a mouse.

## Reference walkthrough

Cue P1 asks projection to prepare a title and requires projection readiness. Cue S1 asks stage to reveal a prop and requires P1 to be COMPLETED. The caller puts P1 on standby, issues GO, and projection acknowledges but has not completed. S1 remains blocked. A HOLD then arrives; projection may still complete P1, but S1 cannot receive GO until resume.

If the caller loses the GO response and retries the original command, the same P1 occurrence is returned. If a second caller takes over after ownership expiry, the first caller's epoch is rejected. Editing the title passage creates an anchor review in a draft; it cannot move the active cue behind the caller's back.

## Acceptance catalogue

- SR-A01 Import scripts, rename and reorder cues, and verify stable identity. Reject missing departments and cyclic cue dependencies with useful diagnostics.

- SR-A02 Compare revisions containing unchanged passages, repeated text, splits and deleted blocks. Required ambiguous/orphaned anchors block publication until explicitly mapped.

- SR-A03 Exercise all allowed and forbidden run, occurrence and department transitions against an independently written transition table.

- SR-A04 Race two caller acquisitions and then issue commands from both epochs. Exactly one owner is accepted; the stale owner cannot issue GO after handover.

- SR-A05 Race HOLD, readiness withdrawal and GO in controlled write orders. Each history must match its committed sequence, with no GO accepted against a preceding unmet condition.

- SR-A06 Retry GO, acknowledge and complete commands after deliberately dropped responses. Each produces one domain effect; conflicting command reuse is rejected.

- SR-A07 Reconnect an operator after missing at least 100 events. Its snapshot plus event stream equals a fresh authoritative read and does not repeat instructions.

- SR-A08 Restart after GO commit and before response delivery. Restore on HOLD with the accepted occurrence intact, and reject commands from the previous caller epoch.

- SR-A09 Use a controlled monotonic clock to verify due advisories, multiple holds and resume. Browser wall-clock changes cannot alter ordering or cause automatic GO.

- SR-A10 Adopt a package with a renamed issued cue, an added unissued cue and a changed prerequisite. Preserve original issued definitions and require explicit review of broken links.

- SR-A11 Repeat a cue in rehearsal. Its new occurrence ID cannot accept acknowledgements for the old occurrence, and downstream dependency impacts must be reviewed.

- SR-A12 Run the complete walkthrough with caller, projection and stage windows. Verify keyboard repeat suppression, pending-command visibility and stale connection display.

- SR-A13 Independently reconstruct the final run state and report from committed events. Match all cue outcomes, active elapsed time and ownership changes after restart.

- SR-A14 Finish with every cue resolved or skipped, and abort a separate run with unresolved issues. The reports must distinguish the two outcomes and retain the real unresolved records.

## Performance and operation targets

Proposed targets, not measured results: support a script of 10,000 blocks, 2,000 cues, ten department desks and 100,000 run events. On one desktop, target a median below 200 ms for accepted command commits and visibility in connected desks within one second. Record five runs, median, slowest observed result, configured polling interval and hardware. Target process memory at most 1 GiB.

Keep the live command path separate from expensive revision comparison and report generation. Cap draft operations and show progress without blocking caller commands. Limit event payloads and attachment sizes. A slow or disconnected browser cannot block committed events for other desks. Write consistent database backups with immutable package and attachment manifests; restore into an empty directory and verify digests before opening a session.

## Milestones and release evidence

Milestone 1 establishes original scripts, stable identities, cue validation and the transition-table checker. Milestone 2 delivers revision comparison and anchor resolution. Milestone 3 adds rehearsals, readiness and department desks. Milestone 4 implements caller ownership, GO receipts, holds and acknowledgements. Milestone 5 handles handover, reconnect, restart and reviewed package adoption. Milestone 6 completes run reports, multi-window acceptance and resource measurements.

The first useful slice publishes a short package and completes P1 before enabling S1. A complete release must also demonstrate a lost response, an operator reconnect, a stale caller rejection, a HOLD race and a script revision requiring anchor review. Deliver source, original fixtures, launch guide, architecture, transition contracts, test commands, recorded acceptance evidence and known limitations. A cue list with editable statuses does not meet this scope.

## Further product development

Possible extensions include rehearsal comparison across casts represented by fictional roles, reusable department desk layouts, multi-scene run packages and production handover checklists tied to unresolved notes. Real hardware integration and sound are separate future work and are not required for the offline release.
