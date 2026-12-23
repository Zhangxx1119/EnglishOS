import Foundation
import GRDB

public enum V2PlanError: Error, LocalizedError {
    case invalidBudget(Int)
    case unknownLesson(String)
    case conflict(String)
    case database(String)

    public var errorDescription: String? {
        switch self {
        case .invalidBudget(let minutes): return "不支持的时长档位：\(minutes) 分钟"
        case .unknownLesson(let lessonID): return "课次未制作：\(lessonID)"
        case .conflict(let detail): return "计划写入冲突：\(detail)"
        case .database(let detail): return "计划无法保存：\(detail)"
        }
    }
}

public struct V2PlanStep: Equatable, Sendable, Identifiable {
    public var stepID: String
    public var planID: String
    public var position: Int
    public var sourceKind: String
    public var sourceID: String
    public var stepKey: String?
    public var questionID: String
    public var objectiveID: String
    public var ability: String
    public var family: String
    public var variantGroup: String
    public var expectedSeconds: Int
    public var status: String
    public var substituteFor: String?
    public var attemptNamespace: String?
    public var attemptID: String?
    public var updatedAt: Double

    public var id: String { stepID }

    public static let statuses: Set<String> = ["ready", "started", "done", "deferred", "missing"]

    /// 排课理由由来源与状态推导，不额外存储，避免与计划内容脱节。
    public var reason: String {
        switch sourceKind {
        case "review": return status == "done" ? "到期复习已完成" : "到期复习：换一条材料先独立做"
        case "variant": return "同族换题：原题答案已暴露，用未见材料验证迁移"
        case "silent": return "静默改写：不便开口时用书面完成同一目标"
        case "supplement": return "补充练习：补足本档位剩余时间"
        case "draft": return "继续未完成的步骤"
        default:
            if status == "started" { return "继续未完成的步骤" }
            return status == "done" ? "本课步骤已完成" : "本课步骤"
        }
    }

    public var isDeferredOriginal: Bool { status == "deferred" }
}

public struct V2Plan: Equatable, Sendable {
    public var planID: String
    public var dayKey: String
    public var revision: Int
    public var minutes: Int
    public var quiet: Bool
    public var rulesVersion: String
    public var createdAt: Double
    public var steps: [V2PlanStep]

    public var queue: [V2PlanStep] { steps.filter { $0.status != "deferred" } }
    public var totalSeconds: Int { queue.reduce(0) { $0 + $1.expectedSeconds } }
    public var doneSeconds: Int { queue.filter { $0.status == "done" }.reduce(0) { $0 + $1.expectedSeconds } }
    public func nextStep() -> V2PlanStep? { queue.first { $0.status == "ready" || $0.status == "started" } }
}

/// 2.0 排课：冻结输入快照后生成当日计划，并在一个写事务内归档旧 revision、写入新 revision。
/// 排序按草稿优先、到期日升序、薄弱能力、课序与稳定 ID；到期复习不超过预算的三分之一。
public final class V2Planner {
    public let userDB: UserDatabase
    public let learning: LearningService
    public let curriculum: V2Curriculum

    public static let rulesVersion = "eos2.plan/2"
    public static let namespace = "eos2"
    public static let budgets = [5, 15, 30, 60]

    public init(userDB: UserDatabase, learning: LearningService, curriculum: V2Curriculum) {
        self.userDB = userDB
        self.learning = learning
        self.curriculum = curriculum
    }

    // MARK: - 读取

    public func activePlan(day: String) -> V2Plan? {
        guard let row = try? userDB.queue.read({ db -> Row? in
            try Row.fetchOne(db, sql: "SELECT * FROM eos2_plan WHERE day_key = ? AND status = 'active' ORDER BY revision DESC LIMIT 1", arguments: [day])
        }) else { return nil }
        let planID: String = row["plan_id"]
        return V2Plan(
            planID: planID,
            dayKey: row["day_key"],
            revision: row["revision"],
            minutes: row["minutes"],
            quiet: (row["quiet"] as Int) != 0,
            rulesVersion: row["rules_version"],
            createdAt: row["created_at"],
            steps: steps(planID: planID)
        )
    }

    public func steps(planID: String) -> [V2PlanStep] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM eos2_step WHERE plan_id = ? ORDER BY position", arguments: [planID]).map { self.step(from: $0) }
        }) ?? []
    }

    public func step(stepID: String) -> V2PlanStep? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM eos2_step WHERE step_id = ?", arguments: [stepID]) else { return nil }
            return self.step(from: row)
        }
    }

    func step(from row: Row) -> V2PlanStep {
        let sourceKind: String = row["source_kind"]
        let sourceID: String = row["source_id"]
        return V2PlanStep(
            stepID: row["step_id"],
            planID: row["plan_id"],
            position: row["position"],
            sourceKind: sourceKind,
            sourceID: sourceID,
            stepKey: sourceKind == "review" ? nil : sourceID,
            questionID: sourceKind == "review" ? sourceID : (curriculum.step(sourceID)?.questionID ?? sourceID),
            objectiveID: row["objective_id"],
            ability: row["ability"],
            family: row["family"],
            variantGroup: row["variant_group"],
            expectedSeconds: row["expected_seconds"],
            status: row["status"],
            substituteFor: row["substitute_for"],
            attemptNamespace: row["attempt_ns"],
            attemptID: row["attempt_id"],
            updatedAt: row["updated_at"]
        )
    }

    // MARK: - 曝光

    public func isExposed(family: String, variantGroup: String, eventKind: String) -> Bool {
        let count = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM eos2_exposure WHERE family = ? AND variant_group = ? AND event_kind = ?", arguments: [family, variantGroup, eventKind]) ?? 0
        }) ?? 0
        return count > 0
    }

    /// 首次曝光只记录一次。内容侧换版本也不会恢复「未见」状态。
    @discardableResult
    public func recordExposure(family: String, variantGroup: String, eventKind: String, origin: String, now: Date = Date()) -> Bool {
        var inserted = false
        try? userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO eos2_exposure(family, variant_group, event_kind, first_at, origin)
                VALUES (?,?,?,?,?) ON CONFLICT(family, variant_group, event_kind) DO NOTHING
                """, arguments: [family, variantGroup, eventKind, now.timeIntervalSince1970, origin])
            inserted = db.changesCount > 0
        }
        return inserted
    }

    public func exposureRows() -> [(family: String, variantGroup: String, eventKind: String, firstAt: Double, origin: String)] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM eos2_exposure ORDER BY first_at").map { row in
                (family: row["family"] as String, variantGroup: row["variant_group"] as String, eventKind: row["event_kind"] as String, firstAt: row["first_at"] as Double, origin: row["origin"] as String)
            }
        }) ?? []
    }

    public func practiceStep(key: String, now: Date = Date()) throws -> V2PlanStep {
        guard let content = curriculum.step(key) else { throw V2PlanError.conflict("步骤未制作：\(key)") }
        let timestamp = now.timeIntervalSince1970
        return V2PlanStep(stepID: "practice.\(key)", planID: "practice.\(key)", position: 0,
            sourceKind: "practice", sourceID: key, stepKey: key, questionID: content.questionID,
            objectiveID: content.objectiveID, ability: content.evidenceAbility, family: content.family,
            variantGroup: content.variantGroup, expectedSeconds: content.minutes * 60, status: "ready",
            substituteFor: nil, attemptNamespace: nil, attemptID: nil, updatedAt: timestamp)
    }

    // MARK: - 排课

    private struct Candidate {
        var sourceKind: String
        var sourceID: String
        var sourceVersion: String
        var objectiveID: String
        var ability: String
        var family: String
        var variantGroup: String
        var expectedSeconds: Int
        var substituteFor: String?
        var status: String = "ready"
        var attemptNamespace: String?
        var attemptID: String?
    }

    /// 生成或复用当日计划。相同课次、档位与静默设置直接复用既有计划，不重复写入。
    public func plan(day: String, minutes: Int, quiet: Bool, cannotSpeak: Bool, cannotListen: Bool, catalog: ContentCatalog, lessonID: String? = nil, now: Date = Date()) throws -> V2Plan {
        let selected: V2Lesson
        if let lessonID {
            guard let found = curriculum.lesson(id: lessonID) else { throw V2PlanError.unknownLesson(lessonID) }
            selected = found
        } else {
            selected = curriculum.lesson
        }
        guard V2Planner.budgets.contains(minutes), curriculum.supportedBudgets(forLessonID: selected.lessonID).contains(minutes) else {
            throw V2PlanError.invalidBudget(minutes)
        }
        var rules = "\(Self.rulesVersion)|speak=\(cannotSpeak ? 1 : 0)|listen=\(cannotListen ? 1 : 0)"
        if selected.lessonID != curriculum.lesson.lessonID {
            rules += "|lesson=\(selected.lessonID)"
        }
        if let existing = activePlan(day: day), existing.minutes == minutes, existing.quiet == quiet, existing.rulesVersion == rules {
            return existing
        }
        let previous = activePlan(day: day)
        let candidates = buildCandidates(day: day, minutes: minutes, quiet: quiet, cannotSpeak: cannotSpeak, cannotListen: cannotListen, catalog: catalog, previous: previous, lesson: selected)
        for attempt in 0..<2 {
            do {
                return try write(day: day, minutes: minutes, quiet: quiet, candidates: candidates, previous: previous, rules: rules, now: now)
            } catch {
                // 并发冲突：读取有效计划后重算一次，仍不满足请求才报错。
                if let current = activePlan(day: day), current.minutes == minutes, current.quiet == quiet, current.rulesVersion == rules { return current }
                if attempt == 1 { throw V2PlanError.conflict(error.localizedDescription) }
            }
        }
        throw V2PlanError.conflict("无法生成当日计划")
    }

    private func buildCandidates(day: String, minutes: Int, quiet: Bool, cannotSpeak: Bool, cannotListen: Bool, catalog: ContentCatalog, previous: V2Plan?, lesson: V2Lesson) -> [Candidate] {
        let budgetSeconds = minutes * 60
        let v2Version = curriculum.manifest.contentVersionId
        let catalogVersion = catalog.versionSignature.isEmpty ? "none" : catalog.versionSignature
        var result: [Candidate] = []
        var usedSeconds = 0
        var usedKeys = Set<String>()
        // 同一份计划里同一来源只能出现一次：换题与补充练习可能指向同一个步骤键。
        var usedSourceIDs = Set<String>()
        var inherited: [String: V2PlanStep] = [:]
        for step in previous?.steps ?? [] {
            inherited["\(step.sourceKind)|\(step.sourceID)"] = step
        }

        func append(_ candidate: Candidate) {
            let key = "\(candidate.sourceKind)|\(candidate.sourceID)"
            guard !usedKeys.contains(key), !usedSourceIDs.contains(candidate.sourceID) else { return }
            usedKeys.insert(key)
            usedSourceIDs.insert(candidate.sourceID)
            var item = candidate
            if let old = inherited[key], old.status == "done" || old.status == "started" {
                item.status = old.status
                item.attemptNamespace = old.attemptNamespace
                item.attemptID = old.attemptID
            }
            result.append(item)
            usedSeconds += item.expectedSeconds
        }

        // 重排不抹掉同日已完成的步骤，也不拆分已有草稿。
        for old in previous?.steps ?? [] where old.status == "started" || old.status == "done" {
            if old.status == "started", catalog.question(id: old.questionID) == nil { continue }
            append(Candidate(
                sourceKind: old.sourceKind, sourceID: old.sourceID,
                sourceVersion: old.sourceKind == "review" ? catalogVersion : v2Version,
                objectiveID: old.objectiveID, ability: old.ability, family: old.family, variantGroup: old.variantGroup,
                expectedSeconds: old.expectedSeconds, substituteFor: old.substituteFor,
                status: old.status, attemptNamespace: old.attemptNamespace, attemptID: old.attemptID
            ))
        }

        func available(_ step: V2Step) -> Bool {
            guard catalog.question(id: step.questionID) != nil else { return false }
            return !cannotListen || (!step.requiresAudio && step.evidenceAbility != Ability.listening.rawValue)
        }

        // 2) 到期复习：按到期日升序、稳定 ID 排序，最多占预算三分之一。
        let reviewBudget = budgetSeconds / 3
        var reviewSeconds = 0
        let due = learning.activeReviewTasks()
            .filter { ReviewScheduler.isDue($0, on: day) && $0.targetKind != "word" && $0.targetKind != "word_meaning" }
            .sorted { ($0.dueDay, $0.id) < ($1.dueDay, $1.id) }
        for task in due {
            guard reviewSeconds < reviewBudget else { break }
            guard let next = learning.resolveReviewTask(task, today: day, catalog: catalog, cannotSpeak: quiet || cannotSpeak, cannotListen: cannotListen),
                  let questionID = next.questionId, !usedSourceIDs.contains(questionID),
                  let question = catalog.question(id: questionID), !cannotListen || question.payload.audioId == nil else { continue }
            let seconds = max(60, next.minutes * 60)
            guard reviewSeconds + seconds <= reviewBudget, usedSeconds + seconds <= budgetSeconds else { continue }
            reviewSeconds += seconds
            append(Candidate(
                sourceKind: "review", sourceID: questionID, sourceVersion: catalogVersion,
                objectiveID: question.knowledgePointId, ability: question.ability.rawValue,
                family: question.sourceFamily, variantGroup: "v1.review", expectedSeconds: seconds
            ))
        }

        // 3) 课内步骤：按清单档位与课序，未安装、权限不可用与答案已暴露的步骤被过滤。
        var deferredOriginals: [Candidate] = []
        for step in curriculum.steps(forBudget: minutes, lessonID: lesson.lessonID) {
            guard !usedSourceIDs.contains(step.stepKey), catalog.question(id: step.questionID) != nil else { continue }
            if quiet || cannotSpeak, step.interaction == "speaking" {
                if let substitute = curriculum.silentSubstitute(for: step.stepKey), available(substitute),
                   usedSeconds + substitute.minutes * 60 <= budgetSeconds {
                    append(Candidate(
                        sourceKind: "silent", sourceID: substitute.stepKey, sourceVersion: v2Version,
                        objectiveID: substitute.objectiveID, ability: substitute.evidenceAbility,
                        family: substitute.family, variantGroup: substitute.variantGroup,
                        expectedSeconds: substitute.minutes * 60, substituteFor: step.stepKey
                    ))
                    deferredOriginals.append(Candidate(
                        sourceKind: "lesson", sourceID: step.stepKey, sourceVersion: v2Version,
                        objectiveID: step.objectiveID, ability: step.evidenceAbility,
                        family: step.family, variantGroup: step.variantGroup,
                        expectedSeconds: step.minutes * 60, status: "deferred"
                    ))
                }
                continue
            }
            guard available(step) else { continue }
            if isExposed(family: step.family, variantGroup: step.variantGroup, eventKind: "answer") {
                // 答案已暴露：改用未见过的同族换题；没有可用换题则不再重复出题。
                if let variant = curriculum.variant(of: step.stepKey), available(variant),
                   usedSeconds + variant.minutes * 60 <= budgetSeconds,
                   !isExposed(family: variant.family, variantGroup: variant.variantGroup, eventKind: "answer") {
                    append(Candidate(
                        sourceKind: "variant", sourceID: variant.stepKey, sourceVersion: v2Version,
                        objectiveID: variant.objectiveID, ability: variant.evidenceAbility,
                        family: variant.family, variantGroup: variant.variantGroup,
                        expectedSeconds: variant.minutes * 60
                    ))
                }
                continue
            }
            guard usedSeconds + step.minutes * 60 <= budgetSeconds else { continue }
            append(Candidate(
                sourceKind: "lesson", sourceID: step.stepKey, sourceVersion: v2Version,
                objectiveID: step.objectiveID, ability: step.evidenceAbility,
                family: step.family, variantGroup: step.variantGroup, expectedSeconds: step.minutes * 60
            ))
        }

        // 4) 剩余时间用补充练习补足，按薄弱能力优先，其余保持清单顺序。
        let weak = weakAbilities()
        let supplements = curriculum.supplementarySteps(of: lesson.lessonID)
            .filter { step in
                guard available(step) else { return false }
                if (quiet || cannotSpeak) && step.interaction == "speaking" { return false }
                return !isExposed(family: step.family, variantGroup: step.variantGroup, eventKind: "answer")
            }
            .enumerated()
            .sorted { a, b in
                let aRank = weak.firstIndex(of: a.element.evidenceAbilityValue ?? .listening) ?? weak.count
                let bRank = weak.firstIndex(of: b.element.evidenceAbilityValue ?? .listening) ?? weak.count
                return (aRank, a.offset) < (bRank, b.offset)
            }
            .map { $0.element }
        for step in supplements {
            let seconds = step.minutes * 60
            guard usedSeconds + seconds <= budgetSeconds else { continue }
            append(Candidate(
                sourceKind: "supplement", sourceID: step.stepKey, sourceVersion: v2Version,
                objectiveID: step.objectiveID, ability: step.evidenceAbility,
                family: step.family, variantGroup: step.variantGroup, expectedSeconds: seconds
            ))
        }

        // 静默替代保留原步骤，排在队列之后，不参与当日队列。
        for original in deferredOriginals {
            let key = "\(original.sourceKind)|\(original.sourceID)"
            guard !usedKeys.contains(key), !usedSourceIDs.contains(original.sourceID) else { continue }
            usedKeys.insert(key)
            usedSourceIDs.insert(original.sourceID)
            result.append(original)
        }
        return result
    }

    /// 薄弱能力排序：待复练与辅助完成越多越靠前，未评估不参与排序。
    private func weakAbilities() -> [Ability] {
        var score: [Ability: Int] = [:]
        for record in learning.formalRecords() {
            switch record.effectiveClassification {
            case .retry: score[record.ability, default: 0] += 2
            case .assisted: score[record.ability, default: 0] += 1
            case .independent, .notEvaluated: break
            }
        }
        return Ability.reportSkills.sorted { a, b in
            let sa = score[a] ?? 0
            let sb = score[b] ?? 0
            if sa != sb { return sa > sb }
            return (Ability.reportSkills.firstIndex(of: a) ?? 0) < (Ability.reportSkills.firstIndex(of: b) ?? 0)
        }
    }

    private func write(day: String, minutes: Int, quiet: Bool, candidates: [Candidate], previous: V2Plan?, rules: String, now: Date) throws -> V2Plan {
        let timestamp = now.timeIntervalSince1970
        let revision = ((try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COALESCE(MAX(revision), 0) FROM eos2_plan WHERE day_key = ?", arguments: [day]) ?? 0
        }) ?? 0) + 1
        let planID = "eos2.\(day).r\(revision)"
        var written: [V2PlanStep] = []
        do {
            try userDB.queue.write { db in
                try db.execute(sql: "UPDATE eos2_plan SET status = 'archived' WHERE day_key = ? AND status = 'active'", arguments: [day])
                try db.execute(sql: """
                    INSERT INTO eos2_plan(plan_id, day_key, revision, minutes, quiet, status, rules_version, created_at)
                    VALUES (?,?,?,?,?,'active',?,?)
                    """, arguments: [planID, day, revision, minutes, quiet ? 1 : 0, rules, timestamp])
                for (index, candidate) in candidates.enumerated() {
                    let stepID = "\(planID)#\(index)"
                    try db.execute(sql: """
                        INSERT INTO eos2_step(step_id, plan_id, position, objective_id, ability, source_kind, source_id, source_version,
                                              family, variant_group, expected_seconds, status, substitute_for, attempt_ns, attempt_id, updated_at)
                        VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                        """, arguments: [
                            stepID, planID, index, candidate.objectiveID, candidate.ability, candidate.sourceKind, candidate.sourceID,
                            candidate.sourceVersion, candidate.family, candidate.variantGroup, candidate.expectedSeconds, candidate.status,
                            candidate.substituteFor, candidate.attemptNamespace, candidate.attemptID, timestamp
                        ])
                    written.append(V2PlanStep(
                        stepID: stepID, planID: planID, position: index, sourceKind: candidate.sourceKind, sourceID: candidate.sourceID,
                        stepKey: candidate.sourceKind == "review" ? nil : candidate.sourceID,
                        questionID: candidate.sourceKind == "review" ? candidate.sourceID : (curriculum.step(candidate.sourceID)?.questionID ?? candidate.sourceID),
                        objectiveID: candidate.objectiveID, ability: candidate.ability, family: candidate.family,
                        variantGroup: candidate.variantGroup, expectedSeconds: candidate.expectedSeconds, status: candidate.status,
                        substituteFor: candidate.substituteFor, attemptNamespace: candidate.attemptNamespace, attemptID: candidate.attemptID,
                        updatedAt: timestamp
                    ))
                }
            }
        } catch {
            throw V2PlanError.database(error.localizedDescription)
        }
        _ = previous
        return V2Plan(planID: planID, dayKey: day, revision: revision, minutes: minutes, quiet: quiet, rulesVersion: rules, createdAt: timestamp, steps: written)
    }

    // MARK: - 状态

    public func updateStatus(stepID: String, status: String, attemptNamespace: String? = nil, attemptID: String? = nil, now: Date = Date()) {
        guard V2PlanStep.statuses.contains(status) else { return }
        try? userDB.queue.write { db in
            try db.execute(sql: """
                UPDATE eos2_step SET status = ?, attempt_ns = COALESCE(?, attempt_ns), attempt_id = COALESCE(?, attempt_id), updated_at = ?
                WHERE step_id = ?
                """, arguments: [status, attemptNamespace, attemptID, now.timeIntervalSince1970, stepID])
        }
    }

    /// 按作答号补齐步骤投影。重启或投影写入失败后调用，不重复调用评分。
    @discardableResult
    public func backfill(stepID: String, attemptID: String, now: Date = Date()) -> Bool {
        var updated = false
        try? userDB.queue.write { db in
            try db.execute(sql: """
                UPDATE eos2_step SET status = 'done', attempt_ns = ?, attempt_id = ?, updated_at = ?
                WHERE step_id = ? AND (attempt_id IS NULL OR attempt_id = ?)
                """, arguments: [V2Planner.namespace, attemptID, now.timeIntervalSince1970, stepID, attemptID])
            updated = db.changesCount > 0
        }
        return updated
    }
}
