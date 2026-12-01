-- StageRelay v1 proposed SQLite schema. Transition, epoch and clock checks live in command transactions.
PRAGMA foreign_keys = ON;
CREATE TABLE production (production_id TEXT PRIMARY KEY, title TEXT NOT NULL);
CREATE TABLE department (department_id TEXT PRIMARY KEY, production_id TEXT NOT NULL REFERENCES production(production_id), label TEXT NOT NULL);
CREATE TABLE actor_department (actor_id TEXT NOT NULL, department_id TEXT NOT NULL REFERENCES department(department_id), PRIMARY KEY(actor_id,department_id));
CREATE TABLE script_revision (revision_id TEXT PRIMARY KEY, production_id TEXT NOT NULL REFERENCES production(production_id), source_sha256 TEXT NOT NULL);
CREATE TABLE script_block (
 revision_id TEXT NOT NULL REFERENCES script_revision(revision_id), block_id TEXT NOT NULL,
 display_order INTEGER NOT NULL, text TEXT NOT NULL, PRIMARY KEY(revision_id,block_id), UNIQUE(revision_id,display_order)
);
CREATE TABLE cue_definition (
 cue_revision_id TEXT NOT NULL, cue_id TEXT NOT NULL, label TEXT NOT NULL, display_order INTEGER NOT NULL,
 type TEXT NOT NULL CHECK(type IN ('MANUAL','READINESS_GATED','TIMED_ADVISORY')),
 anchor_json TEXT NOT NULL, departments_json TEXT NOT NULL, guards_json TEXT NOT NULL, timing_json TEXT NOT NULL,
 PRIMARY KEY(cue_revision_id,cue_id), UNIQUE(cue_revision_id,display_order)
);
CREATE TABLE show_package (
 package_id TEXT PRIMARY KEY, production_id TEXT NOT NULL REFERENCES production(production_id),
 script_revision_id TEXT NOT NULL REFERENCES script_revision(revision_id), cue_revision_id TEXT NOT NULL,
 canonical_json TEXT NOT NULL, package_sha256 TEXT NOT NULL UNIQUE
);
CREATE TABLE package_cue (
 package_id TEXT NOT NULL REFERENCES show_package(package_id), cue_id TEXT NOT NULL,
 cue_revision_id TEXT NOT NULL, definition_json TEXT NOT NULL, PRIMARY KEY(package_id,cue_id),
 FOREIGN KEY(cue_revision_id,cue_id) REFERENCES cue_definition(cue_revision_id,cue_id)
);
CREATE TABLE cue_dependency (
 package_id TEXT NOT NULL, cue_id TEXT NOT NULL, predecessor_cue_id TEXT NOT NULL,
 skipped_acceptable INTEGER NOT NULL CHECK(skipped_acceptable IN (0,1)),
 PRIMARY KEY(package_id,cue_id,predecessor_cue_id),
 FOREIGN KEY(package_id,cue_id) REFERENCES package_cue(package_id,cue_id),
 FOREIGN KEY(package_id,predecessor_cue_id) REFERENCES package_cue(package_id,cue_id), CHECK(cue_id <> predecessor_cue_id)
);
CREATE TABLE run_session (
 run_id TEXT PRIMARY KEY, production_id TEXT NOT NULL REFERENCES production(production_id),
 mode TEXT NOT NULL CHECK(mode IN ('REHEARSAL','LIVE')), package_id TEXT NOT NULL REFERENCES show_package(package_id),
 state TEXT NOT NULL CHECK(state IN ('PREPARED','RUNNING','HOLD','FINISHED','ABORTED')),
 record_revision INTEGER NOT NULL CHECK(record_revision >= 1), last_sequence INTEGER NOT NULL DEFAULT 0,
 active_elapsed_ms INTEGER NOT NULL DEFAULT 0 CHECK(active_elapsed_ms >= 0), readiness_epoch INTEGER NOT NULL DEFAULT 1,
 clock_boot_id TEXT, clock_monotonic_anchor_ms INTEGER, clock_base_elapsed_ms INTEGER,
 time_uncertainty_json TEXT NOT NULL DEFAULT '[]'
);
CREATE UNIQUE INDEX one_active_live_run ON run_session(production_id) WHERE mode='LIVE' AND state IN ('PREPARED','RUNNING','HOLD');
CREATE TABLE caller_ownership (
 run_id TEXT PRIMARY KEY REFERENCES run_session(run_id), actor_id TEXT, epoch INTEGER NOT NULL CHECK(epoch >= 0),
 boot_id TEXT NOT NULL, lease_monotonic_expires_ms INTEGER, record_revision INTEGER NOT NULL CHECK(record_revision >= 1)
);
CREATE TABLE cue_occurrence (
 occurrence_id TEXT PRIMARY KEY, run_id TEXT NOT NULL REFERENCES run_session(run_id), cue_id TEXT NOT NULL,
 package_id TEXT NOT NULL, occurrence_number INTEGER NOT NULL CHECK(occurrence_number >= 1),
 is_current INTEGER NOT NULL CHECK(is_current IN (0,1)), definition_json TEXT NOT NULL,
 state TEXT NOT NULL CHECK(state IN ('PLANNED','STANDBY','GO_ISSUED','ACKNOWLEDGED','COMPLETED','NEEDS_ATTENTION','SKIPPED')),
 record_revision INTEGER NOT NULL CHECK(record_revision >= 1), go_sequence INTEGER,
 eligibility_json TEXT, FOREIGN KEY(package_id,cue_id) REFERENCES package_cue(package_id,cue_id),
 UNIQUE(run_id,cue_id,occurrence_number)
);
CREATE UNIQUE INDEX one_current_occurrence ON cue_occurrence(run_id,cue_id) WHERE is_current=1;
CREATE TABLE department_outcome (
 occurrence_id TEXT NOT NULL REFERENCES cue_occurrence(occurrence_id), department_id TEXT NOT NULL REFERENCES department(department_id),
 state TEXT NOT NULL CHECK(state IN ('NOT_ACKNOWLEDGED','ACKNOWLEDGED','COMPLETED','ISSUE')),
 record_revision INTEGER NOT NULL CHECK(record_revision >= 1), last_sequence INTEGER,
 issue_reason TEXT, PRIMARY KEY(occurrence_id,department_id)
);
CREATE TABLE readiness (
 run_id TEXT NOT NULL REFERENCES run_session(run_id), department_id TEXT NOT NULL REFERENCES department(department_id),
 actor_id TEXT NOT NULL, ready INTEGER NOT NULL CHECK(ready IN (0,1)), readiness_epoch INTEGER NOT NULL,
 record_revision INTEGER NOT NULL CHECK(record_revision >= 1), PRIMARY KEY(run_id,department_id)
);
CREATE TABLE command_receipt (
 command_id TEXT PRIMARY KEY, actor_id TEXT NOT NULL, run_id TEXT REFERENCES run_session(run_id),
 operation TEXT NOT NULL, payload_sha256 TEXT NOT NULL, outcome_json TEXT NOT NULL,
 http_status INTEGER NOT NULL, accepted_sequence INTEGER, recorded_at_ms INTEGER NOT NULL
);
CREATE TABLE run_event (
 run_id TEXT NOT NULL REFERENCES run_session(run_id), sequence INTEGER NOT NULL CHECK(sequence >= 1),
 event_type TEXT NOT NULL, occurrence_id TEXT REFERENCES cue_occurrence(occurrence_id), active_elapsed_ms INTEGER NOT NULL CHECK(active_elapsed_ms >= 0),
 actor_id TEXT NOT NULL, command_id TEXT REFERENCES command_receipt(command_id) DEFERRABLE INITIALLY DEFERRED,
 recorded_at_ms INTEGER NOT NULL, payload_json TEXT NOT NULL, PRIMARY KEY(run_id,sequence), CHECK(event_type <> 'GO_ISSUED' OR occurrence_id IS NOT NULL)
);
CREATE UNIQUE INDEX one_go_per_occurrence ON run_event(run_id,occurrence_id) WHERE event_type='GO_ISSUED';
CREATE TABLE run_package_history (
 run_id TEXT NOT NULL REFERENCES run_session(run_id), sequence INTEGER NOT NULL,
 old_package_id TEXT REFERENCES show_package(package_id), new_package_id TEXT NOT NULL REFERENCES show_package(package_id),
 reviewed_changes_json TEXT NOT NULL, PRIMARY KEY(run_id,sequence)
);
CREATE TABLE review_obligation (
 obligation_id TEXT PRIMARY KEY, run_id TEXT NOT NULL REFERENCES run_session(run_id), occurrence_id TEXT REFERENCES cue_occurrence(occurrence_id),
 kind TEXT NOT NULL, source_json TEXT NOT NULL, status TEXT NOT NULL CHECK(status IN ('OPEN','RESOLVED')),
 caller_decision_json TEXT, department_confirmation_json TEXT, record_revision INTEGER NOT NULL
);
CREATE TABLE rehearsal_note (
 note_id TEXT PRIMARY KEY, source_run_id TEXT NOT NULL REFERENCES run_session(run_id),
 source_occurrence_id TEXT REFERENCES cue_occurrence(occurrence_id), source_package_id TEXT NOT NULL REFERENCES show_package(package_id),
 source_anchor_json TEXT NOT NULL, text TEXT NOT NULL, recorded_sequence INTEGER NOT NULL
);
CREATE TABLE note_disposition (
 note_id TEXT NOT NULL REFERENCES rehearsal_note(note_id), package_id TEXT NOT NULL REFERENCES show_package(package_id),
 status TEXT NOT NULL CHECK(status IN ('OPEN','RESOLVED','NEEDS_REVIEW')), mapping_json TEXT, reviewer_id TEXT,
 reason TEXT, record_revision INTEGER NOT NULL, PRIMARY KEY(note_id,package_id)
);
CREATE TABLE run_report (
 report_id TEXT PRIMARY KEY, run_id TEXT NOT NULL REFERENCES run_session(run_id), final_sequence INTEGER NOT NULL,
 payload_json TEXT NOT NULL, payload_sha256 TEXT NOT NULL, UNIQUE(run_id,final_sequence)
);
PRAGMA user_version = 1;

CREATE TABLE package_condition (package_id TEXT NOT NULL REFERENCES show_package(package_id), condition_id TEXT NOT NULL, label TEXT NOT NULL, department_id TEXT NOT NULL REFERENCES department(department_id), PRIMARY KEY(package_id,condition_id));
CREATE TABLE run_condition (run_id TEXT NOT NULL REFERENCES run_session(run_id), package_id TEXT NOT NULL, condition_id TEXT NOT NULL, satisfied INTEGER NOT NULL CHECK(satisfied IN (0,1)), record_revision INTEGER NOT NULL, PRIMARY KEY(run_id,condition_id), FOREIGN KEY(package_id,condition_id) REFERENCES package_condition(package_id,condition_id));

CREATE TABLE actor (actor_id TEXT PRIMARY KEY, display_name TEXT NOT NULL, enabled INTEGER NOT NULL CHECK(enabled IN (0,1)));
CREATE TABLE actor_role (actor_id TEXT NOT NULL REFERENCES actor(actor_id), role TEXT NOT NULL, PRIMARY KEY(actor_id,role));
CREATE TABLE local_session (token_sha256 TEXT PRIMARY KEY, actor_id TEXT NOT NULL REFERENCES actor(actor_id), expires_ms INTEGER NOT NULL);
CREATE TABLE staged_job (job_id TEXT PRIMARY KEY, source_revision_id TEXT NOT NULL, expected_revision INTEGER NOT NULL, state TEXT NOT NULL CHECK(state IN ('QUEUED','RUNNING','CANCEL_REQUESTED','CANCELLED','COMPLETE','FAILED')), processed INTEGER NOT NULL, total INTEGER, result_id TEXT, error_code TEXT);
CREATE TABLE export_record (artifact_id TEXT PRIMARY KEY, source_record_id TEXT NOT NULL, payload_sha256 TEXT NOT NULL, state TEXT NOT NULL CHECK(state IN ('PENDING','COMPLETE','FAILED')), selected_manifest_sha256 TEXT);
CREATE TABLE script_draft (draft_id TEXT PRIMARY KEY, production_id TEXT NOT NULL REFERENCES production(production_id), content_json TEXT NOT NULL, record_revision INTEGER NOT NULL); CREATE TABLE cue_draft (draft_id TEXT PRIMARY KEY, production_id TEXT NOT NULL REFERENCES production(production_id), content_json TEXT NOT NULL, record_revision INTEGER NOT NULL); CREATE TABLE anchor_decision (decision_id TEXT PRIMARY KEY, source_anchor_json TEXT NOT NULL, target_anchor_json TEXT, status TEXT NOT NULL, actor_id TEXT NOT NULL REFERENCES actor(actor_id), reason TEXT NOT NULL, record_revision INTEGER NOT NULL);
