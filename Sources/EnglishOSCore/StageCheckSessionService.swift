import Foundation
import GRDB

public struct StageCheckSessionInfo: Equatable, Sendable {
    public var sessionID: String
    public var scope: StageCheckScope
    public var mode: StageCheckMode
    public var scopeID: String
    public var isSkipLevel: Bool
    public var status: StageCheckStatus
    public var requiredTotal: Int
    public var requiredCorrect: Int
    public var itemIDs: [String]
    public var keyItemIDs: [String]
    public var attemptIDs: [Int: String]
    public var targetGateIDs: [String]
    public var requiredGateIDs: [String]
    public var notes: [String]
    public var result: StageCheckResult?
    public var createdAt: Double
    public var updatedAt: Double
    public var completedAt: Double?

    public var shortage: Int { max(0, requiredTotal - itemIDs.count) }
    public var isFinalized: Bool { completedAt != nil || status != .inProgress }

    public func itemID(at slot: Int) -> String? {
        guard slot >= 0, slot < itemIDs.count else { return nil }
        return itemIDs[slot]
    }

    public func attemptID(at slot: Int) -> String? { attemptIDs[slot] }
}

private struct StageCheckSessionScopePayload: Codable {
    var target: [String]
    var required: [String]
    var sections: [String]
    var notes: [String]
    var audioAvailable: Bool
    var cannotListen: Bool
    var cannotSpeak: Bool
}

/// 关卡/阶段/跳级检查会话：固定分母、槽位新尝试号、缺题/设备/争议换题、幂等结算与「回看原因」。
/// 绝不写 knowledge_mastery、origin='auto' 的 review_task 或 eos2_attempt_link，也不直接写 study_interval。
public final class StageCheckSessionService: @unchecked Sendable {
    public let userDB: UserDatabase
    public let catalog: StageCatalog
    public let progress: StageProgressService

    public init(userDB: UserDatabase, catalog: StageCatalog, progress: StageProgressService) {
        self.userDB = userDB
        self.catalog = catalog
        self.progress = progress
    }

    public static func newSessionID() -> String { "sc." + UUID().uuidString.lowercased() }

    // MARK: - 开启会话

    public func start(
        scope: StageCheckScope,
        mode: StageCheckMode,
        scopeID: String,
        isSkipLevel: Bool = false,
        conditions: StageCheckConditions? = nil,
        now: Date = Date()
    ) throws -> StageCheckSessionInfo {
        let sessionID = Self.newSessionID()
        let effective = effectiveConditions(base: conditions)
        let skipped = progress.skippedGateIDs()
        let exposure = exposureSnapshot()

        let plan = StageCheckEvaluator.makePlan(
            catalog: catalog,
            request: StageCheckPoolRequest(
                scope: scope, mode: mode, scopeID: scopeID, isSkipLevel: isSkipLevel,
                skippedGateIDs: skipped,
                priorAttemptItemIDs: exposure.priorItemIDs,
                exposedItemIDs: exposure.exposedItemIDs,
                exposedFamilies: exposure.exposedFamilies,
                exposedGroups: exposure.exposedGroups,
                conditions: effective
            )
        )

        let ts = now.timeIntervalSince1970
        let payload = StageCheckSessionScopePayload(
            target: plan.targetGateIDs, required: plan.requiredGateIDs,
            sections: Array(plan.allowedSectionIDs).sorted(), notes: plan.notes,
            audioAvailable: effective.audioAvailable, cannotListen: effective.cannotListen, cannotSpeak: effective.cannotSpeak
        )
        let gateJSON = JSONCoding.encodeString(payload)
        let itemJSON = JSONCoding.encodeString(plan.itemIDs)
        let keyJSON = JSONCoding.encodeString(plan.keyItemIDs)

        try userDB.queue.write { db in
            try db.execute(
                sql: """
                INSERT INTO stage_check_session(
                    session_id, scope, mode, scope_id, is_skip_level,
                    gate_ids_json, item_ids_json, key_item_ids_json, attempt_ids_json,
                    required_total, required_correct, status, result_json, created_at, updated_at
                ) VALUES (?,?,?,?,?,?,?,?, '{}', ?, ?, 'inProgress', '{}', ?, ?)
                """,
                arguments: [
                    sessionID, scope.rawValue, mode.rawValue, scopeID, isSkipLevel ? 1 : 0,
                    gateJSON, itemJSON, keyJSON, plan.requiredTotal, plan.requiredCorrect, ts, ts
                ]
            )
        }

        guard let info = loadSession(sessionID: sessionID) else {
            throw StageError.invalidState("检查会话创建后无法读取：\(sessionID)")
        }
        return info
    }

    /// 默认会话条件：读取用户「不能听/不能开口」偏好，强制剔除所有未交付音频的听力题。
    public func defaultConditions(audioAvailable: Bool = false) -> StageCheckConditions {
        let prefs = (try? userDB.queue.read { db in
            (
                StageProgressService.boolPreference(in: db, key: "cannot_listen", default: false),
                StageProgressService.boolPreference(in: db, key: "cannot_speak", default: false)
            )
        }) ?? (false, false)
        return StageCheckConditions(audioAvailable: audioAvailable, cannotListen: prefs.0, cannotSpeak: prefs.1, unavailableItemIDs: [])
    }

    private func effectiveConditions(base: StageCheckConditions?) -> StageCheckConditions {
        var c = base ?? defaultConditions(audioAvailable: false)
        for item in catalog.gates.flatMap(\.checkItems) where item.requiresListeningEvidence && !item.isAudioDelivered {
            c.unavailableItemIDs.insert(item.id)
        }
        if c.cannotListen {
            c.audioAvailable = false
        }
        return c
    }

    private func conditions(from payload: StageCheckSessionScopePayload) -> StageCheckConditions {
        effectiveConditions(base: StageCheckConditions(
            audioAvailable: payload.audioAvailable,
            cannotListen: payload.cannotListen,
            cannotSpeak: payload.cannotSpeak,
            unavailableItemIDs: []
        ))
    }

    private struct ExposureSnapshot {
        var priorItemIDs: Set<String>
        var exposedItemIDs: Set<String>
        var exposedFamilies: Set<String>
        var exposedGroups: Set<String>
    }

    private func exposureSnapshot() -> ExposureSnapshot {
        let result = try? userDB.queue.read { db -> ExposureSnapshot in
            let prior = Set(try String.fetchAll(db, sql: "SELECT DISTINCT item_id FROM stage_attempt WHERE submitted_at IS NOT NULL"))
            let exposed = Set(try String.fetchAll(db, sql: "SELECT DISTINCT item_id FROM stage_attempt"))
            let groups = Set(try String.fetchAll(db, sql: "SELECT DISTINCT variant_group FROM eos2_exposure WHERE origin = 'stage' AND event_kind IN ('answer', 'help', 'served')"))
            let families = Set(try String.fetchAll(db, sql: "SELECT DISTINCT family FROM eos2_exposure WHERE origin = 'stage' AND event_kind IN ('answer', 'help')"))
            return ExposureSnapshot(priorItemIDs: prior, exposedItemIDs: exposed, exposedFamilies: families, exposedGroups: groups)
        }
        return result ?? ExposureSnapshot(priorItemIDs: [], exposedItemIDs: [], exposedFamilies: [], exposedGroups: [])
    }

    // MARK: - 槽位作答尝试

    /// 为指定槽位取得作答尝试号：未提交则恢复原尝试；已提交则默认返回原回执（避免无意重答触发 priorSubmittedOnItem）。
    /// 只有显式 createNew = true 才为同一槽位题目换发新尝试号。
    public func attemptForSlot(sessionID: String, slot: Int, createNew: Bool = false, now: Date = Date()) throws -> String {
        let snapshot = try readSessionRow(sessionID: sessionID)
        guard snapshot.status == .inProgress, snapshot.completedAt == nil else {
            throw StageError.invalidState("检查会话已结束（\(snapshot.status.rawValue)），不能再作答。")
        }
        guard slot >= 0, slot < snapshot.itemIDs.count, let item = catalog.item(id: snapshot.itemIDs[slot]) else {
            throw StageError.itemMissing("第 \(slot + 1) 槽位缺合格题目（分母保持 \(snapshot.requiredTotal) 不变，可结算为暂不能验证）")
        }
        let itemID = item.id

        if !createNew, let existingID = snapshot.attemptIDs[slot] {
            let state = try userDB.queue.read { db -> (String, Double?)? in
                guard let r = try Row.fetchOne(db, sql: "SELECT item_id, submitted_at FROM stage_attempt WHERE attempt_id = ?", arguments: [existingID]) else { return nil }
                return (r["item_id"] ?? "", r["submitted_at"] as Double?)
            }
            if let state, state.0 == itemID {
                return existingID
            }
        }

        let started = try progress.startOrResumeAttempt(
            item: item, context: .check, contextRef: sessionID, slot: slot,
            resumeExisting: false, now: now
        )
        let ts = now.timeIntervalSince1970
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT status, attempt_ids_json FROM stage_check_session WHERE session_id = ?", arguments: [sessionID]) else {
                throw StageError.attemptNotFound(sessionID)
            }
            let status: String = row["status"]
            guard status == StageCheckStatus.inProgress.rawValue else { return }
            var map = Self.decodeStringIntMap(row["attempt_ids_json"] ?? "{}")
            map[slot] = started.attemptID
            try db.execute(
                sql: "UPDATE stage_check_session SET attempt_ids_json = ?, updated_at = ? WHERE session_id = ? AND status = 'inProgress'",
                arguments: [Self.encodeIntKeyMap(map), ts, sessionID]
            )
        }
        return started.attemptID
    }

    // MARK: - 换题（不降低分母）

    /// 用合格新题替换指定槽位：更新 item_ids、同步替换 key_item_ids、换发新 attemptID；原 attempt 行保留不删。
    /// 找不到合格新题时返回 false（原槽位保留，由结算按未评估处理，分母不变）。
    @discardableResult
    public func replaceSlotItem(sessionID: String, slot: Int, reason: String, now: Date = Date()) throws -> Bool {
        let snapshot = try readSessionRow(sessionID: sessionID)
        guard snapshot.status == .inProgress, snapshot.completedAt == nil else { return false }
        guard slot >= 0, slot < snapshot.requiredTotal else { return false }
        let oldItemID: String? = slot < snapshot.itemIDs.count ? snapshot.itemIDs[slot] : nil
        if slot >= snapshot.itemIDs.count, slot != snapshot.itemIDs.count { return false }
        let cond = conditions(from: snapshot.payload)
        let sectionsFromPayload = Set(snapshot.payload.sections)
        let allowedSectionIDs: Set<String> = sectionsFromPayload.isEmpty ? Set(snapshot.itemIDs.compactMap { catalog.item(id: $0)?.sectionId }) : sectionsFromPayload

        let gateIDs: [String]
        if snapshot.scope == .stage {
            let active = snapshot.payload.required.isEmpty ? snapshot.targetGateIDs : snapshot.payload.required
            gateIDs = active
        } else {
            gateIDs = snapshot.targetGateIDs.isEmpty ? [snapshot.scopeID] : snapshot.targetGateIDs
        }
        var pool: [StageItem] = []
        for gid in gateIDs {
            if let gate = catalog.gate(id: gid) {
                pool.append(contentsOf: gate.checkItems)
            }
        }

        let exposure = exposureSnapshot()
        let currentIDs = Set(snapshot.itemIDs)
        let remainingItems = snapshot.itemIDs.enumerated().compactMap { idx, id -> StageItem? in idx == slot ? nil : catalog.item(id: id) }
        let usedGroups = Set(remainingItems.map(\.exposureGroup))

        func dedupKey(_ item: StageItem) -> String {
            let np = StageGrader.normalize(item.prompt)
            if np.count >= 14 { return np }
            return np + "|" + item.options.map(\.text).sorted().joined(separator: "|")
        }
        let usedPrompts = Set(remainingItems.map(dedupKey))

        var candidates = pool.filter { item in
            guard item.id != oldItemID, !currentIDs.contains(item.id) else { return false }
            guard StageCheckEvaluator.isDeliverable(item, scope: snapshot.scope, conditions: cond, allowedSectionIDs: allowedSectionIDs) else { return false }
            if snapshot.mode == .formal {
                guard item.isApprovedForFormalCheck else { return false }
                if exposure.priorItemIDs.contains(item.id) || exposure.exposedItemIDs.contains(item.id) { return false }
                if exposure.exposedGroups.contains(item.exposureGroup) { return false }
            }
            guard !usedGroups.contains(item.exposureGroup), !usedPrompts.contains(dedupKey(item)) else { return false }
            return true
        }

        let wasKey = oldItemID.map { snapshot.keyItemIDs.contains($0) } ?? false
        if wasKey {
            // 关键槽位只换入关键题，找不到关键题则保留缺槽按未评估处理，不偷降关键项约束。
            candidates = candidates.filter(\.isKeyApplication)
        }
        // 优先覆盖尚未覆盖的必修关，其次保持关键项属性。
        let coveredGates = Set(remainingItems.compactMap { catalog.section(id: $0.sectionId)?.gateId })
        let uncoveredRequired = Set(snapshot.requiredGateIDs).subtracting(coveredGates)

        candidates.sort { a, b in
            let aKey = a.isKeyApplication == wasKey ? 0 : 1
            let bKey = b.isKeyApplication == wasKey ? 0 : 1
            if aKey != bKey { return aKey < bKey }
            let ag = itemGateID(a)
            let bg = itemGateID(b)
            let aCov = uncoveredRequired.contains(ag) ? 0 : 1
            let bCov = uncoveredRequired.contains(bg) ? 0 : 1
            if aCov != bCov { return aCov < bCov }
            if a.difficulty != b.difficulty { return a.difficulty < b.difficulty }
            return a.id < b.id
        }

        guard let chosen = candidates.first else {
            var payload = snapshot.payload
            payload.notes.append("第 \(slot + 1) 题（\(reason)）需换题但题库暂无合格新题，分母保持 \(snapshot.requiredTotal) 不变。")
            try userDB.queue.write { db in
                try db.execute(
                    sql: "UPDATE stage_check_session SET gate_ids_json = ?, updated_at = ? WHERE session_id = ? AND status = 'inProgress'",
                    arguments: [JSONCoding.encodeString(payload), now.timeIntervalSince1970, sessionID]
                )
            }
            return false
        }

        // 先在事务外创建新尝试（startOrResumeAttempt 自带写事务），再在单写事务内提交槽位映射。
        let started = try progress.startOrResumeAttempt(
            item: chosen, context: .check, contextRef: sessionID, slot: slot,
            resumeExisting: false, now: now
        )

        var replaced = false
        var payload = snapshot.payload
        payload.notes.append("第 \(slot + 1) 题因「\(reason)」换为合格新题 \(chosen.id)（新尝试号，分母保持 \(snapshot.requiredTotal) 不变）。")

        var newItemIDs = snapshot.itemIDs
        if slot < newItemIDs.count {
            newItemIDs[slot] = chosen.id
        } else {
            newItemIDs.append(chosen.id)
        }
        var newKeyIDs = snapshot.keyItemIDs
        if wasKey, let oldItemID, let kIdx = newKeyIDs.firstIndex(of: oldItemID) {
            newKeyIDs[kIdx] = chosen.id
        }

        var map = snapshot.attemptIDs
        map[slot] = started.attemptID

        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT status FROM stage_check_session WHERE session_id = ?", arguments: [sessionID]) else { return }
            let status: String = row["status"]
            guard status == StageCheckStatus.inProgress.rawValue else { return }
            try db.execute(
                sql: """
                UPDATE stage_check_session
                SET item_ids_json = ?, key_item_ids_json = ?, attempt_ids_json = ?, gate_ids_json = ?, updated_at = ?
                WHERE session_id = ? AND status = 'inProgress'
                """,
                arguments: [
                    JSONCoding.encodeString(newItemIDs), JSONCoding.encodeString(newKeyIDs),
                    Self.encodeIntKeyMap(map), JSONCoding.encodeString(payload),
                    now.timeIntervalSince1970, sessionID
                ]
            )
            replaced = db.changesCount == 1
        }
        return replaced
    }

    private func itemGateID(_ item: StageItem) -> String {
        String(item.sectionId.split(separator: ".").dropFirst().first ?? "")
    }

    // MARK: - 结算（幂等）

    @discardableResult
    public func finalize(sessionID: String, now: Date = Date()) throws -> StageCheckResult {
        // 已结算：直接返回存储结果，零写入，保证重复 finalize/重启幂等。
        if let done = loadFinalizedResult(sessionID: sessionID) {
            return done
        }

        // 对设备异常、媒体失败、跳过、争议、缺音频等槽位先自动尝试换合格新题（不改 assisted / incorrect）。
        let current = try readSessionRow(sessionID: sessionID)
        guard current.status == .inProgress, current.completedAt == nil else {
            if let stored = loadResult(sessionID: sessionID) { return stored }
            throw StageError.invalidState("检查会话状态为 \(current.status.rawValue)，无法结算。")
        }

        var slotsToReplace: [(Int, String)] = []
        for slot in 0..<min(current.itemIDs.count, current.requiredTotal) {
            guard let aid = current.attemptIDs[slot], let item = catalog.item(id: current.itemIDs[slot]) else { continue }
            let reason = try userDB.queue.read { db -> String? in
                guard let r = try Row.fetchOne(db, sql: "SELECT sa.submitted_at, sa.classification, sa.hint_used, sa.answer_revealed, sa.transcript_revealed, lr.device_failure, lr.skipped, lr.disputed FROM stage_attempt sa LEFT JOIN learning_record lr ON lr.attempt_id = sa.attempt_id WHERE sa.attempt_id = ?", arguments: [aid]) else { return nil }
                guard (r["submitted_at"] as Double?) != nil else { return nil }
                let extras = self.progress.attemptMetaExtras(in: db, attemptID: aid)
                if (r["disputed"] as Int? ?? 0) != 0 { return "回执争议" }
                if (r["device_failure"] as Int? ?? 0) != 0 || extras.mediaFailed { return "设备或媒体异常" }
                if (r["skipped"] as Int? ?? 0) != 0 || ((r["classification"] as String?) == Classification.notEvaluated.rawValue && (r["hint_used"] as Int? ?? 0) == 0 && item.type != "freeSentence" && extras.mediaFailed) { return "跳过作答" }
                if item.requiresListeningEvidence && !extras.audioAvailable { return "音频不可用" }
                return nil
            }
            if let reason { slotsToReplace.append((slot, reason)) }
        }
        for (slot, reason) in slotsToReplace {
            _ = try? replaceSlotItem(sessionID: sessionID, slot: slot, reason: reason, now: now)
        }

        let ts = now.timeIntervalSince1970
        return try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM stage_check_session WHERE session_id = ?", arguments: [sessionID]) else {
                throw StageError.attemptNotFound(sessionID)
            }
            if let completedAt = row["completed_at"] as Double?, let result = self.decodeResult(row["result_json"] ?? "") {
                _ = completedAt
                return result
            }
            let status: String = row["status"]
            if status != StageCheckStatus.inProgress.rawValue, let result = self.decodeResult(row["result_json"] ?? "") {
                return result
            }
            guard let plan = self.reconstructPlan(from: row) else {
                throw StageError.invalidState("检查会话计划解析失败：\(sessionID)")
            }
            let attemptMap = Self.decodeStringIntMap(row["attempt_ids_json"] ?? "{}")
            var evidence: [Int: StageCheckSlotEvidence] = [:]
            for slot in 0..<plan.requiredTotal {
                guard let aid = attemptMap[slot] else { continue }
                evidence[slot] = self.buildEvidence(in: db, attemptID: aid)
            }
            let result = StageCheckEvaluator.evaluate(plan: plan, catalog: self.catalog, evidenceBySlot: evidence)
            let resultJSON = JSONCoding.encodeString(result)
            try db.execute(
                sql: """
                UPDATE stage_check_session
                SET status = ?, result_json = ?, completed_at = COALESCE(completed_at, ?), updated_at = ?
                WHERE session_id = ?
                """,
                arguments: [result.status, resultJSON, ts, ts, sessionID]
            )
            return result
        }
    }

    private func loadFinalizedResult(sessionID: String) -> StageCheckResult? {
        (try? userDB.queue.read { db -> StageCheckResult? in
            guard let row = try Row.fetchOne(db, sql: "SELECT status, result_json, completed_at FROM stage_check_session WHERE session_id = ?", arguments: [sessionID]) else { return nil }
            let status: String = row["status"]
            let completed: Double? = row["completed_at"]
            guard completed != nil || status != StageCheckStatus.inProgress.rawValue else { return nil }
            return self.decodeResult(row["result_json"] ?? "")
        }) ?? nil
    }

    private func decodeResult(_ json: String) -> StageCheckResult? {
        guard !json.isEmpty, json != "{}" else { return nil }
        return JSONCoding.decode(StageCheckResult.self, fromString: json)
    }

    private func reconstructPlan(from row: Row) -> StageCheckPlan? {
        let scopeRaw: String = row["scope"]
        let modeRaw: String = row["mode"]
        guard let scope = StageCheckScope(rawValue: scopeRaw), let mode = StageCheckMode(rawValue: modeRaw) else { return nil }
        let payload = Self.decodePayload(row["gate_ids_json"] ?? "")
        let itemIDs = Self.decodeStringArray(row["item_ids_json"] ?? "[]")
        let keyIDs = Self.decodeStringArray(row["key_item_ids_json"] ?? "[]")
        let sections = Set(payload.sections)
        let allowed = sections.isEmpty ? Set(itemIDs.compactMap { self.catalog.item(id: $0)?.sectionId }) : sections
        return StageCheckPlan(
            scope: scope, mode: mode, scopeID: row["scope_id"],
            isSkipLevel: (row["is_skip_level"] as Int? ?? 0) != 0,
            targetGateIDs: payload.target, requiredGateIDs: payload.required,
            allowedSectionIDs: allowed, itemIDs: itemIDs, keyItemIDs: keyIDs,
            requiredTotal: row["required_total"], requiredCorrect: row["required_correct"],
            notes: payload.notes
        )
    }

    private func buildEvidence(in db: Database, attemptID: String) -> StageCheckSlotEvidence? {
        guard let r = try? Row.fetchOne(db, sql: """
            SELECT sa.attempt_id, sa.item_id, sa.item_version, sa.submitted_at, sa.is_correct, sa.classification,
                   sa.hint_used, sa.answer_revealed, sa.transcript_revealed, sa.self_assess,
                   lr.formal, lr.disputed, lr.self_assessed, lr.skipped, lr.device_failure, lr.source_valid
            FROM stage_attempt sa LEFT JOIN learning_record lr ON lr.attempt_id = sa.attempt_id
            WHERE sa.attempt_id = ?
            """, arguments: [attemptID]) else { return nil }
        let itemID: String = r["item_id"]
        let submittedAt: Double? = r["submitted_at"]
        let isCorrect: Int? = r["is_correct"]
        let clsRaw: String = r["classification"] ?? "not_evaluated"
        let extras = progress.attemptMetaExtras(in: db, attemptID: attemptID)
        let priorCount = (try? Int.fetchOne(db, sql: "SELECT COUNT(*) FROM stage_attempt WHERE item_id = ? AND submitted_at IS NOT NULL AND attempt_id != ?", arguments: [itemID, attemptID])) ?? 0
        let selfAssessRaw: String = r["self_assess"] ?? ""
        let lrSelfAssessed = (r["self_assessed"] as Int? ?? 0) != 0

        return StageCheckSlotEvidence(
            attemptID: attemptID,
            itemVersion: r["item_version"] ?? "",
            submittedAt: submittedAt,
            isCorrect: isCorrect.map { $0 == 1 },
            classification: Classification(rawValue: clsRaw) ?? .notEvaluated,
            hintUsed: (r["hint_used"] as Int? ?? 0) != 0,
            answerRevealed: (r["answer_revealed"] as Int? ?? 0) != 0,
            transcriptRevealed: (r["transcript_revealed"] as Int? ?? 0) != 0,
            dictionaryUsed: extras.dictionaryUsed,
            priorSubmittedOnItem: priorCount,
            selfAssess: selfAssessRaw == "1" || lrSelfAssessed,
            skipped: (r["skipped"] as Int? ?? 0) != 0,
            deviceFailure: (r["device_failure"] as Int? ?? 0) != 0,
            disputed: (r["disputed"] as Int? ?? 0) != 0,
            mediaFailed: extras.mediaFailed,
            formalRecordValid: (r["formal"] as Int? ?? 0) == 1 && (r["disputed"] as Int? ?? 0) == 0 && (r["source_valid"] as Int? ?? 1) == 1 && submittedAt != nil,
            audioAvailable: extras.audioAvailable
        )
    }

    // MARK: - 中止与查询

    public func abandon(sessionID: String, now: Date = Date()) throws {
        let ts = now.timeIntervalSince1970
        try userDB.queue.write { db in
            try db.execute(
                sql: "UPDATE stage_check_session SET status = 'abandoned', completed_at = COALESCE(completed_at, ?), updated_at = ? WHERE session_id = ? AND status = 'inProgress'",
                arguments: [ts, ts, sessionID]
            )
        }
    }

    public func loadResult(sessionID: String) -> StageCheckResult? {
        (try? userDB.queue.read { db -> StageCheckResult? in
            guard let json = try String.fetchOne(db, sql: "SELECT result_json FROM stage_check_session WHERE session_id = ?", arguments: [sessionID]) else { return nil }
            return self.decodeResult(json)
        }) ?? nil
    }

    public func loadSession(sessionID: String) -> StageCheckSessionInfo? {
        try? userDB.queue.read { db -> StageCheckSessionInfo? in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM stage_check_session WHERE session_id = ?", arguments: [sessionID]) else { return nil }
            return self.info(from: row)
        }
    }

    public func inProgressSession(scope: StageCheckScope, scopeID: String, mode: StageCheckMode? = nil) -> StageCheckSessionInfo? {
        try? userDB.queue.read { db -> StageCheckSessionInfo? in
            let row: Row?
            if let mode {
                row = try Row.fetchOne(db, sql: "SELECT * FROM stage_check_session WHERE scope = ? AND scope_id = ? AND mode = ? AND status = 'inProgress' ORDER BY created_at DESC LIMIT 1", arguments: [scope.rawValue, scopeID, mode.rawValue])
            } else {
                row = try Row.fetchOne(db, sql: "SELECT * FROM stage_check_session WHERE scope = ? AND scope_id = ? AND status = 'inProgress' ORDER BY created_at DESC LIMIT 1", arguments: [scope.rawValue, scopeID])
            }
            return row.flatMap { self.info(from: $0) }
        }
    }

    public func latestSession(scope: StageCheckScope, scopeID: String, mode: StageCheckMode? = nil) -> StageCheckSessionInfo? {
        try? userDB.queue.read { db -> StageCheckSessionInfo? in
            let row: Row?
            if let mode {
                row = try Row.fetchOne(db, sql: "SELECT * FROM stage_check_session WHERE scope = ? AND scope_id = ? AND mode = ? ORDER BY COALESCE(completed_at, updated_at) DESC LIMIT 1", arguments: [scope.rawValue, scopeID, mode.rawValue])
            } else {
                row = try Row.fetchOne(db, sql: "SELECT * FROM stage_check_session WHERE scope = ? AND scope_id = ? ORDER BY COALESCE(completed_at, updated_at) DESC LIMIT 1", arguments: [scope.rawValue, scopeID])
            }
            return row.flatMap { self.info(from: $0) }
        }
    }

    public func history(scope: StageCheckScope, scopeID: String, limit: Int = 30) -> [StageCheckSessionInfo] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM stage_check_session WHERE scope = ? AND scope_id = ? ORDER BY COALESCE(completed_at, updated_at) DESC LIMIT ?", arguments: [scope.rawValue, scopeID, limit]).compactMap { self.info(from: $0) }
        }) ?? []
    }

    public func stageHistory(stageID: String, limit: Int = 30) -> [StageCheckSessionInfo] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM stage_check_session WHERE scope = 'stage' AND scope_id = ? ORDER BY COALESCE(completed_at, updated_at) DESC LIMIT ?", arguments: [stageID, limit]).compactMap { self.info(from: $0) }
        }) ?? []
    }

    /// 换题验证（复习原错题后开启新会话）：新 sessionID、新槽位题目与新 attemptID。
    public func startRetrySession(from sessionID: String, conditions: StageCheckConditions? = nil, now: Date = Date()) throws -> StageCheckSessionInfo {
        guard let old = loadSession(sessionID: sessionID) else { throw StageError.attemptNotFound(sessionID) }
        let merged: StageCheckConditions = conditions ?? defaultConditions(audioAvailable: false)
        return try start(scope: old.scope, mode: old.mode, scopeID: old.scopeID, isSkipLevel: old.isSkipLevel, conditions: merged, now: now)
    }

    // MARK: - 行解析辅助

    private struct SessionRowSnapshot {
        var status: StageCheckStatus
        var completedAt: Double?
        var scope: StageCheckScope
        var mode: StageCheckMode
        var scopeID: String
        var targetGateIDs: [String]
        var requiredGateIDs: [String]
        var requiredTotal: Int
        var requiredCorrect: Int
        var itemIDs: [String]
        var keyItemIDs: [String]
        var attemptIDs: [Int: String]
        var payload: StageCheckSessionScopePayload
    }

    private func readSessionRow(sessionID: String) throws -> SessionRowSnapshot {
        try userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM stage_check_session WHERE session_id = ?", arguments: [sessionID]) else {
                throw StageError.attemptNotFound(sessionID)
            }
            let payload = Self.decodePayload(row["gate_ids_json"] ?? "")
            let map = Self.decodeStringIntMap(row["attempt_ids_json"] ?? "{}")
            return SessionRowSnapshot(
                status: StageCheckStatus(rawValue: row["status"] ?? "") ?? .notEvaluated,
                completedAt: row["completed_at"] as Double?,
                scope: StageCheckScope(rawValue: row["scope"] ?? "gate") ?? .gate,
                mode: StageCheckMode(rawValue: row["mode"] ?? "preview") ?? .preview,
                scopeID: row["scope_id"] ?? "",
                targetGateIDs: payload.target, requiredGateIDs: payload.required,
                requiredTotal: row["required_total"], requiredCorrect: row["required_correct"],
                itemIDs: Self.decodeStringArray(row["item_ids_json"] ?? "[]"),
                keyItemIDs: Self.decodeStringArray(row["key_item_ids_json"] ?? "[]"),
                attemptIDs: map, payload: payload
            )
        }
    }

    private func info(from row: Row) -> StageCheckSessionInfo {
        let payload = Self.decodePayload(row["gate_ids_json"] ?? "")
        let map = Self.decodeStringIntMap(row["attempt_ids_json"] ?? "{}")
        return StageCheckSessionInfo(
            sessionID: row["session_id"],
            scope: StageCheckScope(rawValue: row["scope"] ?? "gate") ?? .gate,
            mode: StageCheckMode(rawValue: row["mode"] ?? "preview") ?? .preview,
            scopeID: row["scope_id"] ?? "",
            isSkipLevel: (row["is_skip_level"] as Int? ?? 0) != 0,
            status: StageCheckStatus(rawValue: row["status"] ?? "") ?? .notEvaluated,
            requiredTotal: row["required_total"],
            requiredCorrect: row["required_correct"],
            itemIDs: Self.decodeStringArray(row["item_ids_json"] ?? "[]"),
            keyItemIDs: Self.decodeStringArray(row["key_item_ids_json"] ?? "[]"),
            attemptIDs: map,
            targetGateIDs: payload.target,
            requiredGateIDs: payload.required,
            notes: payload.notes,
            result: decodeResult(row["result_json"] ?? ""),
            createdAt: row["created_at"] ?? 0,
            updatedAt: row["updated_at"] ?? 0,
            completedAt: row["completed_at"] as Double?
        )
    }

    private static func decodePayload(_ json: String) -> StageCheckSessionScopePayload {
        if let p = JSONCoding.decode(StageCheckSessionScopePayload.self, fromString: json) { return p }
        return StageCheckSessionScopePayload(target: [], required: [], sections: [], notes: [], audioAvailable: false, cannotListen: false, cannotSpeak: false)
    }

    private static func decodeStringArray(_ json: String) -> [String] {
        guard let data = json.data(using: .utf8), let arr = try? JSONDecoder().decode([String].self, from: data) else { return [] }
        return arr
    }

    private static func decodeStringIntMap(_ json: String) -> [Int: String] {
        guard let data = json.data(using: .utf8), let raw = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        var out: [Int: String] = [:]
        for (k, v) in raw { if let i = Int(k) { out[i] = v } }
        return out
    }

    private static func encodeIntKeyMap(_ map: [Int: String]) -> String {
        var strMap: [String: String] = [:]
        for (k, v) in map { strMap["\(k)"] = v }
        guard let data = try? JSONSerialization.data(withJSONObject: strMap, options: [.sortedKeys]), let s = String(data: data, encoding: .utf8) else { return "{}" }
        return s
    }
}
