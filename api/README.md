# OpenAPI contract

[OpenAPI 3.1](openapi.json) lists 34 route/method pairs and references the local schema files. Resolve it as a multi-file contract; external references are intentional. No dependency download or runtime API service is included.

Path IDs must equal target IDs in a body. The operation selects the permitted action even when several actions share a payload family. expected_revision is scoped to the target: case/occurrence for those mutations, department outcome for ACK/COMPLETE/ISSUE, readiness row for SET_READINESS, and run/campaign for their controls. New aggregates use 0; persisted records start at 1. Match caller/run/precondition revisions separately under the write transaction.

The local session binds actor identity and role; the actor_id field cannot choose another session's privileges. Browser mutations require same-origin/CSRF checks. A successful HTTP response identifies either a stored receipt/read or a staged job, never an uncommitted UI action.

Jobs expose QUEUED/RUNNING/CANCEL_REQUESTED/CANCELLED/COMPLETE/FAILED with pinned source revision. Cancel is a request before selection; after an accepted commit, return the existing receipt rather than pretending rollback. Expensive work cannot hold the live writer queue.

GET /reports/{id} returns the project-specific [run report](../schemas/run-report.schema.json) plus immutable export identity. Read-only views may use specialised bounded representations; their content must retain the source revision and required evidence IDs.
