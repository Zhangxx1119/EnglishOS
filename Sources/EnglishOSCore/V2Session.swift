import Foundation
import GRDB

public enum V2SessionError: Error, LocalizedError {
    case attemptNotFound(String)
    case questionMissing(String)
    case audioNotHeard
    case policyViolation(String)
    case helpNotPersisted(HelpKind)

    public var errorDescription: String? {
        switch self {
        case .attemptNotFound(let id): return "找不到作答 \(id)"
        case .questionMissing(let id): return "题目 \(id) 在已安装课包中不存在"
        case .audioNotHeard: return "请先听完音频，或改用提示做辅助练习"
        case .policyViolation(let detail): return detail
        case .helpNotPersisted(let kind): return "\(kind.displayName)未能记录，本次不显示答案"
        }
    }
}

/// 断点草稿。正文由原有断点机制持有，这里只做结构化读写。
public struct V2Draft: Codable, Equatable, Sendable {
    public var selected: [Int]
    public var text: String
    public var playCount: Int
    public var hintLevel: Int
    public var subtitleMode: String
    public var assembly: [Int]
    public var audioHeard: Bool

    public init(selected: [Int] = [], text: String = "", playCount: Int = 0, hintLevel: Int = 0, subtitleMode: String = "off", assembly: [Int] = [], audioHeard: Bool = false) {
        self.selected = selected; self.text = text; self.playCount = playCount
        self.hintLevel = hintLevel; self.subtitleMode = subtitleMode
        self.assembly = assembly; self.audioHeard = audioHeard
    }
}

public struct V2SessionStart: Equatable, Sendable {
    public var stepID: String
    public var stepKey: String?
    public var question: QuestionInfo
    public var attemptID: String
    public var sessionKind: SessionKind
    public var formal: Bool
    public var practiceReason: String?
    public var resumed: Bool
    public var contentVersion: String
    public var helpKinds: [HelpKind]
    public var draft: V2Draft?
}

public struct V2HelpPayload: Equatable, Sendable {
    public var kind: HelpKind
    public var hints: [String]
    public var teacherNote: String
    public var audioText: String?
    public var audioZh: String?
    public var modelAnswer: String?
    public var explanation: String?
    public var board: [String]
    public var wordLinks: [V2WordLink]
}

public struct V2Submission: Equatable, Sendable {
    public var receipt: AttemptReceipt
    /// 同一作答号重复提交相同内容：返回原回执，不重复评分。
    public var idempotent: Bool
    /// 同一作答号提交了不同内容：呈现已有结果，不覆盖。
    public var conflict: Bool
    public var stepStatus: String
    public var selfAssessmentOnly: Bool
}

public struct V2Resume: Equatable, Sendable {
    public var planID: String
    public var stepID: String
    public var attemptID: String?
    public var route: String
    public var sourceVersion: String
    public var contentChanged: Bool
    public var draft: V2Draft?
}

/// 2.0 作答协调：复用未提交作答、帮助先落库再展示、幂等与冲突回执、投影可重建。
/// 评分仍由原有领域服务完成，这里不产生第二套成绩。
public final class V2Session {
    public let userDB: UserDatabase
    public let learning: LearningService
    public let planner: V2Planner
    public let curriculum: V2Curriculum

    /// 展示答案前必须先落库的帮助类型。
    public static let answerBearing: Set<HelpKind> = [.originalText, .translation, .subtitle, .modelAnswer, .board, .hint]

    public init(userDB: UserDatabase, learning: LearningService, planner: V2Planner, curriculum: V2Curriculum) {
        self.userDB = userDB
        self.learning = learning
        self.planner = planner
        self.curriculum = curriculum
    }

    // MARK: - 证据口径

    /// 只有已审校、允许独立证据且题目已发布的步骤才可能计入正式成绩；
    /// 其余一律按练习处理，并在回执中给出原因。
    public func sessionKind(for step: V2PlanStep, catalog: ContentCatalog) -> (kind: SessionKind, reason: String?) {
        if step.sourceKind == "review" { return (.review, nil) }
        if step.sourceKind == "practice" { return (.practice, "单项练习不计入正式成绩") }
        guard let content = step.stepKey.flatMap({ curriculum.step($0) }) else {
            return (.practice, "该步骤不在 2.0 清单中，本次只作练习")
        }
        guard let question = catalog.question(id: content.questionID) else {
            return (.practice, "题目未安装，本次只作练习")
        }
        if content.isIndependentEligible && curriculum.isReviewed && question.status == "published" {
            return (.check, nil)
        }
        if content.requiresSelfAssessment {
            return (.practice, "本题为自评练习，不计入正式成绩")
        }
        return (.practice, "内容尚未审校或仅作教学演示，本次只作练习")
    }

    // MARK: - 开始与续接

    public func start(step: V2PlanStep, catalog: ContentCatalog, now: Date = Date()) throws -> V2SessionStart {
        guard let question = catalog.question(id: step.questionID) else {
            throw V2SessionError.questionMissing(step.questionID)
        }
        let current = step.sourceKind == "practice" ? nil : planner.step(stepID: step.stepID)
        if current?.status == "done" {
            throw V2SessionError.policyViolation("这一步已完成；可以在学习中心查看原回执或复练")
        }
        let gate = sessionKind(for: step, catalog: catalog)
        let contentVersion = sourceVersion(for: route(for: step), catalog: catalog)
        let attemptID: String
        let resumed: Bool
        var formal = false
        var practiceReason = gate.reason
        let anchor = resume(planID: step.planID, catalog: catalog)
        let pendingID = current?.attemptID ?? (anchor?.stepID == step.stepID && anchor?.contentChanged == false ? anchor?.attemptID : nil)
        if let pendingID, let existing = learning.attempt(attemptId: pendingID), existing.submittedAt == nil, existing.questionId == question.id, existing.contentVersion == contentVersion, existing.questionVersion == question.rubricVersion {
            attemptID = existing.attemptId
            resumed = true
            formal = existing.formal
            if !formal { practiceReason = practiceReason ?? "续接未完成的作答" }
        } else {
            let started = try learning.startAttempt(question: question, sessionKind: gate.kind, contentVersion: contentVersion, now: now, preserveOpenAttempts: true)
            attemptID = started.attemptId
            resumed = false
            formal = started.formal
            practiceReason = started.practiceReason ?? gate.reason
            if step.sourceKind == "practice", planner.isExposed(family: step.family, variantGroup: step.variantGroup, eventKind: "answer") {
                learning.recordHelp(attemptId: attemptID, kind: .priorAnswer, ability: question.ability, now: now)
            }
        }
        do {
            try userDB.queue.write { db in
                if step.sourceKind != "practice" {
                    try db.execute(sql: """
                        UPDATE eos2_step SET status = 'started', attempt_ns = ?, attempt_id = ?, updated_at = ?
                        WHERE step_id = ? AND plan_id = ? AND status != 'done'
                        """, arguments: [V2Planner.namespace, attemptID, now.timeIntervalSince1970, step.stepID, step.planID])
                    guard db.changesCount == 1 else { throw V2SessionError.policyViolation("计划已变更，无法打开此步骤") }
                }
                if step.sourceKind != "review" {
                    try db.execute(sql: """
                        INSERT INTO eos2_exposure(family, variant_group, event_kind, first_at, origin)
                        VALUES (?,?, 'served', ?, 'eos2') ON CONFLICT(family, variant_group, event_kind) DO NOTHING
                        """, arguments: [step.family, step.variantGroup, now.timeIntervalSince1970])
                }
                let route = route(for: step)
                let anchor = V2ResumeAnchor(v: 1, stepID: step.stepID, attemptID: attemptID, route: route)
                try db.execute(sql: """
                    INSERT INTO eos2_resume(session_id, route, step_id, source_version, anchor_json, updated_at)
                    VALUES (?,?,?,?,?,?)
                    ON CONFLICT(session_id) DO UPDATE SET route = excluded.route, step_id = excluded.step_id,
                        source_version = excluded.source_version, anchor_json = excluded.anchor_json, updated_at = excluded.updated_at
                    """, arguments: [step.planID, route, step.stepID, contentVersion, JSONCoding.encodeString(anchor), now.timeIntervalSince1970])
            }
        } catch {
            if !resumed { learning.discardAttempt(attemptId: attemptID) }
            throw error
        }
        return V2SessionStart(
            stepID: step.stepID, stepKey: step.stepKey, question: question, attemptID: attemptID,
            sessionKind: gate.kind, formal: formal, practiceReason: practiceReason, resumed: resumed,
            contentVersion: contentVersion, helpKinds: learning.helpEvents(attemptId: attemptID),
            draft: loadDraft(attemptID: attemptID)
        )
    }

    private func route(for step: V2PlanStep) -> String {
        step.sourceKind == "review" ? "eos2.review" : "eos2.lesson"
    }

    // MARK: - 帮助与答案

    /// 展示提示、原文、译文或范句前先落库；写入或核对失败时不返回任何答案内容。
    public func help(step: V2PlanStep, attemptID: String, kind: HelpKind, catalog: ContentCatalog, now: Date = Date()) throws -> V2HelpPayload {
        guard let record = learning.attempt(attemptId: attemptID) else { throw V2SessionError.attemptNotFound(attemptID) }
        guard let question = catalog.question(id: record.questionId) else { throw V2SessionError.questionMissing(record.questionId) }
        guard record.submittedAt == nil else { throw V2SessionError.policyViolation("作答已提交，不能再记录帮助") }
        learning.recordHelp(attemptId: attemptID, kind: kind, ability: question.ability, detail: nil, now: now)
        guard learning.helpEvents(attemptId: attemptID).contains(kind) else { throw V2SessionError.helpNotPersisted(kind) }
        if V2Session.answerBearing.contains(kind), step.sourceKind != "review" {
            planner.recordExposure(family: step.family, variantGroup: step.variantGroup, eventKind: "answer", origin: "eos2.help", now: now)
            guard planner.isExposed(family: step.family, variantGroup: step.variantGroup, eventKind: "answer") else {
                throw V2SessionError.helpNotPersisted(kind)
            }
        }
        return payload(kind: kind, step: step, question: question)
    }

    private func payload(kind: HelpKind, step: V2PlanStep, question: QuestionInfo) -> V2HelpPayload {
        let content = step.stepKey.flatMap { curriculum.step($0) }
        let p = question.payload
        return V2HelpPayload(
            kind: kind,
            hints: content?.hints ?? p.hints ?? [],
            teacherNote: content?.teacherNote ?? "",
            audioText: kind == .originalText || kind == .subtitle ? (p.audioText ?? content?.audioText) : nil,
            audioZh: kind == .translation ? (p.audioZh ?? content?.audioZh) : nil,
            modelAnswer: kind == .modelAnswer ? p.modelAnswer : nil,
            explanation: p.explanationZh,
            board: kind == .board ? (p.board ?? []).map { "\($0.en)　\($0.zh)" } : [],
            wordLinks: content?.wordLinks ?? []
        )
    }

    /// 自评核对清单。属于步骤内容而不是帮助内容，不经过帮助落库，
    /// 由界面在自评阶段展示，避免在作答前泄露评分要点。
    public func checklist(step: V2PlanStep) -> [String] {
        step.stepKey.flatMap { curriculum.step($0)?.checklist } ?? []
    }

    // MARK: - 草稿与断点

    public func saveDraft(question: QuestionInfo, sessionKind: SessionKind, attemptID: String, draft: V2Draft, now: Date = Date()) {
        try? userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO eos2_resume(session_id, route, step_id, source_version, anchor_json, updated_at)
                VALUES (?, 'eos2.draft', ?, ?, ?, ?)
                ON CONFLICT(session_id) DO UPDATE SET anchor_json = excluded.anchor_json, updated_at = excluded.updated_at
                """, arguments: ["eos2.draft.\(attemptID)", question.id, curriculum.manifest.contentVersionId, JSONCoding.encodeString(draft), now.timeIntervalSince1970])
        }
    }

    /// 草稿只属于原作答号，其他步骤的草稿不会被误用到新题。
    public func loadDraft(attemptID: String) -> V2Draft? {
        if let json = try? userDB.queue.read({ db in
            try String.fetchOne(db, sql: "SELECT anchor_json FROM eos2_resume WHERE session_id = ?", arguments: ["eos2.draft.\(attemptID)"])
        }), let draft = JSONCoding.decode(V2Draft.self, fromString: json) { return draft }
        guard let bp = learning.loadBreakpoint(), bp.route == "eos2", bp.attemptId == attemptID else { return nil }
        return V2Draft(selected: bp.selected, text: bp.draftText, playCount: bp.playCount, hintLevel: bp.hintLevel, subtitleMode: bp.subtitleMode)
    }

    private func readAnchor(planID: String, in db: Database) throws -> V2ResumeAnchor? {
        guard let raw = try String.fetchOne(db, sql: "SELECT anchor_json FROM eos2_resume WHERE session_id = ?", arguments: [planID]) else { return nil }
        return JSONCoding.decode(V2ResumeAnchor.self, fromString: raw)
    }

    private func sourceVersion(for route: String, catalog: ContentCatalog) -> String {
        if route == "eos2.review" {
            let version = catalog.versionSignature
            return version.isEmpty ? "none" : version
        }
        return curriculum.manifest.contentVersionId
    }

    public func clearResume(planID: String) {
        try? userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM eos2_resume WHERE session_id = ?", arguments: [planID])
        }
    }

    /// 读取可恢复的会话。内容代变化时保留旧草稿为只读，由界面提示改做新题。
    public func resume(planID: String, catalog: ContentCatalog) -> V2Resume? {
        guard let row = try? userDB.queue.read({ db in
            try Row.fetchOne(db, sql: "SELECT * FROM eos2_resume WHERE session_id = ?", arguments: [planID])
        }) else { return nil }
        let route: String = row["route"]
        let sourceVersion: String = row["source_version"]
        let anchorJSON: String = row["anchor_json"]
        guard let anchor = JSONCoding.decode(V2ResumeAnchor.self, fromString: anchorJSON) else { return nil }
        let current = route == "eos2.review" ? (catalog.versionSignature.isEmpty ? "none" : catalog.versionSignature) : curriculum.manifest.contentVersionId
        return V2Resume(
            planID: planID, stepID: anchor.stepID, attemptID: anchor.attemptID, route: route,
            sourceVersion: sourceVersion, contentChanged: sourceVersion != current,
            draft: anchor.attemptID.flatMap { loadDraft(attemptID: $0) }
        )
    }

    // MARK: - 提交

    public func submit(step: V2PlanStep, attemptID: String, answer: AttemptAnswer, audioHeard: Bool, catalog: ContentCatalog, now: Date = Date()) throws -> V2Submission {
        guard let record = learning.attempt(attemptId: attemptID) else { throw V2SessionError.attemptNotFound(attemptID) }
        guard record.questionId == step.questionID else { throw V2SessionError.policyViolation("此作答不属于当前步骤") }
        let selfAssessment = step.stepKey.flatMap { curriculum.step($0)?.requiresSelfAssessment } ?? false

        if record.submittedAt == nil {
            guard let question = catalog.question(id: record.questionId) else { throw V2SessionError.questionMissing(record.questionId) }
            guard record.contentVersion == sourceVersion(for: route(for: step), catalog: catalog), record.questionVersion == question.rubricVersion else {
                throw V2SessionError.policyViolation("教材已更新，原草稿保留，请重新打开题目再作答")
            }
            switch answer {
            case .skipped, .deviceFailure: break
            default:
                if case .selfAssess = answer {
                    guard selfAssessment else { throw V2SessionError.policyViolation("本题不接受自评") }
                } else if selfAssessment {
                    throw V2SessionError.policyViolation("本题为自评练习，只能提交自评结果")
                }
                let requiresAudio = step.stepKey.flatMap { curriculum.step($0)?.requiresAudio } ?? (question.kind == .listeningChoice)
                if requiresAudio, !audioHeard, Self.answerBearing.isDisjoint(with: learning.helpEvents(attemptId: attemptID)) {
                    throw V2SessionError.audioNotHeard
                }
            }
        }

        let receipt = try learning.submit(attemptId: attemptID, answer: answer, catalog: catalog, now: now) { db in
            try self.project(step: step, attemptID: attemptID, in: db, now: now)
        }
        let stored = receipt.alreadyExisted ? learning.attempt(attemptId: attemptID) : nil
        let same = stored?.firstAnswer == answer.storedText && stored?.answerKind == answer.answerKind.rawValue
        return V2Submission(receipt: receipt, idempotent: receipt.alreadyExisted && same, conflict: receipt.alreadyExisted && !same, stepStatus: "done", selfAssessmentOnly: selfAssessment)
    }

    private func project(step: V2PlanStep, attemptID: String, in db: Database, now: Date) throws {
        guard let record = try Row.fetchOne(db, sql: "SELECT question_id, content_version, submitted_at FROM learning_record WHERE attempt_id = ? AND submitted_at IS NOT NULL", arguments: [attemptID]),
              (record["question_id"] as String) == step.questionID else {
            throw V2SessionError.policyViolation("找不到该步骤的已提交回执")
        }
        let submittedAt: Double = record["submitted_at"]
        let contentVersion: String = record["content_version"]
        var completedSteps: [(planID: String, stepID: String)] = []
        if step.sourceKind == "practice" {
            let linked = try Int.fetchOne(db, sql: "SELECT 1 FROM eos2_attempt_link WHERE namespace = ? AND attempt_id = ? AND objective_id = ? AND family = ?", arguments: [V2Planner.namespace, attemptID, step.objectiveID, step.family]) != nil
            let active = try readAnchor(planID: step.planID, in: db)
            guard linked || (active?.stepID == step.stepID && active?.attemptID == attemptID) else {
                throw V2SessionError.policyViolation("此作答不属于当前练习")
            }
            completedSteps = [(step.planID, step.stepID)]
        } else {
            // 同一作答可被新计划继承，但只能写一条成绩索引。
            let rows = try Row.fetchAll(db, sql: """
                SELECT plan_id, step_id FROM eos2_step
                WHERE attempt_ns = ? AND attempt_id = ? AND source_kind = ? AND source_id = ? AND family = ?
                """, arguments: [V2Planner.namespace, attemptID, step.sourceKind, step.sourceID, step.family])
            completedSteps = rows.map { (planID: $0["plan_id"], stepID: $0["step_id"]) }
            guard completedSteps.contains(where: { $0.planID == step.planID && $0.stepID == step.stepID }) else {
                throw V2SessionError.policyViolation("计划中的作答已变更，请重新打开步骤")
            }
            try db.execute(sql: """
                UPDATE eos2_step SET status = 'done', updated_at = ?
                WHERE attempt_ns = ? AND attempt_id = ? AND source_kind = ? AND source_id = ? AND family = ? AND status != 'done'
                """, arguments: [now.timeIntervalSince1970, V2Planner.namespace, attemptID, step.sourceKind, step.sourceID, step.family])
        }
        try db.execute(sql: """
            INSERT INTO eos2_attempt_link(namespace, attempt_id, objective_id, family, content_version, submitted_at)
            VALUES (?,?,?,?,?,?) ON CONFLICT(namespace, attempt_id) DO NOTHING
            """, arguments: [V2Planner.namespace, attemptID, step.objectiveID, step.family, contentVersion, submittedAt])
        if step.sourceKind != "review" {
            try db.execute(sql: """
                INSERT INTO eos2_exposure(family, variant_group, event_kind, first_at, origin)
                VALUES (?,?, 'answer', ?, 'eos2.submit') ON CONFLICT(family, variant_group, event_kind) DO NOTHING
                """, arguments: [step.family, step.variantGroup, submittedAt])
        }
        for completed in completedSteps {
            if let anchor = try readAnchor(planID: completed.planID, in: db), anchor.stepID == completed.stepID, anchor.attemptID == attemptID {
                try db.execute(sql: "DELETE FROM eos2_resume WHERE session_id = ?", arguments: [completed.planID])
            }
        }
        try db.execute(sql: "DELETE FROM eos2_resume WHERE session_id = ?", arguments: ["eos2.draft.\(attemptID)"])
        if let raw = try String.fetchOne(db, sql: "SELECT value FROM preference WHERE key = 'breakpoint'"),
           let bp = JSONCoding.decode(Breakpoint.self, fromString: raw), bp.route == "eos2", bp.attemptId == attemptID {
            try db.execute(sql: "DELETE FROM preference WHERE key = 'breakpoint'")
        }
    }

    /// 仅用已提交的回执修复旧投影，不重新评分。
    @discardableResult
    public func repairSubmittedProjections(now: Date = Date()) throws -> Int {
        try userDB.queue.write { db in
            let rows = try Row.fetchAll(db, sql: """
                SELECT s.*, r.question_id AS receipt_question FROM eos2_step s
                JOIN learning_record r ON r.attempt_id = s.attempt_id AND r.submitted_at IS NOT NULL
                LEFT JOIN eos2_attempt_link l ON l.namespace = s.attempt_ns AND l.attempt_id = s.attempt_id
                WHERE s.attempt_ns = ? AND (s.status = 'started' OR s.status = 'done' AND l.attempt_id IS NULL)
                ORDER BY s.plan_id, s.position
                """, arguments: [V2Planner.namespace])
            var repaired: Set<String> = []
            for row in rows {
                let step = planner.step(from: row)
                guard let attemptID = step.attemptID, !repaired.contains(attemptID), step.questionID == (row["receipt_question"] as String) else { continue }
                try project(step: step, attemptID: attemptID, in: db, now: now)
                repaired.insert(attemptID)
            }
            for row in try Row.fetchAll(db, sql: "SELECT session_id, anchor_json FROM eos2_resume WHERE session_id LIKE 'practice.%'") {
                let planID: String = row["session_id"]
                let json: String = row["anchor_json"]
                guard let anchor = JSONCoding.decode(V2ResumeAnchor.self, fromString: json), let attemptID = anchor.attemptID,
                      let questionID = try String.fetchOne(db, sql: "SELECT question_id FROM learning_record WHERE attempt_id = ? AND submitted_at IS NOT NULL", arguments: [attemptID]),
                      let step = try? planner.practiceStep(key: String(planID.dropFirst("practice.".count)), now: now), step.questionID == questionID, step.stepID == anchor.stepID else { continue }
                try project(step: step, attemptID: attemptID, in: db, now: now)
                repaired.insert(attemptID)
            }
            return repaired.count
        }
    }

    // MARK: - 状态

    public func deferStep(stepID: String, now: Date = Date()) {
        planner.updateStatus(stepID: stepID, status: "deferred", now: now)
    }

    /// 设备异常或资源缺口：标记为缺失，不当作答错。
    public func markMissing(stepID: String, now: Date = Date()) {
        planner.updateStatus(stepID: stepID, status: "missing", now: now)
    }

    public func attemptLinks(limit: Int = 200) -> [(namespace: String, attemptID: String, objectiveID: String, family: String, submittedAt: Double)] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM eos2_attempt_link ORDER BY submitted_at DESC LIMIT ?", arguments: [limit]).map { row in
                (namespace: row["namespace"] as String, attemptID: row["attempt_id"] as String, objectiveID: row["objective_id"] as String, family: row["family"] as String, submittedAt: row["submitted_at"] as Double)
            }
        }) ?? []
    }
}

struct V2ResumeAnchor: Codable, Equatable, Sendable {
    var v: Int
    var stepID: String
    var attemptID: String?
    var route: String
}
