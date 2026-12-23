import Foundation
import GRDB

public enum StageError: Error, LocalizedError, Equatable {
    case sectionNotFound(String)
    case gateNotFound(String)
    case attemptNotFound(String)
    case itemMissing(String)
    case staleItemVersion(attemptID: String, storedVersion: String, currentVersion: String)
    case invalidState(String)

    public var errorDescription: String? {
        switch self {
        case .sectionNotFound(let id): return "未找到阶段小节：\(id)"
        case .gateNotFound(let id): return "未找到阶段关卡：\(id)"
        case .attemptNotFound(let id): return "未找到作答尝试：\(id)"
        case .itemMissing(let id): return "题目在当前内容版本中不存在：\(id)"
        case .staleItemVersion(let id, _, _): return "题目已换版，原草稿保留为只读，请在新题上作答（尝试号 \(id)）。"
        case .invalidState(let detail): return detail
        }
    }
}

public enum StageContext: String, Sendable {
    case teaching
    case plan
    case practice
    case quick
    case check
    case review
    case starter
}

public struct StageTextbookSnapshot: Codable, Equatable, Sendable {
    public var v2Lesson: String
    public var v2Budget: Int
    public var v2Quiet: Bool
    public var dayBudgetMinutes: Int
    public var sessionMinutes: Int
    public var cannotSpeak: Bool
    public var cannotListen: Bool
    public var activePlanID: String

    public init(v2Lesson: String = "", v2Budget: Int = 60, v2Quiet: Bool = false, dayBudgetMinutes: Int = 60, sessionMinutes: Int = 30, cannotSpeak: Bool = false, cannotListen: Bool = false, activePlanID: String = "") {
        self.v2Lesson = v2Lesson
        self.v2Budget = v2Budget
        self.v2Quiet = v2Quiet
        self.dayBudgetMinutes = dayBudgetMinutes
        self.sessionMinutes = sessionMinutes
        self.cannotSpeak = cannotSpeak
        self.cannotListen = cannotListen
        self.activePlanID = activePlanID
    }

    private enum CodingKeys: String, CodingKey {
        case v2Lesson, v2Budget, v2Quiet, dayBudgetMinutes, sessionMinutes, cannotSpeak, cannotListen, activePlanID
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        v2Lesson = try c.decodeIfPresent(String.self, forKey: .v2Lesson) ?? ""
        v2Budget = try c.decodeIfPresent(Int.self, forKey: .v2Budget) ?? 60
        v2Quiet = try c.decodeIfPresent(Bool.self, forKey: .v2Quiet) ?? false
        dayBudgetMinutes = try c.decodeIfPresent(Int.self, forKey: .dayBudgetMinutes) ?? 60
        sessionMinutes = try c.decodeIfPresent(Int.self, forKey: .sessionMinutes) ?? 30
        cannotSpeak = try c.decodeIfPresent(Bool.self, forKey: .cannotSpeak) ?? false
        cannotListen = try c.decodeIfPresent(Bool.self, forKey: .cannotListen) ?? false
        activePlanID = try c.decodeIfPresent(String.self, forKey: .activePlanID) ?? ""
    }
}

public struct StageStarterState: Codable, Equatable, Sendable {
    public var subBatchSize: Int
    public var activeBatchID: String
    public var selectedBatchID: String
    public var activeWordIDs: [String]
    public var studiedWordIDs: [String]
    public var recallAttemptedWordIDs: [String]
    public var recallCorrectWordIDs: [String]
    public var completedSubBatches: Int
    public var currentSubBatchCounted: Bool
    public var g04StarterCleared: Bool
    public var perBatchOffsets: [String: Int]

    public init(
        subBatchSize: Int = 5,
        activeBatchID: String = "",
        selectedBatchID: String = "",
        activeWordIDs: [String] = [],
        studiedWordIDs: [String] = [],
        recallAttemptedWordIDs: [String] = [],
        recallCorrectWordIDs: [String] = [],
        completedSubBatches: Int = 0,
        currentSubBatchCounted: Bool = false,
        g04StarterCleared: Bool = false,
        perBatchOffsets: [String: Int] = [:]
    ) {
        self.subBatchSize = subBatchSize
        self.activeBatchID = activeBatchID
        self.selectedBatchID = selectedBatchID
        self.activeWordIDs = activeWordIDs
        self.studiedWordIDs = studiedWordIDs
        self.recallAttemptedWordIDs = recallAttemptedWordIDs
        self.recallCorrectWordIDs = recallCorrectWordIDs
        self.completedSubBatches = completedSubBatches
        self.currentSubBatchCounted = currentSubBatchCounted
        self.g04StarterCleared = g04StarterCleared
        self.perBatchOffsets = perBatchOffsets
    }

    private enum CodingKeys: String, CodingKey {
        case subBatchSize, activeBatchID, selectedBatchID, activeWordIDs, studiedWordIDs, recallAttemptedWordIDs
        case recallCorrectWordIDs, completedSubBatches, currentSubBatchCounted, g04StarterCleared, perBatchOffsets
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        subBatchSize = try c.decodeIfPresent(Int.self, forKey: .subBatchSize) ?? 5
        activeBatchID = try c.decodeIfPresent(String.self, forKey: .activeBatchID) ?? ""
        selectedBatchID = try c.decodeIfPresent(String.self, forKey: .selectedBatchID) ?? ""
        activeWordIDs = try c.decodeIfPresent([String].self, forKey: .activeWordIDs) ?? []
        studiedWordIDs = try c.decodeIfPresent([String].self, forKey: .studiedWordIDs) ?? []
        recallAttemptedWordIDs = try c.decodeIfPresent([String].self, forKey: .recallAttemptedWordIDs) ?? []
        recallCorrectWordIDs = try c.decodeIfPresent([String].self, forKey: .recallCorrectWordIDs) ?? []
        completedSubBatches = try c.decodeIfPresent(Int.self, forKey: .completedSubBatches) ?? 0
        currentSubBatchCounted = try c.decodeIfPresent(Bool.self, forKey: .currentSubBatchCounted) ?? false
        g04StarterCleared = try c.decodeIfPresent(Bool.self, forKey: .g04StarterCleared) ?? false
        perBatchOffsets = try c.decodeIfPresent([String: Int].self, forKey: .perBatchOffsets) ?? [:]
    }
}

public struct StageProfileState: Equatable, Sendable {
    public var activeSource: String
    public var currentStageID: String
    public var currentGateID: String
    public var currentSectionID: String?
    public var browseGateID: String?
    public var started: Bool
    public var textbookSnapshot: StageTextbookSnapshot?
    public var starter: StageStarterState

    public var isFoundationMainline: Bool { activeSource == "foundation" }
    public var suggestsFoundation: Bool { activeSource == "textbook" && !started }
}

public struct StageDraftSnapshot: Equatable, Sendable {
    public var attemptID: String
    public var itemID: String
    public var sectionID: String
    public var gateID: String
    public var context: String
    public var contextRef: String
    public var itemVersion: String
    public var currentItemVersion: String?
    public var answer: StageAnswer
    public var hintUsed: Bool
    public var answerRevealed: Bool
    public var transcriptRevealed: Bool
    public var audioPlayed: Bool
    public var dictionaryUsed: Bool
    public var isSubmitted: Bool
    public var isVersionMismatch: Bool
    public var isReadOnly: Bool
    public var classification: String
    public var startedAt: Double
    public var updatedAt: Double
    public var localDay: String
    public var effectiveSeconds: Int
}

public struct StageSubmitResult: Equatable, Sendable {
    public var attemptID: String
    public var itemID: String
    public var sectionID: String
    public var gateID: String
    public var itemVersion: String
    public var isCorrect: Bool?
    public var classification: Classification
    public var countsForLearning: Bool
    public var selfAssess: Bool
    public var skipped: Bool
    public var deviceFailure: Bool
    public var formal: Bool
    public var effectiveSeconds: Int
    public var localDay: String
    public var evidenceLabel: String
    public var feedback: StageFeedback
    public var alreadyExisted: Bool

    public var classificationValue: Classification { classification }
}

public struct StageSectionProgress: Equatable, Sendable {
    public var sectionID: String
    public var gateID: String
    public var isRequired: Bool
    public var teachingCompleted: Bool
    public var practiceCompleted: Bool
    public var practiceAnsweredCount: Int
    public var practiceTotalCount: Int
    public var applicationAttempted: Bool
    public var applicationSubmittedCount: Int
    public var isLearned: Bool
    public var hasAssistedEvidence: Bool
    public var assistedCount: Int
    public var selfAssessCount: Int
    public var independentCount: Int
    public var evidenceLabel: String
    public var lastItemID: String?
    public var lastPosition: Int
    public var nextItemID: String?
}

public struct StageMasterySummary: Equatable, Sendable {
    public var level: MasteryLevel
    public var dueDay: String?
    public var intervalDays: Int
    public var independentCount: Int
    public var assistedCount: Int
    public var retryCount: Int
    public var formalEvidenceCount: Int
    public var pendingReviewCount: Int
    public var label: String
}

public struct StageGateProgress: Equatable, Sendable {
    public var gateID: String
    public var stageID: String
    public var title: String
    public var isCurrent: Bool
    public var isBrowse: Bool
    public var isSkipped: Bool
    public var skipReason: String
    public var skippedAt: Double?
    public var startedHere: Bool
    public var requiredSectionCount: Int
    public var learnedRequiredSectionCount: Int
    public var optionalSectionCount: Int
    public var learnedOptionalSectionCount: Int
    public var isLearned: Bool
    public var isVerified: Bool
    public var previewCheckPassed: Bool
    public var lastCheckLabel: String
    public var starterCleared: Bool
    public var mastery: StageMasterySummary
    public var statusText: String
    public var verificationBadgeText: String
}

public struct StageStageProgress: Equatable, Sendable {
    public var stageID: String
    public var order: Int
    public var name: String
    public var objective: String
    public var gateIDs: [String]
    public var totalGates: Int
    public var learnedGates: Int
    public var verifiedGates: Int
    public var skippedGates: Int
    public var requiredSectionTotal: Int
    public var learnedRequiredSections: Int

    public var summaryText: String {
        "已学 \(learnedGates)/\(totalGates)，跳过 \(skippedGates)，独立验证 \(verifiedGates)/\(totalGates)"
    }
}

public struct StageOverviewSummary: Equatable, Sendable {
    public var totalGates: Int
    public var learnableGateCount: Int
    public var learnedGateCount: Int
    public var verifiedGateCount: Int
    public var previewCheckPassedGateCount: Int
    public var skippedGateCount: Int
    public var learnedRequiredSections: Int
    public var totalRequiredSections: Int
    public var approvedCheckItemCount: Int
    public var totalCheckItems: Int
    public var currentStageID: String
    public var currentGateID: String
    public var currentSectionID: String
    public var nextActionText: String
    public var mainlineIsFoundation: Bool
    public var suggestsFoundation: Bool
}

public struct StageStarterWordStatus: Identifiable, Equatable, Sendable {
    public var item: StarterBatchItem
    public var packReady: Bool
    public var masteredInVocab: Bool
    public var studied: Bool
    public var recallAttempted: Bool
    public var recallCorrect: Bool

    public var id: String { item.wordId }
    public var missingPack: Bool { !packReady }
    /// 已装对应词包或内置离线词卡可用，即可离线学习与回忆。
    public var canLearnOffline: Bool { packReady || item.hasOfflineEntry }
    public var satisfied: Bool { masteredInVocab || recallCorrect || (studied && recallAttempted) }

    public var statusLabel: String {
        if recallCorrect { return "回忆正确" }
        if recallAttempted { return "已回忆·待巩固" }
        if studied { return "已学·待回忆" }
        if masteredInVocab { return "词库已掌握" }
        if !canLearnOffline { return "暂缺词条" }
        return "未学"
    }
}

public struct StageStarterSnapshot: Equatable, Sendable {
    public var batches: [StarterBatch]
    public var activeBatchID: String
    public var selectedBatchID: String
    public var subBatchSize: Int
    public var coverage: StarterCoverage
    public var builtInTotal: Int
    public var extensionTotal: Int
    public var builtInReadyCount: Int
    public var extensionReadyCount: Int
    public var installedPackIDs: Set<String>
    public var words: [StageStarterWordStatus]
    public var extraBatchWords: [StageStarterWordStatus]
    public var isCurrentSubBatchComplete: Bool
    public var completedSubBatches: Int
    public var canContinueToG05: Bool
    public var allStarterSatisfied: Bool

    public var installedReadyCount: Int { coverage.installedReadyCount }
    public var installedMissingCount: Int { coverage.installedMissingCount }
    public var allWords: [StageStarterWordStatus] { words + extraBatchWords }

    public func filteredItems(filter: StarterFilter, searchText: String = "", learnedWordIDs: Set<String> = []) -> [StageStarterWordStatus] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return allWords.filter { status in
            let learnedSet = learnedWordIDs.union(status.masteredInVocab ? [status.item.wordId] : [])
            guard starterFilterMatch(status, filter: filter, learned: learnedSet) else { return false }
            if query.isEmpty { return true }
            let gloss = status.item.lexicon?.gloss.lowercased() ?? ""
            return status.item.headword.lowercased().contains(query) || gloss.contains(query)
                || status.item.wordId.lowercased().contains(query) || status.item.candidateId.lowercased().contains(query)
        }
    }

    private func starterFilterMatch(_ status: StageStarterWordStatus, filter: StarterFilter, learned: Set<String>) -> Bool {
        switch filter {
        case .all: return true
        case .builtIn: return status.item.builtInGroup || StageCatalog.defaultBuiltInPackIDs.contains(status.item.packId)
        case .missingPack: return !status.packReady
        case .unlearned: return !learned.contains(status.item.wordId)
        case .readyOnly: return status.canLearnOffline
        }
    }
}

struct StageAttemptMeta: Codable, Equatable, Sendable {
    var slot: Int?
    var stepID: String?
    var dictionaryUsed: Bool
    var mediaFailed: Bool
    var audioAvailable: Bool
    var textAssistedAudio: Bool
    var priorSubmittedOnItem: Int
    var formalEvidenceLabel: String
    var isStarterRecall: Bool
    var starterWordID: String?

    init(slot: Int? = nil, stepID: String? = nil, dictionaryUsed: Bool = false, mediaFailed: Bool = false, audioAvailable: Bool = true, textAssistedAudio: Bool = false, priorSubmittedOnItem: Int = 0, formalEvidenceLabel: String = "", isStarterRecall: Bool = false, starterWordID: String? = nil) {
        self.slot = slot
        self.stepID = stepID
        self.dictionaryUsed = dictionaryUsed
        self.mediaFailed = mediaFailed
        self.audioAvailable = audioAvailable
        self.textAssistedAudio = textAssistedAudio
        self.priorSubmittedOnItem = priorSubmittedOnItem
        self.formalEvidenceLabel = formalEvidenceLabel
        self.isStarterRecall = isStarterRecall
        self.starterWordID = starterWordID
    }
}

private struct StageFeedbackEnvelope: Codable {
    var feedback: StageFeedback
    var meta: StageAttemptMeta
    var evidenceLabel: String
}

private struct StageDraftAnchor: Codable {
    var attemptID: String
    var itemID: String
    var sectionID: String
    var gateID: String
    var itemVersion: String
    var text: String
    var selectedOptionIds: [String]
    var orderedTokens: [String]
    var selfAssess: Bool
    var selfAssessPassed: Bool?
    var textAssistedAudio: Bool
    var hintUsed: Bool
    var answerRevealed: Bool
    var transcriptRevealed: Bool
    var audioPlayed: Bool
    var dictionaryUsed: Bool
    var position: Int
    var updatedAt: Double

    func answer() -> StageAnswer {
        StageAnswer(text: text, selectedOptionIds: selectedOptionIds, orderedTokens: orderedTokens, selfAssess: selfAssess, selfAssessPassed: selfAssessPassed, textAssistedAudio: textAssistedAudio)
    }
}

private struct StageCheckGateScopeJSON: Codable {
    var target: [String]
    var required: [String]
    var sections: [String]
}

/// 阶段学习进度、作答草稿、原子回执与起步词汇滚动服务。
/// 只写阶段自身表与 namespace='stage' 关联，绝不写 knowledge_mastery 或 classic 断点。
public final class StageProgressService: @unchecked Sendable {
    public static let profileRowID = "default"
    public static let attemptNamespace = "stage"
    public static let rulesVersionPrefix = "stage.plan/"

    public let userDB: UserDatabase
    public let catalog: StageCatalog
    public let notes: NoteService
    public let vocabCatalog: VocabularyCatalog?

    public init(userDB: UserDatabase, catalog: StageCatalog, notes: NoteService, vocabularyCatalog: VocabularyCatalog? = nil) {
        self.userDB = userDB
        self.catalog = catalog
        self.notes = notes
        self.vocabCatalog = vocabularyCatalog
    }

    // MARK: - 通用静态工具

    static func encodeStrings(_ values: [String]) -> String {
        JSONCoding.encodeString(values)
    }

    static func decodeStrings(_ json: String) -> [String] {
        JSONCoding.decode([String].self, fromString: json) ?? []
    }

    static func writePreference(in db: Database, key: String, value: String, now: Date) throws {
        try db.execute(sql: "INSERT INTO preference(key, value, updated_at) VALUES (?,?,?) ON CONFLICT(key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at", arguments: [key, value, now.timeIntervalSince1970])
    }

    static func preferenceValue(in db: Database, key: String) -> String? {
        try? String.fetchOne(db, sql: "SELECT value FROM preference WHERE key = ?", arguments: [key])
    }

    static func boolPreference(in db: Database, key: String, default def: Bool) -> Bool {
        guard let raw = preferenceValue(in: db, key: key) else { return def }
        return raw == "1" || raw.lowercased() == "true"
    }

    static func intPreference(in db: Database, key: String, default def: Int) -> Int {
        guard let raw = preferenceValue(in: db, key: key), let v = Int(raw) else { return def }
        return v
    }

    public static func isAudioDelivered(_ item: StageItem) -> Bool { item.isAudioDelivered }

    public static func ability(for item: StageItem, gateID: String) -> Ability {
        if item.type == "audioChoice" || item.requiresAudio || item.type == "listeningChoice" { return .listening }
        if item.type == "speakingResponse" { return .speaking }
        if item.type == "pronunciation" { return .pronunciation }
        if item.type == "spelling" || item.prompt.contains("拼写") { return .spelling }
        if item.type == "translation" {
            let hasChineseAnswer = item.acceptedAnswers.contains { $0.range(of: "\\p{Han}", options: .regularExpression) != nil }
            return hasChineseAnswer ? .reading : .writing
        }
        if item.type == "wordOrder" { return .writing }
        if item.type == "freeSentence" || item.type == "writingPrompt" {
            if item.prompt.contains("口头") || item.prompt.contains("说一说") || item.prompt.contains("开口") { return .speaking }
            return .writing
        }
        if gateID == "G31" && (item.prompt.contains("开口") || item.prompt.contains("口头")) { return .speaking }
        if gateID == "G30" && item.type != "singleChoice" { return .listening }
        return .reading
    }

    public static func canonicalSectionAbility(_ section: StageSection, gateID: String) -> Ability {
        for item in section.practice + section.transfer {
            let a = ability(for: item, gateID: gateID)
            if a != .listening { return a }
        }
        return section.practice.first.map { ability(for: $0, gateID: gateID) } ?? .reading
    }

    public static func teachingItem(for section: StageSection) -> StageItem {
        StageItem(
            id: "teach.\(section.id)",
            type: "teaching",
            prompt: section.title,
            sectionId: section.id,
            itemFamilyId: "teach.\(section.id)",
            exposureGroup: "teach.\(section.id)"
        )
    }

    // MARK: - Profile 与位置

    public func profile() -> StageProfileState {
        (try? userDB.queue.read { db in self.profile(in: db) }) ?? defaultProfile()
    }

    private func defaultProfile() -> StageProfileState {
        StageProfileState(activeSource: "textbook", currentStageID: "S01", currentGateID: "G01", currentSectionID: catalog.firstSection(gateID: "G01")?.id, browseGateID: nil, started: false, textbookSnapshot: nil, starter: StageStarterState())
    }

    func profile(in db: Database) -> StageProfileState {
        guard let row = try? Row.fetchOne(db, sql: "SELECT * FROM stage_profile WHERE id = ?", arguments: [Self.profileRowID]) else {
            return defaultProfile()
        }
        let snapJSON: String = row["textbook_snapshot_json"] ?? "{}"
        let starterJSON: String = row["starter_progress_json"] ?? "{}"
        let currentGate: String = row["current_gate_id"] ?? "G01"
        let validCurrentGate = catalog.gate(id: currentGate) != nil ? currentGate : "G01"
        let snap = snapJSON == "{}" || snapJSON.isEmpty ? nil : JSONCoding.decode(StageTextbookSnapshot.self, fromString: snapJSON)
        var starter = JSONCoding.decode(StageStarterState.self, fromString: starterJSON) ?? StageStarterState()
        if starter.subBatchSize < 1 || starter.subBatchSize > 20 { starter.subBatchSize = min(20, max(1, starter.subBatchSize)) }
        return StageProfileState(
            activeSource: row["active_source"] ?? "textbook",
            currentStageID: catalog.gate(id: validCurrentGate)?.stageId ?? (row["current_stage_id"] ?? "S01"),
            currentGateID: validCurrentGate,
            currentSectionID: row["current_section_id"],
            browseGateID: row["browse_gate_id"],
            started: (row["started"] as Int? ?? 0) != 0,
            textbookSnapshot: snap,
            starter: starter
        )
    }

    private func ensureProfileRow(in db: Database, now: Date) throws {
        let firstSection = catalog.firstSection(gateID: "G01")?.id
        try db.execute(
            sql: "INSERT OR IGNORE INTO stage_profile(id, active_source, current_stage_id, current_gate_id, current_section_id, browse_gate_id, started, textbook_snapshot_json, starter_progress_json, updated_at) VALUES (?, 'textbook', 'S01', 'G01', ?, NULL, 0, '{}', '{}', ?)",
            arguments: [Self.profileRowID, firstSection, now.timeIntervalSince1970]
        )
    }

    func saveStarterState(in db: Database, _ state: StageStarterState, now: Date) throws {
        try ensureProfileRow(in: db, now: now)
        try db.execute(sql: "UPDATE stage_profile SET starter_progress_json = ?, updated_at = ? WHERE id = ?", arguments: [JSONCoding.encodeString(state), now.timeIntervalSince1970, Self.profileRowID])
    }

    func writeTextbookSnapshot(in db: Database, _ snapshot: StageTextbookSnapshot, now: Date) throws {
        try ensureProfileRow(in: db, now: now)
        try db.execute(sql: "UPDATE stage_profile SET textbook_snapshot_json = ?, updated_at = ? WHERE id = ?", arguments: [JSONCoding.encodeString(snapshot), now.timeIntervalSince1970, Self.profileRowID])
    }

    func setActiveSource(in db: Database, activeSource: String, started: Bool? = nil, now: Date) throws {
        try ensureProfileRow(in: db, now: now)
        if let started {
            try db.execute(sql: "UPDATE stage_profile SET active_source = ?, started = ?, updated_at = ? WHERE id = ?", arguments: [activeSource, started ? 1 : 0, now.timeIntervalSince1970, Self.profileRowID])
        } else {
            try db.execute(sql: "UPDATE stage_profile SET active_source = ?, updated_at = ? WHERE id = ?", arguments: [activeSource, now.timeIntervalSince1970, Self.profileRowID])
        }
    }

    /// 只更新浏览位置，绝不改当前关、计划或 v2_lesson。
    public func browse(gateID: String, now: Date = Date()) throws {
        guard catalog.gate(id: gateID) != nil else { throw StageError.gateNotFound(gateID) }
        try userDB.queue.write { db in
            try self.ensureProfileRow(in: db, now: now)
            try db.execute(sql: "UPDATE stage_profile SET browse_gate_id = ?, updated_at = ? WHERE id = ?", arguments: [gateID, now.timeIntervalSince1970, Self.profileRowID])
        }
    }

    public func clearBrowse(now: Date = Date()) throws {
        try userDB.queue.write { db in
            try self.ensureProfileRow(in: db, now: now)
            try db.execute(sql: "UPDATE stage_profile SET browse_gate_id = NULL, updated_at = ? WHERE id = ?", arguments: [now.timeIntervalSince1970, Self.profileRowID])
        }
    }

    /// 用户显式「设为当前关」改变推荐/当前位置并取消本关略过标记，不批量标记其他关已学或跳过。
    public func setCurrentGate(gateID: String, sectionID: String? = nil, now: Date = Date()) throws {
        guard let gate = catalog.gate(id: gateID) else { throw StageError.gateNotFound(gateID) }
        try userDB.queue.write { db in
            let sec = sectionID ?? self.nextSectionInGate(in: db, gate: gate) ?? self.catalog.firstSection(gateID: gateID)?.id
            try self.ensureProfileRow(in: db, now: now)
            try db.execute(
                sql: "UPDATE stage_profile SET current_stage_id = ?, current_gate_id = ?, current_section_id = ?, browse_gate_id = NULL, started = 1, updated_at = ? WHERE id = ?",
                arguments: [gate.stageId, gate.id, sec, now.timeIntervalSince1970, Self.profileRowID]
            )
            try db.execute(
                sql: "UPDATE stage_gate_state SET is_skipped = 0, updated_at = ? WHERE gate_id = ? AND is_skipped = 1",
                arguments: [now.timeIntervalSince1970, gateID]
            )
            if let sec { try self.touchSectionCursor(in: db, sectionID: sec, gateID: gateID, lastItemID: nil, now: now) }
        }
    }

    /// 「从这里开始」：定位到该关并把前面未学、未验证的关标记为跳过（不判错、不授予已学、无需听力诊断）。
    public func startHere(gateID: String, reason: String = "", now: Date = Date()) throws {
        guard let gate = catalog.gate(id: gateID) else { throw StageError.gateNotFound(gateID) }
        try userDB.queue.write { db in
            try self.ensureProfileRow(in: db, now: now)
            let ts = now.timeIntervalSince1970
            let reasonText = reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "从 \(gate.id) 开始，跳过此前未学关" : reason
            for prior in self.catalog.gates where prior.order < gate.order {
                let alreadySkipped: Int? = try Int.fetchOne(db, sql: "SELECT is_skipped FROM stage_gate_state WHERE gate_id = ?", arguments: [prior.id])
                if alreadySkipped == 1 { continue }
                let learned = self.computeGateLearned(in: db, gate: prior, starter: nil)
                let verified = self.computeGateVerified(in: db, gateID: prior.id)
                guard !learned && !verified else { continue }
                try db.execute(
                    sql: "INSERT INTO stage_gate_state(gate_id, is_skipped, skip_reason, skipped_at, started_here, updated_at) VALUES (?, 1, ?, ?, 0, ?) ON CONFLICT(gate_id) DO UPDATE SET is_skipped = 1, skip_reason = excluded.skip_reason, skipped_at = excluded.skipped_at, updated_at = excluded.updated_at",
                    arguments: [prior.id, reasonText, ts, ts]
                )
            }
            try db.execute(
                sql: "INSERT INTO stage_gate_state(gate_id, is_skipped, skip_reason, skipped_at, started_here, updated_at) VALUES (?, 0, '', NULL, 1, ?) ON CONFLICT(gate_id) DO UPDATE SET is_skipped = 0, started_here = 1, updated_at = excluded.updated_at",
                arguments: [gateID, ts]
            )
            let sec = self.nextSectionInGate(in: db, gate: gate) ?? self.catalog.firstSection(gateID: gateID)?.id
            try db.execute(
                sql: "UPDATE stage_profile SET current_stage_id = ?, current_gate_id = ?, current_section_id = ?, browse_gate_id = NULL, started = 1, updated_at = ? WHERE id = ?",
                arguments: [gate.stageId, gateID, sec, ts, Self.profileRowID]
            )
        }
    }

    public func skipGate(gateID: String, reason: String, now: Date = Date()) throws {
        guard catalog.gate(id: gateID) != nil else { throw StageError.gateNotFound(gateID) }
        try userDB.queue.write { db in
            try self.ensureProfileRow(in: db, now: now)
            let ts = now.timeIntervalSince1970
            try db.execute(
                sql: "INSERT INTO stage_gate_state(gate_id, is_skipped, skip_reason, skipped_at, updated_at) VALUES (?, 1, ?, ?, ?) ON CONFLICT(gate_id) DO UPDATE SET is_skipped = 1, skip_reason = excluded.skip_reason, skipped_at = excluded.skipped_at, updated_at = excluded.updated_at",
                arguments: [gateID, reason, ts, ts]
            )
            let current: String = try String.fetchOne(db, sql: "SELECT current_gate_id FROM stage_profile WHERE id = ?", arguments: [Self.profileRowID]) ?? "G01"
            if current == gateID, let next = self.nextNonSkippedGate(in: db, afterGateID: gateID) {
                let nextSec = self.nextSectionInGate(in: db, gate: next) ?? self.catalog.firstSection(gateID: next.id)?.id
                try db.execute(sql: "UPDATE stage_profile SET current_gate_id = ?, current_stage_id = ?, current_section_id = ?, updated_at = ? WHERE id = ?", arguments: [next.id, next.stageId, nextSec, ts, Self.profileRowID])
            }
        }
    }

    /// 撤销跳过：只恢复 is_skipped=0，保留 skip_reason、skipped_at 和全部作答历史。
    public func unskipGate(gateID: String, now: Date = Date()) throws {
        guard catalog.gate(id: gateID) != nil else { throw StageError.gateNotFound(gateID) }
        try userDB.queue.write { db in
            try self.ensureProfileRow(in: db, now: now)
            try db.execute(
                sql: "INSERT INTO stage_gate_state(gate_id, is_skipped, updated_at) VALUES (?, 0, ?) ON CONFLICT(gate_id) DO UPDATE SET is_skipped = 0, updated_at = excluded.updated_at",
                arguments: [gateID, now.timeIntervalSince1970]
            )
        }
    }

    public func skippedGateIDs() -> Set<String> {
        Set(((try? userDB.queue.read { db in try String.fetchAll(db, sql: "SELECT gate_id FROM stage_gate_state WHERE is_skipped = 1") }) ?? []))
    }

    private func nextNonSkippedGate(in db: Database, afterGateID gateID: String) -> StageGate? {
        guard let idx = catalog.orderedGateIDs.firstIndex(of: gateID) else { return nil }
        for i in (idx + 1)..<catalog.orderedGateIDs.count {
            let candidate = catalog.orderedGateIDs[i]
            let skipped: Int = (try? Int.fetchOne(db, sql: "SELECT is_skipped FROM stage_gate_state WHERE gate_id = ?", arguments: [candidate])) ?? 0
            if skipped != 1, let g = catalog.gate(id: candidate) { return g }
        }
        return nil
    }

    // MARK: - 进度派生

    public func sectionProgress(sectionID: String) -> StageSectionProgress? {
        guard let section = catalog.section(id: sectionID) else { return nil }
        return try? userDB.queue.read { db in self.sectionProgress(in: db, section: section) }
    }

    func sectionProgress(in db: Database, section: StageSection) -> StageSectionProgress {
        let progRow = try? Row.fetchOne(db, sql: "SELECT * FROM stage_section_progress WHERE section_id = ?", arguments: [section.id])
        let teachingCompleted = (progRow?["teaching_completed"] as Int? ?? 0) != 0
        let lastItemID: String? = progRow?["last_item_id"]
        let lastPosition: Int = progRow?["last_position"] ?? 0

        let practiceIDs = Set(section.practice.map(\.id))
        let transferIDs = Set(section.transfer.map(\.id))
        let rows = (try? Row.fetchAll(db, sql: """
            SELECT item_id, is_correct, self_assess, hint_used, answer_revealed, transcript_revealed, classification
            FROM stage_attempt
            WHERE section_id = ? AND context != 'teaching' AND submitted_at IS NOT NULL AND (is_correct IS NOT NULL OR self_assess = '1')
            """, arguments: [section.id])) ?? []

        var answeredPractice = Set<String>()
        var applicationAttempts = 0
        var assistedCount = 0
        var selfAssessCount = 0
        var independentCount = 0

        for r in rows {
            let itemID: String = r["item_id"]
            let selfAssessFlag = (r["self_assess"] as String? ?? "") == "1"
            let isAssisted = (r["hint_used"] as Int? ?? 0) != 0 || (r["answer_revealed"] as Int? ?? 0) != 0 || (r["transcript_revealed"] as Int? ?? 0) != 0 || selfAssessFlag || (r["classification"] as String? ?? "") == Classification.assisted.rawValue
            if isAssisted { assistedCount += 1 }
            if selfAssessFlag { selfAssessCount += 1 }
            if (r["classification"] as String? ?? "") == Classification.independent.rawValue { independentCount += 1 }
            if practiceIDs.contains(itemID) { answeredPractice.insert(itemID) }
            if transferIDs.contains(itemID) { applicationAttempts += 1 }
        }

        if section.transfer.isEmpty {
            applicationAttempts = max(applicationAttempts, rows.count)
        }

        let practiceCompleted = practiceIDs.isEmpty ? !rows.isEmpty : practiceIDs.isSubset(of: answeredPractice)
        let applicationAttempted = applicationAttempts > 0
        let learned = teachingCompleted && practiceCompleted && applicationAttempted

        let allOrdered = section.practice.map(\.id) + section.transfer.map(\.id)
        let nextItem: String? = allOrdered.first { id in
            if teachingCompleted && !practiceIDs.contains(id) { return false }
            return !answeredPractice.contains(id) || (transferIDs.contains(id) && !applicationAttempted)
        } ?? allOrdered.last

        let evidenceLabel: String
        if !learned {
            if !teachingCompleted { evidenceLabel = "待完成讲解" }
            else if !practiceCompleted { evidenceLabel = "待完成练习（\(min(answeredPractice.intersection(practiceIDs).count, practiceIDs.count))/\(practiceIDs.count)）" }
            else { evidenceLabel = "待提交一次应用尝试" }
        } else if assistedCount > 0 || selfAssessCount > 0 {
            evidenceLabel = "已学（含辅助/自评证据：辅助 \(assistedCount)，自评 \(selfAssessCount)，不作独立验证）"
        } else {
            evidenceLabel = "已学（独立完成）"
        }

        return StageSectionProgress(
            sectionID: section.id,
            gateID: section.gateId,
            isRequired: section.isRequired,
            teachingCompleted: teachingCompleted,
            practiceCompleted: practiceCompleted,
            practiceAnsweredCount: answeredPractice.intersection(practiceIDs).count,
            practiceTotalCount: practiceIDs.count,
            applicationAttempted: applicationAttempted,
            applicationSubmittedCount: applicationAttempts,
            isLearned: learned,
            hasAssistedEvidence: assistedCount > 0 || selfAssessCount > 0,
            assistedCount: assistedCount,
            selfAssessCount: selfAssessCount,
            independentCount: independentCount,
            evidenceLabel: evidenceLabel,
            lastItemID: lastItemID,
            lastPosition: lastPosition,
            nextItemID: nextItem
        )
    }

    private func nextSectionInGate(in db: Database?, gate: StageGate) -> String? {
        let ordered = catalog.sections(gateID: gate.id, requiredOnly: true)
        guard !ordered.isEmpty else { return catalog.sections(gateID: gate.id).first?.id }
        if let db {
            for sec in ordered where !sectionProgress(in: db, section: sec).isLearned { return sec.id }
        }
        return ordered.first?.id
    }

    private func touchSectionCursor(in db: Database, sectionID: String, gateID: String, lastItemID: String?, position: Int? = nil, now: Date) throws {
        let pos = position ?? 0
        try db.execute(
            sql: """
            INSERT INTO stage_section_progress(section_id, gate_id, last_item_id, last_position, updated_at)
            VALUES (?,?,?,?,?)
            ON CONFLICT(section_id) DO UPDATE SET
              last_item_id = COALESCE(excluded.last_item_id, stage_section_progress.last_item_id),
              last_position = CASE WHEN excluded.last_item_id IS NOT NULL THEN excluded.last_position ELSE stage_section_progress.last_position END,
              updated_at = excluded.updated_at
            """,
            arguments: [sectionID, gateID, lastItemID, pos, now.timeIntervalSince1970]
        )
    }

    func computeGateLearned(in db: Database, gate: StageGate, starter: StageStarterState?) -> Bool {
        let skipped: Int = (try? Int.fetchOne(db, sql: "SELECT is_skipped FROM stage_gate_state WHERE gate_id = ?", arguments: [gate.id])) ?? 0
        if skipped == 1 { return false }
        let req = catalog.sections(gateID: gate.id, requiredOnly: true)
        if gate.id == "G04" {
            let st = starter ?? profile(in: db).starter
            if st.g04StarterCleared { return true }
            if isStarterSubBatchComplete(in: db, state: st) { return true }
        }
        guard !req.isEmpty else { return false }
        return req.allSatisfy { sectionProgress(in: db, section: $0).isLearned }
    }

    func computeGateVerified(in db: Database, gateID: String) -> Bool {
        let skipped: Int = (try? Int.fetchOne(db, sql: "SELECT is_skipped FROM stage_gate_state WHERE gate_id = ?", arguments: [gateID])) ?? 0
        if skipped == 1 { return false }
        guard let rows = try? Row.fetchAll(db, sql: "SELECT result_json FROM stage_check_session WHERE scope = 'gate' AND scope_id = ? AND mode = 'formal' AND status = 'completed'", arguments: [gateID]) else { return false }
        for r in rows {
            let json: String = r["result_json"] ?? "{}"
            if let res = JSONCoding.decode(StageCheckResult.self, fromString: json), res.passed, res.status == StageCheckStatus.completed.rawValue {
                return true
            }
        }
        return false
    }

    private func checkBadge(in db: Database, gateID: String) -> (formal: Bool, preview: Bool, label: String, lastAt: Double?) {
        guard let rows = try? Row.fetchAll(db, sql: "SELECT mode, result_json, completed_at, updated_at FROM stage_check_session WHERE scope = 'gate' AND scope_id = ? AND status IN ('completed','notEvaluated') ORDER BY COALESCE(completed_at, updated_at) DESC", arguments: [gateID]) else {
            return (false, false, "未验证", nil)
        }
        var formal = false
        var preview = false
        var latestLabel = "未验证"
        var latestAt: Double? = nil
        for r in rows {
            let mode: String = r["mode"] ?? "preview"
            let json: String = r["result_json"] ?? "{}"
            let at: Double? = r["completed_at"] ?? r["updated_at"]
            if latestAt == nil { latestAt = at; latestLabel = "" }
            if let res = JSONCoding.decode(StageCheckResult.self, fromString: json) {
                if mode == "formal", res.passed, res.status == "completed" { formal = true }
                if mode == "preview", res.previewScoreMet { preview = true }
                if at == latestAt && latestLabel.isEmpty { latestLabel = res.evidenceLabel }
            }
        }
        let skipped: Int = (try? Int.fetchOne(db, sql: "SELECT is_skipped FROM stage_gate_state WHERE gate_id = ?", arguments: [gateID])) ?? 0
        if skipped == 1 { return (false, preview, "已跳过·不授予验证", latestAt) }
        let label = formal ? "独立验证通过" : (latestLabel.isEmpty ? (preview ? "预览自测达标（非正式）" : "未通过·可继续学习") : latestLabel)
        return (formal, preview, label, latestAt)
    }

    private func computeMastery(in db: Database, sectionIDs: [String], abilityHint: Ability) -> StageMasterySummary {
        guard !sectionIDs.isEmpty else {
            return StageMasterySummary(level: .unseen, dueDay: nil, intervalDays: 0, independentCount: 0, assistedCount: 0, retryCount: 0, formalEvidenceCount: 0, pendingReviewCount: 0, label: "未形成正式长期掌握")
        }
        let placeholders = sectionIDs.map { _ in "?" }.joined(separator: ",")
        let rows = (try? Row.fetchAll(db, sql: """
            SELECT attempt_id, classification, local_day, source_family FROM learning_record
            WHERE knowledge_point_id IN (\(placeholders)) AND formal = 1 AND disputed = 0 AND submitted_at IS NOT NULL
            ORDER BY local_day, submitted_at, id
            """, arguments: StatementArguments(sectionIDs))) ?? []
        var evidence: [EvidencePoint] = []
        for r in rows {
            let cls = Classification(rawValue: r["classification"] ?? "") ?? .notEvaluated
            evidence.append(EvidencePoint(classification: cls, day: r["local_day"] ?? "", scenario: r["source_family"] ?? "", attemptId: r["attempt_id"] ?? ""))
        }
        let pendingRow = try? Row.fetchOne(db, sql: """
            SELECT COUNT(*) AS c FROM learning_record
            WHERE knowledge_point_id IN (\(placeholders)) AND formal = 0 AND submitted_at IS NOT NULL AND disputed = 0
              AND (self_assessed = 1 OR ability IN ('speaking','pronunciation') OR answer_kind = 'self')
            """, arguments: StatementArguments(sectionIDs))
        let pending = pendingRow?["c"] as Int? ?? 0

        guard !evidence.isEmpty else {
            let label: String
            if pending > 0 { label = "待评阅 \(pending) 条（自评/口语/自由表达不作独立分数）" }
            else { label = "未形成正式长期掌握（当前学习为预览或非正式证据）" }
            return StageMasterySummary(level: .unseen, dueDay: nil, intervalDays: 0, independentCount: 0, assistedCount: 0, retryCount: 0, formalEvidenceCount: 0, pendingReviewCount: pending, label: label)
        }
        let comp = ReviewScheduler.compute(evidence: evidence)
        var label = comp.level.label(for: abilityHint) + "（仅正式回执）"
        if pending > 0 { label += "；待评阅 \(pending) 条" }
        return StageMasterySummary(
            level: comp.level, dueDay: comp.dueDay, intervalDays: comp.intervalDays,
            independentCount: comp.independentCount, assistedCount: comp.assistedCount, retryCount: comp.retryCount,
            formalEvidenceCount: evidence.count, pendingReviewCount: pending, label: label
        )
    }

    public func gateProgress(gateID: String) -> StageGateProgress? {
        guard let gate = catalog.gate(id: gateID) else { return nil }
        return try? userDB.queue.read { db in self.gateProgress(in: db, gate: gate) }
    }

    func gateProgress(in db: Database, gate: StageGate) -> StageGateProgress {
        let p = profile(in: db)
        let row = try? Row.fetchOne(db, sql: "SELECT * FROM stage_gate_state WHERE gate_id = ?", arguments: [gate.id])
        let skipped = (row?["is_skipped"] as Int? ?? 0) != 0
        let reqSections = catalog.sections(gateID: gate.id, requiredOnly: true)
        let optSections = gate.sections.filter { !$0.isRequired }
        let reqProgress = reqSections.map { sectionProgress(in: db, section: $0) }
        let optProgress = optSections.map { sectionProgress(in: db, section: $0) }
        let learnedReqCount = reqProgress.filter(\.isLearned).count
        let learnedOptCount = optProgress.filter(\.isLearned).count
        let starterCleared = gate.id == "G04" && (p.starter.g04StarterCleared || isStarterSubBatchComplete(in: db, state: p.starter))
        let learned = computeGateLearned(in: db, gate: gate, starter: p.starter)
        let badge = checkBadge(in: db, gateID: gate.id)
        let verified = !skipped && badge.formal
        let allSections = reqSections + optSections
        let secIDs = allSections.map(\.id)
        let canonicalAbility = reqSections.first.map { Self.canonicalSectionAbility($0, gateID: gate.id) } ?? .reading
        let mastery = skipped
            ? StageMasterySummary(level: .unseen, dueDay: nil, intervalDays: 0, independentCount: 0, assistedCount: 0, retryCount: 0, formalEvidenceCount: 0, pendingReviewCount: 0, label: "已跳过·不授予掌握")
            : computeMastery(in: db, sectionIDs: secIDs, abilityHint: canonicalAbility)

        let statusText: String
        if skipped {
            statusText = "已跳过"
        } else if learned {
            statusText = learnedReqCount < reqSections.count ? "已学（起步批次）" : "已学"
        } else if learnedReqCount > 0 || reqProgress.contains(where: { $0.teachingCompleted }) {
            statusText = "进行中（待复练/续学）"
        } else {
            statusText = "未开始"
        }
        _ = allSections
        return StageGateProgress(
            gateID: gate.id, stageID: gate.stageId, title: gate.title,
            isCurrent: p.currentGateID == gate.id, isBrowse: (p.browseGateID ?? p.currentGateID) == gate.id,
            isSkipped: skipped, skipReason: row?["skip_reason"] ?? "", skippedAt: row?["skipped_at"], startedHere: (row?["started_here"] as Int? ?? 0) != 0,
            requiredSectionCount: reqSections.count, learnedRequiredSectionCount: learnedReqCount,
            optionalSectionCount: optSections.count, learnedOptionalSectionCount: learnedOptCount,
            isLearned: learned, isVerified: verified, previewCheckPassed: !skipped && badge.preview, lastCheckLabel: badge.label,
            starterCleared: starterCleared, mastery: mastery,
            statusText: statusText, verificationBadgeText: verified ? "独立验证" : (badge.preview && !skipped ? "预览达标·非正式" : "未独立验证")
        )
    }

    public func stageProgress(stageID: String) -> StageStageProgress? {
        guard let stage = catalog.stage(id: stageID) else { return nil }
        return try? userDB.queue.read { db in self.stageProgress(in: db, stage: stage) }
    }

    func stageProgress(in db: Database, stage: StageStage) -> StageStageProgress {
        let gates = catalog.gates(inStage: stage.id)
        let infos = gates.map { gateProgress(in: db, gate: $0) }
        let nonSkipped = infos.filter { !$0.isSkipped }
        return StageStageProgress(
            stageID: stage.id, order: stage.order, name: stage.name, objective: stage.objective,
            gateIDs: gates.map(\.id), totalGates: gates.count,
            learnedGates: nonSkipped.filter(\.isLearned).count,
            verifiedGates: nonSkipped.filter(\.isVerified).count,
            skippedGates: infos.filter(\.isSkipped).count,
            requiredSectionTotal: infos.reduce(0) { $0 + $1.requiredSectionCount },
            learnedRequiredSections: nonSkipped.reduce(0) { $0 + $1.learnedRequiredSectionCount }
        )
    }

    public func overviewSummary() -> StageOverviewSummary {
        if let result = try? userDB.queue.read({ db in self.overviewSummary(in: db) }) {
            return result
        }
        let p = profile()
        return StageOverviewSummary(
            totalGates: catalog.gates.count, learnableGateCount: 0, learnedGateCount: 0, verifiedGateCount: 0,
            previewCheckPassedGateCount: 0, skippedGateCount: 0, learnedRequiredSections: 0,
            totalRequiredSections: catalog.gates.reduce(0) { $0 + $1.requiredSections.count },
            approvedCheckItemCount: catalog.gates.flatMap(\.checkItems).filter(\.isApprovedForFormalCheck).count,
            totalCheckItems: catalog.gates.flatMap(\.checkItems).count,
            currentStageID: p.currentStageID, currentGateID: p.currentGateID,
            currentSectionID: p.currentSectionID ?? "", nextActionText: p.currentGateID,
            mainlineIsFoundation: p.isFoundationMainline, suggestsFoundation: p.suggestsFoundation
        )
    }

    private func overviewSummary(in db: Database) -> StageOverviewSummary {
        let p = profile(in: db)
        let gates = catalog.gates
        let infos = gates.map { gateProgress(in: db, gate: $0) }
        let stages = catalog.stages.map { stageProgress(in: db, stage: $0) }
        let learnable = gates.filter { g in
            let secs = catalog.sections(gateID: g.id)
            return !secs.isEmpty && secs.contains { !$0.rules.isEmpty || !$0.examples.isEmpty || !$0.explanation.isEmpty } && secs.contains { !$0.practice.isEmpty }
        }.count
        let currentGate = catalog.gate(id: p.currentGateID)
        let secID = p.currentSectionID.flatMap { catalog.section(id: $0)?.id } ?? (currentGate.flatMap { self.nextSectionInGate(in: db, gate: $0) }) ?? catalog.firstSection(gateID: p.currentGateID)?.id ?? ""
        let nextText: String
        if let sec = catalog.section(id: secID), let curGate = currentGate {
            let sp = sectionProgress(in: db, section: sec)
            nextText = "\(curGate.title) · \(sec.title)（\(sp.evidenceLabel)）"
        } else {
            nextText = currentGate?.title ?? "选择起点"
        }
        let allCheck = catalog.gates.flatMap(\.checkItems)
        return StageOverviewSummary(
            totalGates: gates.count, learnableGateCount: learnable,
            learnedGateCount: infos.filter { !$0.isSkipped && $0.isLearned }.count,
            verifiedGateCount: infos.filter(\.isVerified).count,
            previewCheckPassedGateCount: infos.filter { !$0.isSkipped && $0.previewCheckPassed }.count,
            skippedGateCount: infos.filter(\.isSkipped).count,
            learnedRequiredSections: stages.reduce(0) { $0 + $1.learnedRequiredSections },
            totalRequiredSections: stages.reduce(0) { $0 + $1.requiredSectionTotal },
            approvedCheckItemCount: allCheck.filter(\.isApprovedForFormalCheck).count,
            totalCheckItems: allCheck.count,
            currentStageID: p.currentStageID, currentGateID: p.currentGateID, currentSectionID: secID,
            nextActionText: nextText, mainlineIsFoundation: p.isFoundationMainline, suggestsFoundation: p.suggestsFoundation
        )
    }

    // MARK: - G28 小目标

    /// G28 当前应推进的小目标索引（0...7），全部完成返回 8。
    public func currentGoalIndex(forGate gateID: String) -> Int {
        let req = catalog.sections(gateID: gateID, requiredOnly: true).sorted { $0.order < $1.order }
        guard let result = try? userDB.queue.read({ db -> Int in
            for (idx, sec) in req.enumerated() where !self.sectionProgress(in: db, section: sec).isLearned { return idx }
            return req.count
        }) else { return 0 }
        return result
    }

    // MARK: - 起步 Starter-300

    public func installedPackIDs() -> Set<String> {
        Set(((try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT DISTINCT pack_id FROM pack_activation WHERE status = 'active'")
        }) ?? []))
    }

    /// 复用现有掌握记录：词库 knowledge_mastery 已掌握义项 + 阶段起步已回忆正确词，绝不修改原掌握记录。
    public func starterLearnedWordIDs(installedPackIDs: Set<String>? = nil) -> Set<String> {
        (try? userDB.queue.read { db in
            self.starterLearnedWordIDs(in: db).union(self.profile(in: db).starter.recallCorrectWordIDs)
        }) ?? []
    }

    public func starterSnapshot(installedPackIDs: Set<String>? = nil) -> StageStarterSnapshot {
        (try? userDB.queue.write { db in
            let before = self.profile(in: db).starter
            let installed = installedPackIDs ?? self.installedPackIDs(in: db)
            let normalized = self.normalizedStarterState(in: db, state: before, installed: installed)
            if normalized != before {
                try self.saveStarterState(in: db, normalized, now: Date())
            }
            return self.starterSnapshot(in: db, installedPackIDs: installed)
        }) ?? starterSnapshotFallback(installedPackIDs: installedPackIDs)
    }

    private func normalizedStarterState(in db: Database, state: StageStarterState, installed: Set<String>) -> StageStarterState {
        var st = state
        let batches = catalog.starterBatchesSorted()
        st.subBatchSize = min(20, max(1, st.subBatchSize))
        if st.activeBatchID.isEmpty || !batches.contains(where: { $0.batchId == st.activeBatchID }) {
            st.activeBatchID = batches.first?.batchId ?? ""
        }
        if st.selectedBatchID.isEmpty {
            st.selectedBatchID = st.activeBatchID
        }
        if st.activeWordIDs.isEmpty {
            st = buildNextStarterWindow(in: db, state: st, installed: installed)
        }
        return st
    }

    private func starterSnapshotFallback(installedPackIDs: Set<String>?) -> StageStarterSnapshot {
        let installed = installedPackIDs ?? Set<String>()
        let batches = catalog.starterBatchesSorted()
        let allItems = batches.flatMap(\.items)
        let cov = catalog.starterCoverage(installedPackIDs: installed, learnedWordIDs: [])
        let builtIn = allItems.filter(\.builtInGroup)
        let ext = allItems.filter { !$0.builtInGroup }
        return StageStarterSnapshot(
            batches: batches, activeBatchID: batches.first?.batchId ?? "", selectedBatchID: batches.first?.batchId ?? "",
            subBatchSize: 5, coverage: cov,
            builtInTotal: builtIn.count, extensionTotal: ext.count,
            builtInReadyCount: builtIn.filter { installed.contains($0.packId) }.count,
            extensionReadyCount: ext.filter { installed.contains($0.packId) }.count,
            installedPackIDs: installed, words: [], extraBatchWords: [],
            isCurrentSubBatchComplete: false, completedSubBatches: 0,
            canContinueToG05: false, allStarterSatisfied: false
        )
    }

    func starterSnapshot(in db: Database, installedPackIDs: Set<String>? = nil) -> StageStarterSnapshot {
        let installed = installedPackIDs ?? self.installedPackIDs(in: db)
        let state = normalizedStarterState(in: db, state: profile(in: db).starter, installed: installed)
        let batches = catalog.starterBatchesSorted()
        let allItems = batches.flatMap(\.items)

        let itemByWord = Dictionary(allItems.map { ($0.wordId, $0) }, uniquingKeysWith: { a, _ in a })
        let meaningToWord = Dictionary(allItems.map { ($0.meaningId, $0.wordId) }, uniquingKeysWith: { a, _ in a })
        var mastered = Set<String>()
        if let rows = try? Row.fetchAll(db, sql: "SELECT DISTINCT target_kind, target_id FROM knowledge_mastery WHERE target_kind IN ('word_meaning','word') AND level IN ('initial_independent','independent')") {
            for r in rows {
                let kind: String = r["target_kind"] ?? ""
                let tid: String = r["target_id"] ?? ""
                if kind == "word_meaning", let w = meaningToWord[tid] { mastered.insert(w) }
                else if itemByWord[tid] != nil { mastered.insert(tid) }
            }
        }
        let studiedSet = Set(state.studiedWordIDs)
        let attemptedSet = Set(state.recallAttemptedWordIDs)
        let correctSet = Set(state.recallCorrectWordIDs)
        func status(for it: StarterBatchItem) -> StageStarterWordStatus {
            let m = mastered.contains(it.wordId)
            return StageStarterWordStatus(
                item: it, packReady: installed.contains(it.packId), masteredInVocab: m,
                studied: studiedSet.contains(it.wordId) || m,
                recallAttempted: attemptedSet.contains(it.wordId) || m,
                recallCorrect: correctSet.contains(it.wordId) || m
            )
        }
        let activeWords = state.activeWordIDs.compactMap { itemByWord[$0] }.map(status)
        let activeSet = Set(state.activeWordIDs)
        let allWords = allItems.map(status)
        let extraWords = allWords.filter { !activeSet.contains($0.item.wordId) }

        let requiredWords = activeWords.filter { $0.canLearnOffline }
        let subComplete = !requiredWords.isEmpty && requiredWords.allSatisfy { $0.satisfied }
        let allSatisfied = !allWords.isEmpty && allWords.allSatisfy { $0.satisfied }

        let cov = catalog.starterCoverage(installedPackIDs: installed, learnedWordIDs: starterLearnedWordIDs(in: db).union(state.recallCorrectWordIDs))
        let builtInItems = allItems.filter(\.builtInGroup)
        let extItems = allItems.filter { !$0.builtInGroup }

        return StageStarterSnapshot(
            batches: batches, activeBatchID: state.activeBatchID, selectedBatchID: state.selectedBatchID,
            subBatchSize: state.subBatchSize, coverage: cov,
            builtInTotal: builtInItems.count, extensionTotal: extItems.count,
            builtInReadyCount: builtInItems.filter { installed.contains($0.packId) }.count,
            extensionReadyCount: extItems.filter { installed.contains($0.packId) }.count,
            installedPackIDs: installed,
            words: activeWords, extraBatchWords: extraWords,
            isCurrentSubBatchComplete: subComplete,
            completedSubBatches: state.completedSubBatches,
            canContinueToG05: state.g04StarterCleared || subComplete,
            allStarterSatisfied: allSatisfied
        )
    }

    private func isStarterSubBatchComplete(in db: Database, state: StageStarterState) -> Bool {
        guard !state.activeWordIDs.isEmpty else { return false }
        let installed = installedPackIDs(in: db)
        let snap = starterSnapshot(in: db, installedPackIDs: installed)
        let required = snap.words.filter { $0.canLearnOffline }
        return !required.isEmpty && required.allSatisfy { $0.satisfied }
    }

    /// 构造下一个起步小批：优先当前主题剩余未满足词，带上轮未回忆正确的词滚动，随后跨主题滚动。
    private func buildNextStarterWindow(in db: Database, state: StageStarterState, installed: Set<String>) -> StageStarterState {
        var next = state
        next.subBatchSize = min(20, max(1, next.subBatchSize))
        let batches = catalog.starterBatchesSorted()
        guard !batches.isEmpty else { return next }

        let allItems = batches.flatMap(\.items)
        let itemByWord = Dictionary(allItems.map { ($0.wordId, $0) }, uniquingKeysWith: { a, _ in a })
        let learnedIDs = starterLearnedWordIDs(in: db)
        let studiedSet = Set(next.studiedWordIDs)
        let correctSet = Set(next.recallCorrectWordIDs)

        let activeBatch = batches.first(where: { $0.batchId == next.activeBatchID }) ?? batches[0]
        let startOrderIdx = batches.firstIndex(where: { $0.batchId == activeBatch.batchId }) ?? 0

        func isSatisfied(_ wid: String) -> Bool {
            learnedIDs.contains(wid) || correctSet.contains(wid)
        }

        // 1) 当前小批中已学习/已回忆但未正确回忆的词优先滚入下一轮，避免遗留词丢失。
        var orderedCandidates: [String] = []
        var seen = Set<String>()
        func appendCandidate(_ wid: String) {
            guard !seen.contains(wid), itemByWord[wid] != nil else { return }
            seen.insert(wid)
            orderedCandidates.append(wid)
        }
        for wid in next.activeWordIDs where !isSatisfied(wid) { appendCandidate(wid) }

        // 2) 当前主题游标之后的未满足词。
        let batchItems = activeBatch.items.sorted { $0.position < $1.position }
        let offset = next.perBatchOffsets[activeBatch.batchId] ?? 0
        let rotated = Array(batchItems[offset...]) + Array(batchItems[..<min(offset, batchItems.count)])
        for it in rotated where !isSatisfied(it.wordId) { appendCandidate(it.wordId) }

        // 3) 其它主题依次补足（贯穿后续各关滚动）。
        for step in 1..<batches.count {
            let b = batches[(startOrderIdx + step) % batches.count]
            for it in b.items.sorted(by: { $0.position < $1.position }) where !isSatisfied(it.wordId) {
                appendCandidate(it.wordId)
            }
        }

        // 已装词包或内置离线词卡就绪的词按主题顺序优先进入小批。
        let readyFirst = orderedCandidates.filter { itemByWord[$0].map { installed.contains($0.packId) || $0.hasOfflineEntry } ?? false }
        let missingLater = orderedCandidates.filter { itemByWord[$0].map { !(installed.contains($0.packId) || $0.hasOfflineEntry) } ?? true }
        let chosen = Array((readyFirst + missingLater).prefix(next.subBatchSize))

        next.activeWordIDs = chosen
        // 更新所属批次游标（只前进经过的词位置，不清空已学/已回忆去重进度）。
        if !chosen.isEmpty, let firstItem = itemByWord[chosen[0]] {
            if let bIdx = batches.firstIndex(where: { $0.batchId == firstItem.packBatchID(in: batches) }) {
                next.activeBatchID = batches[bIdx].batchId
                let b = batches[bIdx]
                let lastInBatch = chosen.reversed().compactMap { wid -> Int? in
                    b.items.first(where: { $0.wordId == wid })?.position
                }.max() ?? offset
                next.perBatchOffsets[b.batchId] = lastInBatch % max(1, b.items.count)
            }
        }
        next.currentSubBatchCounted = false
        return next
    }

    public func setStarterSubBatchSize(_ size: Int, now: Date = Date()) throws {
        let clamped = min(20, max(1, size))
        try userDB.queue.write { db in
            var st = self.profile(in: db).starter
            st.subBatchSize = clamped
            let installed = self.installedPackIDs(in: db)
            if !st.activeWordIDs.isEmpty && clamped < st.activeWordIDs.count {
                st.activeWordIDs = Array(st.activeWordIDs.prefix(clamped))
                st.currentSubBatchCounted = false
            } else if st.activeWordIDs.count < clamped {
                st = self.buildNextStarterWindow(in: db, state: st, installed: installed)
            }
            try self.saveStarterState(in: db, st, now: now)
        }
    }

    public func selectStarterTheme(batchID: String, now: Date = Date()) throws {
        guard catalog.starterBatchesSorted().contains(where: { $0.batchId == batchID }) else {
            throw StageError.invalidState("未知起步主题批次：\(batchID)")
        }
        try userDB.queue.write { db in
            var st = self.profile(in: db).starter
            // 只切换浏览与目标批次，保留 activeWordIDs 中未完成进度与全局 studied/recalled 集合。
            st.selectedBatchID = batchID
            if st.activeWordIDs.isEmpty {
                st.activeBatchID = batchID
                let installed = self.installedPackIDs(in: db)
                st = self.buildNextStarterWindow(in: db, state: st, installed: installed)
            }
            try self.saveStarterState(in: db, st, now: now)
        }
    }

    /// 以所选主题开启下一小批（原主题游标与已学去重保留在 perBatchOffsets 与全局集合中）。
    public func startSubBatchFromSelectedTheme(now: Date = Date()) throws {
        try userDB.queue.write { db in
            var st = self.profile(in: db).starter
            let batches = self.catalog.starterBatchesSorted()
            let target = batches.first(where: { $0.batchId == st.selectedBatchID }) ?? batches.first
            guard let target else { return }
            st.activeBatchID = target.batchId
            // 把该主题剩余未满足词放到 activeWordIDs 最前滚动。
            let installed = self.installedPackIDs(in: db)
            let offset = st.perBatchOffsets[target.batchId] ?? 0
            let items = target.items.sorted { $0.position < $1.position }
            let rot = Array(items[offset...]) + Array(items[..<min(offset, items.count)])
            let learned = self.starterLearnedWordIDs(in: db)
            let correct = Set(st.recallCorrectWordIDs)
            let preferred = rot.map(\.wordId).filter { !learned.contains($0) && !correct.contains($0) }
            let carry = st.activeWordIDs.filter { !learned.contains($0) && !correct.contains($0) && !preferred.contains($0) }
            st.activeWordIDs = Array((preferred + carry).prefix(st.subBatchSize))
            st.currentSubBatchCounted = false
            try self.saveStarterState(in: db, st, now: now)
        }
    }

    public func advanceStarterSubBatch(now: Date = Date()) throws {
        try userDB.queue.write { db in
            var st = self.profile(in: db).starter
            if self.isStarterSubBatchComplete(in: db, state: st) && !st.currentSubBatchCounted {
                st.completedSubBatches += 1
                st.g04StarterCleared = true
                st.currentSubBatchCounted = true
            }
            let installed = self.installedPackIDs(in: db)
            st = self.buildNextStarterWindow(in: db, state: st, installed: installed)
            try self.saveStarterState(in: db, st, now: now)
        }
    }

    public func markStarterWordStudied(wordID: String, now: Date = Date()) throws {
        guard let starterItem = catalog.allStarterItems.first(where: { $0.wordId == wordID }) else {
            throw StageError.itemMissing(wordID)
        }
        try userDB.queue.write { db in
            var st = self.profile(in: db).starter
            if !st.studiedWordIDs.contains(wordID) { st.studiedWordIDs.append(wordID) }
            self.refreshStarterMilestone(in: db, state: &st, installed: self.installedPackIDs(in: db))
            try self.saveStarterState(in: db, st, now: now)
            // 记录已学曝光（持久、可备份），不生成正式成绩。
            try db.execute(
                sql: "INSERT INTO eos2_exposure(family, variant_group, event_kind, first_at, origin) VALUES (?, ?, 'study', ?, 'stage') ON CONFLICT(family, variant_group, event_kind) DO NOTHING",
                arguments: ["starter.\(starterItem.packId)", "starter.\(starterItem.wordId)", now.timeIntervalSince1970]
            )
        }
    }

    private func refreshStarterMilestone(in db: Database, state: inout StageStarterState, installed: Set<String>) {
        let learned = starterLearnedWordIDs(in: db).union(state.recallCorrectWordIDs)
        if isStarterSubBatchCompleteStatic(state: state, installed: installed, itemByWord: Dictionary(catalog.allStarterItems.map { ($0.wordId, $0) }, uniquingKeysWith: { a, _ in a }), learned: learned) {
            state.g04StarterCleared = true
        }
    }

    private func isStarterSubBatchCompleteStatic(state: StageStarterState, installed: Set<String>, itemByWord: [String: StarterBatchItem], learned: Set<String>) -> Bool {
        guard !state.activeWordIDs.isEmpty else { return false }
        let studied = Set(state.studiedWordIDs)
        let attempted = Set(state.recallAttemptedWordIDs)
        let required = state.activeWordIDs.compactMap { itemByWord[$0] }.filter { installed.contains($0.packId) || $0.hasOfflineEntry }
        guard !required.isEmpty else { return false }
        return required.allSatisfy { it in
            learned.contains(it.wordId) || (studied.contains(it.wordId) && attempted.contains(it.wordId))
        }
    }

    private func installedPackIDs(in db: Database) -> Set<String> {
        Set(((try? String.fetchAll(db, sql: "SELECT DISTINCT pack_id FROM pack_activation WHERE status = 'active'")) ?? []))
    }

    private func starterLearnedWordIDs(in db: Database) -> Set<String> {
        let starterItems = catalog.allStarterItems
        let meaningToWord = Dictionary(starterItems.map { ($0.meaningId, $0.wordId) }, uniquingKeysWith: { a, _ in a })
        let known = Set(starterItems.map(\.wordId))
        var learned = Set<String>()
        if let rows = try? Row.fetchAll(db, sql: "SELECT DISTINCT target_kind, target_id FROM knowledge_mastery WHERE target_kind IN ('word_meaning','word') AND level IN ('initial_independent','independent')") {
            for r in rows {
                let kind: String = r["target_kind"] ?? ""
                let tid: String = r["target_id"] ?? ""
                if kind == "word_meaning", let w = meaningToWord[tid] { learned.insert(w) }
                else if known.contains(tid) { learned.insert(tid) }
            }
        }
        return learned
    }

    /// 起步回忆客观题：确定性的四选一中文释义（离线可用、不依赖音频与模型）。
    public func starterRecallItem(for starterItem: StarterBatchItem) -> StageItem {
        let sectionID = catalog.sections(gateID: "G04", requiredOnly: true).first?.id ?? "foundation.G04.starter"
        let gloss = starterGloss(for: starterItem)
        var pool: [String] = []
        let allItems = catalog.allStarterItems.sorted { $0.wordId < $1.wordId }
        // 以 wordId 哈希为起点确定性挑选干扰项释义。
        let seed = abs(starterItem.wordId.unicodeScalars.reduce(0) { ($0 &* 31) &+ Int($1.value) })
        if allItems.count > 1 {
            for offset in stride(from: 1, through: allItems.count, by: 1) {
                let idx = (seed + offset * 7) % allItems.count
                let candidateGloss = starterGloss(for: allItems[idx])
                if candidateGloss != gloss, !pool.contains(candidateGloss), !candidateGloss.isEmpty {
                    pool.append(candidateGloss)
                    if pool.count == 3 { break }
                }
            }
        }
        while pool.count < 3 { pool.append(gloss) }

        struct Opt { let id: String; let text: String; let correct: Bool }
        var opts = [
            Opt(id: "a", text: pool[0], correct: false),
            Opt(id: "b", text: pool[1], correct: false),
            Opt(id: "c", text: pool[2], correct: false),
            Opt(id: "d", text: gloss, correct: true)
        ]
        // 确定性轮换正确项位置，避免永远固定在同一选项。
        let shift = seed % 4
        opts = (0..<4).map { opts[($0 + shift) % 4] }
        let correctID = opts.first(where: { $0.correct })!.id
        return StageItem(
            id: "starter.recall.\(starterItem.wordId)",
            type: "singleChoice",
            prompt: "回忆词义：\(starterItem.headword)",
            options: opts.map { StageOption(id: $0.id, text: $0.text) },
            correctOptionIds: [correctID],
            acceptedAnswers: [gloss],
            sampleAnswer: gloss,
            gradingMode: "objective",
            keyPoint: starterItem.headword,
            explanation: starterRecallExplanation(for: starterItem, gloss: gloss),
            hint: starterItem.lexicon?.exampleEn.isEmpty == false ? "回想例句：\(starterItem.lexicon?.exampleEn ?? "")" : "先回想它在常用句里的意思，再选择释义。",
            reviewStatus: "editorial-preview",
            formalEvidence: false,
            sectionId: sectionID,
            itemFamilyId: "starter.recall.\(starterItem.wordId)",
            exposureGroup: "starter.recall.\(starterItem.wordId)"
        )
    }

    private func starterRecallExplanation(for starterItem: StarterBatchItem, gloss: String) -> String {
        var text = "「\(starterItem.headword)」在这里的核心意思是「\(gloss)」。"
        if let lex = starterItem.lexicon, !lex.exampleEn.isEmpty {
            text += "\n例句：\(lex.exampleEn)\n\(lex.exampleZh)"
        }
        return text
    }

    public func starterGloss(for starterItem: StarterBatchItem) -> String {
        if let g = starterItem.lexicon?.gloss.trimmingCharacters(in: .whitespacesAndNewlines), !g.isEmpty {
            return g
        }
        if let vc = vocabCatalog {
            if let info = vc.meaningInfo(meaningId: starterItem.meaningId), !info.sense.cn.trimmingCharacters(in: .whitespaces).isEmpty {
                return info.sense.cn
            }
            if let cand = vc.candidate(byMeaningId: starterItem.meaningId) ?? vc.candidate(candidateId: starterItem.candidateId) ?? vc.candidate(byWordId: starterItem.wordId) {
                if let sense = cand.legacySenses.first(where: { $0.id == starterItem.meaningId }) ?? cand.legacySenses.first, !sense.cn.isEmpty {
                    return sense.cn
                }
                if !cand.gloss.isEmpty { return cand.gloss }
            }
        }
        return starterItem.headword
    }

    // MARK: - 作答草稿与开始/恢复

    public func startOrResumeAttempt(item: StageItem, context: StageContext, contextRef: String = "", stepID: String? = nil, slot: Int? = nil, resumeExisting: Bool? = nil, now: Date = Date()) throws -> StartedStageAttempt {
        let shouldResume: Bool
        if let resumeExisting { shouldResume = resumeExisting } else { shouldResume = context == .plan || context == .teaching || context == .practice || context == .review || context == .starter }
        let resolvedSectionID = item.sectionId.isEmpty ? (catalog.section(id: contextRef)?.id ?? "") : item.sectionId
        guard let resolvedSection = catalog.section(id: resolvedSectionID) ?? catalog.section(id: contextRef) ?? catalog.sections(gateID: contextRef).first else {
            if context != .starter && item.sectionId.isEmpty {
                throw StageError.sectionNotFound(resolvedSectionID.isEmpty ? contextRef : resolvedSectionID)
            }
            // starter 合成题允许显式 sectionId（已在 starterRecallItem 设置），此处兜底第一小节
            throw StageError.sectionNotFound(resolvedSectionID)
        }
        let sectionID = resolvedSection.id
        let gateID = resolvedSection.gateId
        let version = catalog.itemVersion(item)
        let ref = contextRef.isEmpty ? sectionID : contextRef
        let effectiveStepID = stepID ?? (context == .plan ? ref : nil)

        return try userDB.queue.write { db in
            if shouldResume {
                let existingRows = try Row.fetchAll(db, sql: "SELECT * FROM stage_attempt WHERE item_id = ? AND context = ? AND context_ref = ? AND submitted_at IS NULL ORDER BY started_at DESC, rowid DESC", arguments: [item.id, context.rawValue, ref])
                for row in existingRows {
                    let oldID: String = row["attempt_id"]
                    let oldVer: String = row["item_version"]
                    if oldVer == version {
                        if let requestedStepID = stepID {
                            let envelope: StageFeedbackEnvelope? = (row["feedback_json"] as String?).flatMap { JSONCoding.decode(StageFeedbackEnvelope.self, fromString: $0) }
                            let resumeRow = try Row.fetchOne(db, sql: "SELECT step_id FROM eos2_resume WHERE session_id = ?", arguments: [self.draftSessionID(oldID)])
                            let draftStepID: String? = envelope?.meta.stepID ?? (resumeRow?["step_id"] as String?)
                            guard draftStepID == requestedStepID else { continue }
                        }
                        return StartedStageAttempt(attemptID: oldID, itemID: item.id, itemVersion: oldVer, sectionID: sectionID, gateID: gateID, context: context.rawValue, contextRef: ref, resumed: true, replacedReadOnlyAttemptID: nil, draft: self.loadDraft(in: db, attemptID: oldID, item: item))
                    } else {
                        // 旧版草稿只读保留，换发新版本号的新尝试号
                        let newAttemptID = Self.newAttemptID()
                        try self.insertNewAttempt(in: db, attemptID: newAttemptID, item: item, version: version, context: context.rawValue, contextRef: ref, sectionID: sectionID, gateID: gateID, stepID: effectiveStepID, slot: slot, now: now)
                        let draft = self.loadDraft(in: db, attemptID: newAttemptID, item: item)
                        return StartedStageAttempt(attemptID: newAttemptID, itemID: item.id, itemVersion: version, sectionID: sectionID, gateID: gateID, context: context.rawValue, contextRef: ref, resumed: false, replacedReadOnlyAttemptID: oldID, draft: draft)
                    }
                }
            }

            let attemptID = Self.newAttemptID()
            try insertNewAttempt(in: db, attemptID: attemptID, item: item, version: version, context: context.rawValue, contextRef: ref, sectionID: sectionID, gateID: gateID, stepID: effectiveStepID, slot: slot, now: now)
            let draft = loadDraft(in: db, attemptID: attemptID, item: item)
            return StartedStageAttempt(attemptID: attemptID, itemID: item.id, itemVersion: version, sectionID: sectionID, gateID: gateID, context: context.rawValue, contextRef: ref, resumed: false, replacedReadOnlyAttemptID: nil, draft: draft)
        }
    }

    public static func newAttemptID() -> String { "sa." + UUID().uuidString.lowercased() }

    private func insertNewAttempt(in db: Database, attemptID: String, item: StageItem, version: String, context: String, contextRef: String, sectionID: String, gateID: String, stepID: String?, slot: Int?, now: Date) throws {
        let ts = now.timeIntervalSince1970
        let day = DayClock.dayKey(for: now)
        try db.execute(
            sql: """
            INSERT INTO stage_attempt(attempt_id, item_id, item_version, content_version, section_id, gate_id, context, context_ref, local_day, started_at)
            VALUES (?,?,?,?,?,?,?,?,?,?)
            """,
            arguments: [attemptID, item.id, version, catalog.contentVersion, sectionID, gateID, context, contextRef, day, ts]
        )
        let ability = Self.ability(for: item, gateID: gateID)
        let sessionKind: String = context == StageContext.check.rawValue ? SessionKind.check.rawValue : (context == StageContext.review.rawValue ? SessionKind.review.rawValue : SessionKind.practice.rawValue)
        let sourceFamily = "stage." + (context == StageContext.practice.rawValue ? (item.isKeyApplication ? "transfer" : "practice") : context)
        try db.execute(
            sql: """
            INSERT INTO learning_record(attempt_id, question_id, question_version, content_version, lesson_id, knowledge_point_id, ability, difficulty, session_kind, source_family, source_valid, formal, started_at, local_day)
            VALUES (?,?,?,?,?,?,?,?,?,?,1,0,?,?)
            """,
            arguments: [attemptID, item.id, version, catalog.contentVersion, gateID, sectionID, ability.rawValue, String(max(1, item.difficulty)), sessionKind, sourceFamily, ts, day]
        )

        // 初始化 meta（保存 slot / stepID）到 feedback_json，确保重开恢复时仍能读到。
        let initMeta = StageAttemptMeta(slot: slot, stepID: stepID, audioAvailable: true, isStarterRecall: item.id.hasPrefix("starter.recall."), starterWordID: item.id.hasPrefix("starter.recall.") ? String(item.id.dropFirst("starter.recall.".count)) : nil)
        let envelope = StageFeedbackEnvelope(feedback: emptyFeedback(item), meta: initMeta, evidenceLabel: "未作答")
        try db.execute(sql: "UPDATE stage_attempt SET feedback_json = ? WHERE attempt_id = ?", arguments: [JSONCoding.encodeString(envelope), attemptID])

        let anchor = StageDraftAnchor(
            attemptID: attemptID, itemID: item.id, sectionID: sectionID, gateID: gateID, itemVersion: version,
            text: "", selectedOptionIds: [], orderedTokens: [], selfAssess: false, selfAssessPassed: nil, textAssistedAudio: false,
            hintUsed: false, answerRevealed: false, transcriptRevealed: false, audioPlayed: false, dictionaryUsed: false,
            position: positionOf(item: item, sectionID: sectionID), updatedAt: ts
        )
        try upsertResume(in: db, sessionID: draftSessionID(attemptID), stepID: stepID, sourceVersion: version, anchor: anchor, now: ts)
        try db.execute(
            sql: "INSERT INTO eos2_resume(session_id, route, step_id, source_version, anchor_json, updated_at) VALUES (?, 'stage', ?, ?, ?, ?) ON CONFLICT(session_id) DO UPDATE SET step_id = excluded.step_id, source_version = excluded.source_version, anchor_json = excluded.anchor_json, updated_at = excluded.updated_at",
            arguments: ["stage.resume.\(sectionID)", stepID, catalog.contentVersion, JSONCoding.encodeString(anchor), ts]
        )
        try touchSectionCursor(in: db, sectionID: sectionID, gateID: gateID, lastItemID: item.id, position: positionOf(item: item, sectionID: sectionID), now: now)

        if context == StageContext.plan.rawValue, let stepID {
            try db.execute(
                sql: "UPDATE eos2_step SET status = 'started', attempt_ns = 'stage', attempt_id = ?, updated_at = ? WHERE step_id = ? AND status IN ('ready','started') AND (attempt_ns IS NULL OR attempt_ns = 'stage')",
                arguments: [attemptID, ts, stepID]
            )
        }
    }

    private func upsertResume(in db: Database, sessionID: String, stepID: String?, sourceVersion: String, anchor: StageDraftAnchor, now: Double) throws {
        try db.execute(
            sql: "INSERT INTO eos2_resume(session_id, route, step_id, source_version, anchor_json, updated_at) VALUES (?, 'stage', ?, ?, ?, ?) ON CONFLICT(session_id) DO UPDATE SET step_id = excluded.step_id, source_version = excluded.source_version, anchor_json = excluded.anchor_json, updated_at = excluded.updated_at",
            arguments: [sessionID, stepID, sourceVersion, JSONCoding.encodeString(anchor), now]
        )
    }

    private func draftSessionID(_ attemptID: String) -> String { "stage.draft.\(attemptID)" }

    private func positionOf(item: StageItem, sectionID: String) -> Int {
        guard let sec = catalog.section(id: sectionID) else { return 0 }
        let ids = sec.practice.map(\.id) + sec.transfer.map(\.id)
        return ids.firstIndex(of: item.id) ?? 0
    }

    private func emptyFeedback(_ item: StageItem) -> StageFeedback {
        StageFeedback(errorPoint: "", reason: "", sampleAnswer: item.sampleAnswer, keyPoint: item.keyPoint, avoidTip: item.avoidTip, markedToken: "", headline: item.titleFallback, body: item.explanation)
    }

    public func loadDraft(attemptID: String) -> StageDraftSnapshot? {
        try? userDB.queue.read { db in self.loadDraft(in: db, attemptID: attemptID, item: nil) }
    }

    func loadDraft(in db: Database, attemptID: String, item: StageItem?) -> StageDraftSnapshot? {
        guard let row = try? Row.fetchOne(db, sql: "SELECT * FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]) else { return nil }
        let itemID: String = row["item_id"]
        let resolvedItem = item ?? catalog.item(id: itemID)
        let version: String = row["item_version"]
        let currentVersion = resolvedItem.map { catalog.itemVersion($0) } ?? catalog.itemVersion(forItemID: itemID)
        let isSubmitted = row["submitted_at"] as Double? != nil
        let versionMismatch = currentVersion.map { $0 != version } ?? false

        let selected = Self.decodeStrings(row["selected_json"] ?? "[]")
        let ordered = Self.decodeStrings(row["order_json"] ?? "[]")
        let text: String = row["answer_text"] ?? ""
        var anchor: StageDraftAnchor? = nil
        let anchorJSON = try? String.fetchOne(db, sql: "SELECT anchor_json FROM eos2_resume WHERE session_id = ?", arguments: [draftSessionID(attemptID)])
        if let s = anchorJSON {
            anchor = JSONCoding.decode(StageDraftAnchor.self, fromString: s)
        }
        let envelope: StageFeedbackEnvelope? = (row["feedback_json"] as String?).flatMap { JSONCoding.decode(StageFeedbackEnvelope.self, fromString: $0) }
        let dictUsed = (envelope?.meta.dictionaryUsed ?? false) || ((try? Int.fetchOne(db, sql: "SELECT COUNT(*) FROM assistance_event WHERE attempt_id = ? AND kind = ?", arguments: [attemptID, HelpKind.dictionary.rawValue])) ?? 0) > 0

        var answer = StageAnswer(
            text: text,
            selectedOptionIds: selected,
            orderedTokens: ordered,
            selfAssess: anchor?.selfAssess ?? false,
            selfAssessPassed: anchor?.selfAssessPassed,
            textAssistedAudio: anchor?.textAssistedAudio ?? envelope?.meta.textAssistedAudio ?? false
        )
        if answer.text.isEmpty, let a = anchor?.text { answer.text = a }

        return StageDraftSnapshot(
            attemptID: attemptID, itemID: itemID,
            sectionID: row["section_id"], gateID: row["gate_id"],
            context: row["context"], contextRef: row["context_ref"] ?? "",
            itemVersion: version, currentItemVersion: currentVersion,
            answer: answer,
            hintUsed: (row["hint_used"] as Int? ?? 0) != 0 || (anchor?.hintUsed ?? false),
            answerRevealed: (row["answer_revealed"] as Int? ?? 0) != 0 || (anchor?.answerRevealed ?? false),
            transcriptRevealed: (row["transcript_revealed"] as Int? ?? 0) != 0 || (anchor?.transcriptRevealed ?? false),
            audioPlayed: (row["audio_played"] as Int? ?? 0) != 0 || (anchor?.audioPlayed ?? false),
            dictionaryUsed: dictUsed,
            isSubmitted: isSubmitted, isVersionMismatch: versionMismatch, isReadOnly: isSubmitted || versionMismatch,
            classification: row["classification"] ?? "",
            startedAt: row["started_at"] ?? 0,
            updatedAt: anchor?.updatedAt ?? (row["submitted_at"] as Double? ?? (row["started_at"] as Double? ?? 0)),
            localDay: row["local_day"] ?? "",
            effectiveSeconds: row["effective_seconds"] ?? 0
        )
    }

    /// 自动保存未提交草稿（输入、选项、排序、辅助标记、位置），只写 route='stage' 的草稿行。
    public func saveDraft(attemptID: String, answer: StageAnswer, now: Date = Date()) throws {
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT submitted_at, item_version, section_id, gate_id, item_id FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]) else {
                throw StageError.attemptNotFound(attemptID)
            }
            let submitted: Double? = row["submitted_at"]
            guard submitted == nil else { return }
            let version: String = row["item_version"]
            let sectionID: String = row["section_id"]
            let gateID: String = row["gate_id"]
            let itemID: String = row["item_id"]
            try db.execute(
                sql: "UPDATE stage_attempt SET answer_text = ?, selected_json = ?, order_json = ? WHERE attempt_id = ? AND submitted_at IS NULL",
                arguments: [answer.text, Self.encodeStrings(answer.selectedOptionIds), Self.encodeStrings(answer.orderedTokens), attemptID]
            )
            let ts = now.timeIntervalSince1970
            let envJSON = try? String.fetchOne(db, sql: "SELECT feedback_json FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID])
            let env = envJSON.flatMap { JSONCoding.decode(StageFeedbackEnvelope.self, fromString: $0) }
            let audioPlayedVal = ((try? Int.fetchOne(db, sql: "SELECT audio_played FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID])) ?? 0) != 0
            let anchor = StageDraftAnchor(
                attemptID: attemptID, itemID: itemID, sectionID: sectionID, gateID: gateID, itemVersion: version,
                text: answer.text, selectedOptionIds: answer.selectedOptionIds, orderedTokens: answer.orderedTokens,
                selfAssess: answer.selfAssess, selfAssessPassed: answer.selfAssessPassed, textAssistedAudio: answer.textAssistedAudio,
                hintUsed: (try? Int.fetchOne(db, sql: "SELECT hint_used FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID])) == 1,
                answerRevealed: (try? Int.fetchOne(db, sql: "SELECT answer_revealed FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID])) == 1,
                transcriptRevealed: (try? Int.fetchOne(db, sql: "SELECT transcript_revealed FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID])) == 1,
                audioPlayed: audioPlayedVal,
                dictionaryUsed: env?.meta.dictionaryUsed ?? false,
                position: self.positionOf(itemID: itemID, sectionID: sectionID), updatedAt: ts
            )
            let stepID = try? String.fetchOne(db, sql: "SELECT step_id FROM eos2_resume WHERE session_id = ?", arguments: [self.draftSessionID(attemptID)])
            try self.upsertResume(in: db, sessionID: self.draftSessionID(attemptID), stepID: stepID, sourceVersion: version, anchor: anchor, now: ts)
            try self.touchSectionCursor(in: db, sectionID: sectionID, gateID: gateID, lastItemID: itemID, position: anchor.position, now: now)
        }
    }

    private func positionOf(itemID: String, sectionID: String) -> Int {
        guard let sec = catalog.section(id: sectionID) else { return 0 }
        return (sec.practice.map(\.id) + sec.transfer.map(\.id)).firstIndex(of: itemID) ?? 0
    }

    /// 查找指定小节最近未提交且版本匹配的作答尝试（两个入口恢复同一作答）。
    public func findUnsubmittedAttempt(sectionID: String, context: StageContext? = nil) -> String? {
        try? userDB.queue.read { db -> String? in
            if let context {
                return try String.fetchOne(db, sql: "SELECT attempt_id FROM stage_attempt WHERE section_id = ? AND context = ? AND submitted_at IS NULL ORDER BY started_at DESC, rowid DESC LIMIT 1", arguments: [sectionID, context.rawValue])
            }
            return try String.fetchOne(db, sql: "SELECT attempt_id FROM stage_attempt WHERE section_id = ? AND submitted_at IS NULL ORDER BY started_at DESC, rowid DESC LIMIT 1", arguments: [sectionID])
        }
    }

    public func latestAttemptID(sectionID: String) -> String? {
        try? userDB.queue.read { db in
            try String.fetchOne(db, sql: "SELECT attempt_id FROM stage_attempt WHERE section_id = ? AND submitted_at IS NOT NULL ORDER BY submitted_at DESC, rowid DESC LIMIT 1", arguments: [sectionID])
        }
    }

    // MARK: - 辅助信息先写库后展示

    /// 返回 true 才允许界面展示对应提示/答案/原文；写库失败抛错，界面不得显示。
    @discardableResult
    public func requestHelp(attemptID: String, kind: HelpKind, detail: String = "", item: StageItem? = nil, now: Date = Date(), transactionHook: ((Database) throws -> Void)? = nil) throws -> Bool {
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT submitted_at, item_id, item_version, section_id FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]) else {
                throw StageError.attemptNotFound(attemptID)
            }
            guard (row["submitted_at"] as Double?) == nil else { return false }
            let itemID: String = row["item_id"]
            let resolvedItem = item ?? self.catalog.item(id: itemID)
            let ability = resolvedItem.map { Self.ability(for: $0, gateID: (row["section_id"] as String?).flatMap { self.catalog.section(id: $0)?.gateId } ?? "") } ?? .reading

            let existing = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM assistance_event WHERE attempt_id = ? AND kind = ?", arguments: [attemptID, kind.rawValue]) ?? 0
            let ts = now.timeIntervalSince1970
            if existing == 0 {
                let seq = (try Int.fetchOne(db, sql: "SELECT COALESCE(MAX(seq), 0) FROM assistance_event WHERE attempt_id = ?", arguments: [attemptID]) ?? 0) + 1
                try db.execute(sql: "INSERT INTO assistance_event(attempt_id, kind, ability, seq, detail, created_at) VALUES (?,?,?,?,?,?)", arguments: [attemptID, kind.rawValue, ability.rawValue, seq, detail, ts])
            }

            switch kind {
            case .hint, .board:
                try db.execute(sql: "UPDATE stage_attempt SET hint_used = 1 WHERE attempt_id = ?", arguments: [attemptID])
            case .modelAnswer, .priorAnswer:
                try db.execute(sql: "UPDATE stage_attempt SET answer_revealed = 1 WHERE attempt_id = ?", arguments: [attemptID])
            case .originalText, .subtitle:
                try db.execute(sql: "UPDATE stage_attempt SET transcript_revealed = 1 WHERE attempt_id = ?", arguments: [attemptID])
            case .replay, .slow:
                break
            case .translation, .dictionary:
                break
            }

            let helpKinds = try String.fetchAll(db, sql: "SELECT kind FROM assistance_event WHERE attempt_id = ? ORDER BY seq", arguments: [attemptID])
            try db.execute(sql: "UPDATE learning_record SET help_json = ? WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [Self.encodeStrings(helpKinds), attemptID])

            // 同步更新 draft anchor 辅助标志
            let draftID = self.draftSessionID(attemptID)
            if let anchorJSON = try String.fetchOne(db, sql: "SELECT anchor_json FROM eos2_resume WHERE session_id = ?", arguments: [draftID]), let decoded = JSONCoding.decode(StageDraftAnchor.self, fromString: anchorJSON) {
                let updated = StageDraftAnchor(
                    attemptID: decoded.attemptID, itemID: decoded.itemID, sectionID: decoded.sectionID, gateID: decoded.gateID, itemVersion: decoded.itemVersion,
                    text: decoded.text, selectedOptionIds: decoded.selectedOptionIds, orderedTokens: decoded.orderedTokens,
                    selfAssess: decoded.selfAssess, selfAssessPassed: decoded.selfAssessPassed, textAssistedAudio: decoded.textAssistedAudio,
                    hintUsed: decoded.hintUsed || kind == .hint || kind == .board,
                    answerRevealed: decoded.answerRevealed || kind == .modelAnswer || kind == .priorAnswer,
                    transcriptRevealed: decoded.transcriptRevealed || kind == .originalText || kind == .subtitle,
                    audioPlayed: decoded.audioPlayed,
                    dictionaryUsed: decoded.dictionaryUsed || kind == .dictionary,
                    position: decoded.position, updatedAt: ts
                )
                try self.upsertResume(in: db, sessionID: draftID, stepID: nil, sourceVersion: decoded.itemVersion, anchor: updated, now: ts)
            }

            // 答案/原文/提示曝光写入曝光表，供正式检查「未见」过滤。
            if let it = resolvedItem, kind == .modelAnswer || kind == .priorAnswer || kind == .originalText || kind == .subtitle || kind == .hint {
                try db.execute(
                    sql: "INSERT INTO eos2_exposure(family, variant_group, event_kind, first_at, origin) VALUES (?, ?, 'help', ?, 'stage') ON CONFLICT(family, variant_group, event_kind) DO NOTHING",
                    arguments: [it.itemFamilyId, it.exposureGroup, ts]
                )
            }

            try transactionHook?(db)
            return true
        }
    }

    /// 播放音频后标记（正常首播不算提示；重播由调用方决定是否记录 replay 辅助）。
    public func markAudioPlayed(attemptID: String, countAsReplayHelp: Bool = false, now: Date = Date()) throws {
        try userDB.queue.write { db in
            try db.execute(sql: "UPDATE stage_attempt SET audio_played = 1 WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [attemptID])
            if countAsReplayHelp {
                let already = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM assistance_event WHERE attempt_id = ? AND kind = ?", arguments: [attemptID, HelpKind.replay.rawValue]) ?? 0
                if already == 0 {
                    let seq = (try Int.fetchOne(db, sql: "SELECT COALESCE(MAX(seq), 0) FROM assistance_event WHERE attempt_id = ?", arguments: [attemptID]) ?? 0) + 1
                    try db.execute(sql: "INSERT INTO assistance_event(attempt_id, kind, ability, seq, detail, created_at) VALUES (?,?,?,?,?,?)", arguments: [attemptID, HelpKind.replay.rawValue, Ability.listening.rawValue, seq, nil, now.timeIntervalSince1970])
                }
            }
        }
    }

    // MARK: - 完成讲解

    @discardableResult
    public func completeTeaching(sectionID: String, stepID: String? = nil, elapsedSeconds: Int, now: Date = Date()) throws -> StageSubmitResult {
        guard let section = catalog.section(id: sectionID) else { throw StageError.sectionNotFound(sectionID) }
        let item = Self.teachingItem(for: section)
        let ref = stepID ?? sectionID
        let started = try startOrResumeAttempt(item: item, context: .teaching, contextRef: ref, stepID: stepID, now: now)
        return try submit(attemptID: started.attemptID, item: item, answer: StageAnswer(text: "已阅读讲解"), elapsedSeconds: elapsedSeconds, now: now)
    }

    // MARK: - 原子提交回执（幂等）

    @discardableResult
    public func submit(
        attemptID: String,
        item: StageItem,
        answer: StageAnswer,
        elapsedSeconds: Int,
        audioAvailable: Bool? = nil,
        mediaFailed: Bool = false,
        now: Date = Date(),
        transactionHook: ((Database) throws -> Void)? = nil
    ) throws -> StageSubmitResult {
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]) else {
                throw StageError.attemptNotFound(attemptID)
            }
            let storedVersion: String = row["item_version"]
            let sectionID: String = row["section_id"]
            let gateID: String = row["gate_id"]
            let contextRaw: String = row["context"]
            let contextRef: String = row["context_ref"] ?? ""
            let startedAt: Double = row["started_at"] ?? now.timeIntervalSince1970

            if let submittedAt = row["submitted_at"] as Double? {
                return try self.storedSubmitResult(in: db, row: row, submittedAt: submittedAt, alreadyExisted: true)
            }

            let currentVersion = self.catalog.itemVersion(item)
            guard item.id == (row["item_id"] as String), storedVersion == currentVersion else {
                throw StageError.staleItemVersion(attemptID: attemptID, storedVersion: storedVersion, currentVersion: currentVersion)
            }

            let priorCount = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM stage_attempt WHERE item_id = ? AND submitted_at IS NOT NULL AND attempt_id != ?", arguments: [item.id, attemptID]) ?? 0
            let helpKinds = try String.fetchAll(db, sql: "SELECT kind FROM assistance_event WHERE attempt_id = ? ORDER BY seq", arguments: [attemptID])
            let envExisting: StageFeedbackEnvelope? = (row["feedback_json"] as String?).flatMap { JSONCoding.decode(StageFeedbackEnvelope.self, fromString: $0) }
            let slot = envExisting?.meta.slot
            let stepIDFromMeta = envExisting?.meta.stepID
            let stepID = stepIDFromMeta ?? (contextRaw == StageContext.plan.rawValue ? contextRef : (contextRaw == StageContext.teaching.rawValue && contextRef != sectionID ? contextRef : nil))

            let hintUsed = (row["hint_used"] as Int? ?? 0) != 0 || helpKinds.contains(HelpKind.hint.rawValue)
            let answerRevealed = (row["answer_revealed"] as Int? ?? 0) != 0 || helpKinds.contains(HelpKind.modelAnswer.rawValue) || helpKinds.contains(HelpKind.priorAnswer.rawValue)
            let transcriptRevealed = (row["transcript_revealed"] as Int? ?? 0) != 0 || helpKinds.contains(HelpKind.originalText.rawValue) || helpKinds.contains(HelpKind.subtitle.rawValue)
            let dictionaryUsed = helpKinds.contains(HelpKind.dictionary.rawValue)
            let audioPlayed = (row["audio_played"] as Int? ?? 0) != 0

            let deliveredAudio = Self.isAudioDelivered(item)
            let effectiveAudioAvailable = (audioAvailable ?? true) && (!item.requiresListeningEvidence || (deliveredAudio && effectiveAudioPermitted(audioAvailable)))

            var grade: StageGradeResult
            let isTeaching = contextRaw == StageContext.teaching.rawValue
            if isTeaching {
                let sec = self.catalog.section(id: sectionID)
                let fb = StageFeedback(
                    errorPoint: "", reason: sec?.summary ?? sectionPromptSummary(sec), sampleAnswer: item.sampleAnswer,
                    keyPoint: sec?.topic ?? item.keyPoint, avoidTip: sec?.avoidTipText ?? item.avoidTip, markedToken: "",
                    headline: "讲解已完成", body: sec?.why ?? item.explanation
                )
                grade = StageGradeResult(attemptId: attemptID, itemId: item.id, isCorrect: nil, classification: .notEvaluated, countsForLearning: false, selfAssess: false, skipped: false, deviceFailure: false, errorPoint: "", feedback: fb, evidenceLabel: "讲解已完成·不计练习")
            } else {
                let flags = StageGradeFlags(
                    hintUsed: hintUsed, answerRevealed: answerRevealed, transcriptRevealed: transcriptRevealed,
                    dictionaryUsed: dictionaryUsed, priorSubmittedOnItem: priorCount, itemVersionMatches: true,
                    mediaFailed: mediaFailed, audioAvailable: effectiveAudioAvailable || !item.requiresListeningEvidence
                )
                grade = StageGrader.grade(item: item, answer: answer, flags: flags)
                grade.attemptId = attemptID
            }

            let ts = now.timeIntervalSince1970
            let day = DayClock.dayKey(for: now)
            let seconds = max(0, min(3600, elapsedSeconds))

            // formal 判定：仅已审客观题、非口语/发音、正式检查或正式复习上下文、无辅助、无设备异常、有真实音频。
            let materialOK = item.isApprovedForFormalCheck && Self.ability(for: item, gateID: gateID) != .speaking && Self.ability(for: item, gateID: gateID) != .pronunciation
            var contextOK = contextRaw == StageContext.review.rawValue
            if contextRaw == StageContext.check.rawValue {
                let modeStr = try? String.fetchOne(db, sql: "SELECT mode FROM stage_check_session WHERE session_id = ?", arguments: [contextRef])
                contextOK = modeStr == StageCheckMode.formal.rawValue
            }
            let audioOK = !item.requiresListeningEvidence || (effectiveAudioAvailable && audioPlayed && !answer.textAssistedAudio && !transcriptRevealed)
            let outcomeOK = !grade.selfAssess && !grade.deviceFailure && !grade.skipped && grade.classification != .notEvaluated
            let isFormal = materialOK && contextOK && audioOK && outcomeOK
            let formalInt = isFormal ? 1 : 0

            let answerKind: String
            if answer.skipped { answerKind = AnswerKind.skipped.rawValue }
            else if answer.deviceFailure || grade.deviceFailure { answerKind = AnswerKind.deviceFailure.rawValue }
            else if answer.selfAssess || grade.selfAssess { answerKind = AnswerKind.selfAssess.rawValue }
            else if !answer.selectedOptionIds.isEmpty { answerKind = AnswerKind.choice.rawValue }
            else { answerKind = AnswerKind.text.rawValue }

            let selfAssessColumn = grade.selfAssess ? (grade.countsForLearning ? "1" : "0") : ""
            let isCorrectInt: Int? = grade.isCorrect.map { $0 ? 1 : 0 }
            let helpJSON = Self.encodeStrings(helpKinds)
            let firstClassification = grade.classification.rawValue

            try db.execute(
                sql: """
                UPDATE learning_record SET
                    submitted_at = ?, local_day = ?, first_answer = ?, answer_kind = ?,
                    first_classification = ?, classification = ?, help_json = ?,
                    self_assessed = ?, skipped = ?, device_failure = ?, formal = ?
                WHERE attempt_id = ? AND submitted_at IS NULL
                """,
                arguments: [
                    ts, day, answer.storedText, answerKind, firstClassification, grade.classification.rawValue, helpJSON,
                    grade.selfAssess ? 1 : 0, grade.skipped || answer.skipped ? 1 : 0, grade.deviceFailure ? 1 : 0, formalInt, attemptID
                ]
            )
            guard db.changesCount == 1 else {
                guard let fresh = try Row.fetchOne(db, sql: "SELECT * FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]) else {
                    throw StageError.attemptNotFound(attemptID)
                }
                return try self.storedSubmitResult(in: db, row: fresh, submittedAt: ts, alreadyExisted: true)
            }

            try db.execute(
                sql: "INSERT INTO record_revision(attempt_id, revision_no, answer_text, classification, created_at, note) VALUES (?, 1, ?, ?, ?, ?)",
                arguments: [attemptID, answer.storedText, grade.classification.rawValue, ts, grade.evidenceLabel]
            )

            var meta = envExisting?.meta ?? StageAttemptMeta()
            meta.dictionaryUsed = dictionaryUsed
            meta.mediaFailed = mediaFailed || answer.deviceFailure
            meta.audioAvailable = effectiveAudioAvailable
            meta.textAssistedAudio = answer.textAssistedAudio
            meta.priorSubmittedOnItem = priorCount
            meta.formalEvidenceLabel = isFormal ? "正式回执" : grade.evidenceLabel
            meta.stepID = stepID

            let envelope = StageFeedbackEnvelope(feedback: grade.feedback, meta: meta, evidenceLabel: grade.evidenceLabel)
            try db.execute(
                sql: """
                UPDATE stage_attempt SET
                    answer_text = ?, selected_json = ?, order_json = ?, is_correct = ?, self_assess = ?,
                    hint_used = ?, answer_revealed = ?, transcript_revealed = ?, audio_played = ?,
                    classification = ?, error_point = ?, feedback_json = ?, effective_seconds = ?, local_day = ?, submitted_at = ?
                WHERE attempt_id = ?
                """,
                arguments: [
                    answer.text, Self.encodeStrings(answer.selectedOptionIds), Self.encodeStrings(answer.orderedTokens),
                    isCorrectInt, selfAssessColumn,
                    hintUsed ? 1 : 0, answerRevealed ? 1 : 0, transcriptRevealed ? 1 : 0, audioPlayed ? 1 : 0,
                    grade.classification.rawValue, grade.errorPoint, JSONCoding.encodeString(envelope), seconds, day, ts, attemptID
                ]
            )

            let method = isTeaching ? "teaching" : (grade.selfAssess ? "self" : ((grade.deviceFailure || grade.skipped || grade.classification == .notEvaluated) ? "none" : "rule"))
            try db.execute(
                sql: "INSERT INTO evaluation(attempt_id, rule_version, method, points_json, status, note, created_at) VALUES (?,?,?,?, 'active', ?, ?)",
                arguments: [attemptID, StageGrader.ruleVersion, method, JSONCoding.encodeString(envelope), grade.evidenceLabel, ts]
            )

            // 有效学习时长：每条首次提交写 1 条 study_interval（ref_id = attemptID），同步 daily_statistics。
            let existingIntervals = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM study_interval WHERE source = 'stage' AND ref_id = ?", arguments: [attemptID]) ?? 0
            if existingIntervals == 0 {
                try db.execute(
                    sql: "INSERT INTO study_interval(start_at, end_at, local_day, effective_seconds, source, ref_id) VALUES (?,?,?,?, 'stage', ?)",
                    arguments: [startedAt, ts, day, seconds, attemptID]
                )
            }

            // 计划步骤完成：仅限计划内步骤（以及显式关联 stepID 的讲解步骤）；快练、检查、练习绝不标计划完成。
            var stepCompletedNow = false
            if contextRaw == StageContext.plan.rawValue || (contextRaw == StageContext.teaching.rawValue && stepID != nil) {
                if let stepID {
                    if contextRaw == StageContext.teaching.rawValue {
                        // 讲解提交只允许完成讲解计划步骤，防止先讲后练串联时误把 stage_practice 步骤标 done。
                        try db.execute(
                            sql: "UPDATE eos2_step SET status = 'done', attempt_ns = 'stage', attempt_id = ?, updated_at = ? WHERE step_id = ? AND source_kind = 'stage_teaching' AND status != 'done' AND (attempt_ns IS NULL OR attempt_ns = 'stage')",
                            arguments: [attemptID, ts, stepID]
                        )
                    } else {
                        try db.execute(
                            sql: "UPDATE eos2_step SET status = 'done', attempt_ns = 'stage', attempt_id = ?, updated_at = ? WHERE step_id = ? AND status != 'done' AND (attempt_ns IS NULL OR attempt_ns = 'stage')",
                            arguments: [attemptID, ts, stepID]
                        )
                    }
                    stepCompletedNow = db.changesCount == 1
                }
            }
            let attemptsDelta = isTeaching ? 0 : 1
            try db.execute(
                sql: """
                INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at)
                VALUES (?, ?, ?, ?, ?)
                ON CONFLICT(local_day) DO UPDATE SET
                    effective_seconds = effective_seconds + excluded.effective_seconds,
                    completed_tasks = completed_tasks + excluded.completed_tasks,
                    attempts_count = attempts_count + excluded.attempts_count,
                    updated_at = excluded.updated_at
                """,
                arguments: [day, seconds, stepCompletedNow ? 1 : 0, attemptsDelta, ts]
            )

            if isTeaching {
                try db.execute(
                    sql: "UPDATE stage_section_progress SET teaching_completed = 1, teaching_completed_at = COALESCE(teaching_completed_at, ?), updated_at = ? WHERE section_id = ?",
                    arguments: [ts, ts, sectionID]
                )
            }

            // 暴露记录：实际作答（非跳过、非设备异常、非空未答）才记 answer 暴露；合成起步题单独 family。
            let hasResponse = !answer.storedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !answer.selectedOptionIds.isEmpty || !answer.orderedTokens.isEmpty || grade.selfAssess
            if !grade.skipped && !grade.deviceFailure && (grade.isCorrect != nil || grade.selfAssess || hasResponse) {
                try db.execute(
                    sql: "INSERT INTO eos2_exposure(family, variant_group, event_kind, first_at, origin) VALUES (?, ?, 'answer', ?, 'stage') ON CONFLICT(family, variant_group, event_kind) DO NOTHING",
                    arguments: [item.itemFamilyId, item.exposureGroup, ts]
                )
            }

            // 小节游标更新（不改 current_gate_id，避免回看旧关篡改主线位置）
            try self.touchSectionCursor(in: db, sectionID: sectionID, gateID: gateID, lastItemID: item.id, position: self.positionOf(item: item, sectionID: sectionID), now: now)
            let nextItem = self.catalog.section(id: sectionID).map { self.sectionProgress(in: db, section: $0).nextItemID } ?? nil
            let resumeAnchor = StageDraftAnchor(
                attemptID: attemptID, itemID: nextItem ?? item.id, sectionID: sectionID, gateID: gateID, itemVersion: currentVersion,
                text: "", selectedOptionIds: [], orderedTokens: [], selfAssess: false, selfAssessPassed: nil, textAssistedAudio: false,
                hintUsed: false, answerRevealed: false, transcriptRevealed: false, audioPlayed: false, dictionaryUsed: false,
                position: self.positionOf(itemID: nextItem ?? item.id, sectionID: sectionID), updatedAt: ts
            )
            try db.execute(
                sql: "INSERT INTO eos2_resume(session_id, route, step_id, source_version, anchor_json, updated_at) VALUES (?, 'stage', NULL, ?, ?, ?) ON CONFLICT(session_id) DO UPDATE SET source_version = excluded.source_version, anchor_json = excluded.anchor_json, updated_at = excluded.updated_at",
                arguments: ["stage.resume.\(sectionID)", self.catalog.contentVersion, JSONCoding.encodeString(resumeAnchor), ts]
            )
            // 提交成功后清除该尝试的草稿键（原作答保留在 stage_attempt / learning_record）。
            try db.execute(sql: "DELETE FROM eos2_resume WHERE session_id = ? AND route = 'stage'", arguments: [self.draftSessionID(attemptID)])

            // 起步回忆联动：同一写事务内更新 starter 进度，崩溃/重试幂等。
            if contextRaw == StageContext.starter.rawValue || item.id.hasPrefix("starter.recall.") {
                let wid = item.id.hasPrefix("starter.recall.") ? String(item.id.dropFirst("starter.recall.".count)) : (item.id)
                var st = self.profile(in: db).starter
                if !grade.skipped && !grade.deviceFailure && (grade.isCorrect != nil || grade.selfAssess || hasResponse) {
                    if !st.studiedWordIDs.contains(wid) { st.studiedWordIDs.append(wid) }
                    if !st.recallAttemptedWordIDs.contains(wid) { st.recallAttemptedWordIDs.append(wid) }
                    if (grade.isCorrect == true || grade.selfAssess) && !st.recallCorrectWordIDs.contains(wid) {
                        st.recallCorrectWordIDs.append(wid)
                    }
                }
                let installed = self.installedPackIDs(in: db)
                self.refreshStarterMilestone(in: db, state: &st, installed: installed)
                try self.saveStarterState(in: db, st, now: now)
            }

            // 阶段小节复习任务重算（origin='manual'，永不写 knowledge_mastery 或 origin='auto'）。
            if !isTeaching, contextRaw != StageContext.quick.rawValue, contextRaw != StageContext.check.rawValue {
                try self.recomputeSectionReviewTask(in: db, sectionID: sectionID, now: now)
            }

            // 故障注入钩子（测试专用）：抛错将回滚上述全部写入。
            try transactionHook?(db)

            return StageSubmitResult(
                attemptID: attemptID, itemID: item.id, sectionID: sectionID, gateID: gateID, itemVersion: currentVersion,
                isCorrect: grade.isCorrect, classification: grade.classification, countsForLearning: grade.countsForLearning,
                selfAssess: grade.selfAssess, skipped: grade.skipped, deviceFailure: grade.deviceFailure,
                formal: isFormal, effectiveSeconds: seconds, localDay: day, evidenceLabel: grade.evidenceLabel,
                feedback: grade.feedback, alreadyExisted: false
            )
        }
    }

    private func effectiveAudioPermitted(_ audioAvailable: Bool?) -> Bool { audioAvailable ?? true }

    private func sectionPromptSummary(_ sec: StageSection?) -> String {
        guard let sec else { return "已阅读本节讲解" }
        return sec.summary.isEmpty ? sec.explanation : sec.summary
    }

    private func storedSubmitResult(in db: Database, row: Row, submittedAt: Double, alreadyExisted: Bool) throws -> StageSubmitResult {
        let env: StageFeedbackEnvelope? = (row["feedback_json"] as String?).flatMap { JSONCoding.decode(StageFeedbackEnvelope.self, fromString: $0) }
        let fb = env?.feedback ?? StageFeedback(errorPoint: "", reason: "", sampleAnswer: "", keyPoint: "", avoidTip: "", headline: "已提交", body: "")
        let selfAssessRaw: String = row["self_assess"] ?? ""
        let lr = try? Row.fetchOne(db, sql: "SELECT formal, self_assessed, skipped, device_failure FROM learning_record WHERE attempt_id = ?", arguments: [row["attempt_id"] as String])
        return StageSubmitResult(
            attemptID: row["attempt_id"], itemID: row["item_id"], sectionID: row["section_id"], gateID: row["gate_id"], itemVersion: row["item_version"],
            isCorrect: (row["is_correct"] as Int?).map { $0 == 1 },
            classification: Classification(rawValue: row["classification"] ?? "") ?? .notEvaluated,
            countsForLearning: (row["is_correct"] as Int? != nil) || selfAssessRaw == "1",
            selfAssess: selfAssessRaw != "" || (lr?["self_assessed"] as Int? ?? 0) != 0,
            skipped: (lr?["skipped"] as Int? ?? 0) != 0,
            deviceFailure: (lr?["device_failure"] as Int? ?? 0) != 0,
            formal: (lr?["formal"] as Int? ?? 0) == 1,
            effectiveSeconds: row["effective_seconds"] ?? 0, localDay: row["local_day"] ?? "",
            evidenceLabel: env?.evidenceLabel ?? "", feedback: fb, alreadyExisted: alreadyExisted
        )
    }

    public func submitResult(attemptID: String) -> StageSubmitResult? {
        (try? userDB.queue.read { db -> StageSubmitResult? in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]), let submittedAt = row["submitted_at"] as Double? else { return nil }
            return try self.storedSubmitResult(in: db, row: row, submittedAt: submittedAt, alreadyExisted: true)
        }) ?? nil
    }

    public func feedbackEnvelope(attemptID: String) -> (feedback: StageFeedback, evidenceLabel: String, metaSlot: Int?)? {
        (try? userDB.queue.read { db -> (StageFeedback, String, Int?)? in
            guard let row = try Row.fetchOne(db, sql: "SELECT feedback_json FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]), let json = row["feedback_json"] as String? else { return nil }
            guard let env = JSONCoding.decode(StageFeedbackEnvelope.self, fromString: json) else { return nil }
            return (env.feedback, env.evidenceLabel, env.meta.slot)
        }) ?? nil
    }

    /// 供检查结算读取辅助/设备标记与音频可用标记（内部使用，不暴露元数据类型）。
    func attemptMetaExtras(in db: Database, attemptID: String) -> (dictionaryUsed: Bool, mediaFailed: Bool, audioAvailable: Bool, textAssistedAudio: Bool) {
        let json = try? String.fetchOne(db, sql: "SELECT feedback_json FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID])
        if let s = json, let env = JSONCoding.decode(StageFeedbackEnvelope.self, fromString: s) {
            return (env.meta.dictionaryUsed, env.meta.mediaFailed, env.meta.audioAvailable, env.meta.textAssistedAudio)
        }
        return (false, false, true, false)
    }

    // MARK: - 阶段复习任务（manual origin，隔离经典自动重算）

    private func recomputeSectionReviewTask(in db: Database, sectionID: String, now: Date) throws {
        guard let section = catalog.section(id: sectionID) else { return }
        let canonicalAbility = Self.canonicalSectionAbility(section, gateID: section.gateId).rawValue
        let rows = try Row.fetchAll(db, sql: """
            SELECT attempt_id, classification, local_day, source_family FROM learning_record
            WHERE knowledge_point_id = ? AND formal = 1 AND disputed = 0 AND submitted_at IS NOT NULL
            ORDER BY local_day, submitted_at, id
            """, arguments: [sectionID])
        let evidence: [EvidencePoint] = rows.map { r in
            EvidencePoint(classification: Classification(rawValue: r["classification"] ?? "") ?? .notEvaluated, day: r["local_day"] ?? "", scenario: r["source_family"] ?? "", attemptId: r["attempt_id"] ?? "")
        }
        let ts = now.timeIntervalSince1970
        if evidence.isEmpty {
            try db.execute(
                sql: "DELETE FROM review_task WHERE target_kind = 'stage_section' AND target_id = ? AND ability = ? AND origin = 'manual' AND source_attempt_id IS NOT NULL",
                arguments: [sectionID, canonicalAbility]
            )
            return
        }
        let comp = ReviewScheduler.compute(evidence: evidence)
        let lastAttempt = rows.last?["attempt_id"] as String? ?? ""

        // 只维护 origin='manual' 的 canonical 行，绝不写 origin='auto'。
        let existing = try Row.fetchOne(db, sql: "SELECT id FROM review_task WHERE target_kind = 'stage_section' AND target_id = ? AND ability = ? AND difficulty = '1' AND state IN ('active','suspended') AND origin = 'manual' LIMIT 1", arguments: [sectionID, canonicalAbility])
        if comp.level == .unseen || comp.dueDay == nil {
            if let existing {
                let id: Int64 = existing["id"]
                try db.execute(sql: "DELETE FROM review_task WHERE id = ? AND origin = 'manual' AND source_attempt_id IS NOT NULL", arguments: [id])
            }
            return
        }
        let dueDay = comp.dueDay ?? DayClock.dayKey(for: now)
        if let existing {
            let id: Int64 = existing["id"]
            try db.execute(
                sql: "UPDATE review_task SET due_day = ?, interval_days = ?, state = 'active', reason = ?, lesson_id = ?, question_hint = ?, source_attempt_id = ?, updated_at = ? WHERE id = ? AND origin = 'manual'",
                arguments: [dueDay, comp.intervalDays, comp.reason, section.gateId, section.title, lastAttempt, ts, id]
            )
        } else {
            try db.execute(
                sql: "INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, knowledge_point_id, lesson_id, question_hint, source_attempt_id, created_at, updated_at) VALUES ('stage_section', ?, ?, '1', ?, ?, 'active', 'manual', ?, ?, ?, ?, ?, ?, ?)",
                arguments: [sectionID, canonicalAbility, dueDay, comp.intervalDays, comp.reason, sectionID, section.gateId, section.title, lastAttempt, ts, ts]
            )
        }
    }

    public func addSectionReviewTask(sectionID: String, now: Date = Date()) throws -> Int64 {
        guard let section = catalog.section(id: sectionID) else { throw StageError.sectionNotFound(sectionID) }
        let canonicalAbility = Self.canonicalSectionAbility(section, gateID: section.gateId).rawValue
        return try userDB.queue.write { db in
            let ts = now.timeIntervalSince1970
            let day = DayClock.dayKey(for: now)
            if let existing = try Row.fetchOne(db, sql: "SELECT id FROM review_task WHERE target_kind = 'stage_section' AND target_id = ? AND ability = ? AND difficulty = '1' AND state IN ('active','suspended') AND origin = 'manual' LIMIT 1", arguments: [sectionID, canonicalAbility]) {
                let id: Int64 = existing["id"]
                try db.execute(sql: "UPDATE review_task SET state = 'active', due_day = ?, updated_at = ?, completed_at = NULL WHERE id = ?", arguments: [day, ts, id])
                return id
            }
            try db.execute(
                sql: "INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, knowledge_point_id, lesson_id, question_hint, created_at, updated_at) VALUES ('stage_section', ?, ?, '1', ?, 0, 'active', 'manual', '手动加入阶段学习复习', ?, ?, ?, ?, ?)",
                arguments: [sectionID, canonicalAbility, day, sectionID, section.gateId, section.title, ts, ts]
            )
            return db.lastInsertedRowID
        }
    }

    public func completeReviewTask(id: Int64, now: Date = Date()) throws {
        try userDB.queue.write { db in
            try db.execute(sql: "UPDATE review_task SET state = 'done', completed_at = ?, updated_at = ? WHERE id = ? AND target_kind = 'stage_section'", arguments: [now.timeIntervalSince1970, now.timeIntervalSince1970, id])
        }
    }

    public func stageReviewTasks(includeDone: Bool = false) -> [ReviewTaskRow] {
        let sql = includeDone
            ? "SELECT * FROM review_task WHERE target_kind = 'stage_section' ORDER BY due_day, id"
            : "SELECT * FROM review_task WHERE target_kind = 'stage_section' AND state IN ('active','suspended') ORDER BY due_day, id"
        return ((try? userDB.queue.read { db in try Row.fetchAll(db, sql: sql).map { Self.reviewTaskRow(from: $0) } }) ?? [])
    }

    static func reviewTaskRow(from row: Row) -> ReviewTaskRow {
        ReviewTaskRow(
            id: row["id"], targetKind: row["target_kind"], targetId: row["target_id"],
            ability: row["ability"], difficulty: row["difficulty"], dueDay: row["due_day"],
            intervalDays: row["interval_days"], state: ReviewState(rawValue: row["state"]) ?? .active,
            origin: ReviewOrigin(rawValue: row["origin"]) ?? .auto, reason: row["reason"] ?? "",
            knowledgePointId: row["knowledge_point_id"], lessonId: row["lesson_id"],
            questionHint: row["question_hint"] ?? "", sourceAttemptId: row["source_attempt_id"]
        )
    }

    // MARK: - 争议与删除（仅阶段作用域，不触碰 knowledge_mastery / 经典计划）

    public func disputeAttempt(attemptID: String, reason: String, now: Date = Date()) throws {
        let ts = now.timeIntervalSince1970
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT submitted_at, knowledge_point_id FROM learning_record WHERE attempt_id = ?", arguments: [attemptID]) else {
                throw StageError.attemptNotFound(attemptID)
            }
            guard (row["submitted_at"] as Double?) != nil else { throw StageError.invalidState("未提交的草稿不能标记争议，可直接丢弃草稿。") }
            try db.execute(sql: "UPDATE learning_record SET disputed = 1 WHERE attempt_id = ?", arguments: [attemptID])
            try db.execute(sql: "UPDATE dispute SET reason = ? WHERE attempt_id = ? AND status = 'open'", arguments: [reason, attemptID])
            if db.changesCount == 0 {
                try db.execute(sql: "INSERT INTO dispute(attempt_id, reason, status, created_at) VALUES (?,?, 'open', ?)", arguments: [attemptID, reason, ts])
            }
            let sectionID: String = row["knowledge_point_id"] ?? ""
            try self.recomputeSectionReviewTask(in: db, sectionID: sectionID, now: now)
        }
    }

    public func resolveDispute(attemptID: String, now: Date = Date()) throws {
        let ts = now.timeIntervalSince1970
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT knowledge_point_id FROM learning_record WHERE attempt_id = ?", arguments: [attemptID]) else {
                throw StageError.attemptNotFound(attemptID)
            }
            try db.execute(sql: "UPDATE learning_record SET disputed = 0 WHERE attempt_id = ?", arguments: [attemptID])
            try db.execute(sql: "UPDATE dispute SET status = 'resolved', resolved_at = ? WHERE attempt_id = ? AND status = 'open'", arguments: [ts, attemptID])
            let sectionID: String = row["knowledge_point_id"] ?? ""
            try self.recomputeSectionReviewTask(in: db, sectionID: sectionID, now: now)
        }
    }

    public func deleteAttempt(attemptID: String, now: Date = Date()) throws {
        let ts = now.timeIntervalSince1970
        try userDB.queue.write { db in
            guard let lr = try Row.fetchOne(db, sql: "SELECT local_day, session_kind, knowledge_point_id FROM learning_record WHERE attempt_id = ?", arguments: [attemptID]) else {
                throw StageError.attemptNotFound(attemptID)
            }
            let day: String = lr["local_day"] ?? DayClock.dayKey(for: now)
            let sectionID: String = lr["knowledge_point_id"] ?? ""
            let isNonTeachingSession = (lr["session_kind"] as String? ?? "") != ""

            let affectedDays = Set(((try? String.fetchAll(db, sql: "SELECT DISTINCT local_day FROM study_interval WHERE source = 'stage' AND ref_id = ?", arguments: [attemptID])) ?? []))

            for table in ["assistance_event", "evaluation", "record_revision", "dispute"] {
                try db.execute(sql: "DELETE FROM \(table) WHERE attempt_id = ?", arguments: [attemptID])
            }
            try db.execute(sql: "DELETE FROM study_interval WHERE source = 'stage' AND ref_id = ?", arguments: [attemptID])
            try db.execute(sql: "DELETE FROM eos2_resume WHERE session_id = ? AND route = 'stage'", arguments: [self.draftSessionID(attemptID)])

            // 仅重置引用本阶段 attempt 的计划步骤（不动 namespace='eos2'）。
            let linkedSteps = try Row.fetchAll(db, sql: "SELECT step_id FROM eos2_step WHERE attempt_ns = 'stage' AND attempt_id = ? AND status = 'done'", arguments: [attemptID])
            var doneDelta = 0
            for s in linkedSteps {
                let sid: String = s["step_id"]
                try db.execute(sql: "UPDATE eos2_step SET status = 'ready', attempt_ns = NULL, attempt_id = NULL, updated_at = ? WHERE step_id = ? AND attempt_ns = 'stage' AND attempt_id = ?", arguments: [ts, sid, attemptID])
                if db.changesCount == 1 { doneDelta += 1 }
            }

            try db.execute(sql: "DELETE FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID])
            try db.execute(sql: "DELETE FROM learning_record WHERE attempt_id = ?", arguments: [attemptID])

            // 重算受影响日的 effective_seconds，保证 rebuildDailyStatistics() 完全一致。
            var allDays = affectedDays
            allDays.insert(day)
            for d in allDays {
                let secs = try Int.fetchOne(db, sql: "SELECT COALESCE(SUM(effective_seconds), 0) FROM study_interval WHERE local_day = ?", arguments: [d]) ?? 0
                try db.execute(
                    sql: """
                    INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at)
                    VALUES (?, ?, ?, ?, ?)
                    ON CONFLICT(local_day) DO UPDATE SET effective_seconds = excluded.effective_seconds, updated_at = excluded.updated_at
                    """,
                    arguments: [d, secs, 0, 0, ts]
                )
            }
            if doneDelta > 0 || isNonTeachingSession {
                try db.execute(
                    sql: "UPDATE daily_statistics SET completed_tasks = MAX(0, completed_tasks - ?), attempts_count = CASE WHEN ? = 1 THEN MAX(0, attempts_count - 1) ELSE attempts_count END, updated_at = ? WHERE local_day = ?",
                    arguments: [doneDelta, isNonTeachingSession ? 1 : 0, ts, day]
                )
            }
            try self.recomputeSectionReviewTask(in: db, sectionID: sectionID, now: now)
        }
    }

    public func discardUnsubmittedDraft(attemptID: String, now: Date = Date()) throws {
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT submitted_at FROM stage_attempt WHERE attempt_id = ?", arguments: [attemptID]) else { return }
            guard (row["submitted_at"] as Double?) == nil else { return }
            for table in ["assistance_event", "evaluation", "record_revision", "dispute", "learning_record", "stage_attempt"] {
                try db.execute(sql: "DELETE FROM \(table) WHERE attempt_id = ?", arguments: [attemptID])
            }
            try db.execute(sql: "DELETE FROM eos2_resume WHERE session_id = ? AND route = 'stage'", arguments: [self.draftSessionID(attemptID)])
        }
    }

    // MARK: - 统一笔记（NoteKind.stageSection，ref_id = section.id 稳定锚点）

    public func saveSectionNote(sectionID: String, body: String, now: Date = Date()) throws -> NoteRecord? {
        guard catalog.section(id: sectionID) != nil else { throw StageError.sectionNotFound(sectionID) }
        return try notes.save(kind: .stageSection, refID: sectionID, body: body, now: now)
    }

    public func sectionNote(sectionID: String) -> String {
        notes.body(kind: .stageSection, refID: sectionID)
    }

    public func allSectionNotes() -> [NoteRecord] {
        notes.rows(kind: .stageSection)
    }

    public func sectionForNote(_ note: NoteRecord) -> StageSection? {
        guard note.kind == NoteKind.stageSection.rawValue else { return nil }
        return catalog.section(id: note.refID)
    }

    public func sectionAttempts(sectionID: String, limit: Int = 50) -> [StageDraftSnapshot] {
        ((try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT attempt_id FROM stage_attempt WHERE section_id = ? AND context != 'teaching' ORDER BY started_at DESC, rowid DESC LIMIT ?", arguments: [sectionID, limit]).compactMap { row in
                let aid: String = row["attempt_id"]
                return self.loadDraft(in: db, attemptID: aid, item: nil)
            }
        }) ?? [])
    }
}

public struct StartedStageAttempt: Equatable, Sendable {
    public var attemptID: String
    public var itemID: String
    public var itemVersion: String
    public var sectionID: String
    public var gateID: String
    public var context: String
    public var contextRef: String
    public var resumed: Bool
    public var replacedReadOnlyAttemptID: String?
    public var draft: StageDraftSnapshot?
}

private extension StarterBatchItem {
    func packBatchID(in batches: [StarterBatch]) -> String {
        for b in batches where b.items.contains(where: { $0.wordId == wordId }) { return b.batchId }
        return ""
    }
}

private extension StageItem {
    var titleFallback: String { prompt.isEmpty ? "讲解与练习" : prompt }
    var avoidTipText: String { avoidTip }
}

private extension StageSection {
    var avoidTipText: String { reviewTip.isEmpty ? mistakes.first?.avoid ?? "" : reviewTip }
}
