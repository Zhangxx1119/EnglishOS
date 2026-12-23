import Foundation
import GRDB

public enum UserDBError: Error, LocalizedError {
    case notOpen
    case corrupted(String)
    case migrationFailed(String)

    public var errorDescription: String? {
        switch self {
        case .notOpen: return "个人学习库未打开"
        case .corrupted(let detail): return "个人学习库损坏：\(detail)"
        case .migrationFailed(let detail): return "个人学习库迁移失败：\(detail)"
        }
    }
}

public final class UserDatabase {
    public let url: URL
    public let queue: DatabaseQueue

    public static let currentSchemaVersion = 6

    public init(url: URL) throws {
        self.url = url
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        var config = Configuration()
        config.prepareDatabase { db in
            try db.execute(sql: "PRAGMA foreign_keys = ON")
            try db.execute(sql: "PRAGMA busy_timeout = 3000")
        }
        self.queue = try DatabaseQueue(path: url.path, configuration: config)
        do {
            try queue.writeWithoutTransaction { db in
                try db.execute(sql: "PRAGMA journal_mode = WAL")
            }
            try Self.migrate(queue: queue)
        } catch {
            throw UserDBError.migrationFailed(error.localizedDescription)
        }
        try seedIfNeeded()
    }

    /// 迁移入口。upTo 仅用于在隔离档案上重放旧结构，不参与正式启动。
    public static func migrate(queue: DatabaseQueue, upTo target: String? = nil) throws {
        if let target {
            try migrator.migrate(queue, upTo: target)
        } else {
            try migrator.migrate(queue)
        }
    }

    private static let migrator: DatabaseMigrator = {
        var m = DatabaseMigrator()
        m.registerMigration("v1_initial") { db in
            try db.execute(sql: """
            CREATE TABLE app_meta(key TEXT PRIMARY KEY, value TEXT NOT NULL);
            CREATE TABLE user_profile(id TEXT PRIMARY KEY, display_name TEXT, created_at REAL NOT NULL, updated_at REAL NOT NULL);
            CREATE TABLE preference(key TEXT PRIMARY KEY, value TEXT NOT NULL, updated_at REAL NOT NULL);
            CREATE TABLE pack_activation(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                pack_id TEXT NOT NULL, pack_version TEXT NOT NULL, generation INTEGER NOT NULL,
                install_path TEXT NOT NULL, manifest_sha TEXT NOT NULL, resource_bytes INTEGER NOT NULL DEFAULT 0,
                status TEXT NOT NULL, installed_at REAL NOT NULL, activated_at REAL
            );
            CREATE INDEX idx_pack_activation_pack ON pack_activation(pack_id, status);

            CREATE TABLE learning_record(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL UNIQUE,
                question_id TEXT NOT NULL,
                question_version TEXT NOT NULL,
                content_version TEXT NOT NULL,
                lesson_id TEXT NOT NULL,
                knowledge_point_id TEXT NOT NULL,
                ability TEXT NOT NULL,
                difficulty TEXT NOT NULL,
                session_kind TEXT NOT NULL,
                source_family TEXT NOT NULL,
                source_valid INTEGER NOT NULL DEFAULT 1,
                formal INTEGER NOT NULL DEFAULT 1,
                started_at REAL NOT NULL,
                submitted_at REAL,
                local_day TEXT NOT NULL,
                first_answer TEXT NOT NULL DEFAULT '',
                answer_kind TEXT NOT NULL DEFAULT 'choice',
                first_classification TEXT,
                classification TEXT,
                help_json TEXT NOT NULL DEFAULT '[]',
                device_failure INTEGER NOT NULL DEFAULT 0,
                skipped INTEGER NOT NULL DEFAULT 0,
                self_assessed INTEGER NOT NULL DEFAULT 0,
                disputed INTEGER NOT NULL DEFAULT 0,
                note TEXT
            );
            CREATE INDEX idx_record_question ON learning_record(question_id, formal);
            CREATE INDEX idx_record_day ON learning_record(local_day);
            CREATE INDEX idx_record_kp ON learning_record(knowledge_point_id, ability);
            CREATE INDEX idx_record_ability ON learning_record(ability, local_day);

            CREATE TABLE record_revision(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL, revision_no INTEGER NOT NULL, answer_text TEXT NOT NULL,
                classification TEXT, created_at REAL NOT NULL, note TEXT
            );
            CREATE UNIQUE INDEX idx_revision ON record_revision(attempt_id, revision_no);

            CREATE TABLE assistance_event(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL, kind TEXT NOT NULL, ability TEXT NOT NULL,
                seq INTEGER NOT NULL, detail TEXT, created_at REAL NOT NULL
            );
            CREATE INDEX idx_assist_attempt ON assistance_event(attempt_id);

            CREATE TABLE evaluation(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL, rule_version TEXT NOT NULL, method TEXT NOT NULL,
                points_json TEXT NOT NULL DEFAULT '[]', status TEXT NOT NULL DEFAULT 'active',
                note TEXT, created_at REAL NOT NULL
            );
            CREATE INDEX idx_eval_attempt ON evaluation(attempt_id);

            CREATE TABLE dispute(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL, reason TEXT NOT NULL DEFAULT '',
                status TEXT NOT NULL DEFAULT 'open', created_at REAL NOT NULL, resolved_at REAL
            );
            CREATE INDEX idx_dispute_attempt ON dispute(attempt_id);

            CREATE TABLE knowledge_mastery(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                target_kind TEXT NOT NULL, target_id TEXT NOT NULL, ability TEXT NOT NULL,
                difficulty TEXT NOT NULL, level TEXT NOT NULL DEFAULT 'unseen',
                interval_days INTEGER NOT NULL DEFAULT 0,
                independent_count INTEGER NOT NULL DEFAULT 0,
                assisted_count INTEGER NOT NULL DEFAULT 0,
                retry_count INTEGER NOT NULL DEFAULT 0,
                not_evaluated_count INTEGER NOT NULL DEFAULT 0,
                last_effective_day TEXT, last_advanced_day TEXT,
                independent_days_json TEXT NOT NULL DEFAULT '[]',
                independent_scenarios_json TEXT NOT NULL DEFAULT '[]',
                last_scenario TEXT, updated_at REAL NOT NULL,
                UNIQUE(target_kind, target_id, ability, difficulty)
            );

            CREATE TABLE review_task(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                target_kind TEXT NOT NULL, target_id TEXT NOT NULL, ability TEXT NOT NULL,
                difficulty TEXT NOT NULL, due_day TEXT NOT NULL, interval_days INTEGER NOT NULL DEFAULT 0,
                state TEXT NOT NULL DEFAULT 'active', origin TEXT NOT NULL DEFAULT 'auto',
                reason TEXT NOT NULL DEFAULT '', knowledge_point_id TEXT, lesson_id TEXT,
                question_hint TEXT, source_attempt_id TEXT,
                created_at REAL NOT NULL, updated_at REAL NOT NULL, completed_at REAL
            );
            CREATE UNIQUE INDEX idx_review_unique ON review_task(target_kind, target_id, ability, difficulty) WHERE state IN ('active','suspended');
            CREATE INDEX idx_review_due ON review_task(state, due_day);

            CREATE TABLE study_interval(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                start_at REAL NOT NULL, end_at REAL NOT NULL, local_day TEXT NOT NULL,
                effective_seconds INTEGER NOT NULL, source TEXT NOT NULL DEFAULT 'lesson', ref_id TEXT
            );
            CREATE INDEX idx_interval_day ON study_interval(local_day);

            CREATE TABLE daily_statistics(
                local_day TEXT PRIMARY KEY,
                effective_seconds INTEGER NOT NULL DEFAULT 0,
                completed_tasks INTEGER NOT NULL DEFAULT 0,
                attempts_count INTEGER NOT NULL DEFAULT 0,
                updated_at REAL NOT NULL
            );

            CREATE TABLE favorite(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                kind TEXT NOT NULL, ref_id TEXT NOT NULL, title TEXT NOT NULL, subtitle TEXT NOT NULL DEFAULT '',
                source_lesson TEXT, created_at REAL NOT NULL, UNIQUE(kind, ref_id)
            );
            CREATE TABLE note(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                ref_kind TEXT NOT NULL, ref_id TEXT NOT NULL, body TEXT NOT NULL,
                created_at REAL NOT NULL, updated_at REAL NOT NULL
            );
            CREATE TABLE pending_lookup(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                query TEXT NOT NULL UNIQUE, created_at REAL NOT NULL, resolved INTEGER NOT NULL DEFAULT 0
            );
            CREATE TABLE saved_recording(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT, rel_path TEXT NOT NULL, duration_ms INTEGER NOT NULL DEFAULT 0,
                note TEXT, created_at REAL NOT NULL
            );
            CREATE TABLE personal_resource(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                source_kind TEXT NOT NULL, display_name TEXT NOT NULL, file_ref TEXT,
                content_locator_json TEXT NOT NULL DEFAULT '{}', created_at REAL NOT NULL, removed_at REAL
            );
            CREATE TABLE ai_memory(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                lesson_id TEXT, attempt_id TEXT, summary TEXT NOT NULL,
                evidence_json TEXT NOT NULL DEFAULT '[]', created_at REAL NOT NULL, deleted_at REAL
            );
            CREATE TABLE permission(
                key TEXT PRIMARY KEY, value TEXT NOT NULL, generation INTEGER NOT NULL DEFAULT 0, updated_at REAL NOT NULL
            );
            CREATE TABLE usage_record(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                request_id TEXT NOT NULL UNIQUE, service TEXT NOT NULL, task TEXT NOT NULL,
                local_day TEXT NOT NULL, local_month TEXT NOT NULL,
                input_units INTEGER NOT NULL DEFAULT 0, output_units INTEGER NOT NULL DEFAULT 0,
                estimated_cost REAL NOT NULL DEFAULT 0, reserved_cost REAL NOT NULL DEFAULT 0,
                status TEXT NOT NULL DEFAULT 'settled', permission_generation INTEGER NOT NULL DEFAULT 0,
                created_at REAL NOT NULL, settled_at REAL
            );
            CREATE INDEX idx_usage_day ON usage_record(local_day);
            CREATE TABLE job(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                kind TEXT NOT NULL, ref_id TEXT, status TEXT NOT NULL DEFAULT 'pending',
                payload_json TEXT NOT NULL DEFAULT '{}', created_at REAL NOT NULL, updated_at REAL NOT NULL
            );
            CREATE TABLE backup_ledger(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                path TEXT NOT NULL, kind TEXT NOT NULL, local_day TEXT NOT NULL, created_at REAL NOT NULL
            );
            """)
        }
        m.registerMigration("v2_wordbook") { db in
            try db.execute(sql: """
            CREATE TABLE user_word(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                word_id TEXT NOT NULL UNIQUE,
                lemma TEXT NOT NULL,
                lemma_key TEXT NOT NULL UNIQUE,
                pos TEXT NOT NULL DEFAULT '',
                phonetic TEXT NOT NULL DEFAULT '',
                meaning TEXT NOT NULL,
                example TEXT NOT NULL DEFAULT '',
                example_zh TEXT NOT NULL DEFAULT '',
                source TEXT NOT NULL DEFAULT 'import',
                created_at REAL NOT NULL,
                updated_at REAL NOT NULL
            );
            CREATE INDEX idx_user_word_created ON user_word(created_at, id);

            CREATE TABLE word_study_attempt(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL UNIQUE,
                word_id TEXT NOT NULL,
                ability TEXT NOT NULL DEFAULT 'reading',
                difficulty TEXT NOT NULL DEFAULT 'basic',
                session_kind TEXT NOT NULL DEFAULT 'new',
                quiz_mode TEXT NOT NULL DEFAULT 'recognition',
                is_new INTEGER NOT NULL DEFAULT 0,
                local_day TEXT NOT NULL,
                self_rating TEXT NOT NULL DEFAULT '',
                started_at REAL NOT NULL,
                submitted_at REAL,
                answer TEXT NOT NULL DEFAULT '',
                correct INTEGER,
                classification TEXT
            );
            CREATE INDEX idx_word_attempt_target ON word_study_attempt(word_id, ability, difficulty);
            CREATE INDEX idx_word_attempt_day ON word_study_attempt(local_day);
            UPDATE review_task SET ability = 'reading' WHERE target_kind = 'word' AND ability = 'listening';
            """)
        }
        m.registerMigration("v3_vocabulary") { db in
            try db.execute(sql: """
            CREATE TABLE vocabulary_source(
                meaning_id TEXT NOT NULL,
                source_kind TEXT NOT NULL,
                source_id TEXT NOT NULL,
                created_at REAL NOT NULL,
                PRIMARY KEY (meaning_id, source_kind, source_id)
            );
            CREATE INDEX vocabulary_source_reverse ON vocabulary_source(source_kind, source_id);

            CREATE TABLE vocabulary_plan_item(
                plan_id TEXT NOT NULL,
                plan_version TEXT NOT NULL,
                meaning_id TEXT NOT NULL,
                word_id TEXT NOT NULL,
                ordinal INTEGER NOT NULL,
                state TEXT NOT NULL CHECK (state IN ('active','paused','completed')),
                PRIMARY KEY (plan_id, plan_version, meaning_id)
            );
            CREATE INDEX idx_vocab_plan_ordinal ON vocabulary_plan_item(plan_id, plan_version, ordinal);

            CREATE TABLE vocabulary_attempt(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL UNIQUE,
                meaning_id TEXT NOT NULL,
                word_id TEXT NOT NULL,
                ability TEXT NOT NULL,
                difficulty TEXT NOT NULL DEFAULT 'basic',
                session_kind TEXT NOT NULL DEFAULT 'learn',
                task_type TEXT NOT NULL DEFAULT 'recognition',
                source_scenario TEXT NOT NULL DEFAULT 'vocabulary',
                is_new INTEGER NOT NULL DEFAULT 0,
                answer TEXT NOT NULL DEFAULT '',
                correct INTEGER,
                self_rating TEXT NOT NULL DEFAULT '',
                help_used INTEGER NOT NULL DEFAULT 0,
                classification TEXT,
                disputed INTEGER NOT NULL DEFAULT 0,
                local_day TEXT NOT NULL,
                started_at REAL NOT NULL,
                submitted_at REAL
            );
            CREATE INDEX idx_vocab_attempt_target ON vocabulary_attempt(meaning_id, ability, difficulty);
            CREATE INDEX idx_vocab_attempt_day ON vocabulary_attempt(local_day);

            CREATE TABLE vocabulary_diagnosis(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                taken_at REAL NOT NULL,
                local_day TEXT NOT NULL,
                total_items INTEGER NOT NULL DEFAULT 0,
                tested_items INTEGER NOT NULL DEFAULT 0,
                listening_understood INTEGER NOT NULL DEFAULT 0,
                reading_understood INTEGER NOT NULL DEFAULT 0,
                speaking_tested INTEGER NOT NULL DEFAULT 0,
                summary_json TEXT NOT NULL DEFAULT '{}'
            );
            """)
        }
        m.registerMigration("v4_week1_and_attempt_drafts") { db in
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN draft_key TEXT")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN plan_id TEXT")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN material_family TEXT")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN content_version TEXT NOT NULL DEFAULT ''")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN prompt_version TEXT NOT NULL DEFAULT ''")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN prompt TEXT NOT NULL DEFAULT ''")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN options_json TEXT NOT NULL DEFAULT '[]'")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN correct_index INTEGER")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN expected_answer TEXT NOT NULL DEFAULT ''")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN selected_index INTEGER")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN draft_text TEXT NOT NULL DEFAULT ''")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN hint_shown INTEGER NOT NULL DEFAULT 0")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN help_json TEXT NOT NULL DEFAULT '[]'")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN audio_played INTEGER NOT NULL DEFAULT 0")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN updated_at REAL NOT NULL DEFAULT 0")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN receipt_json TEXT")
            try db.execute(sql: "ALTER TABLE vocabulary_attempt ADD COLUMN review_auto INTEGER NOT NULL DEFAULT 0")
            try db.execute(sql: "CREATE INDEX idx_vocab_attempt_draft ON vocabulary_attempt(draft_key, submitted_at)")
            try db.execute(sql: "CREATE UNIQUE INDEX idx_vocab_attempt_open_draft ON vocabulary_attempt(draft_key) WHERE submitted_at IS NULL AND draft_key IS NOT NULL")
            try db.execute(sql: """
            CREATE TABLE week1_progress(
                day INTEGER NOT NULL,
                item_kind TEXT NOT NULL,
                item_id TEXT NOT NULL,
                state TEXT NOT NULL DEFAULT 'pending',
                first_day TEXT,
                last_day TEXT,
                updated_at REAL NOT NULL,
                PRIMARY KEY(day, item_kind, item_id)
            );
            CREATE TABLE week1_transfer_session(
                id TEXT PRIMARY KEY,
                mode TEXT NOT NULL DEFAULT 'formal',
                started_day TEXT NOT NULL,
                started_at REAL NOT NULL,
                completed_at REAL,
                family_list_json TEXT NOT NULL,
                current_family TEXT
            );
            CREATE TABLE week1_transfer_attempt(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                attempt_id TEXT NOT NULL UNIQUE,
                family TEXT NOT NULL,
                from_day INTEGER NOT NULL,
                occurrence INTEGER NOT NULL DEFAULT 1,
                session_id TEXT,
                mode TEXT NOT NULL DEFAULT 'formal',
                is_unseen INTEGER NOT NULL DEFAULT 1,
                audio_played INTEGER NOT NULL DEFAULT 0,
                oral_text TEXT NOT NULL DEFAULT '',
                message_text TEXT NOT NULL DEFAULT '',
                hint_shown INTEGER NOT NULL DEFAULT 0,
                oral_skipped INTEGER NOT NULL DEFAULT 0,
                started_at REAL NOT NULL,
                submitted_at REAL,
                local_day TEXT NOT NULL,
                classification TEXT,
                detail_json TEXT NOT NULL DEFAULT '{}'
            );
            CREATE INDEX idx_week1_transfer_family ON week1_transfer_attempt(family, occurrence);
            CREATE INDEX idx_week1_transfer_session ON week1_transfer_attempt(session_id, submitted_at);
            """)
        }
        m.registerMigration("v5_eos2_plan_and_evidence") { db in
            try db.execute(sql: """
            CREATE TABLE eos2_plan(
                plan_id TEXT PRIMARY KEY NOT NULL,
                day_key TEXT NOT NULL,
                revision INTEGER NOT NULL CHECK(revision > 0),
                minutes INTEGER NOT NULL CHECK(minutes IN (5,15,30,60)),
                quiet INTEGER NOT NULL CHECK(quiet IN (0,1)),
                status TEXT NOT NULL CHECK(status IN ('active','archived')),
                rules_version TEXT NOT NULL,
                created_at REAL NOT NULL,
                UNIQUE(day_key, revision)
            );
            CREATE UNIQUE INDEX eos2_active_day ON eos2_plan(day_key) WHERE status = 'active';
            CREATE TABLE eos2_step(
                step_id TEXT PRIMARY KEY NOT NULL,
                plan_id TEXT NOT NULL REFERENCES eos2_plan(plan_id) ON DELETE CASCADE,
                position INTEGER NOT NULL CHECK(position >= 0),
                objective_id TEXT NOT NULL,
                ability TEXT NOT NULL,
                source_kind TEXT NOT NULL,
                source_id TEXT NOT NULL,
                source_version TEXT NOT NULL,
                family TEXT NOT NULL,
                variant_group TEXT NOT NULL,
                expected_seconds INTEGER NOT NULL CHECK(expected_seconds > 0),
                status TEXT NOT NULL CHECK(status IN ('ready','started','done','deferred','missing')),
                substitute_for TEXT,
                attempt_ns TEXT,
                attempt_id TEXT,
                updated_at REAL NOT NULL,
                CHECK ((attempt_ns IS NULL) = (attempt_id IS NULL)),
                CHECK (status != 'done' OR attempt_id IS NOT NULL),
                UNIQUE(plan_id, position),
                UNIQUE(plan_id, attempt_ns, attempt_id)
            );
            CREATE INDEX eos2_step_queue ON eos2_step(plan_id, status, position);
            CREATE INDEX eos2_step_attempt ON eos2_step(attempt_ns, attempt_id);
            CREATE TABLE eos2_attempt_link(
                namespace TEXT NOT NULL,
                attempt_id TEXT NOT NULL,
                objective_id TEXT NOT NULL,
                family TEXT NOT NULL,
                content_version TEXT NOT NULL,
                submitted_at REAL NOT NULL,
                PRIMARY KEY(namespace, attempt_id)
            );
            CREATE INDEX eos2_link_objective ON eos2_attempt_link(objective_id, submitted_at);
            CREATE TABLE eos2_exposure(
                family TEXT NOT NULL,
                variant_group TEXT NOT NULL,
                event_kind TEXT NOT NULL,
                first_at REAL NOT NULL,
                origin TEXT NOT NULL,
                PRIMARY KEY(family, variant_group, event_kind)
            );
            CREATE TABLE eos2_resume(
                session_id TEXT PRIMARY KEY NOT NULL,
                route TEXT NOT NULL,
                step_id TEXT,
                source_version TEXT NOT NULL,
                anchor_json TEXT NOT NULL,
                updated_at REAL NOT NULL
            );
            """)
        }
        m.registerMigration("v6_stage_learning") { db in
            try db.execute(sql: """
            CREATE TABLE stage_profile(
                id TEXT PRIMARY KEY NOT NULL,
                active_source TEXT NOT NULL DEFAULT 'textbook' CHECK(active_source IN ('textbook','foundation')),
                current_stage_id TEXT NOT NULL DEFAULT 'S01',
                current_gate_id TEXT NOT NULL DEFAULT 'G01',
                current_section_id TEXT,
                browse_gate_id TEXT,
                started INTEGER NOT NULL DEFAULT 0 CHECK(started IN (0,1)),
                textbook_snapshot_json TEXT NOT NULL DEFAULT '{}',
                starter_progress_json TEXT NOT NULL DEFAULT '{}',
                updated_at REAL NOT NULL
            );
            CREATE TABLE stage_gate_state(
                gate_id TEXT PRIMARY KEY NOT NULL,
                is_skipped INTEGER NOT NULL DEFAULT 0 CHECK(is_skipped IN (0,1)),
                skip_reason TEXT NOT NULL DEFAULT '',
                skipped_at REAL,
                started_here INTEGER NOT NULL DEFAULT 0 CHECK(started_here IN (0,1)),
                updated_at REAL NOT NULL
            );
            CREATE TABLE stage_section_progress(
                section_id TEXT PRIMARY KEY NOT NULL,
                gate_id TEXT NOT NULL,
                teaching_completed INTEGER NOT NULL DEFAULT 0 CHECK(teaching_completed IN (0,1)),
                teaching_completed_at REAL,
                last_item_id TEXT,
                last_position INTEGER NOT NULL DEFAULT 0,
                updated_at REAL NOT NULL
            );
            CREATE INDEX stage_section_progress_gate ON stage_section_progress(gate_id);
            CREATE TABLE stage_attempt(
                attempt_id TEXT PRIMARY KEY NOT NULL,
                item_id TEXT NOT NULL,
                item_version TEXT NOT NULL,
                content_version TEXT NOT NULL,
                section_id TEXT NOT NULL,
                gate_id TEXT NOT NULL,
                context TEXT NOT NULL,
                context_ref TEXT NOT NULL DEFAULT '',
                answer_text TEXT NOT NULL DEFAULT '',
                selected_json TEXT NOT NULL DEFAULT '[]',
                order_json TEXT NOT NULL DEFAULT '[]',
                is_correct INTEGER,
                self_assess TEXT NOT NULL DEFAULT '',
                hint_used INTEGER NOT NULL DEFAULT 0,
                answer_revealed INTEGER NOT NULL DEFAULT 0,
                transcript_revealed INTEGER NOT NULL DEFAULT 0,
                audio_played INTEGER NOT NULL DEFAULT 0,
                classification TEXT NOT NULL DEFAULT '',
                error_point TEXT NOT NULL DEFAULT '',
                feedback_json TEXT NOT NULL DEFAULT '{}',
                effective_seconds INTEGER NOT NULL DEFAULT 0 CHECK(effective_seconds >= 0),
                local_day TEXT NOT NULL,
                started_at REAL NOT NULL,
                submitted_at REAL
            );
            CREATE INDEX stage_attempt_item ON stage_attempt(item_id, submitted_at);
            CREATE INDEX stage_attempt_section ON stage_attempt(section_id, submitted_at);
            CREATE INDEX stage_attempt_gate ON stage_attempt(gate_id, submitted_at);
            CREATE INDEX stage_attempt_context ON stage_attempt(context, context_ref);
            CREATE TABLE stage_check_session(
                session_id TEXT PRIMARY KEY NOT NULL,
                scope TEXT NOT NULL CHECK(scope IN ('gate','stage')),
                mode TEXT NOT NULL CHECK(mode IN ('formal','preview')),
                scope_id TEXT NOT NULL,
                is_skip_level INTEGER NOT NULL DEFAULT 0 CHECK(is_skip_level IN (0,1)),
                gate_ids_json TEXT NOT NULL,
                item_ids_json TEXT NOT NULL,
                key_item_ids_json TEXT NOT NULL,
                attempt_ids_json TEXT NOT NULL,
                required_total INTEGER NOT NULL CHECK(required_total > 0),
                required_correct INTEGER NOT NULL CHECK(required_correct >= 0),
                status TEXT NOT NULL CHECK(status IN ('inProgress','completed','abandoned','notEvaluated')),
                result_json TEXT NOT NULL DEFAULT '{}',
                created_at REAL NOT NULL,
                updated_at REAL NOT NULL,
                completed_at REAL
            );
            CREATE INDEX stage_check_scope ON stage_check_session(scope, scope_id, created_at);
            CREATE INDEX stage_check_status ON stage_check_session(status);
            """)
        }
        return m
    }()

    private func seedIfNeeded() throws {
        try queue.write { db in
            let now = Date().timeIntervalSince1970
            try db.execute(sql: "INSERT OR IGNORE INTO user_profile(id, display_name, created_at, updated_at) VALUES ('default', '本机学习者', ?, ?)", arguments: [now, now])
            try db.execute(sql: "INSERT OR IGNORE INTO app_meta(key, value) VALUES ('schema_version', ?)", arguments: [String(Self.currentSchemaVersion)])
            try db.execute(sql: "INSERT INTO app_meta(key, value) VALUES ('schema_version', ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value", arguments: [String(Self.currentSchemaVersion)])
            try db.execute(sql: "INSERT OR IGNORE INTO app_meta(key, value) VALUES ('created_at', ?)", arguments: [String(now)])
        }
    }

    // MARK: - Preferences

    public func preference(_ key: String) -> String? {
        try? queue.read { db in
            try String.fetchOne(db, sql: "SELECT value FROM preference WHERE key = ?", arguments: [key])
        }
    }

    public func setPreference(_ key: String, _ value: String) {
        try? queue.write { db in
            try db.execute(sql: "INSERT INTO preference(key, value, updated_at) VALUES (?,?,?) ON CONFLICT(key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at", arguments: [key, value, Date().timeIntervalSince1970])
        }
    }

    public func removePreference(_ key: String) {
        try? queue.write { db in
            try db.execute(sql: "DELETE FROM preference WHERE key = ?", arguments: [key])
        }
    }

    public func boolPreference(_ key: String, default def: Bool) -> Bool {
        guard let raw = preference(key) else { return def }
        return raw == "1" || raw.lowercased() == "true"
    }

    public func intPreference(_ key: String, default def: Int) -> Int {
        guard let raw = preference(key), let v = Int(raw) else { return def }
        return v
    }

    public func doublePreference(_ key: String, default def: Double) -> Double {
        guard let raw = preference(key), let v = Double(raw) else { return def }
        return v
    }

    // MARK: - Permissions

    public func permission(_ key: String) -> (value: String, generation: Int)? {
        try? queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT value, generation FROM permission WHERE key = ?", arguments: [key]) else { return nil }
            let v: String = row["value"]
            let g: Int = row["generation"]
            return (v, g)
        }
    }

    /// 更新授权值并递增许可代次；用于撤权时立即作废旧请求。
    @discardableResult
    public func setPermission(_ key: String, value: String) -> Int {
        let now = Date().timeIntervalSince1970
        var newGeneration = 0
        try? queue.write { db in
            let current = try Row.fetchOne(db, sql: "SELECT value, generation FROM permission WHERE key = ?", arguments: [key])
            let oldValue: String? = current?["value"]
            let oldGen: Int = current?["generation"] ?? 0
            let nextGen = oldValue == value ? oldGen : oldGen + 1
            newGeneration = nextGen
            try db.execute(sql: "INSERT INTO permission(key, value, generation, updated_at) VALUES (?,?,?,?) ON CONFLICT(key) DO UPDATE SET value = excluded.value, generation = excluded.generation, updated_at = excluded.updated_at", arguments: [key, value, nextGen, now])
        }
        return newGeneration
    }

    public func currentPermissionGeneration() -> Int {
        let rows = (try? queue.read { db in
            try Row.fetchAll(db, sql: "SELECT generation FROM permission")
        }) ?? []
        var maxGen = 0
        for r in rows { let g: Int = r["generation"]; maxGen = max(maxGen, g) }
        return maxGen
    }

    public func bumpAllPermissionGenerations() {
        try? queue.write { db in
            try db.execute(sql: "UPDATE permission SET generation = generation + 1, updated_at = ?", arguments: [Date().timeIntervalSince1970])
        }
    }

    // MARK: - Daily statistics helpers (rebuildable)

    public func addEffectiveSeconds(_ seconds: Int, day: String, source: String = "lesson", refId: String? = nil, startAt: Date, endAt: Date) {
        guard seconds > 0 else { return }
        let now = Date().timeIntervalSince1970
        try? queue.write { db in
            try db.execute(sql: "INSERT INTO study_interval(start_at, end_at, local_day, effective_seconds, source, ref_id) VALUES (?,?,?,?,?,?)", arguments: [startAt.timeIntervalSince1970, endAt.timeIntervalSince1970, day, seconds, source, refId])
            try db.execute(sql: "INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at) VALUES (?, ?, 0, 0, ?) ON CONFLICT(local_day) DO UPDATE SET effective_seconds = effective_seconds + excluded.effective_seconds, updated_at = excluded.updated_at", arguments: [day, seconds, now])
        }
    }

    public func incrementCompletedTasks(day: String) {
        let now = Date().timeIntervalSince1970
        try? queue.write { db in
            try db.execute(sql: "INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at) VALUES (?, 0, 1, 0, ?) ON CONFLICT(local_day) DO UPDATE SET completed_tasks = completed_tasks + 1, updated_at = excluded.updated_at", arguments: [day, now])
        }
    }

    public func incrementAttempts(day: String) {
        let now = Date().timeIntervalSince1970
        try? queue.write { db in
            try db.execute(sql: "INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at) VALUES (?, 0, 0, 1, ?) ON CONFLICT(local_day) DO UPDATE SET attempts_count = attempts_count + 1, updated_at = excluded.updated_at", arguments: [day, now])
        }
    }

    public func effectiveSeconds(day: String) -> Int {
        (try? queue.read { db in
            try Int.fetchOne(db, sql: "SELECT effective_seconds FROM daily_statistics WHERE local_day = ?", arguments: [day]) ?? 0
        }) ?? 0
    }

    public func rebuildDailyStatistics() {
        try? queue.write { db in
            let rows = try Row.fetchAll(db, sql: "SELECT local_day, SUM(effective_seconds) AS seconds FROM study_interval GROUP BY local_day")
            for row in rows {
                let day: String = row["local_day"]
                let seconds: Int = row["seconds"] ?? 0
                try db.execute(sql: "INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at) VALUES (?, ?, 0, 0, ?) ON CONFLICT(local_day) DO UPDATE SET effective_seconds = excluded.effective_seconds, updated_at = excluded.updated_at", arguments: [day, seconds, Date().timeIntervalSince1970])
            }
        }
    }

    public func close() {
        try? queue.close()
    }
}
