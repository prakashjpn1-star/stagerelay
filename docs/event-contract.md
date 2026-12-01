# Event payload and reconstruction contract

Every committed run event carries run_id, contiguous sequence, type, active_elapsed_ms, actor_id, optional command_id and a bounded typed payload. Wall recorded_at_ms is audit context only. A system CLOCK_CHECKPOINT may have no user command receipt; it still receives a run sequence in its transaction. Domain commands record their persisted elapsed value even when they do not advance show time.

| Event family | Required payload evidence |
| --- | --- |
| RUN_PREPARED / STARTED / HOLD / RESUMED / FINISHED / ABORTED | Before/after state, reason, caller epoch and elapsed base |
| CALLER_ACQUIRED / RENEWED / HANDED_OVER / EXPIRED_TAKEOVER | Previous/new actor, epoch, boot identity, lease and takeover-review obligations |
| READINESS_CHANGED / CONDITION_CHANGED | Department or condition, previous/new value, record revision and readiness epoch |
| STANDBY / SKIPPED | Exact occurrence and definition/package identity; skip reason |
| GO_ISSUED | Exact occurrence, package digest, caller epoch, required departments, prerequisite occurrence IDs and accepted guard/readiness revisions |
| DEPARTMENT_ACK / COMPLETE / ISSUE / ISSUE_RESOLVED | Occurrence, department, old/new outcome, reason, aggregate result and review evidence |
| OCCURRENCE_RESET | Old/new occurrence IDs, rehearsal mode and downstream eligibility impacts |
| PACKAGE_ADOPTED | Old/new package digests, reviewed cue mappings, preserved issued definitions and unresolved links |
| CLOCK_CHECKPOINT / RECOVERY_HOLD | Persisted active elapsed, boot boundary, old/new fencing epoch and unmeasured-time notice |
| NOTE_CREATED / NOTE_DISPOSITION / REVIEW_RECORDED | Stable note/review ID, original source identity, revision-specific decision and reason |

The independent reducer starts from the pinned initial package and applies only these recorded transitions. It checks continuity and source IDs instead of calling command services. A compacted read stream can require a snapshot; retained evidence for report reconstruction must remain complete through a verified snapshot plus subsequent event archive. Never prune the only copy needed for an immutable run report.

Clock state after crash is the latest persisted elapsed value across all accepted events, not elapsed wall time and not necessarily the last event named CLOCK_CHECKPOINT. Department delay is elapsed at ACK/COMPLETE minus elapsed at GO; HOLD duration is shown separately, and crash uncertainty is disclosed. Missing outcomes remain missing.

Declarative named conditions are declared in a package with an owning department. Changes require that department's actor and expected condition revision. A cue guard compares its required Boolean value with the current condition row inside GO's transaction. Unknown conditions block publication; no expression is executed with eval. The default fixture needs no named conditions.
