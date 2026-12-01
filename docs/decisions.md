# Architecture decisions

## Offline reference stack

Use Python standard-library HTTP/application modules, sqlite3, hashlib, json, pathlib and bounded worker processes with plain local browser assets. Inventory exact interpreter/tools before implementation. SQLite provides transactions; it does not supply the temporal, cue or workflow algorithms. No package download is part of the mandatory launch path.

## Decision 1 Stable identities and text offsets

Use ASCII IDs and Unicode code-point ranges in immutable block text. Browser adapters convert UTF-16 selections before requests. A quote must be unique within its stated block/context; split/deleted blocks require reviewed mapping.

## Decision 2 SQLite command order

A single SQLite writer transaction commits state, per-run event sequence and receipt. Readiness withdrawal, HOLD and GO are ordered by that transaction boundary. Expensive draft comparison and report generation run outside the live write path.

## Decision 3 Monotonic clock and restart

Keep active show time separate from UTC audit time. Lease expiry is monotonic within a boot. A new boot fences old epochs, records recovery HOLD and restores only the last persisted elapsed checkpoint.

## Decision 4 Declarative guards

The baseline guard language is an AND of configured department-readiness references and caller-checked named conditions, with optional NOT for a condition. No eval, arbitrary JavaScript or downloaded rules. Record exact guard/readiness versions at GO.

## Decision 5 Review and issued history

Adoption maps unissued cues only. Issued occurrences retain their original definition, required departments, prerequisite occurrence IDs and package digest, including after a rename or rehearsal reset.

## Decision 6 Delivery semantics

GO is a committed instruction in this application. Exactly-once acceptance means one database effect per command ID. It cannot promise that a person performed an external manual action exactly once.

## Decision 7 Bounded polling

Use same-origin polling as the mandatory adapter, with a proposed 250 ms active-desk interval, head watermark and bounded pages. SSE is optional. A snapshot/event cursor is separate from command deduplication.

## Canonical bytes and versioning

Schema version 1 uses UTF-8 JSON, sorted object keys, no insignificant whitespace in hashed payloads, no floats for time/counters and decimal strings for wide integers. Array order is semantically preserved. Hash input is the defined command/package/report content, not its display rendering. Unsupported versions fail before mutation. SQLite commits use signed Int64 counters and fail explicitly before overflow.
