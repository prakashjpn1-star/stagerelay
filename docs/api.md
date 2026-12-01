# JSON API and command protocol

Base path is /v1. The [OpenAPI contract](../api/openapi.json) lists every planned operation; [JSON Schemas](../schemas/README.md) define its structured payloads. These are design contracts, not running endpoints.

| Method | Route under /v1 | Behaviour |
| --- | --- | --- |
| POST | /scripts/drafts | Import or edit an original script draft. |
| POST | /scripts/{id}/publish | Publish immutable block text and source digest. |
| POST | /cues/drafts | Edit stable cue definitions and order. |
| POST | /anchors/compare | Propose deterministic mappings outside the live command lock. |
| POST | /anchors/{id}/resolve | Record an explicit mapping decision. |
| POST | /packages | Validate and publish a digest-identified package. |
| POST | /runs | Prepare a rehearsal or the unique active live session. |
| POST | /runs/{id}/caller/acquire | Acquire caller ownership with a new epoch. |
| POST | /runs/{id}/caller/renew | Renew the current boot-local lease. |
| POST | /runs/{id}/caller/handover | Atomically transfer ownership and increment epoch. |
| POST | /runs/{id}/start | Start from PREPARED under valid ownership. |
| POST | /runs/{id}/readiness | Update assigned department readiness and revision. |
| POST | /runs/{id}/occurrences/{occ}/standby | Select a PLANNED occurrence for explicit standby. |
| POST | /runs/{id}/occurrences/{occ}/go | Recheck all eligibility and commit GO once. |
| POST | /runs/{id}/occurrences/{occ}/outcome | Record ACK, COMPLETE or ISSUE for the exact department occurrence. |
| POST | /runs/{id}/hold | Freeze active time and prevent further GO. |
| POST | /runs/{id}/review | Record issue/readiness/dependency review decisions. |
| POST | /runs/{id}/resume | Recheck review obligations and restart active time. |
| POST | /runs/{id}/occurrences/{occ}/skip | Skip only PLANNED/STANDBY with a reason. |
| POST | /runs/{id}/occurrences/{occ}/reset | Rehearsal-only repeat on HOLD with dependency review. |
| POST | /runs/{id}/adopt | Review and adopt a package on HOLD. |
| POST | /runs/{id}/notes | Attach an original rehearsal note. |
| POST | /runs/{id}/finish | Finish only after every current cue is completed or skipped. |
| POST | /runs/{id}/abort | Retain unresolved work in an aborted run. |
| GET | /runs/{id}/events | Read ordered events after a sequence, with a head watermark. |
| GET | /runs/{id}/snapshot | Read consistent package, state, outcomes and sequence. |
| GET | /commands/{id} | Resolve a locally pending command by its stored receipt. |
| GET | /reports/{id} | Read a fixed run report without executing commands. |

GET /commands/{id}, GET /health and GET /ready are also provided. The first resolves a pending receipt; readiness checks database schema, immutable-store access and recovery completion.

## Mutation acceptance

Every mutation carries command_id, actor_id and the relevant target/expected_revision; multi-record changes carry every revision they test. Caller commands also carry caller_epoch and run_id. All wide counters/timestamps are canonical decimal strings. Server role assignment is authoritative.

1. Bound and parse the request, authenticate the local actor session and calculate the canonical command digest from operation, target, actor and payload.
2. BEGIN IMMEDIATE; look up command_id. Identical digest returns the original stored result, including its original record IDs. A different digest returns COMMAND_CONFLICT.
3. For a new command, recheck roles, expected revisions, current domain state and clock/lease conditions inside the transaction. A preview has no authority to skip this step.
4. Commit domain changes, ordered event/audit and the receipt together. Structured domain rejection may be retained as a receipt with no domain changes; malformed input is rejected before it is an accepted command.
5. If the response is lost, query the receipt or retry the same ID and bytes. A changed intent requires a deliberate new command. Replaying an accepted receipt is a read, not another domain action.

## Errors and read pagination

Errors contain code, message, current_revision where relevant, blocking_record_ids, field/row location and correlation_id. Domain errors include NOT_CALLER, STALE_EPOCH, VERSION_CONFLICT, RUN_ON_HOLD, CUE_BLOCKED, WRONG_OCCURRENCE, ANCHOR_UNRESOLVED, COMMAND_CONFLICT, SNAPSHOT_REQUIRED.

Malformed JSON is 400; missing actor/session is 401; forbidden role is 403; unknown record is 404; stale revision, command reuse or unmet state is 409; structurally invalid data is 422; excess bytes is 413; busy admission is 503 with bounded retry advice. No error payload pretends a mutation committed. A client must resolve uncertain commands by their original ID.

List endpoints use a stable snapshot identity, default 50 and maximum 200 rows with an opaque continuation cursor. A page limit never silently truncates a report. Events additionally expose head_sequence and next_sequence. Unknown schema versions fail before mutation.

## Jobs and supporting routes

GET /jobs/{job_id} and POST /jobs/{job_id}/cancel expose bounded staged work. GET /packages/{id} returns immutable content/digest; POST /runs/{id}/conditions changes a declared guard condition only for its assigned department. Condition changes have a revision and participate in the same ordered command/event protocol. The full [OpenAPI catalogue](../api/openapi.json) includes these operations.
