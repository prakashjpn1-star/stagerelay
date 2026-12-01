# Source review and scope decisions

StageRelay is an operational web product with concurrency and recovery requirements. The full mandatory scope is retained as 18 functional requirements and 14 acceptance items. The original wording is archived separately; this repository contains the documentation requested by the user. Source statements asking for a complete application describe future release obligations, not an instruction to claim that a runtime has already been delivered.

## Stable identities and text offsets

Use ASCII IDs and Unicode code-point ranges in immutable block text. Browser adapters convert UTF-16 selections before requests. A quote must be unique within its stated block/context; split/deleted blocks require reviewed mapping.

## SQLite command order

A single SQLite writer transaction commits state, per-run event sequence and receipt. Readiness withdrawal, HOLD and GO are ordered by that transaction boundary. Expensive draft comparison and report generation run outside the live write path.

## Monotonic clock and restart

Keep active show time separate from UTC audit time. Lease expiry is monotonic within a boot. A new boot fences old epochs, records recovery HOLD and restores only the last persisted elapsed checkpoint.

## Declarative guards

The baseline guard language is an AND of configured department-readiness references and caller-checked named conditions, with optional NOT for a condition. No eval, arbitrary JavaScript or downloaded rules. Record exact guard/readiness versions at GO.

## Review and issued history

Adoption maps unissued cues only. Issued occurrences retain their original definition, required departments, prerequisite occurrence IDs and package digest, including after a rename or rehearsal reset.

## Delivery semantics

GO is a committed instruction in this application. Exactly-once acceptance means one database effect per command ID. It cannot promise that a person performed an external manual action exactly once.

## Bounded polling

Use same-origin polling as the mandatory adapter, with a proposed 250 ms active-desk interval, head watermark and bounded pages. SSE is optional. A snapshot/event cursor is separate from command deduplication.

The designs choose explicit defaults where the source leaves a format open. Limits and defaults are design decisions until measured. None of the source targets, concurrent race outcomes or restart claims has been executed during this documentation delivery.
