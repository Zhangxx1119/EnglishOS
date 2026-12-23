import Foundation

public enum StageCheckScope: String, Codable, Sendable {
    case gate
    case stage
}

public enum StageCheckMode: String, Codable, Sendable {
    case formal
    case preview

    public var title: String { self == .formal ? "正式验证" : "预览自测" }
}

public enum StageCheckStatus: String, Codable, Sendable {
    case inProgress
    case completed
    case abandoned
    case notEvaluated

    public var title: String {
        switch self {
        case .inProgress: return "进行中"
        case .completed: return "已完成"
        case .abandoned: return "已中止"
        case .notEvaluated: return "未评估"
        }
    }
}

/// 基础阶段（G01–G28）自动任务、快练与检查共用的禁区规则。
public enum StageFoundationRules {
    public static let forbiddenPromptKeywords = [
        "听录音", "听音频", "听写", "听完", "请听", "录音", "朗读并", "跟读", "口头回答", "开口说"
    ]

    public static func isFoundationGateID(_ gateID: String) -> Bool {
        Int(gateID.dropFirst()) ?? 99 <= 28
    }

    public static func violatesFoundationBoundary(_ item: StageItem) -> Bool {
        if item.requiresListeningEvidence { return true }
        if !item.passage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
        return forbiddenPromptKeywords.contains { item.prompt.contains($0) }
    }
}

public struct StageCheckConditions: Equatable, Sendable {
    public var audioAvailable: Bool
    public var cannotListen: Bool
    public var cannotSpeak: Bool
    public var unavailableItemIDs: Set<String>

    public init(audioAvailable: Bool = false, cannotListen: Bool = false, cannotSpeak: Bool = false, unavailableItemIDs: Set<String> = []) {
        self.audioAvailable = audioAvailable
        self.cannotListen = cannotListen
        self.cannotSpeak = cannotSpeak
        self.unavailableItemIDs = unavailableItemIDs
    }
}

public struct StageCheckPoolRequest: Equatable, Sendable {
    public var scope: StageCheckScope
    public var mode: StageCheckMode
    public var scopeID: String
    public var isSkipLevel: Bool
    public var skippedGateIDs: Set<String>
    public var priorAttemptItemIDs: Set<String>
    public var exposedItemIDs: Set<String>
    public var exposedFamilies: Set<String>
    public var exposedGroups: Set<String>
    public var conditions: StageCheckConditions

    public init(
        scope: StageCheckScope,
        mode: StageCheckMode,
        scopeID: String,
        isSkipLevel: Bool = false,
        skippedGateIDs: Set<String> = [],
        priorAttemptItemIDs: Set<String> = [],
        exposedItemIDs: Set<String> = [],
        exposedFamilies: Set<String> = [],
        exposedGroups: Set<String> = [],
        conditions: StageCheckConditions = StageCheckConditions()
    ) {
        self.scope = scope
        self.mode = mode
        self.scopeID = scopeID
        self.isSkipLevel = isSkipLevel
        self.skippedGateIDs = skippedGateIDs
        self.priorAttemptItemIDs = priorAttemptItemIDs
        self.exposedItemIDs = exposedItemIDs
        self.exposedFamilies = exposedFamilies
        self.exposedGroups = exposedGroups
        self.conditions = conditions
    }
}

public struct StageCheckPlan: Equatable, Sendable {
    public var scope: StageCheckScope
    public var mode: StageCheckMode
    public var scopeID: String
    public var isSkipLevel: Bool
    public var targetGateIDs: [String]
    public var requiredGateIDs: [String]
    public var allowedSectionIDs: Set<String>
    public var itemIDs: [String]
    public var keyItemIDs: [String]
    public var requiredTotal: Int
    public var requiredCorrect: Int
    public var notes: [String]

    public var shortage: Int { max(0, requiredTotal - itemIDs.count) }
    public var isSufficient: Bool { shortage == 0 }

    public func itemID(atSlot slot: Int) -> String? {
        guard slot >= 0, slot < itemIDs.count else { return nil }
        return itemIDs[slot]
    }
}

public struct StageCheckSlotEvidence: Equatable, Sendable {
    public var attemptID: String?
    public var itemVersion: String
    public var submittedAt: Double?
    public var isCorrect: Bool?
    public var classification: Classification
    public var hintUsed: Bool
    public var answerRevealed: Bool
    public var transcriptRevealed: Bool
    public var dictionaryUsed: Bool
    public var priorSubmittedOnItem: Int
    public var selfAssess: Bool
    public var skipped: Bool
    public var deviceFailure: Bool
    public var disputed: Bool
    public var mediaFailed: Bool
    public var formalRecordValid: Bool
    public var audioAvailable: Bool

    public init(
        attemptID: String? = nil,
        itemVersion: String = "",
        submittedAt: Double? = nil,
        isCorrect: Bool? = nil,
        classification: Classification = .notEvaluated,
        hintUsed: Bool = false,
        answerRevealed: Bool = false,
        transcriptRevealed: Bool = false,
        dictionaryUsed: Bool = false,
        priorSubmittedOnItem: Int = 0,
        selfAssess: Bool = false,
        skipped: Bool = false,
        deviceFailure: Bool = false,
        disputed: Bool = false,
        mediaFailed: Bool = false,
        formalRecordValid: Bool = false,
        audioAvailable: Bool = true
    ) {
        self.attemptID = attemptID
        self.itemVersion = itemVersion
        self.submittedAt = submittedAt
        self.isCorrect = isCorrect
        self.classification = classification
        self.hintUsed = hintUsed
        self.answerRevealed = answerRevealed
        self.transcriptRevealed = transcriptRevealed
        self.dictionaryUsed = dictionaryUsed
        self.priorSubmittedOnItem = priorSubmittedOnItem
        self.selfAssess = selfAssess
        self.skipped = skipped
        self.deviceFailure = deviceFailure
        self.disputed = disputed
        self.mediaFailed = mediaFailed
        self.formalRecordValid = formalRecordValid
        self.audioAvailable = audioAvailable
    }

    public var helped: Bool { hintUsed || answerRevealed || transcriptRevealed || dictionaryUsed }
}

public struct StageCheckSlotOutcome: Codable, Equatable, Sendable, Identifiable {
    public var slot: Int
    public var itemID: String
    public var sectionID: String
    public var gateID: String
    public var isKeyApplication: Bool
    public var attemptID: String?
    public var outcome: String
    public var countsAsCorrect: Bool
    public var reason: String

    public var id: Int { slot }
}

public struct StageCheckResult: Codable, Equatable, Sendable {
    public var scope: String
    public var mode: String
    public var scopeID: String
    public var isSkipLevel: Bool
    public var status: String
    public var passed: Bool
    public var previewScoreMet: Bool
    public var correctCount: Int
    public var requiredTotal: Int
    public var requiredCorrect: Int
    public var keyItemsAllCorrect: Bool
    public var coverageOK: Bool
    public var notEvaluatedCount: Int
    public var unansweredCount: Int
    public var weakSectionIDs: [String]
    public var evidenceLabel: String
    public var reasonSummary: String
    public var slots: [StageCheckSlotOutcome]

    public var statusValue: StageCheckStatus { StageCheckStatus(rawValue: status) ?? .notEvaluated }
}

public enum StageCheckEvaluator {
    public static let gateTotal = 5
    public static let gateRequiredCorrect = 4
    public static let stageTotal = 10
    public static let stageRequiredCorrect = 8

    public static func requiredTotal(for scope: StageCheckScope) -> Int {
        scope == .gate ? gateTotal : stageTotal
    }

    public static func requiredCorrect(for scope: StageCheckScope) -> Int {
        scope == .gate ? gateRequiredCorrect : stageRequiredCorrect
    }

    /// 题目是否满足当前范围与设备条件（不看曝光与审校，供题池筛选与换题共用）。
    public static func isDeliverable(_ item: StageItem, scope: StageCheckScope, conditions: StageCheckConditions, allowedSectionIDs: Set<String>) -> Bool {
        guard allowedSectionIDs.contains(item.sectionId) else { return false }
        guard item.type != "freeSentence", item.gradingMode == "objective" else { return false }
        guard !conditions.unavailableItemIDs.contains(item.id) else { return false }
        let gateID = item.sectionId.split(separator: ".").dropFirst().first.map(String.init) ?? ""
        let gateNumber = Int(gateID.dropFirst()) ?? 99
        let isFoundation = gateNumber <= 28
        if isFoundation {
            if StageFoundationRules.violatesFoundationBoundary(item) { return false }
            return true
        }
        // G29–G32：篇章仅出现在 G29/G32 范围内；音频仅在音频可用且允许听时出现；绝不出现录音要求。
        if item.prompt.contains("录音") || item.prompt.contains("录下来") { return false }
        if item.requiresListeningEvidence {
            guard conditions.audioAvailable, !conditions.cannotListen else { return false }
        }
        if !item.passage.isEmpty, gateNumber < 29 { return false }
        if conditions.cannotSpeak, item.type == "speakingResponse" { return false }
        return true
    }

    public static func makePlan(catalog: StageCatalog, request: StageCheckPoolRequest) -> StageCheckPlan {
        let total = requiredTotal(for: request.scope)
        let need = requiredCorrect(for: request.scope)
        var targetGateIDs: [String] = []
        var requiredGateIDs: [String] = []
        var allowedSections = Set<String>()
        var candidateItems: [StageItem] = []
        var excludedAudioOrBoundary = 0
        var notes: [String] = []

        switch request.scope {
        case .gate:
            guard let gate = catalog.gate(id: request.scopeID) else {
                return StageCheckPlan(scope: request.scope, mode: request.mode, scopeID: request.scopeID, isSkipLevel: request.isSkipLevel, targetGateIDs: [], requiredGateIDs: [], allowedSectionIDs: [], itemIDs: [], keyItemIDs: [], requiredTotal: total, requiredCorrect: need, notes: ["关卡 \(request.scopeID) 不存在。"])
            }
            targetGateIDs = [gate.id]
            requiredGateIDs = [gate.id]
            let reqSections = Set(catalog.sections(gateID: gate.id, requiredOnly: true).map(\.id))
            allowedSections = reqSections
            candidateItems = gate.checkItems
            if gate.checkItems.contains(where: { !reqSections.contains($0.sectionId) }) {
                notes.append("已排除拓展（非必修）小节对应的检查题，不阻塞必修路径。")
            }
        case .stage:
            let gates = catalog.gates(inStage: request.scopeID).sorted { $0.order < $1.order }
            targetGateIDs = gates.map(\.id)
            let activeGates = gates.filter { !request.skippedGateIDs.contains($0.id) }
            requiredGateIDs = activeGates.map(\.id)
            if gates.count != activeGates.count {
                notes.append("范围含已跳过 \(gates.count - activeGates.count) 关：跳过不计入必修覆盖，也不授予已验证。")
            }
            for gate in activeGates {
                let reqSections = Set(catalog.sections(gateID: gate.id, requiredOnly: true).map(\.id))
                allowedSections.formUnion(reqSections)
                candidateItems.append(contentsOf: gate.checkItems.filter { reqSections.contains($0.sectionId) })
            }
        }

        candidateItems.sort { $0.id < $1.id }

        func deliverable(_ item: StageItem) -> Bool {
            if StageCheckEvaluator.isDeliverable(item, scope: request.scope, conditions: request.conditions, allowedSectionIDs: allowedSections) {
                return true
            }
            excludedAudioOrBoundary += 1
            return false
        }

        let deliverableItems = candidateItems.filter(deliverable)
        if excludedAudioOrBoundary > 0 {
            notes.append("已排除 \(excludedAudioOrBoundary) 道当前不可交付题（缺音频/非本阶段范围/设备条件不满足），不记错也不降低分母。")
        }

        var excludedUnapproved = 0
        var excludedExposed = 0
        var seenDedup = Set<String>()
        var seenPrompts = Set<String>()

        func dedupKey(_ item: StageItem) -> String {
            let np = StageGrader.normalize(item.prompt)
            if np.count >= 14 { return np }
            return np + "|" + item.options.map(\.text).sorted().joined(separator: "|")
        }

        let gateOrder = catalog.gates.map(\.id)
        func sortRank(_ item: StageItem) -> (Int, Int, String) {
            let gateIdx = gateOrder.firstIndex(of: itemGateID(item)) ?? 999
            return (gateIdx, item.difficulty, item.id)
        }
        let eligible = deliverableItems.sorted { a, b in
            let ka = a.isKeyApplication ? 0 : 1
            let kb = b.isKeyApplication ? 0 : 1
            if ka != kb { return ka < kb }
            return sortRank(a) < sortRank(b)
        }

        var filteredEligible: [StageItem] = []
        // 预览自测优先未见题；不足时允许补入已练题并明确标注非正式。
        var previewBackfill: [StageItem] = []
        for item in eligible {
            if request.mode == .formal, !item.isApprovedForFormalCheck {
                excludedUnapproved += 1
                continue
            }
            // itemFamilyId 是目标/题族标签（同族可有多道独立题），未见以具体题目与曝光组 exposureGroup 判定。
            let previouslyExposed = request.priorAttemptItemIDs.contains(item.id)
                || request.exposedItemIDs.contains(item.id)
                || request.exposedGroups.contains(item.exposureGroup)
            if previouslyExposed {
                if request.mode == .formal {
                    excludedExposed += 1
                } else {
                    previewBackfill.append(item)
                }
                continue
            }
            filteredEligible.append(item)
        }

        var selected: [StageItem] = []
        var coveredInSelection = Set<String>()
        var usedFamiliesInSelection = Set<String>()
        seenDedup = []
        func canSelect(_ item: StageItem) -> Bool {
            guard selected.count < total, !selected.contains(where: { $0.id == item.id }) else { return false }
            if seenDedup.contains("eg:" + item.exposureGroup) { return false }
            return !seenPrompts.contains(dedupKey(item))
        }

        func trySelect(_ item: StageItem) -> Bool {
            guard canSelect(item) else { return false }
            seenDedup.insert("eg:" + item.exposureGroup)
            seenPrompts.insert(dedupKey(item))
            if !item.itemFamilyId.isEmpty { usedFamiliesInSelection.insert(item.itemFamilyId) }
            selected.append(item)
            coveredInSelection.insert(itemGateID(item))
            return true
        }

        // 1) 先分散挑选关键应用项（优先各关不重复），并让它们同时承担必修覆盖；关键配额在首轮封顶。
        let desiredKeyCount = min(filteredEligible.filter(\.isKeyApplication).count, request.scope == .gate ? min(2, max(1, total / 2)) : min(3, max(1, total / 3)))
        for item in filteredEligible where item.isKeyApplication {
            if selected.filter(\.isKeyApplication).count >= desiredKeyCount { break }
            guard !coveredInSelection.contains(itemGateID(item)) else { continue }
            _ = trySelect(item)
        }
        if selected.filter(\.isKeyApplication).count < desiredKeyCount {
            for item in filteredEligible where item.isKeyApplication {
                if selected.filter(\.isKeyApplication).count >= desiredKeyCount { break }
                _ = trySelect(item)
            }
        }
        // 必测关键项仅取首轮配额内的题；后续通用补位即使抽到关键标记题，也按普通计分槽位处理，避免整卷全变必测导致 8/10 永不可达。
        let keyIDs = selected.filter(\.isKeyApplication).map(\.id)

        // 2) 未覆盖必修关先补非关键题，保证「每关至少一题」不挤占关键项配额。
        for gateID in requiredGateIDs where !coveredInSelection.contains(gateID) {
            if let pick = filteredEligible.first(where: { itemGateID($0) == gateID && !$0.isKeyApplication && canSelect($0) }) {
                _ = trySelect(pick)
            } else if let alt = filteredEligible.first(where: { itemGateID($0) == gateID && canSelect($0) }) {
                _ = trySelect(alt)
            }
        }

        // 3) 用其余合格题补足固定题数：普通槽优先非关键题，把未入选关键题留作关键槽换题后备；非关键题不足时再补关键标记题（仍按普通槽计分）。
        let generalFillOrder = filteredEligible.filter { !$0.isKeyApplication } + filteredEligible.filter(\.isKeyApplication)
        for item in generalFillOrder where !usedFamiliesInSelection.contains(item.itemFamilyId) {
            if selected.count >= total { break }
            _ = trySelect(item)
        }
        for item in generalFillOrder {
            if selected.count >= total { break }
            _ = trySelect(item)
        }
        if request.mode == .preview, selected.count < total {
            var reusedCount = 0
            for item in previewBackfill.sorted(by: { $0.id < $1.id }) {
                if selected.count >= total { break }
                if trySelect(item) { reusedCount += 1 }
            }
            if reusedCount > 0 {
                notes.append("预览自测含 \(reusedCount) 道此前已练题目，仅作自测参考，不计正式未见验证。")
            }
        }

        if excludedUnapproved > 0 {
            notes.append("\(excludedUnapproved) 道候选题为编辑预览未审材料，不可作正式未见检查。")
        }
        if excludedExposed > 0 {
            notes.append("\(excludedExposed) 道候选题此前已作答或曝光过答案/提示，已按「未见」规则排除。")
        }
        return StageCheckPlan(
            scope: request.scope,
            mode: request.mode,
            scopeID: request.scopeID,
            isSkipLevel: request.isSkipLevel,
            targetGateIDs: targetGateIDs,
            requiredGateIDs: requiredGateIDs,
            allowedSectionIDs: allowedSections,
            itemIDs: selected.map(\.id),
            keyItemIDs: keyIDs,
            requiredTotal: total,
            requiredCorrect: need,
            notes: notes
        )
    }

    private static func itemGateID(_ item: StageItem) -> String {
        String(item.sectionId.split(separator: ".").dropFirst().first ?? "")
    }

    /// 基于注入的当前回执证据逐槽评估。分母与必对数永远来自 plan，绝不因缺题/未评估而降低。
    public static func evaluate(
        plan: StageCheckPlan,
        catalog: StageCatalog,
        evidenceBySlot: [Int: StageCheckSlotEvidence],
        excludedItemIDs: Set<String> = []
    ) -> StageCheckResult {
        var outcomes: [StageCheckSlotOutcome] = []
        var correctCount = 0
        var notEvaluatedCount = 0
        var unansweredCount = 0
        var coveredGates = Set<String>()
        var weakSections = Set<String>()

        for slot in 0..<plan.requiredTotal {
            guard let itemID = plan.itemID(atSlot: slot), let item = catalog.item(id: itemID), !excludedItemIDs.contains(itemID) else {
                notEvaluatedCount += 1
                outcomes.append(StageCheckSlotOutcome(slot: slot, itemID: plan.itemID(atSlot: slot) ?? "", sectionID: "", gateID: "", isKeyApplication: false, attemptID: nil, outcome: "notEvaluated", countsAsCorrect: false, reason: "题库合格题不足，该位置缺题；分母保持 \(plan.requiredTotal) 不变。"))
                continue
            }
            let section = catalog.section(id: item.sectionId)
            let gateID = section?.gateId ?? Self.itemGateID(item)
            coveredGates.insert(gateID)
            let isKey = plan.keyItemIDs.contains(item.id)
            let ev = evidenceBySlot[slot]
            guard let ev, ev.attemptID != nil, ev.submittedAt != nil else {
                unansweredCount += 1
                weakSections.insert(item.sectionId)
                outcomes.append(StageCheckSlotOutcome(slot: slot, itemID: item.id, sectionID: item.sectionId, gateID: gateID, isKeyApplication: isKey, attemptID: ev?.attemptID, outcome: "unanswered", countsAsCorrect: false, reason: "该题尚未作答，不计入通过。"))
                continue
            }

            func slotResult(_ outcome: String, _ correct: Bool, _ reason: String) -> StageCheckSlotOutcome {
                if correct { correctCount += 1 } else { weakSections.insert(item.sectionId) }
                if outcome == "notEvaluated" { notEvaluatedCount += 1 }
                return StageCheckSlotOutcome(slot: slot, itemID: item.id, sectionID: item.sectionId, gateID: gateID, isKeyApplication: isKey, attemptID: ev.attemptID, outcome: outcome, countsAsCorrect: correct, reason: reason)
            }

            if ev.disputed {
                outcomes.append(slotResult("notEvaluated", false, "该题回执已被标记争议，按原回执重算后不计独立证据。"))
                continue
            }
            if ev.deviceFailure || ev.mediaFailed || ev.skipped || (item.requiresListeningEvidence && !ev.audioAvailable) {
                outcomes.append(slotResult("notEvaluated", false, "设备异常、跳过或音频不可用，未形成有效作答证据；需换合格新题验证。"))
                continue
            }
            if !plan.allowedSectionIDs.contains(item.sectionId) {
                outcomes.append(slotResult("notEvaluated", false, "该题不属于本范围必修小节，不能计入正式范围。"))
                continue
            }
            if ev.itemVersion != catalog.itemVersion(item) {
                outcomes.append(slotResult("notEvaluated", false, "题目内容已换版，旧版本作答不用于本次验证。"))
                continue
            }
            if ev.selfAssess || item.type == "freeSentence" || item.gradingMode != "objective" {
                outcomes.append(slotResult("notEvaluated", false, "自评或自由表达没有可靠客观评分，不能转独立证据。"))
                continue
            }
            if plan.mode == .formal, !item.isApprovedForFormalCheck || !ev.formalRecordValid {
                outcomes.append(slotResult("notEvaluated", false, "该题未经审校或回执非正式证据，不可作正式验证。"))
                continue
            }
            if ev.helped || ev.classification == .assisted || ev.priorSubmittedOnItem > 0 {
                let why: String
                if ev.transcriptRevealed { why = "作答前查看过原文/字幕，已中止该题独立资格。" }
                else if ev.answerRevealed { why = "作答前查看过答案，只能算复练，不能原题通过。" }
                else if ev.hintUsed || ev.dictionaryUsed || ev.classification == .assisted { why = "作答中使用过提示/查词或同题改答，属于辅助完成，不计独立正确。" }
                else { why = "同题已作答过（priorSubmittedOnItem=\(ev.priorSubmittedOnItem)），本次属于复练，需换新题验证。" }
                outcomes.append(slotResult("assisted", false, why))
                continue
            }
            if ev.isCorrect == true, ev.classification == .independent {
                outcomes.append(slotResult("independentCorrect", true, "首次独立完成且答对，计入独立正确。"))
            } else {
                outcomes.append(slotResult("incorrect", false, "独立作答但未答对（\(ev.classification.displayName)），需先原题复习再换新题验证。"))
            }
        }

        let keyItemsAllCorrect = plan.keyItemIDs.isEmpty
            ? !plan.itemIDs.isEmpty
            : plan.keyItemIDs.allSatisfy { keyID in outcomes.contains { $0.itemID == keyID && $0.countsAsCorrect } }
        let coverageOK = !plan.requiredGateIDs.isEmpty && plan.requiredGateIDs.allSatisfy { coveredGates.contains($0) }
        let completeSlots = unansweredCount == 0 && notEvaluatedCount == 0 && plan.shortage == 0
        let scoreMet = completeSlots && correctCount >= plan.requiredCorrect && keyItemsAllCorrect && coverageOK

        let status: StageCheckStatus
        if !completeSlots {
            status = .notEvaluated
        } else {
            status = .completed
        }
        let passed = plan.mode == .formal && scoreMet && status == .completed

        var summaryParts: [String] = []
        summaryParts.append("独立答对 \(correctCount)/\(plan.requiredTotal)（要求 ≥\(plan.requiredCorrect)）")
        summaryParts.append(keyItemsAllCorrect ? "关键应用项全部独立正确" : "关键应用项未全部独立正确")
        summaryParts.append(coverageOK ? "必修范围覆盖达标" : "必修范围覆盖不足")
        if plan.isSkipLevel { summaryParts.append("验证跳级（范围与标准同普通检查，不补学习时长）") }
        if unansweredCount > 0 { summaryParts.append("\(unansweredCount) 题未作答") }
        if notEvaluatedCount > 0 { summaryParts.append("\(notEvaluatedCount) 题未评估（分母未降低）") }
        if plan.shortage > 0 { summaryParts.append("合格题缺 \(plan.shortage) 道，保存为未评估") }

        let evidenceLabel: String
        if plan.mode == .preview {
            evidenceLabel = scoreMet ? "预览自测达标（非正式证据）" : "预览自测（非正式证据）"
        } else if passed {
            evidenceLabel = plan.isSkipLevel ? "正式验证通过·验证跳级" : "正式验证通过"
        } else {
            evidenceLabel = status == .notEvaluated ? "题不足或未评估·暂不能验证" : "未通过·可继续学习并补弱"
        }
        summaryParts.append(evidenceLabel)

        return StageCheckResult(
            scope: plan.scope.rawValue,
            mode: plan.mode.rawValue,
            scopeID: plan.scopeID,
            isSkipLevel: plan.isSkipLevel,
            status: status.rawValue,
            passed: passed,
            previewScoreMet: scoreMet,
            correctCount: correctCount,
            requiredTotal: plan.requiredTotal,
            requiredCorrect: plan.requiredCorrect,
            keyItemsAllCorrect: keyItemsAllCorrect,
            coverageOK: coverageOK,
            notEvaluatedCount: notEvaluatedCount,
            unansweredCount: unansweredCount,
            weakSectionIDs: weakSections.sorted(),
            evidenceLabel: evidenceLabel,
            reasonSummary: summaryParts.joined(separator: "；") + "。",
            slots: outcomes
        )
    }
}
