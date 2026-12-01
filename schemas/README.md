# Schema catalogue

JSON Schema draft 2020-12 defines version-1 structural contracts. Runtime checks additionally enforce references, uniqueness across arrays, Int64 bounds, revisions, temporal/state rules and permissions. A schema-valid payload alone is not authority to mutate.

| Schema | Contract |
| --- | --- |
| [command-receipt](command-receipt.schema.json) | Stored immutable command result. A replay is the same result, not another mutation. Hash and counters in actual receipts are measured, never filled with example dummy values. |
| [error](error.schema.json) | Structured failure; code and blocker IDs must agree with the authoritative state. |
| [artifact-manifest](artifact-manifest.schema.json) | Complete immutable export. The runtime additionally rejects symlinks, dot segments, duplicate paths and length/hash mismatch before selection. |
| [show-package](show-package.schema.json) | Canonical package content. Compute its digest from these bytes; reject duplicate IDs/orders, unresolved anchors, quote/range mismatch, invalid departments/guards, non-DAG prerequisites and invalid timing fields. |
| [anchor-comparison](anchor-comparison.schema.json) | Hand-derived anchor comparison. More than one exact quote/context candidate is ambiguous; no first-match fallback. |
| [caller-command](caller-command.schema.json) | Owner and boot-local lease are checked in the transaction. ACQUIRE uses epoch 0 only for a never-owned prepared run; takeover always increments the server epoch. |
| [go-command](go-command.schema.json) | Explicit GO intent only. Recheck current run/occurrence, ownership, dependencies, guards and readiness in one transaction. expected_revision refers to the occurrence; the other preconditions are live reads. |
| [department-command](department-command.schema.json) | SET_READINESS has null occurrence and a Boolean ready. Other actions identify one exact issued occurrence; caller_epoch is not required for an operator outcome. |
| [run-control-command](run-control-command.schema.json) | Action-specific required fields are checked by the operation. ADOPT/RESET require HOLD; RESET is rehearsal-only; SKIP requires an unissued occurrence. |
| [event-page](event-page.schema.json) | Continuous committed event page. The application verifies increasing contiguous sequence, cursor and fixed head; a missing retained range is SNAPSHOT_REQUIRED. next_sequence is the last delivered sequence, used as the next after_sequence. |
| [run-snapshot](run-snapshot.schema.json) | Consistent snapshot. Production responses also provide verified package digests through /packages/{id}; snapshot package IDs resolve to immutable content. Full snapshots are bounded artifacts when they exceed the normal control payload. |
| [run-expectation](run-expectation.schema.json) | Narrative workflow expectation rather than an executed event log or fabricated receipt. |

Counters are non-negative canonical decimal strings. UTC millisecond strings may be signed; all must fit SQLite signed Int64. IDs use the declared bounded ASCII syntax. An HTTP operation selects its specific payload schema; the same envelope never means arbitrary operations are allowed.

- [run-report](run-report.schema.json): Immutable run review. Delay is show-time difference between persisted accepted events; missing ACK/COMPLETE stays null. Holds, repeats, package changes, issues and uncertainty retain source sequence IDs.

- [job-status](job-status.schema.json): Bounded staged import/comparison/export progress. COMPLETE means selected job output, not approval or domain closure; publication compares the pinned base revision.
