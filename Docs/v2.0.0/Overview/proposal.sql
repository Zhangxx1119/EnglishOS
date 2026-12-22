-- Candidate personal-store extension only. Run via the sandbox test, never on a user file.
-- GRDB owns the migration transaction and version. One personal database per local profile.
CREATE TABLE eos2_plan (
 plan_id TEXT PRIMARY KEY NOT NULL,
 day_key TEXT NOT NULL, revision INTEGER NOT NULL CHECK(revision>0),
 minutes INTEGER NOT NULL CHECK(minutes IN (5,15,30,60)),
 quiet INTEGER NOT NULL CHECK(quiet IN(0,1)),
 status TEXT NOT NULL CHECK(status IN ('active','archived')),
 rules_version TEXT NOT NULL, created_at REAL NOT NULL,
 UNIQUE(day_key,revision)
);
CREATE UNIQUE INDEX eos2_active_day ON eos2_plan(day_key) WHERE status='active';
CREATE TABLE eos2_step (
 step_id TEXT PRIMARY KEY NOT NULL,
 plan_id TEXT NOT NULL REFERENCES eos2_plan(plan_id) ON DELETE CASCADE,
 position INTEGER NOT NULL CHECK(position>=0),
 objective_id TEXT NOT NULL, ability TEXT NOT NULL,
 source_kind TEXT NOT NULL, source_id TEXT NOT NULL, source_version TEXT NOT NULL,
 family TEXT NOT NULL, variant_group TEXT NOT NULL, expected_seconds INTEGER NOT NULL CHECK(expected_seconds>0),
 status TEXT NOT NULL CHECK(status IN ('ready','started','done','deferred','missing')),
 substitute_for TEXT, attempt_ns TEXT, attempt_id TEXT, updated_at REAL NOT NULL,
 CHECK ((attempt_ns IS NULL)=(attempt_id IS NULL)),
 CHECK (status!='done' OR attempt_id IS NOT NULL),
 UNIQUE(plan_id,position), UNIQUE(plan_id,attempt_ns,attempt_id)
);
CREATE INDEX eos2_step_queue ON eos2_step(plan_id,status,position);
CREATE TABLE eos2_attempt_link (
 namespace TEXT NOT NULL, attempt_id TEXT NOT NULL, objective_id TEXT NOT NULL,
 family TEXT NOT NULL, content_version TEXT NOT NULL, submitted_at REAL NOT NULL,
 PRIMARY KEY(namespace,attempt_id)
);
CREATE INDEX eos2_link_objective ON eos2_attempt_link(objective_id,submitted_at);
CREATE TABLE eos2_exposure (
 family TEXT NOT NULL, variant_group TEXT NOT NULL, event_kind TEXT NOT NULL,
 first_at REAL NOT NULL, origin TEXT NOT NULL,
 PRIMARY KEY(family,variant_group,event_kind)
);
CREATE TABLE eos2_resume (
 session_id TEXT PRIMARY KEY NOT NULL, route TEXT NOT NULL, step_id TEXT,
 source_version TEXT NOT NULL, anchor_json TEXT NOT NULL, updated_at REAL NOT NULL
);
