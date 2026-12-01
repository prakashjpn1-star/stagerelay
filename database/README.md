# SQLite schema and transaction boundaries

[Schema version 1](schema.sql) is proposed DDL, not an executed migration. It models immutable source definitions/facts, mutable workflow state, ordered events and command receipts. Runtime source is not included.

All stable IDs are ASCII. Store times/counters as signed Int64 and serialise wide values as decimal strings. Foreign keys are enabled on every connection. Write transactions use BEGIN IMMEDIATE; immutable records are insert-only through the application service. Configure WAL, synchronous=FULL and a bounded busy timeout at database initialisation.

The active-live-run index prevents two current live sessions. The current-occurrence index supports one live occurrence and explicit rehearsal repeats. A GO event stores occurrence_id explicitly for uniqueness without requiring SQLite JSON functions. DAG, anchor, caller lease, readiness and aggregate outcome checks remain application invariants; the database does not infer them from a JSON field.

Migrations are transactional and gated by user_version. Reject an unsupported version before serving writes. Backup uses sqlite3’s consistent backup API plus pinned immutable file manifests; verify foreign keys and every content digest before restore becomes ready. Actor, role, hashed local session, staging job and export records are included. Actor IDs in commands must match the local session; production identity verification is outside this offline design.
