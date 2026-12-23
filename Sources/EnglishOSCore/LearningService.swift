import Foundation
import GRDB

public enum LearningError: Error, LocalizedError {
    case attemptNotFound(String)
    case questionMissing(String)
    case alreadySubmitted(String)
    case noFormalEvidence

    public var errorDescription: String? {
        switch self {
        case .attemptNotFound(let id): return "找不到作答 \(id)"
        case .questionMissing(let id): return "题目 \(id) 在已安装课包中不存在"
        case .alreadySubmitted(let id): return "作答 \(id) 已提交"
        case .noFormalEvidence: return "此作答没有可提出异议的正式证据。"
        }
    }
}

public struct StoredEvaluation: Codable, Equatable, Sendable {
    public var classification: String
    public var tag: String?
    public var headline: String
    public var body: String
    public var points: [InfoPointResult]
    public var pointSummary: String?
}

public struct StartedAttempt: Equatable, Sendable {
    public var attemptId: String
    public var questionId: String
    public var formal: Bool
    public var practiceReason: String?
}

public struct AttemptRecord: Equatable, Sendable {
    public var attemptId: String
    public var questionId: String
    public var lessonId: String
    public var knowledgePointId: String
    public var ability: Ability
    public var difficulty: String
    public var sessionKind: String
    public var sourceFamily: String
    public var questionVersion: String
    public var contentVersion: String
    public var formal: Bool
    public var startedAt: Double
    public var submittedAt: Double?
    public var localDay: String
    public var firstAnswer: String
    public var answerKind: String
    public var firstClassification: Classification?
    public var classification: Classification?
    public var helpKinds: [HelpKind]
    public var disputed: Bool
    public var skipped: Bool
    public var deviceFailure: Bool
    public var selfAssessed: Bool

    public var effectiveClassification: Classification {
        disputed ? .notEvaluated : (classification ?? .notEvaluated)
    }
}

public struct Breakpoint: Codable, Equatable, Sendable {
    public var attemptId: String
    public var questionId: String
    public var lessonId: String
    public var kind: String
    public var startedAt: Double
    public var localDay: String
    public var helpKinds: [String]
    public var selected: [Int]
    public var draftText: String
    public var playCount: Int
    public var sessionKind: String
    public var route: String
    public var reviewTaskId: Int64?
    public var hintLevel: Int
    public var subtitleMode: String

    public init(attemptId: String, questionId: String, lessonId: String, kind: String, startedAt: Double, localDay: String, helpKinds: [String], selected: [Int], draftText: String, playCount: Int, sessionKind: String, route: String, reviewTaskId: Int64?, hintLevel: Int, subtitleMode: String) {
        self.attemptId = attemptId; self.questionId = questionId; self.lessonId = lessonId; self.kind = kind; self.startedAt = startedAt
        self.localDay = localDay; self.helpKinds = helpKinds; self.selected = selected; self.draftText = draftText; self.playCount = playCount
        self.sessionKind = sessionKind; self.route = route; self.reviewTaskId = reviewTaskId; self.hintLevel = hintLevel; self.subtitleMode = subtitleMode
    }
}

public struct FavoriteRow: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var kind: String
    public var refId: String
    public var title: String
    public var subtitle: String
    public var sourceLesson: String?
    public var createdAt: Double
}

public struct PendingLookupRow: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var query: String
    public var createdAt: Double
    public var resolved: Bool
}

public struct NextTask: Identifiable, Equatable, Sendable {
    public var id: String
    public var kind: String  // lesson | review | continue | refresher
    public var title: String
    public var subtitle: String
    public var reason: String
    public var minutes: Int
    public var lessonId: String?
    public var questionId: String?
    public var ability: Ability?
    public var route: PracticeRoute?
    public var codeLabel: String?
    public var isReview: Bool
    public var isPracticeRefresher: Bool
    public var reviewTaskId: Int64?
    public var sessionKind: SessionKind
}

public enum PracticeRoute: Equatable, Sendable {
    case listening(lessonId: String, questionId: String?)
    case classroom(lessonId: String, questionId: String?)
    case writing(lessonId: String, questionId: String?)
    case reading(lessonId: String, questionId: String?)
    case comprehensive(lessonId: String)
    case reviewQueue
    case dictionaryWord(String)
    case reviewTask(Int64)
}

public struct TodayPlan: Equatable, Sendable {
    public var hero: NextTask?
    public var upcoming: [NextTask]
    public var currentLessonId: String?
    public var currentLessonTitle: String?
    public var dueReviewCount: Int
    public var dueReviewMinutes: Int
    public var todaySeconds: Int
    public var dayBudgetMinutes: Int
    public var dueWordCount: Int
    public var newWordCount: Int

    public init(hero: NextTask?, upcoming: [NextTask], currentLessonId: String?, currentLessonTitle: String?, dueReviewCount: Int, dueReviewMinutes: Int, todaySeconds: Int, dayBudgetMinutes: Int, dueWordCount: Int = 0, newWordCount: Int = 0) {
        self.hero = hero; self.upcoming = upcoming; self.currentLessonId = currentLessonId; self.currentLessonTitle = currentLessonTitle
        self.dueReviewCount = dueReviewCount; self.dueReviewMinutes = dueReviewMinutes; self.todaySeconds = todaySeconds; self.dayBudgetMinutes = dayBudgetMinutes
        self.dueWordCount = dueWordCount; self.newWordCount = newWordCount
    }
}

public struct ReviewQueueItem: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var task: ReviewTaskRow
    public var title: String
    public var subtitle: String
    public var abilityLabel: String
    public var isDue: Bool
    public var isWordTask: Bool
    public var nextQuestion: QuestionInfo?
    public var isPracticeRefresher: Bool
    public var isVocabularyTask: Bool { task.targetKind == "word_meaning" }
}

public final class LearningService {
    public let userDB: UserDatabase

    public init(userDB: UserDatabase) {
        self.userDB = userDB
    }

    private func str(_ row: Row, _ col: String) -> String { let v: String? = row[col]; return v ?? "" }
    private func optStr(_ row: Row, _ col: String) -> String? { let v: String? = row[col]; return v }
    private func int(_ row: Row, _ col: String) -> Int { let v: Int? = row[col]; return v ?? 0 }

    // MARK: - Attempts

    public func hasPriorFormal(questionId: String) -> Bool {
        let count = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM learning_record WHERE question_id = ? AND formal = 1 AND submitted_at IS NOT NULL", arguments: [questionId]) ?? 0
        }) ?? 0
        return count > 0
    }

    public func attempt(attemptId: String) -> AttemptRecord? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM learning_record WHERE attempt_id = ?", arguments: [attemptId]) else { return nil }
            return self.record(from: row)
        }
    }

    /// 断点续接用：返回该题尚未提交的作答。重新开题会清掉同题草稿与已记录的帮助，
    /// 因此续接必须复用这条记录，不能再调用 startAttempt。
    public func openAttempt(questionId: String) -> AttemptRecord? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM learning_record WHERE question_id = ? AND submitted_at IS NULL ORDER BY started_at DESC, rowid DESC LIMIT 1", arguments: [questionId]) else { return nil }
            return self.record(from: row)
        }
    }

    private func record(from row: Row) -> AttemptRecord {
        let helpRaw: [String] = (optStr(row, "help_json")).flatMap { JSONCoding.decode([String].self, fromString: $0) } ?? []
        return AttemptRecord(
            attemptId: str(row, "attempt_id"), questionId: str(row, "question_id"), lessonId: str(row, "lesson_id"),
            knowledgePointId: str(row, "knowledge_point_id"), ability: Ability(rawValue: str(row, "ability")) ?? .listening,
            difficulty: str(row, "difficulty"), sessionKind: str(row, "session_kind"), sourceFamily: str(row, "source_family"),
            questionVersion: str(row, "question_version"), contentVersion: str(row, "content_version"),
            formal: int(row, "formal") != 0, startedAt: { let v: Double? = row["started_at"]; return v ?? 0 }(),
            submittedAt: { let v: Double? = row["submitted_at"]; return v }(), localDay: str(row, "local_day"),
            firstAnswer: str(row, "first_answer"), answerKind: str(row, "answer_kind"),
            firstClassification: optStr(row, "first_classification").flatMap { Classification(rawValue: $0) },
            classification: optStr(row, "classification").flatMap { Classification(rawValue: $0) },
            helpKinds: helpRaw.compactMap { HelpKind(rawValue: $0) }, disputed: int(row, "disputed") != 0,
            skipped: int(row, "skipped") != 0, deviceFailure: int(row, "device_failure") != 0, selfAssessed: int(row, "self_assessed") != 0
        )
    }

    public func startAttempt(question: QuestionInfo, sessionKind: SessionKind, contentVersion: String, now: Date = Date(), preserveOpenAttempts: Bool = false) throws -> StartedAttempt {
        let day = DayClock.dayKey(for: now)
        let attemptId = "att_\(Int(now.timeIntervalSince1970 * 1000))_\(String(UUID().uuidString.prefix(8)).lowercased())"
        let priorFormal = hasPriorFormal(questionId: question.id)
        let formal = sessionKind != .practice && !priorFormal
        let practiceReason: String? = formal ? nil : (sessionKind == .practice ? "本次是练习，不计入正式检查" : "这道题已有正式检查记录，本次记为复练")
        try userDB.queue.write { db in
            if !preserveOpenAttempts {
                try db.execute(sql: "DELETE FROM learning_record WHERE question_id = ? AND submitted_at IS NULL", arguments: [question.id])
            }
            try db.execute(sql: """
                INSERT INTO learning_record(attempt_id, question_id, question_version, content_version, lesson_id, knowledge_point_id, ability, difficulty, session_kind, source_family, source_valid, formal, started_at, local_day)
                VALUES (?,?,?,?,?,?,?,?,?,?,1,?,?,?)
                """, arguments: [attemptId, question.id, question.rubricVersion, contentVersion, question.lessonId, question.knowledgePointId, question.ability.rawValue, question.difficulty, sessionKind.rawValue, question.sourceFamily, formal ? 1 : 0, now.timeIntervalSince1970, day])
        }
        return StartedAttempt(attemptId: attemptId, questionId: question.id, formal: formal, practiceReason: practiceReason)
    }

    @discardableResult
    public func recordHelp(attemptId: String, kind: HelpKind, ability: Ability, detail: String? = nil, now: Date = Date()) -> Bool {
        var inserted = false
        try? userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT submitted_at FROM learning_record WHERE attempt_id = ?", arguments: [attemptId]) else { return }
            let submitted: Double? = row["submitted_at"]
            if submitted != nil { return }
            let existing = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM assistance_event WHERE attempt_id = ? AND kind = ?", arguments: [attemptId, kind.rawValue]) ?? 0
            if existing > 0 { return }
            let seq = (try Int.fetchOne(db, sql: "SELECT COALESCE(MAX(seq), 0) FROM assistance_event WHERE attempt_id = ?", arguments: [attemptId]) ?? 0) + 1
            try db.execute(sql: "INSERT INTO assistance_event(attempt_id, kind, ability, seq, detail, created_at) VALUES (?,?,?,?,?,?)", arguments: [attemptId, kind.rawValue, ability.rawValue, seq, detail, now.timeIntervalSince1970])
            inserted = true
        }
        return inserted
    }

    public func helpEvents(attemptId: String) -> [HelpKind] {
        (try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT kind FROM assistance_event WHERE attempt_id = ? ORDER BY seq, id", arguments: [attemptId]).compactMap { HelpKind(rawValue: $0) }
        }) ?? []
    }

    public func discardAttempt(attemptId: String) {
        try? userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT submitted_at FROM learning_record WHERE attempt_id = ?", arguments: [attemptId]) else { return }
            let submitted: Double? = row["submitted_at"]
            if submitted == nil {
                try db.execute(sql: "DELETE FROM assistance_event WHERE attempt_id = ?", arguments: [attemptId])
                try db.execute(sql: "DELETE FROM learning_record WHERE attempt_id = ?", arguments: [attemptId])
            }
        }
    }

    public func submit(attemptId: String, answer: AttemptAnswer, explicitHelp: [HelpKind]? = nil, asRevision: Bool = false, catalog: ContentCatalog, now: Date = Date()) throws -> AttemptReceipt {
        try submit(attemptId: attemptId, answer: answer, explicitHelp: explicitHelp, asRevision: asRevision, catalog: catalog, now: now, project: nil)
    }

    func submit(attemptId: String, answer: AttemptAnswer, explicitHelp: [HelpKind]? = nil, asRevision: Bool = false, catalog: ContentCatalog, now: Date, project: ((Database) throws -> Void)?) throws -> AttemptReceipt {
        guard let existing = attempt(attemptId: attemptId) else { throw LearningError.attemptNotFound(attemptId) }
        if existing.submittedAt != nil {
            // 只有首次结果仍为「待复练」时，才允许以同编号追加修订；重复点击返回原回执
            let canRevise = asRevision && existing.classification == .retry && existing.disputed == false
            if !canRevise {
                if let project { try userDB.queue.write(project) }
                return receipt(for: existing, catalog: catalog, alreadyExisted: true)
            }
        }
        guard let question = catalog.question(id: existing.questionId) else {
            throw LearningError.questionMissing(existing.questionId)
        }
        let revisionCount = existing.submittedAt == nil ? 0 : (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM record_revision WHERE attempt_id = ?", arguments: [attemptId]) ?? 0
        }) ?? 0
        let firstAttempt = existing.submittedAt == nil
        let helps = explicitHelp ?? helpEvents(attemptId: attemptId)
        // 正式判定时忽略非目标能力的外部事件？当前帮助事件都以本题目标能力记录
        let outcome = Evaluator.evaluate(question: question, answer: answer, helpKinds: helps, firstAttempt: firstAttempt)
        let day = DayClock.dayKey(for: now)
        let stored = StoredEvaluation(classification: outcome.classification.rawValue, tag: outcome.tag, headline: outcome.headline, body: outcome.body, points: outcome.points, pointSummary: outcome.pointSummary)
        let method: String
        switch answer {
        case .selfAssess: method = "self"
        case .skipped, .deviceFailure: method = "none"
        case .choice, .text: method = "rule"
        }
        let helpJSON = JSONCoding.encodeString(helps.map { $0.rawValue })
        let isSelf = { if case .selfAssess = answer { return true } else { return false } }()
        let isSkipped = { if case .skipped = answer { return true } else { return false } }()
        let isDevice = { if case .deviceFailure = answer { return true } else { return false } }()

        let written = try userDB.queue.write { db in
            if firstAttempt {
                try db.execute(sql: """
                    UPDATE learning_record SET submitted_at = ?, local_day = ?, first_answer = ?, answer_kind = ?, first_classification = ?, classification = ?, help_json = ?, self_assessed = ?, skipped = ?, device_failure = ?, disputed = 0
                    WHERE attempt_id = ? AND submitted_at IS NULL
                    """, arguments: [now.timeIntervalSince1970, day, answer.storedText, answer.answerKind.rawValue, outcome.classification.rawValue, outcome.classification.rawValue, helpJSON, isSelf ? 1 : 0, isSkipped ? 1 : 0, isDevice ? 1 : 0, attemptId])
                guard db.changesCount == 1 else {
                    try project?(db)
                    return false
                }
            } else {
                try db.execute(sql: "UPDATE learning_record SET submitted_at = COALESCE(submitted_at, ?), local_day = ?, classification = ?, help_json = ?, disputed = 0 WHERE attempt_id = ?", arguments: [now.timeIntervalSince1970, day, outcome.classification.rawValue, helpJSON, attemptId])
            }
            let nextRevision = revisionCount + 1
            try db.execute(sql: "INSERT INTO record_revision(attempt_id, revision_no, answer_text, classification, created_at, note) VALUES (?,?,?,?,?,?)", arguments: [attemptId, nextRevision, answer.storedText, outcome.classification.rawValue, now.timeIntervalSince1970, outcome.headline])
            try db.execute(sql: "UPDATE evaluation SET status = 'superseded' WHERE attempt_id = ? AND status = 'active'", arguments: [attemptId])
            try db.execute(sql: "INSERT INTO evaluation(attempt_id, rule_version, method, points_json, status, note, created_at) VALUES (?,?,?,?, 'active', ?, ?)", arguments: [attemptId, question.rubricVersion, method, JSONCoding.encodeString(stored), outcome.headline, now.timeIntervalSince1970])
            if existing.formal, let kp = catalog.knowledgePoint(id: existing.knowledgePointId) {
                try recomputeTarget(ReviewScheduler.targetKey(for: kp), knowledgePointId: kp.id, in: db, now: now)
            }
            try project?(db)
            return true
        }
        guard written else {
            guard let committed = attempt(attemptId: attemptId) else { throw LearningError.attemptNotFound(attemptId) }
            return receipt(for: committed, catalog: catalog, alreadyExisted: true)
        }
        userDB.incrementAttempts(day: day)

        // 复练/练习不进入掌握度与复习
        if existing.formal {
            if existing.firstAnswer.isEmpty || firstAttempt {
                // 首次有效提交后记一次完成任务数
                userDB.incrementCompletedTasks(day: day)
            }
        }
        guard let updated = attempt(attemptId: attemptId) else { throw LearningError.attemptNotFound(attemptId) }
        return receipt(for: updated, catalog: catalog, alreadyExisted: false)
    }

    public func receipt(for record: AttemptRecord, catalog: ContentCatalog, alreadyExisted: Bool) -> AttemptReceipt {
        let stored: StoredEvaluation? = (try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT points_json, note FROM evaluation WHERE attempt_id = ? AND status = 'active' ORDER BY id DESC LIMIT 1", arguments: [record.attemptId]) else { return nil }
            let json: String = row["points_json"] ?? ""
            return JSONCoding.decode(StoredEvaluation.self, fromString: json)
        }) ?? nil
        let question = catalog.question(id: record.questionId)
        let payload = question?.payload
        let finalClass = record.classification ?? .notEvaluated
        let firstClass = record.firstClassification ?? finalClass
        let practiceReason: String?
        if record.formal {
            practiceReason = nil
        } else if record.sessionKind == SessionKind.practice.rawValue {
            practiceReason = "本次是练习，不计入正式检查"
        } else {
            practiceReason = "这道题已有正式检查记录，本次记为复练"
        }
        return AttemptReceipt(
            attemptId: record.attemptId, classification: finalClass, firstClassification: firstClass,
            effectiveClassification: record.effectiveClassification, isFormal: record.formal, practiceOnlyReason: practiceReason,
            feedbackTitle: stored?.headline ?? "", feedbackBody: stored?.body ?? "", tag: stored?.tag,
            points: stored?.points ?? [], modelAnswer: payload?.modelAnswer,
            explanation: payload?.explanationZh,
            audioText: payload?.audioText, audioZh: payload?.audioZh,
            pointSummary: stored?.pointSummary, alreadyExisted: alreadyExisted
        )
    }

    public func activeEvaluation(attemptId: String) -> StoredEvaluation? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT points_json FROM evaluation WHERE attempt_id = ? AND status = 'active' ORDER BY id DESC LIMIT 1", arguments: [attemptId]) else { return nil }
            let json: String = row["points_json"] ?? ""
            return JSONCoding.decode(StoredEvaluation.self, fromString: json)
        }
    }

    // MARK: - Recompute mastery & review

    public func recomputeTarget(knowledgePoint kp: KnowledgePointInfo, now: Date = Date()) {
        try? userDB.queue.write { db in
            try recomputeTarget(ReviewScheduler.targetKey(for: kp), knowledgePointId: kp.id, in: db, now: now)
        }
    }

    private func recomputeTarget(_ key: TargetKey, knowledgePointId: String, in db: Database, now: Date) throws {
        let rows = try Row.fetchAll(db, sql: """
            SELECT * FROM learning_record
            WHERE knowledge_point_id = ? AND ability = ? AND difficulty = ?
              AND formal = 1 AND disputed = 0 AND submitted_at IS NOT NULL
            ORDER BY local_day, submitted_at, id
            """, arguments: [knowledgePointId, key.ability, key.difficulty])
        let evidence = rows.compactMap { row -> EvidencePoint? in
            guard let cls = optStr(row, "classification").flatMap(Classification.init(rawValue:)) else { return nil }
            return EvidencePoint(classification: cls, day: str(row, "local_day"), scenario: str(row, "source_family"), attemptId: str(row, "attempt_id"))
        }
        let computed = ReviewScheduler.compute(evidence: evidence)
        let nowTS = now.timeIntervalSince1970
        if computed.level == .unseen {
            try db.execute(sql: "DELETE FROM knowledge_mastery WHERE target_kind = ? AND target_id = ? AND ability = ? AND difficulty = ?", arguments: [key.targetKind, key.targetId, key.ability, key.difficulty])
            try db.execute(sql: "DELETE FROM review_task WHERE target_kind = ? AND target_id = ? AND ability = ? AND difficulty = ? AND origin = 'auto' AND state IN ('active','suspended')", arguments: [key.targetKind, key.targetId, key.ability, key.difficulty])
            return
        }
        try db.execute(sql: """
            INSERT INTO knowledge_mastery(target_kind, target_id, ability, difficulty, level, interval_days, independent_count, assisted_count, retry_count, not_evaluated_count, last_effective_day, last_advanced_day, independent_days_json, independent_scenarios_json, last_scenario, updated_at)
            VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
            ON CONFLICT(target_kind, target_id, ability, difficulty) DO UPDATE SET
                level = excluded.level, interval_days = excluded.interval_days, independent_count = excluded.independent_count,
                assisted_count = excluded.assisted_count, retry_count = excluded.retry_count, not_evaluated_count = excluded.not_evaluated_count,
                last_effective_day = excluded.last_effective_day, last_advanced_day = excluded.last_advanced_day,
                independent_days_json = excluded.independent_days_json, independent_scenarios_json = excluded.independent_scenarios_json,
                last_scenario = excluded.last_scenario, updated_at = excluded.updated_at
            """, arguments: [key.targetKind, key.targetId, key.ability, key.difficulty, computed.level.rawValue, computed.intervalDays, computed.independentCount, computed.assistedCount, computed.retryCount, computed.notEvaluatedCount, computed.lastEffectiveDay, computed.lastAdvancedDay, JSONCoding.encodeString(computed.independentDays), JSONCoding.encodeString(computed.independentScenarios), computed.lastScenario, nowTS])
        guard let due = computed.dueDay, let effective = evidence.last(where: { $0.classification != .notEvaluated }) else { return }
        let lessonID = rows.last { str($0, "attempt_id") == effective.attemptId }.map { str($0, "lesson_id") }
        if let id = try Int64.fetchOne(db, sql: "SELECT id FROM review_task WHERE target_kind = ? AND target_id = ? AND ability = ? AND difficulty = ? AND state IN ('active','suspended')", arguments: [key.targetKind, key.targetId, key.ability, key.difficulty]) {
            try db.execute(sql: "UPDATE review_task SET due_day = ?, interval_days = ?, state = 'active', reason = ?, knowledge_point_id = ?, lesson_id = ?, source_attempt_id = ?, updated_at = ? WHERE id = ?", arguments: [due, computed.intervalDays, computed.reason, knowledgePointId, lessonID, effective.attemptId, nowTS, id])
        } else {
            try db.execute(sql: """
                INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, knowledge_point_id, lesson_id, source_attempt_id, created_at, updated_at)
                VALUES (?,?,?,?,?,?, 'active', 'auto', ?, ?, ?, ?, ?, ?)
                """, arguments: [key.targetKind, key.targetId, key.ability, key.difficulty, due, computed.intervalDays, computed.reason, knowledgePointId, lessonID, effective.attemptId, nowTS, nowTS])
        }
    }

    // MARK: - Dispute & delete

    public func dispute(attemptId: String, reason: String, catalog: ContentCatalog, now: Date = Date()) throws {
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM learning_record WHERE attempt_id = ?", arguments: [attemptId]) else {
                throw LearningError.attemptNotFound(attemptId)
            }
            let record = record(from: row)
            guard !record.disputed else { return }
            guard record.formal, record.submittedAt != nil, record.effectiveClassification != .notEvaluated else {
                throw LearningError.noFormalEvidence
            }
            try db.execute(sql: "UPDATE learning_record SET disputed = 1 WHERE attempt_id = ?", arguments: [attemptId])
            try db.execute(sql: "INSERT INTO dispute(attempt_id, reason, status, created_at) VALUES (?,?, 'open', ?)", arguments: [attemptId, reason, now.timeIntervalSince1970])
            try recomputeAfterEvidenceChange(record, catalog: catalog, in: db, now: now)
        }
    }

    public func deleteRecord(attemptId: String, catalog: ContentCatalog, now: Date = Date()) throws {
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM learning_record WHERE attempt_id = ? AND submitted_at IS NOT NULL", arguments: [attemptId]) else {
                throw LearningError.attemptNotFound(attemptId)
            }
            let record = record(from: row)
            try db.execute(sql: "DELETE FROM assistance_event WHERE attempt_id = ?", arguments: [attemptId])
            try db.execute(sql: "DELETE FROM evaluation WHERE attempt_id = ?", arguments: [attemptId])
            try db.execute(sql: "DELETE FROM record_revision WHERE attempt_id = ?", arguments: [attemptId])
            try db.execute(sql: "DELETE FROM dispute WHERE attempt_id = ?", arguments: [attemptId])
            try db.execute(sql: "DELETE FROM eos2_attempt_link WHERE namespace = ? AND attempt_id = ?", arguments: [V2Planner.namespace, attemptId])
            try db.execute(sql: """
                UPDATE eos2_step SET status = 'deferred', attempt_ns = NULL, attempt_id = NULL, updated_at = ?
                WHERE attempt_ns = ? AND attempt_id = ?
                """, arguments: [now.timeIntervalSince1970, V2Planner.namespace, attemptId])
            try db.execute(sql: "DELETE FROM learning_record WHERE attempt_id = ?", arguments: [attemptId])
            if record.formal { try recomputeAfterEvidenceChange(record, catalog: catalog, in: db, now: now) }
        }
    }

    private func recomputeAfterEvidenceChange(_ record: AttemptRecord, catalog: ContentCatalog, in db: Database, now: Date) throws {
        let key: TargetKey?
        if let kp = catalog.knowledgePoint(id: record.knowledgePointId) {
            let current = ReviewScheduler.targetKey(for: kp)
            key = TargetKey(targetKind: current.targetKind, targetId: current.targetId, ability: record.ability.rawValue, difficulty: record.difficulty)
        } else if let row = try Row.fetchOne(db, sql: """
            SELECT target_kind, target_id FROM review_task
            WHERE knowledge_point_id = ? AND ability = ? AND difficulty = ? AND origin = 'auto'
            ORDER BY updated_at DESC, id DESC LIMIT 1
            """, arguments: [record.knowledgePointId, record.ability.rawValue, record.difficulty]) {
            key = TargetKey(targetKind: row["target_kind"], targetId: row["target_id"], ability: record.ability.rawValue, difficulty: record.difficulty)
        } else {
            key = nil
        }
        if let key { try recomputeTarget(key, knowledgePointId: record.knowledgePointId, in: db, now: now) }
        try db.execute(sql: "UPDATE eos2_plan SET rules_version = 'evidence-changed' WHERE day_key = ? AND status = 'active'", arguments: [DayClock.dayKey(for: now)])
    }

    // MARK: - Mastery & review queries

    private static let masterySelectSQL = """
        SELECT m.*, r.due_day AS review_due_day, r.reason AS review_reason
        FROM knowledge_mastery m
        LEFT JOIN review_task r ON r.target_kind = m.target_kind AND r.target_id = m.target_id AND r.ability = m.ability AND r.difficulty = m.difficulty AND r.state IN ('active','suspended')
        """

    public func masteryRow(targetKind: String, targetId: String, ability: String, difficulty: String = "basic") -> MasteryRow? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: Self.masterySelectSQL + " WHERE m.target_kind = ? AND m.target_id = ? AND m.ability = ? AND m.difficulty = ?", arguments: [targetKind, targetId, ability, difficulty]) else { return nil }
            return self.mastery(from: row)
        }
    }

    public func masteryRow(knowledgePointId: String, ability: Ability, difficulty: String = "basic") -> MasteryRow? {
        masteryRow(targetKind: "intent", targetId: knowledgePointId, ability: ability.rawValue, difficulty: difficulty)
    }

    private func mastery(from row: Row) -> MasteryRow {
        let level = MasteryLevel(rawValue: str(row, "level")) ?? .unseen
        let due: String? = optStr(row, "review_due_day")
        let reason: String = optStr(row, "review_reason") ?? ""
        return MasteryRow(
            targetKind: str(row, "target_kind"), targetId: str(row, "target_id"), ability: str(row, "ability"), difficulty: str(row, "difficulty"),
            level: level, intervalDays: int(row, "interval_days"), independentCount: int(row, "independent_count"), assistedCount: int(row, "assisted_count"),
            retryCount: int(row, "retry_count"), notEvaluatedCount: int(row, "not_evaluated_count"), lastEffectiveDay: optStr(row, "last_effective_day"),
            dueDay: due, reason: reason, lastScenario: optStr(row, "last_scenario")
        )
    }

    public func allMasteryRows() -> [MasteryRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: Self.masterySelectSQL + " ORDER BY m.updated_at DESC").map { self.mastery(from: $0) }
        }) ?? []
    }

    public func masteryForWord(wordId: String) -> [Ability: MasteryRow] {
        var result: [Ability: MasteryRow] = [:]
        let rows = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: Self.masterySelectSQL + " WHERE m.target_kind = 'word' AND m.target_id = ?", arguments: [wordId])
        }) ?? []
        for row in rows {
            if let ability = Ability(rawValue: str(row, "ability")) {
                result[ability] = mastery(from: row)
            }
        }
        return result
    }

    private func reviewTask(from row: Row) -> ReviewTaskRow {
        let id: Int64 = row["id"] ?? 0
        return ReviewTaskRow(
            id: id, targetKind: str(row, "target_kind"), targetId: str(row, "target_id"), ability: str(row, "ability"), difficulty: str(row, "difficulty"),
            dueDay: str(row, "due_day"), intervalDays: int(row, "interval_days"), state: ReviewState(rawValue: str(row, "state")) ?? .active,
            origin: ReviewOrigin(rawValue: str(row, "origin")) ?? .auto, reason: str(row, "reason"), knowledgePointId: optStr(row, "knowledge_point_id"),
            lessonId: optStr(row, "lesson_id"), questionHint: optStr(row, "question_hint"), sourceAttemptId: optStr(row, "source_attempt_id")
        )
    }

    public func activeReviewTasks() -> [ReviewTaskRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM review_task WHERE state = 'active' ORDER BY due_day, id").map { self.reviewTask(from: $0) }
        }) ?? []
    }

    public func reviewTask(id: Int64) -> ReviewTaskRow? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM review_task WHERE id = ?", arguments: [id]) else { return nil }
            return self.reviewTask(from: row)
        }
    }

    public func markReviewDone(id: Int64, now: Date = Date()) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE review_task SET state = 'done', completed_at = ?, updated_at = ? WHERE id = ?", arguments: [now.timeIntervalSince1970, now.timeIntervalSince1970, id])
        }
    }

    public func addManualWordReview(wordId: String, title: String, now: Date = Date()) -> Int64? {
        let day = DayClock.dayKey(for: now)
        var taskID: Int64?
        try? userDB.queue.write { db in
            if let existing = try Row.fetchOne(db, sql: "SELECT id FROM review_task WHERE target_kind = 'word' AND target_id = ? AND ability = 'reading' AND difficulty = 'basic' AND state IN ('active','suspended')", arguments: [wordId]) {
                let id: Int64 = existing["id"]
                taskID = id
                return
            }
            try db.execute(sql: "INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, question_hint, created_at, updated_at) VALUES ('word', ?, 'reading', 'basic', ?, 0, 'active', 'manual', '已加入复习：在「记单词」里看词回忆释义并完成练习', ?, ?, ?)", arguments: [wordId, day, title, now.timeIntervalSince1970, now.timeIntervalSince1970])
            taskID = db.lastInsertedRowID
        }
        return taskID
    }

    public func removeReviewTask(id: Int64) {
        try? userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM review_task WHERE id = ? AND (origin IN ('manual','favorite') OR target_kind IN ('word','word_meaning'))", arguments: [id])
        }
    }

    // MARK: - Breakpoint

    public func loadBreakpoint() -> Breakpoint? {
        guard let raw = userDB.preference("breakpoint"), let bp = JSONCoding.decode(Breakpoint.self, fromString: raw) else { return nil }
        if let rec = attempt(attemptId: bp.attemptId), rec.submittedAt != nil { return nil }
        return bp
    }

    public func saveBreakpoint(_ bp: Breakpoint) {
        userDB.setPreference("breakpoint", JSONCoding.encodeString(bp))
    }

    public func clearBreakpoint() {
        userDB.removePreference("breakpoint")
    }

    // MARK: - Favorites / notes / pending lookups

    public func toggleFavorite(kind: String, refId: String, title: String, subtitle: String, sourceLesson: String?, now: Date = Date()) -> Bool {
        var added = false
        try? userDB.queue.write { db in
            if let existing = try Int64.fetchOne(db, sql: "SELECT id FROM favorite WHERE kind = ? AND ref_id = ?", arguments: [kind, refId]) {
                try db.execute(sql: "DELETE FROM favorite WHERE id = ?", arguments: [existing])
                added = false
            } else {
                try db.execute(sql: "INSERT INTO favorite(kind, ref_id, title, subtitle, source_lesson, created_at) VALUES (?,?,?,?,?,?)", arguments: [kind, refId, title, subtitle, sourceLesson, now.timeIntervalSince1970])
                added = true
            }
        }
        return added
    }

    public func isFavorite(kind: String, refId: String) -> Bool {
        ((try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM favorite WHERE kind = ? AND ref_id = ?", arguments: [kind, refId]) ?? 0
        }) ?? 0) > 0
    }

    public func favorites() -> [FavoriteRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM favorite ORDER BY created_at DESC").map { row in
                let id: Int64 = row["id"]
                let created: Double = row["created_at"]
                return FavoriteRow(id: id, kind: self.str(row, "kind"), refId: self.str(row, "ref_id"), title: self.str(row, "title"), subtitle: self.str(row, "subtitle"), sourceLesson: self.optStr(row, "source_lesson"), createdAt: created)
            }
        }) ?? []
    }

    public func pendingLookups() -> [PendingLookupRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM pending_lookup ORDER BY created_at DESC").map { row in
                let id: Int64 = row["id"]
                let created: Double = row["created_at"]
                return PendingLookupRow(id: id, query: self.str(row, "query"), createdAt: created, resolved: self.int(row, "resolved") != 0)
            }
        }) ?? []
    }

    public func addPendingLookup(_ query: String, now: Date = Date()) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        var added = false
        try? userDB.queue.write { db in
            let existing = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM pending_lookup WHERE query = ?", arguments: [trimmed]) ?? 0
            if existing == 0 {
                try db.execute(sql: "INSERT INTO pending_lookup(query, created_at, resolved) VALUES (?,?,0)", arguments: [trimmed, now.timeIntervalSince1970])
                added = true
            }
        }
        return added
    }

    public func removePendingLookup(id: Int64) {
        try? userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM pending_lookup WHERE id = ?", arguments: [id])
        }
    }

    public func noteBody(refKind: String, refId: String) -> String {
        (try? userDB.queue.read { db in
            try String.fetchOne(db, sql: "SELECT body FROM note WHERE ref_kind = ? AND ref_id = ? ORDER BY id DESC LIMIT 1", arguments: [refKind, refId])
        }) ?? ""
    }

    public func saveNote(refKind: String, refId: String, body: String, now: Date = Date()) {
        try? userDB.queue.write { db in
            if let existing = try Int64.fetchOne(db, sql: "SELECT id FROM note WHERE ref_kind = ? AND ref_id = ? ORDER BY id DESC LIMIT 1", arguments: [refKind, refId]) {
                try db.execute(sql: "UPDATE note SET body = ?, updated_at = ? WHERE id = ?", arguments: [body, now.timeIntervalSince1970, existing])
            } else {
                try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES (?,?,?,?,?)", arguments: [refKind, refId, body, now.timeIntervalSince1970, now.timeIntervalSince1970])
            }
        }
    }

    // MARK: - Records queries

    public func formalRecords(fromDay: String? = nil, toDay: String? = nil) -> [AttemptRecord] {
        (try? userDB.queue.read { db in
            var sql = "SELECT * FROM learning_record WHERE formal = 1 AND submitted_at IS NOT NULL"
            var args: [DatabaseValueConvertible] = []
            if let fromDay { sql += " AND local_day >= ?"; args.append(fromDay) }
            if let toDay { sql += " AND local_day <= ?"; args.append(toDay) }
            sql += " ORDER BY submitted_at, id"
            return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(args)).map { self.record(from: $0) }
        }) ?? []
    }

    private static let submittedSQL = " WHERE submitted_at IS NOT NULL"
    private static let mistakesSQL = " AND disputed = 0 AND classification = 'retry'"

    public func allRecords(limit: Int = 200, mistakesOnly: Bool = false) -> [AttemptRecord] {
        let whereClause = Self.submittedSQL + (mistakesOnly ? Self.mistakesSQL : "")
        return (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM learning_record" + whereClause + " ORDER BY submitted_at DESC, id DESC LIMIT ?", arguments: [limit]).map { self.record(from: $0) }
        }) ?? []
    }

    public func submittedCount(mistakesOnly: Bool = false) -> Int {
        let whereClause = Self.submittedSQL + (mistakesOnly ? Self.mistakesSQL : "")
        return (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM learning_record" + whereClause) ?? 0
        }) ?? 0
    }

    // MARK: - Today plan / review queue

    private func estimatedMinutes(for kind: QuestionKind) -> Int {
        switch kind {
        case .listeningChoice: return 5
        case .speakingResponse: return 10
        case .readingChoice: return 5
        case .writingPrompt: return 5
        }
    }

    private func route(for question: QuestionInfo) -> PracticeRoute {
        switch question.kind {
        case .listeningChoice: return .listening(lessonId: question.lessonId, questionId: question.id)
        case .speakingResponse: return .classroom(lessonId: question.lessonId, questionId: question.id)
        case .readingChoice: return .reading(lessonId: question.lessonId, questionId: question.id)
        case .writingPrompt: return .writing(lessonId: question.lessonId, questionId: question.id)
        }
    }

    private func questionAllowed(_ question: QuestionInfo, cannotSpeak: Bool, cannotListen: Bool, catalog: ContentCatalog) -> Bool {
        switch question.kind {
        case .speakingResponse:
            if cannotSpeak { return false }
            if let audioId = question.payload.audioId, catalog.mediaFileURL(id: audioId) == nil { return false }
            return true
        case .listeningChoice:
            if cannotListen { return false }
            guard let audioId = question.payload.audioId, catalog.mediaFileURL(id: audioId) != nil else { return false }
            return true
        case .writingPrompt:
            return true
        case .readingChoice:
            return true
        }
    }

    private func kindOrder(_ kind: QuestionKind) -> Int {
        switch kind {
        case .listeningChoice: return 0
        case .speakingResponse: return 1
        case .writingPrompt: return 2
        case .readingChoice: return 3
        }
    }

    /// 课内顺序：先首次听力（第 1 题）→ 口头回应 → 写作 → 阅读 → 其余听力变体。
    private func lessonOrderKey(_ q: QuestionInfo, comprehensive: Bool) -> (Int, Int) {
        switch q.kind {
        case .listeningChoice:
            return q.seq <= 1 ? (0, q.seq) : (4, q.seq)
        case .speakingResponse:
            return (1, q.seq)
        case .writingPrompt:
            return (comprehensive ? 3 : 2, q.seq)
        case .readingChoice:
            return (comprehensive ? 2 : 3, q.seq)
        }
    }

    /// 综合任务先读消息再写回复，课程页和今日推荐共用同一个顺序。
    public func orderedQuestions(lessonId: String, catalog: ContentCatalog) -> [QuestionInfo] {
        let comprehensive = catalog.lesson(id: lessonId)?.isComprehensive ?? false
        return catalog.questions(lessonId: lessonId).sorted { a, b in
            let ka = lessonOrderKey(a, comprehensive: comprehensive)
            let kb = lessonOrderKey(b, comprehensive: comprehensive)
            if ka.0 != kb.0 { return ka.0 < kb.0 }
            if ka.1 != kb.1 { return ka.1 < kb.1 }
            return a.id < b.id
        }
    }

    public func remainingQuestions(lessonId: String, catalog: ContentCatalog) -> [QuestionInfo] {
        orderedQuestions(lessonId: lessonId, catalog: catalog).filter { !hasPriorFormal(questionId: $0.id) }
    }

    /// 当前正在学的课时：按主题与课时顺序，找到第一个还有未正式完成题目的已安装课时。
    public func currentLesson(catalog: ContentCatalog) -> (lesson: LessonInfo, course: CourseInfo)? {
        for course in catalog.courseList() where course.installed {
            for lesson in course.lessons where lesson.installed {
                if !remainingQuestions(lessonId: lesson.id, catalog: catalog).isEmpty {
                    return (lesson, course)
                }
            }
        }
        return nil
    }

    private func makeLessonTask(lesson: LessonInfo, question: QuestionInfo, catalog: ContentCatalog, sessionKind: SessionKind) -> NextTask {
        let code = lesson.isComprehensive ? "\(lesson.id) / 综合任务" : "\(lesson.id) / \(lesson.title)"
        let title: String
        if !question.stem.isEmpty {
            title = question.stem
        } else if question.payload.promptZh?.isEmpty == false {
            title = question.payload.promptZh ?? lesson.title
        } else {
            title = lesson.goal
        }
        var subtitle = question.payload.promptZh ?? lesson.goal
        if question.kind == .writingPrompt { subtitle = question.payload.taskZh ?? subtitle }
        let reasonByKind: String
        switch question.kind {
        case .listeningChoice:
            reasonByKind = lesson.nextHint.isEmpty ? "先试一次只听，不用先看原文。" : lesson.nextHint
        case .speakingResponse:
            reasonByKind = "先自己答一句，再听老师的建议。"
        case .writingPrompt:
            reasonByKind = "先按自己的理解写一稿，本机批改会先核对事实与承诺。"
        case .readingChoice:
            reasonByKind = "先读原文再作答，查词和译文都会记为提示。"
        }
        let reason = reasonByKind
        return NextTask(
            id: "lesson:\(question.id)", kind: lesson.isComprehensive ? "comprehensive" : "lesson", title: title, subtitle: subtitle, reason: reason,
            minutes: estimatedMinutes(for: question.kind), lessonId: lesson.id, questionId: question.id, ability: question.ability,
            route: route(for: question), codeLabel: code, isReview: false, isPracticeRefresher: false, reviewTaskId: nil, sessionKind: sessionKind
        )
    }

    /// 课程与词汇共享的自动复习预算：min(当日剩余, 本次可用, 每日自动复习上限 − 已完成自动复习)。
    public struct DailyReviewBudget: Equatable, Sendable {
        public var dayBudgetMinutes: Int
        public var todaySeconds: Int
        public var dayRemainingMinutes: Int
        public var sessionMinutes: Int
        public var autoReviewCapMinutes: Int
        public var autoReviewCompletedMinutes: Int
        public var autoReviewRemainingMinutes: Int
        public var availableForAutoReviewMinutes: Int
        public var vocabularyAutoReviewCompleted: Int
        public var courseAutoReviewCompleted: Int
    }

    public func dailyReviewBudget(now: Date = Date(), availableMinutes: Int? = nil) -> DailyReviewBudget {
        let today = DayClock.dayKey(for: now)
        let dayBudget = max(5, userDB.intPreference("day_budget_minutes", default: 60))
        let todaySeconds = userDB.effectiveSeconds(day: today)
        let sessionMinutes = max(0, availableMinutes ?? userDB.intPreference("session_minutes", default: 5))
        let cap = min(15, dayBudget / 2)
        let counts: (course: Int, vocab: Int) = (try? userDB.queue.read { db -> (Int, Int) in
            let course = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM learning_record WHERE formal = 1 AND session_kind = 'review' AND local_day = ? AND submitted_at IS NOT NULL", arguments: [today]) ?? 0
            let vocab = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM vocabulary_attempt WHERE submitted_at IS NOT NULL AND local_day = ? AND review_auto = 1", arguments: [today]) ?? 0
            return (course, vocab)
        }) ?? (0, 0)
        let completedMinutes = (counts.course + counts.vocab) * 3
        let capRemaining = max(0, cap - completedMinutes)
        let dayRemaining = max(0, dayBudget - todaySeconds / 60)
        let available = min(dayRemaining, sessionMinutes, capRemaining)
        return DailyReviewBudget(
            dayBudgetMinutes: dayBudget, todaySeconds: todaySeconds, dayRemainingMinutes: dayRemaining,
            sessionMinutes: sessionMinutes, autoReviewCapMinutes: cap, autoReviewCompletedMinutes: completedMinutes,
            autoReviewRemainingMinutes: capRemaining, availableForAutoReviewMinutes: available,
            vocabularyAutoReviewCompleted: counts.vocab, courseAutoReviewCompleted: counts.course
        )
    }

    public func todayPlan(catalog: ContentCatalog, availableMinutes: Int, cannotSpeak: Bool, cannotListen: Bool, now: Date = Date()) -> TodayPlan {
        let today = DayClock.dayKey(for: now)
        let dayBudget = userDB.intPreference("day_budget_minutes", default: 60)
        let todaySeconds = userDB.effectiveSeconds(day: today)
        let allTasks = activeReviewTasks()
        let dueTasks = allTasks.filter { $0.dueDay <= today }
        let budget = dailyReviewBudget(now: now, availableMinutes: availableMinutes)
        let availableForReview = budget.availableForAutoReviewMinutes

        var hero: NextTask?
        var upcoming: [NextTask] = []

        // 1) 可继续的断点
        if let bp = loadBreakpoint(), let q = catalog.question(id: bp.questionId) {
            if questionAllowed(q, cannotSpeak: cannotSpeak, cannotListen: cannotListen, catalog: catalog) {
                if let lesson = catalog.lesson(id: q.lessonId) {
                    var task = makeLessonTask(lesson: lesson, question: q, catalog: catalog, sessionKind: SessionKind(rawValue: bp.sessionKind) ?? .check)
                    task.id = "continue:\(bp.attemptId)"
                    task.kind = "continue"
                    task.title = "继续上次：\(task.title)"
                    task.reason = "上次停在这一题，已保留草稿和已用提示。"
                    task.isReview = (bp.sessionKind == SessionKind.review.rawValue)
                    task.reviewTaskId = bp.reviewTaskId
                    hero = task
                }
            }
        }

        // 2) 到期复习（受每日复习上限与本次可用时长约束）
        let currentLessonPair = currentLesson(catalog: catalog)
        if hero == nil && availableForReview >= 3 {
            let sortedDue = dueTasks.filter { $0.targetKind != "word" && $0.targetKind != "word_meaning" }.sorted { a, b in
                if a.dueDay != b.dueDay { return a.dueDay < b.dueDay }
                let la = a.lessonId ?? "", lb = b.lessonId ?? ""
                return la < lb
            }
            for task in sortedDue {
                if let item = resolveReviewTask(task, today: today, catalog: catalog, cannotSpeak: cannotSpeak, cannotListen: cannotListen) {
                    hero = item
                    break
                }
            }
        }

        // 3) 当前课时的新任务
        if let currentLessonPair {
            let remaining = remainingQuestions(lessonId: currentLessonPair.lesson.id, catalog: catalog)
                .filter { questionAllowed($0, cannotSpeak: cannotSpeak, cannotListen: cannotListen, catalog: catalog) }
            if hero == nil {
                if let first = remaining.first {
                    hero = makeLessonTask(lesson: currentLessonPair.lesson, question: first, catalog: catalog, sessionKind: .check)
                }
            }
            let excluding = hero?.questionId
            let rest = remaining.filter { $0.id != excluding }.prefix(2)
            for q in rest {
                upcoming.append(makeLessonTask(lesson: currentLessonPair.lesson, question: q, catalog: catalog, sessionKind: .check))
            }
        }

        // 若当前课时因条件受限没有可执行任务，尝试下一个课时
        if hero == nil {
            for course in catalog.courseList() where course.installed {
                for lesson in course.lessons where lesson.installed {
                    let remaining = remainingQuestions(lessonId: lesson.id, catalog: catalog)
                        .filter { questionAllowed($0, cannotSpeak: cannotSpeak, cannotListen: cannotListen, catalog: catalog) }
                    if let first = remaining.first {
                        hero = makeLessonTask(lesson: lesson, question: first, catalog: catalog, sessionKind: .check)
                        for q in remaining.filter({ $0.id != first.id }).prefix(2) {
                            upcoming.append(makeLessonTask(lesson: lesson, question: q, catalog: catalog, sessionKind: .check))
                        }
                        break
                    }
                }
                if hero != nil { break }
            }
        }

        let wordOverview = WordbookService(userDB: userDB).overview(catalog: catalog, now: now)
        return TodayPlan(
            hero: hero, upcoming: upcoming,
            currentLessonId: currentLessonPair?.lesson.id, currentLessonTitle: currentLessonPair?.lesson.title,
            dueReviewCount: dueTasks.count, dueReviewMinutes: dueTasks.count * 3,
            todaySeconds: todaySeconds, dayBudgetMinutes: dayBudget,
            dueWordCount: wordOverview.dueCount, newWordCount: wordOverview.newCards.count
        )
    }

    /// 为一个到期复习任务找到同知识点、同能力的新材料（优先未用过的同源族以外的题）。
    public func resolveReviewTask(_ task: ReviewTaskRow, today: String, catalog: ContentCatalog, cannotSpeak: Bool = false, cannotListen: Bool = false) -> NextTask? {
        guard task.targetKind != "word", task.targetKind != "word_meaning" else { return nil }
        guard let kpId = task.knowledgePointId, let kp = catalog.knowledgePoint(id: kpId) else { return nil }
        let ability = Ability(rawValue: task.ability) ?? kp.ability
        let all = catalog.questions(lessonId: kp.lessonId).filter { $0.knowledgePointId == kpId && $0.ability == ability }
        let allowed = all.filter { questionAllowed($0, cannotSpeak: cannotSpeak, cannotListen: cannotListen, catalog: catalog) }
        let unused = allowed.filter { !hasPriorFormal(questionId: $0.id) }
        let lastScenario = masteryRow(targetKind: ReviewScheduler.targetKey(for: kp).targetKind, targetId: ReviewScheduler.targetKey(for: kp).targetId, ability: task.ability, difficulty: task.difficulty)?.lastScenario
        let sortedUnused = unused.sorted { a, b in
            let aDiff = a.sourceFamily == lastScenario ? 1 : 0
            let bDiff = b.sourceFamily == lastScenario ? 1 : 0
            if aDiff != bDiff { return aDiff < bDiff }
            return (a.seq, a.id) < (b.seq, b.id)
        }
        guard let lesson = catalog.lesson(id: kp.lessonId) else { return nil }
        if let q = sortedUnused.first {
            var t = makeLessonTask(lesson: lesson, question: q, catalog: catalog, sessionKind: .review)
            t.id = "review:\(task.id):\(q.id)"
            t.kind = "review"
            t.isReview = true
            t.reviewTaskId = task.id
            t.title = "复习：\(q.stem.isEmpty ? lesson.title : q.stem)"
            t.reason = task.reason.isEmpty ? "到期复查：换一条新材料，先看能否独立完成。" : task.reason
            t.codeLabel = "\(lesson.id) / \(lesson.title) · 复习"
            return t
        }
        // 新材料用尽：只做复练，不产生新的独立证据
        if let q = allowed.first {
            var t = makeLessonTask(lesson: lesson, question: q, catalog: catalog, sessionKind: .practice)
            t.id = "refresher:\(task.id):\(q.id)"
            t.kind = "refresher"
            t.isReview = true
            t.isPracticeRefresher = true
            t.reviewTaskId = task.id
            t.title = "复练：\(q.stem.isEmpty ? lesson.title : q.stem)"
            t.reason = "这个目标的新材料已用完，本次只做复练，不增加独立通过次数。"
            t.codeLabel = "\(lesson.id) / \(lesson.title) · 复练"
            return t
        }
        return nil
    }

    /// 为某个能力找一个接下来可练的任务（优先当前课时，其次任意未完成的同类题）。
    public func suggestedTask(for ability: Ability, catalog: ContentCatalog) -> NextTask? {
        let kinds: [QuestionKind]
        switch ability {
        case .speaking: kinds = [.speakingResponse]
        case .listening: kinds = [.listeningChoice]
        case .reading: kinds = [.readingChoice]
        case .writing: kinds = [.writingPrompt]
        default: kinds = []
        }
        guard !kinds.isEmpty else { return nil }
        let courses = catalog.courseList().filter { $0.installed }
        var ordered: [(LessonInfo, [QuestionInfo])] = []
        for course in courses {
            for lesson in course.lessons where lesson.installed {
                let remaining = remainingQuestions(lessonId: lesson.id, catalog: catalog).filter { kinds.contains($0.kind) && questionAllowed($0, cannotSpeak: false, cannotListen: false, catalog: catalog) }
                if !remaining.isEmpty { ordered.append((lesson, remaining)) }
            }
        }
        // 优先当前正在学的课时
        if let current = currentLesson(catalog: catalog) {
            if let pair = ordered.first(where: { $0.0.id == current.lesson.id }), let q = pair.1.first {
                return makeLessonTask(lesson: pair.0, question: q, catalog: catalog, sessionKind: .check)
            }
        }
        if let pair = ordered.first, let q = pair.1.first {
            return makeLessonTask(lesson: pair.0, question: q, catalog: catalog, sessionKind: .check)
        }
        // 没有未完成的新题时，看是否有同能力的到期复习
        let today = DayClock.dayKey()
        if let task = activeReviewTasks().first(where: { $0.ability == ability.rawValue && $0.dueDay <= today }) {
            return resolveReviewTask(task, today: today, catalog: catalog)
        }
        return nil
    }

    public func reviewQueue(catalog: ContentCatalog, now: Date = Date()) -> [ReviewQueueItem] {
        let today = DayClock.dayKey(for: now)
        let tasks = activeReviewTasks()
        return tasks.map { task in
            let due = task.dueDay <= today
            let ability = Ability(rawValue: task.ability) ?? .listening
            if task.targetKind == "word" {
                let wordTitle = task.questionHint ?? task.targetId
                return ReviewQueueItem(id: task.id, task: task, title: "单词复习：\(wordTitle)", subtitle: task.reason.isEmpty ? "在「记单词」里完成复习" : task.reason, abilityLabel: ability.masteryLabel, isDue: due, isWordTask: true, nextQuestion: nil, isPracticeRefresher: false)
            }
            if task.targetKind == "word_meaning" {
                let title = task.questionHint ?? task.targetId
                return ReviewQueueItem(id: task.id, task: task, title: "单词复习：\(title)", subtitle: task.reason.isEmpty ? "在「单词学习」里完成复习" : task.reason, abilityLabel: ability.masteryLabel, isDue: due, isWordTask: true, nextQuestion: nil, isPracticeRefresher: false)
            }
            let kpTitle = task.knowledgePointId.flatMap { catalog.knowledgePoint(id: $0)?.title } ?? task.targetId
            let resolved = resolveReviewTask(task, today: today, catalog: catalog)
            return ReviewQueueItem(id: task.id, task: task, title: kpTitle, subtitle: task.reason.isEmpty ? "换一条新材料复查" : task.reason, abilityLabel: "\(ability.masteryLabel) · \(task.dueDay == today ? "今天到期" : (due ? "已逾期" : DayClock.weekdayLabel(forDayKey: task.dueDay)))", isDue: due, isWordTask: false, nextQuestion: resolved?.questionId.flatMap { catalog.question(id: $0) }, isPracticeRefresher: resolved?.isPracticeRefresher ?? false)
        }.sorted { a, b in
            if a.isDue != b.isDue { return a.isDue }
            return a.task.dueDay < b.task.dueDay
        }
    }
}
