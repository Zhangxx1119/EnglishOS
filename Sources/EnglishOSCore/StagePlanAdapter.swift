import Foundation
import GRDB

public struct StageSwitchStepSummary: Equatable, Sendable, Identifiable {
    public var stepID: String
    public var sourceKind: String
    public var sourceID: String
    public var title: String
    public var status: String
    public var attemptNamespace: String?
    public var attemptID: String?

    public var id: String { stepID }

    public init(stepID: String, sourceKind: String, sourceID: String, title: String, status: String, attemptNamespace: String?, attemptID: String?) {
        self.stepID = stepID
        self.sourceKind = sourceKind
        self.sourceID = sourceID
        self.title = title
        self.status = status
        self.attemptNamespace = attemptNamespace
        self.attemptID = attemptID
    }
}

public struct StageSwitchPreview: Equatable, Sendable {
    public var preservedCompleted: [StageSwitchStepSummary]
    public var deferredUnfinished: [StageSwitchStepSummary]
    public var continuableDraftCount: Int
    public var deferredListeningReviewCount: Int
    public var deferredSpeakingReviewCount: Int
    public var activeListeningReviewCount: Int
    public var preservedV2Lesson: String
    public var preservedBudget: Int
    public var preservedQuiet: Bool
    public var preservedDayBudget: Int
    public var targetGateID: String
    public var targetGateTitle: String

    public init(
        preservedCompleted: [StageSwitchStepSummary],
        deferredUnfinished: [StageSwitchStepSummary],
        continuableDraftCount: Int,
        deferredListeningReviewCount: Int,
        deferredSpeakingReviewCount: Int,
        activeListeningReviewCount: Int,
        preservedV2Lesson: String,
        preservedBudget: Int,
        preservedQuiet: Bool,
        preservedDayBudget: Int,
        targetGateID: String,
        targetGateTitle: String
    ) {
        self.preservedCompleted = preservedCompleted
        self.deferredUnfinished = deferredUnfinished
        self.continuableDraftCount = continuableDraftCount
        self.deferredListeningReviewCount = deferredListeningReviewCount
        self.deferredSpeakingReviewCount = deferredSpeakingReviewCount
        self.activeListeningReviewCount = activeListeningReviewCount
        self.preservedV2Lesson = preservedV2Lesson
        self.preservedBudget = preservedBudget
        self.preservedQuiet = preservedQuiet
        self.preservedDayBudget = preservedDayBudget
        self.targetGateID = targetGateID
        self.targetGateTitle = targetGateTitle
    }
}

public struct StageQuickPracticeBatch: Equatable, Sendable, Identifiable {
    public var quickSessionID: String
    public var gateID: String
    public var minutes: Int
    public var items: [StageItem]

    public var id: String { quickSessionID }

    public init(quickSessionID: String, gateID: String, minutes: Int, items: [StageItem]) {
        self.quickSessionID = quickSessionID
        self.gateID = gateID
        self.minutes = minutes
        self.items = items
    }

    public var contextRef: String { quickSessionID }
}

private struct StageCandidateStep {
    var sourceKind: String
    var sourceID: String
    var title: String
    var objectiveID: String
    var ability: String
    var family: String
    var variantGroup: String
    var sourceVersion: String
    var categorySeconds: Int
    var inheritedAttemptNS: String? = nil
    var inheritedAttemptID: String? = nil

    var inheritanceKey: String { "\(sourceKind)|\(sourceID)" }
}

/// 阶段主线排课与主线切换适配器。
/// 复用 eos2_plan / eos2_step（rules_version 前缀 stage.plan/），绝不删除计划、绝不改 review_task 到期日/状态、
/// 绝不写 Gxx 到 v2_lesson、绝不触碰 breakpoint 与 namespace='eos2' 的作答关联。
public final class StagePlanAdapter: @unchecked Sendable {
    public let userDB: UserDatabase
    public let catalog: StageCatalog
    public let progress: StageProgressService

    public static let rulesPrefix = "stage.plan/"
    public static let stageSourceKinds: Set<String> = ["stage_review", "stage_vocab", "stage_teaching", "stage_practice", "stage_wrapup"]
    public static let supportedMinutes: Set<Int> = [5, 15, 30, 60]

    public init(userDB: UserDatabase, catalog: StageCatalog, progress: StageProgressService) {
        self.userDB = userDB
        self.catalog = catalog
        self.progress = progress
    }

    public var isFoundationMainline: Bool { progress.profile().isFoundationMainline }

    // MARK: - 主线切换预览（只读）

    public func previewSwitchToFoundation(day: String = DayClock.dayKey(), now: Date = Date()) -> StageSwitchPreview {
        let fallback = StageSwitchPreview(
            preservedCompleted: [], deferredUnfinished: [], continuableDraftCount: 0,
            deferredListeningReviewCount: 0, deferredSpeakingReviewCount: 0, activeListeningReviewCount: 0,
            preservedV2Lesson: "", preservedBudget: 60, preservedQuiet: false, preservedDayBudget: 60,
            targetGateID: "G01", targetGateTitle: ""
        )
        return (try? userDB.queue.read { db -> StageSwitchPreview in
            let profile = self.progress.profile(in: db)
            let gateID = profile.currentGateID
            let gateTitle = self.catalog.gate(id: gateID)?.title ?? gateID
            let v2Lesson = StageProgressService.preferenceValue(in: db, key: "v2_lesson") ?? ""
            let v2Budget = StageProgressService.intPreference(in: db, key: "v2_budget", default: 60)
            let v2Quiet = StageProgressService.boolPreference(in: db, key: "v2_quiet", default: false)
            let dayBudget = StageProgressService.intPreference(in: db, key: "day_budget_minutes", default: v2Budget)

            var completed: [StageSwitchStepSummary] = []
            var unfinished: [StageSwitchStepSummary] = []
            if let planRow = try Row.fetchOne(db, sql: "SELECT plan_id FROM eos2_plan WHERE day_key = ? AND status = 'active' ORDER BY revision DESC LIMIT 1", arguments: [day]) {
                let planID: String = planRow["plan_id"]
                let rows = try Row.fetchAll(db, sql: "SELECT * FROM eos2_step WHERE plan_id = ? ORDER BY position", arguments: [planID])
                for r in rows {
                    let step = self.mapStep(r)
                    let summary = StageSwitchStepSummary(
                        stepID: step.stepID, sourceKind: step.sourceKind, sourceID: step.sourceID,
                        title: self.stepTitle(sourceKind: step.sourceKind, sourceID: step.sourceID),
                        status: step.status, attemptNamespace: step.attemptNamespace, attemptID: step.attemptID
                    )
                    if step.status == "done" { completed.append(summary) }
                    else if step.status != "deferred" { unfinished.append(summary) }
                }
            }

            let drafts = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM learning_record WHERE submitted_at IS NULL AND (source_family IS NULL OR source_family NOT LIKE 'stage.%')") ?? 0
            let isFoundationTarget = self.catalog.isFoundationGate(gateID)
            let deferredListen = isFoundationTarget
                ? (try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task WHERE state = 'active' AND ability = 'listening' AND due_day <= ?", arguments: [day]) ?? 0)
                : 0
            let deferredSpeak = isFoundationTarget
                ? (try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task WHERE state = 'active' AND ability IN ('speaking','pronunciation') AND due_day <= ?", arguments: [day]) ?? 0)
                : 0
            let activeListen = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task WHERE state = 'active' AND ability = 'listening'") ?? 0

            return StageSwitchPreview(
                preservedCompleted: completed, deferredUnfinished: unfinished,
                continuableDraftCount: drafts,
                deferredListeningReviewCount: deferredListen,
                deferredSpeakingReviewCount: deferredSpeak,
                activeListeningReviewCount: activeListen,
                preservedV2Lesson: v2Lesson, preservedBudget: v2Budget, preservedQuiet: v2Quiet, preservedDayBudget: dayBudget,
                targetGateID: gateID, targetGateTitle: gateTitle
            )
        }) ?? fallback
    }

    // MARK: - 设为今日主线（单写事务，失败整体回滚）

    @discardableResult
    public func activateFoundationMainline(
        minutes: Int? = nil,
        day: String = DayClock.dayKey(),
        now: Date = Date(),
        transactionHook: ((Database) throws -> Void)? = nil
    ) throws -> V2Plan {
        let ts = now.timeIntervalSince1970
        return try userDB.queue.write { db in
            let profile = self.progress.profile(in: db)
            var snapshot = profile.textbookSnapshot
            if !profile.isFoundationMainline {
                let v2BudgetRaw = StageProgressService.intPreference(in: db, key: "v2_budget", default: 60)
                let snap = StageTextbookSnapshot(
                    v2Lesson: StageProgressService.preferenceValue(in: db, key: "v2_lesson") ?? "",
                    v2Budget: Self.supportedMinutes.contains(v2BudgetRaw) ? v2BudgetRaw : 60,
                    v2Quiet: StageProgressService.boolPreference(in: db, key: "v2_quiet", default: false),
                    dayBudgetMinutes: StageProgressService.intPreference(in: db, key: "day_budget_minutes", default: v2BudgetRaw),
                    sessionMinutes: StageProgressService.intPreference(in: db, key: "session_minutes", default: 30),
                    cannotSpeak: StageProgressService.boolPreference(in: db, key: "cannot_speak", default: false),
                    cannotListen: StageProgressService.boolPreference(in: db, key: "cannot_listen", default: false),
                    activePlanID: (try? String.fetchOne(db, sql: "SELECT plan_id FROM eos2_plan WHERE day_key = ? AND status = 'active' ORDER BY revision DESC LIMIT 1", arguments: [day])) ?? ""
                )
                try self.progress.writeTextbookSnapshot(in: db, snap, now: now)
                snapshot = snap
            }

            let currentPrefBudget = StageProgressService.intPreference(in: db, key: "v2_budget", default: 30)
            let chosenMinutes = minutes.flatMap { Self.supportedMinutes.contains($0) ? $0 : nil }
                ?? (profile.isFoundationMainline && Self.supportedMinutes.contains(currentPrefBudget) ? currentPrefBudget : nil)
                ?? (snapshot.map { Self.supportedMinutes.contains($0.v2Budget) ? $0.v2Budget : nil } ?? nil)
                ?? 30
            let budget = self.catalog.budget(minutes: chosenMinutes)
            try db.execute(
                sql: "INSERT INTO preference(key, value, updated_at) VALUES ('v2_budget', ?, ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at",
                arguments: [String(chosenMinutes), ts]
            )

            // 继承今天所有阶段计划里已完成的步骤本身（原回执与原预计秒数），重排后仍留在新队列中，既不丢今日小结证据也不重复发已做练习。
            let doneRows = try Row.fetchAll(db, sql: """
                SELECT s.source_kind, s.source_id, s.objective_id, s.ability, s.family, s.variant_group, s.source_version, s.expected_seconds, s.attempt_ns, s.attempt_id
                FROM eos2_step s JOIN eos2_plan p ON p.plan_id = s.plan_id
                WHERE p.day_key = ? AND p.rules_version LIKE 'stage.plan/%' AND s.status = 'done'
                ORDER BY s.updated_at ASC, p.revision ASC, s.position ASC
                """, arguments: [day])
            var preservedDone: [StageCandidateStep] = []
            var seenDoneKeys = Set<String>()
            var seenAttemptTokens = Set<String>()
            for r in doneRows {
                let sk: String = r["source_kind"]
                guard Self.stageSourceKinds.contains(sk) else { continue }
                guard let ns: String = r["attempt_ns"], let aid: String = r["attempt_id"] else { continue }
                let c = StageCandidateStep(
                    sourceKind: sk, sourceID: r["source_id"], title: "",
                    objectiveID: r["objective_id"], ability: r["ability"],
                    family: r["family"], variantGroup: r["variant_group"], sourceVersion: r["source_version"],
                    categorySeconds: max(1, r["expected_seconds"] as Int),
                    inheritedAttemptNS: ns, inheritedAttemptID: aid
                )
                let token = "\(ns)|\(aid)"
                guard !seenDoneKeys.contains(c.inheritanceKey), !seenAttemptTokens.contains(token) else { continue }
                seenDoneKeys.insert(c.inheritanceKey)
                seenAttemptTokens.insert(token)
                preservedDone.append(c)
            }

            // 归档当天活跃计划（绝不 DELETE 计划）。
            try db.execute(sql: "UPDATE eos2_plan SET status = 'archived' WHERE day_key = ? AND status = 'active'", arguments: [day])
            let nextRevision = (try Int.fetchOne(db, sql: "SELECT COALESCE(MAX(revision), 0) + 1 FROM eos2_plan WHERE day_key = ?", arguments: [day])) ?? 1
            let planID = "stage.\(day).r\(nextRevision)"
            let quiet = StageProgressService.boolPreference(in: db, key: "v2_quiet", default: snapshot?.v2Quiet ?? false)
            let rulesVersion = "\(Self.rulesPrefix)1"

            try db.execute(
                sql: "INSERT INTO eos2_plan(plan_id, day_key, revision, minutes, quiet, status, rules_version, created_at) VALUES (?,?,?,?,?, 'active', ?, ?)",
                arguments: [planID, day, nextRevision, budget.minutes, quiet ? 1 : 0, rulesVersion, ts]
            )

            let doneKeys = Set(preservedDone.map(\.inheritanceKey))
            let freshCandidates = self.buildCandidates(in: db, budget: budget, profile: profile, excludingDoneKeys: doneKeys)
            let mergedCandidates = (preservedDone + freshCandidates).enumerated().sorted { a, b in
                let ra = self.categoryRank(a.element.sourceKind)
                let rb = self.categoryRank(b.element.sourceKind)
                if ra != rb { return ra < rb }
                let da = a.element.inheritedAttemptID != nil ? 0 : 1
                let dbDone = b.element.inheritedAttemptID != nil ? 0 : 1
                if da != dbDone { return da < dbDone }
                return a.offset < b.offset
            }.map(\.element)

            var position = 0
            for c in mergedCandidates {
                let stepID = "\(planID)#\(position)"
                let isInheritedDone = c.inheritedAttemptID != nil
                let status = isInheritedDone ? "done" : "ready"
                try db.execute(
                    sql: """
                    INSERT INTO eos2_step(
                        step_id, plan_id, position, objective_id, ability,
                        source_kind, source_id, source_version, family, variant_group,
                        expected_seconds, status, substitute_for, attempt_ns, attempt_id, updated_at
                    ) VALUES (?,?,?,?,?,?,?,?,?,?,?, ?, NULL, ?, ?, ?)
                    """,
                    arguments: [
                        stepID, planID, position, c.objectiveID, c.ability,
                        c.sourceKind, c.sourceID, c.sourceVersion, c.family, c.variantGroup,
                        max(1, c.categorySeconds), status, c.inheritedAttemptNS, c.inheritedAttemptID, ts
                    ]
                )
                position += 1
            }

            try self.progress.setActiveSource(in: db, activeSource: "foundation", started: true, now: now)
            try transactionHook?(db)
            guard let plan = self.fetchPlan(in: db, planID: planID) else {
                throw V2PlanError.database("阶段计划创建后读取失败：\(planID)")
            }
            return plan
        }
    }

    // MARK: - 切回教材主线（单写事务）

    public func switchBackToTextbook(day: String = DayClock.dayKey(), now: Date = Date(), transactionHook: ((Database) throws -> Void)? = nil) throws {
        let ts = now.timeIntervalSince1970
        try userDB.queue.write { db in
            let profile = self.progress.profile(in: db)
            let snap = profile.textbookSnapshot

            try db.execute(sql: "UPDATE eos2_plan SET status = 'archived' WHERE day_key = ? AND status = 'active' AND rules_version LIKE 'stage.plan/%'", arguments: [day])

            if let snap {
                if !snap.v2Lesson.isEmpty, self.catalog.gate(id: snap.v2Lesson) == nil {
                    try StageProgressService.writePreference(in: db, key: "v2_lesson", value: snap.v2Lesson, now: now)
                }
                try StageProgressService.writePreference(in: db, key: "v2_budget", value: "\(Self.supportedMinutes.contains(snap.v2Budget) ? snap.v2Budget : 60)", now: now)
                try StageProgressService.writePreference(in: db, key: "v2_quiet", value: snap.v2Quiet ? "1" : "0", now: now)
                try StageProgressService.writePreference(in: db, key: "day_budget_minutes", value: "\(snap.dayBudgetMinutes)", now: now)
                try StageProgressService.writePreference(in: db, key: "session_minutes", value: "\(snap.sessionMinutes)", now: now)
                try StageProgressService.writePreference(in: db, key: "cannot_speak", value: snap.cannotSpeak ? "1" : "0", now: now)
                try StageProgressService.writePreference(in: db, key: "cannot_listen", value: snap.cannotListen ? "1" : "0", now: now)

                // 恢复切换前的教材计划为 active（不新建、不覆盖草稿与复习日期）。
                var restoredPlanID = snap.activePlanID
                let existing = try String.fetchOne(db, sql: "SELECT plan_id FROM eos2_plan WHERE day_key = ? AND plan_id = ? AND rules_version LIKE 'eos2.plan/%' LIMIT 1", arguments: [day, restoredPlanID])
                if existing == nil {
                    restoredPlanID = (try String.fetchOne(db, sql: "SELECT plan_id FROM eos2_plan WHERE day_key = ? AND rules_version LIKE 'eos2.plan/%' ORDER BY revision DESC LIMIT 1", arguments: [day])) ?? ""
                }
                if !restoredPlanID.isEmpty {
                    try db.execute(sql: "UPDATE eos2_plan SET status = 'active' WHERE plan_id = ? AND day_key = ?", arguments: [restoredPlanID, day])
                }
            }

            try self.progress.setActiveSource(in: db, activeSource: "textbook", started: true, now: now)
            try transactionHook?(db)
        }
    }

    // MARK: - 计划读取与行映射

    public func activeStagePlan(day: String = DayClock.dayKey()) -> V2Plan? {
        try? userDB.queue.read { db -> V2Plan? in
            guard let row = try Row.fetchOne(db, sql: "SELECT plan_id FROM eos2_plan WHERE day_key = ? AND status = 'active' AND rules_version LIKE 'stage.plan/%' ORDER BY revision DESC LIMIT 1", arguments: [day]) else { return nil }
            let planID: String = row["plan_id"]
            return self.fetchPlan(in: db, planID: planID)
        }
    }

    public func activePlan(day: String = DayClock.dayKey()) -> V2Plan? {
        try? userDB.queue.read { db -> V2Plan? in
            guard let row = try Row.fetchOne(db, sql: "SELECT plan_id FROM eos2_plan WHERE day_key = ? AND status = 'active' ORDER BY revision DESC LIMIT 1", arguments: [day]) else { return nil }
            let planID: String = row["plan_id"]
            return self.fetchPlan(in: db, planID: planID)
        }
    }

    public func activePlanIsStage(day: String = DayClock.dayKey()) -> Bool {
        (try? userDB.queue.read { db -> Bool in
            let rv = try? String.fetchOne(db, sql: "SELECT rules_version FROM eos2_plan WHERE day_key = ? AND status = 'active' LIMIT 1", arguments: [day])
            return rv?.hasPrefix(Self.rulesPrefix) ?? false
        }) ?? false
    }

    public func step(stepID: String) -> V2PlanStep? {
        try? userDB.queue.read { db -> V2PlanStep? in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM eos2_step WHERE step_id = ?", arguments: [stepID]) else { return nil }
            return self.mapStep(row)
        }
    }

    private func fetchPlan(in db: Database, planID: String) -> V2Plan? {
        guard let row = try? Row.fetchOne(db, sql: "SELECT * FROM eos2_plan WHERE plan_id = ?", arguments: [planID]) else { return nil }
        let steps = (try? Row.fetchAll(db, sql: "SELECT * FROM eos2_step WHERE plan_id = ? ORDER BY position", arguments: [planID]).map { self.mapStep($0) }) ?? []
        return V2Plan(
            planID: row["plan_id"], dayKey: row["day_key"], revision: row["revision"],
            minutes: row["minutes"], quiet: (row["quiet"] as Int) != 0,
            rulesVersion: row["rules_version"], createdAt: row["created_at"], steps: steps
        )
    }

    private func mapStep(_ row: Row) -> V2PlanStep {
        let sourceKind: String = row["source_kind"]
        let sourceID: String = row["source_id"]
        let item: StageItem? = sourceKind == "stage_practice" ? catalog.item(id: sourceID) : nil
        let section: StageSection? = sectionForSource(sourceKind: sourceKind, sourceID: sourceID)
        return V2PlanStep(
            stepID: row["step_id"], planID: row["plan_id"], position: row["position"],
            sourceKind: sourceKind, sourceID: sourceID,
            stepKey: sourceKind == "stage_review" ? nil : sourceID,
            questionID: item?.id ?? section?.id ?? sourceID,
            objectiveID: row["objective_id"],
            ability: row["ability"],
            family: row["family"], variantGroup: row["variant_group"],
            expectedSeconds: row["expected_seconds"], status: row["status"],
            substituteFor: row["substitute_for"],
            attemptNamespace: row["attempt_ns"], attemptID: row["attempt_id"],
            updatedAt: row["updated_at"]
        )
    }

    private func sectionForSource(sourceKind: String, sourceID: String) -> StageSection? {
        switch sourceKind {
        case "stage_practice":
            return catalog.item(id: sourceID).flatMap { catalog.section(id: $0.sectionId) }
        default:
            if let sec = catalog.section(id: sourceID) { return sec }
            return catalog.sections(gateID: "G04", requiredOnly: true).first
        }
    }

    private func stepTitle(sourceKind: String, sourceID: String) -> String {
        switch sourceKind {
        case "stage_teaching":
            let t = catalog.section(id: sourceID)?.title ?? sourceID
            return "阶段讲解 · \(t)"
        case "stage_practice":
            return catalog.item(id: sourceID)?.prompt ?? "阶段练习"
        case "stage_review":
            return "阶段复习 · \(catalog.section(id: sourceID)?.title ?? sourceID)"
        case "stage_vocab":
            if let st = catalog.allStarterItems.first(where: { $0.wordId == sourceID }) {
                return "起步词汇 · \(st.headword)"
            }
            return "词汇 · \(sourceID)"
        case "stage_wrapup":
            return "错因与小结 · \(catalog.section(id: sourceID)?.title ?? sourceID)"
        case "review":
            return "到期复习（已保留）"
        default:
            return sourceID
        }
    }

    public func stepTitle(_ step: V2PlanStep) -> String {
        stepTitle(sourceKind: step.sourceKind, sourceID: step.sourceID)
    }

    public func sectionForStep(_ step: V2PlanStep) -> StageSection? {
        switch step.sourceKind {
        case "stage_practice":
            return catalog.item(id: step.sourceID).flatMap { catalog.section(id: $0.sectionId) }
        case "stage_review", "stage_teaching", "stage_wrapup":
            return catalog.section(id: step.sourceID)
        case "stage_vocab":
            return catalog.sections(gateID: "G04", requiredOnly: true).first
        default:
            return nil
        }
    }

    public func planItemForStep(_ step: V2PlanStep) -> StageItem? {
        guard step.sourceKind == "stage_practice" else { return nil }
        return catalog.item(id: step.sourceID)
    }

    // MARK: - 两入口恢复同一尝试

    /// 从今日计划或阶段小节入口进入同一计划步骤：恢复同一个未提交 attempt（不新建重复尝试）。
    public func startOrResumePlanStep(_ step: V2PlanStep, now: Date = Date()) throws -> StartedStageAttempt {
        switch step.sourceKind {
        case "stage_teaching":
            guard let sec = catalog.section(id: step.sourceID) else { throw StageError.sectionNotFound(step.sourceID) }
            return try progress.startOrResumeAttempt(
                item: StageProgressService.teachingItem(for: sec), context: .teaching,
                contextRef: sec.id, stepID: step.stepID, resumeExisting: true, now: now
            )
        case "stage_practice":
            guard let item = catalog.item(id: step.sourceID) else { throw StageError.itemMissing(step.sourceID) }
            return try progress.startOrResumeAttempt(
                item: item, context: .plan, contextRef: item.sectionId,
                stepID: step.stepID, resumeExisting: true, now: now
            )
        case "stage_vocab":
            let starter = catalog.allStarterItems.first(where: { $0.wordId == step.sourceID })
                ?? progress.starterSnapshot().words.first?.item
            guard let st = starter else { throw StageError.itemMissing(step.sourceID) }
            let item = progress.starterRecallItem(for: st)
            return try progress.startOrResumeAttempt(
                item: item, context: .plan, contextRef: item.sectionId,
                stepID: step.stepID, resumeExisting: true, now: now
            )
        default:
            guard let sec = sectionForStep(step) else { throw StageError.sectionNotFound(step.sourceID) }
            let candidate = sec.practice.first ?? sec.transfer.first
            guard let item = candidate else { throw StageError.itemMissing(sec.id) }
            return try progress.startOrResumeAttempt(
                item: item, context: .plan, contextRef: sec.id,
                stepID: step.stepID, resumeExisting: true, now: now
            )
        }
    }

    // MARK: - 候选生成与时长分配

    private func categoryRank(_ kind: String) -> Int {
        switch kind {
        case "stage_review": return 0
        case "stage_vocab": return 1
        case "stage_teaching": return 2
        case "stage_practice": return 3
        case "stage_wrapup": return 4
        default: return 5
        }
    }

    private func buildCandidates(in db: Database, budget: StageBudget, profile: StageProfileState, excludingDoneKeys: Set<String> = []) -> [StageCandidateStep] {
        let gateID = profile.currentGateID
        let gateNumber = Int(gateID.dropFirst()) ?? 99
        let isFoundation = gateNumber <= 28 || catalog.isFoundationGate(gateID)
        let cannotListen = StageProgressService.boolPreference(in: db, key: "cannot_listen", default: false)
        let cannotSpeak = StageProgressService.boolPreference(in: db, key: "cannot_speak", default: false)
        let installed = progress.starterSnapshot(in: db).installedPackIDs

        func deliverableForPlan(_ item: StageItem) -> Bool {
            if item.type == "freeSentence" { return false }
            if isFoundation {
                return !StageFoundationRules.violatesFoundationBoundary(item)
            }
            if item.prompt.contains("录音") || item.prompt.contains("录下来") { return false }
            if item.requiresListeningEvidence {
                guard item.isAudioDelivered, !cannotListen else { return false }
            }
            if cannotSpeak && item.type == "speakingResponse" { return false }
            return true
        }

        let sections = catalog.sections(gateID: gateID, requiredOnly: true)
        let targetSection = sections.first(where: { $0.id == profile.currentSectionID })
            ?? sections.first(where: { !progress.sectionProgress(in: db, section: $0).isLearned })
            ?? sections.first
        guard let currentSection = targetSection ?? catalog.firstSection(gateID: gateID) else { return [] }

        // 今日已完成的阶段步骤来源，尽量避免再次排入（继承仍兜底）。
        var doneToday = Set<String>()
        if let rows = try? Row.fetchAll(db, sql: """
            SELECT s.source_kind, s.source_id FROM eos2_step s JOIN eos2_plan p ON p.plan_id = s.plan_id
            WHERE p.day_key = ? AND p.rules_version LIKE 'stage.plan/%' AND s.status = 'done'
            """, arguments: [DayClock.dayKey()]) {
            for r in rows {
                let sk: String = r["source_kind"]
                let sid: String = r["source_id"]
                doneToday.insert("\(sk)|\(sid)")
            }
        }

        var result: [StageCandidateStep] = []

        // 1) 旧知识回忆：仅阶段到期复习（review_task 原样保留，不改 due_day/state；G01–G28 绝不注入经典听力复习）。
        if budget.review > 0 {
            let reviewSecTotal = budget.review * 60
            let dueSections: [String] = (try? String.fetchAll(db, sql: """
                SELECT target_id FROM review_task
                WHERE target_kind = 'stage_section' AND state = 'active' AND due_day <= ?
                ORDER BY due_day, id LIMIT 4
                """, arguments: [DayClock.dayKey()])) ?? []
            var reviewSections = dueSections.filter { !excludingDoneKeys.contains("stage_review|\($0)") }
            if reviewSections.count < max(1, budget.review / 2) {
                let extra = sections.map(\.id).filter { !reviewSections.contains($0) && !excludingDoneKeys.contains("stage_review|\($0)") }
                reviewSections.append(contentsOf: extra.prefix(max(1, budget.review / 2) - reviewSections.count))
            }
            reviewSections = Array(reviewSections.prefix(max(1, min(4, budget.review)))).filter { !excludingDoneKeys.contains("stage_review|\($0)") }
            let per = max(1, reviewSecTotal / max(1, reviewSections.count))
            for (i, sid) in reviewSections.enumerated() {
                let secTitle = catalog.section(id: sid)?.title ?? sid
                result.append(StageCandidateStep(
                    sourceKind: "stage_review", sourceID: sid, title: secTitle,
                    objectiveID: sid, ability: Ability.reading.rawValue,
                    family: "stage.review.\(gateID)", variantGroup: "stage.review.\(sid)",
                    sourceVersion: catalog.contentVersion,
                    categorySeconds: i == 0 ? reviewSecTotal - per * (reviewSections.count - 1) : per
                ))
            }
        }

        // 2) 单词：起步小批离线可学词（未装包但有内置离线词卡的词同样可学）。
        if budget.vocab > 0 {
            let vocabSecTotal = budget.vocab * 60
            let starterSnap = progress.starterSnapshot(in: db, installedPackIDs: installed)
            let notDoneWord: (String) -> Bool = { !excludingDoneKeys.contains("stage_vocab|\($0)") }
            let readyWords = starterSnap.words.filter { $0.canLearnOffline && !$0.satisfied && notDoneWord($0.item.wordId) }.map(\.item)
            let fallbackWords = readyWords.isEmpty ? starterSnap.words.filter { $0.canLearnOffline && notDoneWord($0.item.wordId) }.map(\.item) : readyWords
            let wantedCount = max(1, min(4, budget.vocab / 2))
            let chosenWords = Array(fallbackWords.prefix(wantedCount))
            let per = max(1, vocabSecTotal / max(1, chosenWords.count))
            for (i, w) in chosenWords.enumerated() {
                result.append(StageCandidateStep(
                    sourceKind: "stage_vocab", sourceID: w.wordId, title: w.headword,
                    objectiveID: currentSection.id, ability: Ability.spelling.rawValue,
                    family: "starter.\(w.packId)", variantGroup: w.wordId,
                    sourceVersion: catalog.contentVersion,
                    categorySeconds: i == 0 ? vocabSecTotal - per * (chosenWords.count - 1) : per
                ))
            }
        }

        // 3) 当前关讲解。
        if budget.teaching > 0, !excludingDoneKeys.contains("stage_teaching|\(currentSection.id)") {
            result.append(StageCandidateStep(
                sourceKind: "stage_teaching", sourceID: currentSection.id, title: currentSection.title,
                objectiveID: currentSection.id,
                ability: StageProgressService.canonicalSectionAbility(currentSection, gateID: gateID).rawValue,
                family: "stage.teaching.\(currentSection.id)", variantGroup: currentSection.id,
                sourceVersion: catalog.contentVersion, categorySeconds: budget.teaching * 60
            ))
        }

        // 4) 独立尝试（只取小节 practice / transfer，绝不消耗 checkItems）。
        if budget.practice > 0 {
            let pracSecTotal = budget.practice * 60
            var pool: [StageItem] = []
            let orderedSections = [currentSection] + sections.filter { $0.id != currentSection.id }
            for sec in orderedSections {
                pool.append(contentsOf: (sec.practice + sec.transfer).filter { deliverableForPlan($0) && !excludingDoneKeys.contains("stage_practice|\($0.id)") })
            }
            let priorSubmitted = Set(((try? String.fetchAll(db, sql: "SELECT DISTINCT item_id FROM stage_attempt WHERE submitted_at IS NOT NULL")) ?? []))
            let fresh = pool.filter { !priorSubmitted.contains($0.id) && !doneToday.contains("stage_practice|\($0.id)") }
            let orderedPool = fresh + pool.filter { !fresh.contains($0) && !doneToday.contains("stage_practice|\($0.id)") }
            var picked: [StageItem] = []
            var seenIDs = Set<String>()
            let wantedCount = max(1, min(6, budget.practice))
            for item in orderedPool where picked.count < wantedCount {
                guard !seenIDs.contains(item.id) else { continue }
                seenIDs.insert(item.id)
                picked.append(item)
            }
            let per = max(1, pracSecTotal / max(1, picked.count))
            for (i, item) in picked.enumerated() {
                result.append(StageCandidateStep(
                    sourceKind: "stage_practice", sourceID: item.id, title: item.prompt,
                    objectiveID: item.sectionId,
                    ability: StageProgressService.ability(for: item, gateID: gateID).rawValue,
                    family: item.itemFamilyId, variantGroup: item.exposureGroup,
                    sourceVersion: catalog.itemVersion(item),
                    categorySeconds: i == 0 ? pracSecTotal - per * (picked.count - 1) : per
                ))
            }
        }

        // 5) 错因与小结。
        if budget.wrapUp > 0, !excludingDoneKeys.contains("stage_wrapup|\(currentSection.id)") {
            result.append(StageCandidateStep(
                sourceKind: "stage_wrapup", sourceID: currentSection.id, title: currentSection.title,
                objectiveID: currentSection.id, ability: Ability.writing.rawValue,
                family: "stage.wrapup.\(currentSection.id)", variantGroup: currentSection.id,
                sourceVersion: catalog.contentVersion, categorySeconds: budget.wrapUp * 60
            ))
        }

        return result
    }

    // MARK: - 5 分钟快练（完成即停、新尝试号、不标计划完成）

    public func quickPracticeBatch(gateID: String, minutes: Int = 5, count: Int = 4, now: Date = Date()) -> StageQuickPracticeBatch {
        let sessionID = "sq." + UUID().uuidString.lowercased()
        let gate = catalog.gate(id: gateID)
        let resolvedGateID = gate?.id ?? "G01"
        let gateNumber = Int(resolvedGateID.dropFirst()) ?? 99
        let isFoundation = gateNumber <= 28 || catalog.isFoundationGate(resolvedGateID)
        let cannotListen = (try? userDB.queue.read { db in StageProgressService.boolPreference(in: db, key: "cannot_listen", default: false) }) ?? false

        func allowed(_ item: StageItem) -> Bool {
            if isFoundation { return !StageFoundationRules.violatesFoundationBoundary(item) }
            if item.prompt.contains("录音") || item.prompt.contains("录下来") { return false }
            if item.requiresListeningEvidence { return item.isAudioDelivered && !cannotListen }
            if item.type == "freeSentence" { return false }
            return true
        }

        let priorSubmitted = Set(((try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT DISTINCT item_id FROM stage_attempt WHERE submitted_at IS NOT NULL")
        }) ?? []))

        var all: [StageItem] = []
        for sec in catalog.sections(gateID: resolvedGateID) {
            all.append(contentsOf: (sec.practice + sec.transfer).filter(allowed))
        }
        let fresh = all.filter { !priorSubmitted.contains($0.id) }
        let ordered = fresh + all.filter { !fresh.contains($0) }
        var seen = Set<String>()
        var picked: [StageItem] = []
        for item in ordered where picked.count < max(1, min(8, count)) {
            if seen.insert(item.id).inserted { picked.append(item) }
        }
        return StageQuickPracticeBatch(quickSessionID: sessionID, gateID: resolvedGateID, minutes: minutes, items: picked)
    }

    public func startQuickAttempt(item: StageItem, batch: StageQuickPracticeBatch, now: Date = Date()) throws -> StartedStageAttempt {
        try progress.startOrResumeAttempt(item: item, context: .quick, contextRef: batch.quickSessionID, resumeExisting: false, now: now)
    }
}
