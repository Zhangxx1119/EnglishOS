import Foundation

public enum StageCatalogError: Error, LocalizedError, Equatable {
    case resourceMissing
    case invalidJSON(String)
    case schemaMismatch(String)
    case routeMismatch(String)

    public var errorDescription: String? {
        switch self {
        case .resourceMissing: return "未找到阶段学习资源文件 stage_learning_content.json，请确认已执行 Tools/build_stage_learning_content.py 并打包资源。"
        case .invalidJSON(let detail): return "阶段学习资源解析失败：\(detail)"
        case .schemaMismatch(let value): return "阶段学习资源 schema 不受支持：\(value)"
        case .routeMismatch(let value): return "阶段学习路线标识不匹配：\(value)"
        }
    }
}

public enum StarterFilter: String, Codable, CaseIterable, Sendable {
    case all
    case builtIn
    case missingPack
    case unlearned
    case readyOnly

    public var title: String {
        switch self {
        case .all: return "全部 300 词"
        case .builtIn: return "核心词表词"
        case .missingPack: return "拓展词表词"
        case .unlearned: return "未掌握优先"
        case .readyOnly: return "可立即学习"
        }
    }
}

public struct StarterCoverage: Equatable, Sendable {
    public var totalDistinctWords: Int
    public var totalItems: Int
    public var builtInGroupCount: Int
    public var extensionGroupCount: Int
    public var installedReadyCount: Int
    public var installedMissingCount: Int
    public var learnedCount: Int
    public var batchCount: Int

    public init(totalDistinctWords: Int, totalItems: Int, builtInGroupCount: Int, extensionGroupCount: Int, installedReadyCount: Int, installedMissingCount: Int, learnedCount: Int, batchCount: Int) {
        self.totalDistinctWords = totalDistinctWords
        self.totalItems = totalItems
        self.builtInGroupCount = builtInGroupCount
        self.extensionGroupCount = extensionGroupCount
        self.installedReadyCount = installedReadyCount
        self.installedMissingCount = installedMissingCount
        self.learnedCount = learnedCount
        self.batchCount = batchCount
    }
}

public final class StageCatalog: @unchecked Sendable {
    public static let expectedSchema = "englishos.stage-content/1"
    public static let expectedRouteID = "englishos.foundation"
    public static let defaultBuiltInPackIDs: Set<String> = ["B01", "VOCAB-CORE", "VOCAB-PLUS"]

    public let document: StageCatalogDocument
    public let stages: [StageStage]
    public let gates: [StageGate]
    public let orderedGateIDs: [String]

    private let stagesByID: [String: StageStage]
    private let gatesByID: [String: StageGate]
    private let sectionsByID: [String: StageSection]
    private let itemsByID: [String: StageItem]
    private let sectionOrderIndex: [String: Int]
    private let itemVersions: [String: String]

    public var contentVersion: String { document.contentVersion }
    public var routeID: String { document.routeId }
    public var revision: Int { document.revision }
    public var status: String { document.status }
    public var isEditorialPreview: Bool { document.status == "editorial-preview" || !document.formalEvidence }

    public var budgets: [StageBudget] {
        let supported = Set(StageBudget.defaults.map(\.minutes))
        let valid = document.budgets.filter { supported.contains($0.minutes) }
        return valid.count == 4 ? valid.sorted { $0.minutes < $1.minutes } : StageBudget.defaults
    }

    public func budget(minutes: Int) -> StageBudget {
        budgets.first { $0.minutes == minutes } ?? budgets.first { $0.minutes == 30 } ?? StageBudget.defaults[2]
    }

    public init(document: StageCatalogDocument) {
        self.document = document
        self.stages = document.stages.sorted { $0.order < $1.order }
        self.gates = document.gates.sorted { $0.order < $1.order }
        self.orderedGateIDs = gates.map(\.id)

        var sMap: [String: StageStage] = [:]
        for s in stages { sMap[s.id] = s }
        self.stagesByID = sMap

        var gMap: [String: StageGate] = [:]
        for g in gates { gMap[g.id] = g }
        self.gatesByID = gMap

        var secMap: [String: StageSection] = [:]
        var secOrder: [String: Int] = [:]
        var iMap: [String: StageItem] = [:]
        var iVersions: [String: String] = [:]
        var flatIndex = 0
        for g in gates {
            for s in g.sections.sorted(by: { $0.order < $1.order }) {
                secMap[s.id] = s
                secOrder[s.id] = flatIndex
                flatIndex += 1
                for it in s.allItems {
                    iMap[it.id] = it
                    iVersions[it.id] = StageCatalog.computeItemVersion(it)
                }
            }
            for it in g.checkItems {
                iMap[it.id] = it
                iVersions[it.id] = StageCatalog.computeItemVersion(it)
            }
        }
        self.sectionsByID = secMap
        self.itemsByID = iMap
        self.sectionOrderIndex = secOrder
        self.itemVersions = iVersions
    }

    public convenience init(data: Data) throws {
        let doc: StageCatalogDocument
        do {
            doc = try JSONDecoder().decode(StageCatalogDocument.self, from: data)
        } catch {
            throw StageCatalogError.invalidJSON(error.localizedDescription)
        }
        guard doc.schema == StageCatalog.expectedSchema else {
            throw StageCatalogError.schemaMismatch(doc.schema)
        }
        guard doc.routeId == StageCatalog.expectedRouteID else {
            throw StageCatalogError.routeMismatch(doc.routeId)
        }
        self.init(document: doc)
    }

    public convenience init(url: URL) throws {
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw StageCatalogError.resourceMissing
        }
        try self.init(data: data)
    }

    public static func bundledResourceURL() -> URL? {
        if let url = Bundle.main.url(forResource: "stage_learning_content", withExtension: "json"), FileManager.default.fileExists(atPath: url.path) {
            return url
        }
        if let url = Bundle.module.url(forResource: "stage_learning_content", withExtension: "json"), FileManager.default.fileExists(atPath: url.path) {
            return url
        }
        if let url = Bundle.module.url(forResource: "stage_learning_content", withExtension: "json", subdirectory: "Resources/StageLearning"), FileManager.default.fileExists(atPath: url.path) {
            return url
        }
        if let root = Bundle.module.resourceURL, let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) {
            for case let url as URL in enumerator where url.lastPathComponent == "stage_learning_content.json" {
                return url
            }
        }
        return nil
    }

    public static func loadBundled() throws -> StageCatalog {
        guard let url = bundledResourceURL() else { throw StageCatalogError.resourceMissing }
        return try StageCatalog(url: url)
    }

    // MARK: - 查询

    public func stage(id: String) -> StageStage? { stagesByID[id] }
    public func gate(id: String) -> StageGate? { gatesByID[id] }
    public func section(id: String) -> StageSection? { sectionsByID[id] }
    public func item(id: String) -> StageItem? { itemsByID[id] }

    public func itemVersion(_ item: StageItem) -> String {
        itemVersions[item.id] ?? StageCatalog.computeItemVersion(item)
    }

    public func itemVersion(forItemID id: String) -> String? { itemVersions[id] }

    public func stage(forGateID gateID: String) -> StageStage? {
        guard let gate = gatesByID[gateID] else { return nil }
        return stagesByID[gate.stageId]
    }

    public func gates(inStage stageID: String) -> [StageGate] {
        guard let stage = stagesByID[stageID] else { return gates.filter { $0.stageId == stageID } }
        return stage.gateIds.compactMap { gatesByID[$0] }
    }

    public func sections(gateID: String, requiredOnly: Bool = false) -> [StageSection] {
        guard let gate = gatesByID[gateID] else { return [] }
        return requiredOnly ? gate.requiredSections : gate.sections.sorted { $0.order < $1.order }
    }

    public func nextSection(after sectionID: String, includeOptional: Bool = false) -> StageSection? {
        guard let current = sectionsByID[sectionID] else { return nil }
        let allInGate = sections(gateID: current.gateId).filter { includeOptional || $0.isRequired }
        if let idx = allInGate.firstIndex(where: { $0.id == sectionID }), idx + 1 < allInGate.count {
            return allInGate[idx + 1]
        }
        if let nextGate = nextGate(afterGateID: current.gateId, requiredOnly: !includeOptional) {
            let pool = sections(gateID: nextGate.id, requiredOnly: !includeOptional)
            return pool.first
        }
        return nil
    }

    public func nextGate(afterGateID gateID: String, requiredOnly: Bool = false) -> StageGate? {
        guard let idx = orderedGateIDs.firstIndex(of: gateID), idx + 1 < orderedGateIDs.count else { return nil }
        return gatesByID[orderedGateIDs[idx + 1]]
    }

    public func previousGate(beforeGateID gateID: String) -> StageGate? {
        guard let idx = orderedGateIDs.firstIndex(of: gateID), idx > 0 else { return nil }
        return gatesByID[orderedGateIDs[idx - 1]]
    }

    public func firstSection(gateID: String) -> StageSection? {
        let required = sections(gateID: gateID, requiredOnly: true)
        return required.first ?? sections(gateID: gateID).first
    }

    /// G01–G28 与 G29–G32 的基础边界：基础阶段不得强制听力、篇章阅读或录音。
    public func isFoundationGate(_ gateID: String) -> Bool {
        if let focus = gate(id: gateID)?.isFoundationFocus { return focus }
        return (Int(gateID.dropFirst()) ?? 99) <= 28
    }

    public func validationIssues() -> [String] {
        var issues: [String] = []
        if document.schema != Self.expectedSchema { issues.append("schema 不匹配: \(document.schema)") }
        if document.routeId != Self.expectedRouteID { issues.append("routeId 不匹配: \(document.routeId)") }
        var seenGateIDs = Set<String>()
        for g in gates {
            if !seenGateIDs.insert(g.id).inserted { issues.append("重复关卡 ID: \(g.id)") }
            if let prev = g.previous, prev != g.id, !gatesByID.keys.contains(prev) {
                issues.append("\(g.id).previous 指向不存在的关卡 \(prev)")
            }
            for sec in g.sections {
                for it in sec.allItems where it.sectionId != sec.id {
                    issues.append("\(it.id) sectionId 与所属小节不符")
                }
            }
        }
        return issues
    }

    private static func computeItemVersion(_ item: StageItem) -> String {
        struct Payload: Encodable {
            var id, type, prompt, passage: String
            var options: [StageOption]
            var correctOptionIds: [String]
            var tokens, acceptedAnswers: [String]
            var sampleAnswer: String
            var rubric: [String]
            var gradingMode, reviewStatus, itemFamilyId, exposureGroup: String
            var formalEvidence, requiresAudio: Bool
            var audioId: String
        }
        let payload = Payload(
            id: item.id, type: item.type, prompt: item.prompt, passage: item.passage,
            options: item.options, correctOptionIds: item.correctOptionIds.sorted(),
            tokens: item.tokens, acceptedAnswers: item.acceptedAnswers.sorted(),
            sampleAnswer: item.sampleAnswer, rubric: item.rubric,
            gradingMode: item.gradingMode, reviewStatus: item.reviewStatus,
            itemFamilyId: item.itemFamilyId, exposureGroup: item.exposureGroup,
            formalEvidence: item.formalEvidence, requiresAudio: item.requiresAudio,
            audioId: item.audioId ?? ""
        )
        return String(Hashing.sha256Hex(JSONCoding.encode(payload)).prefix(24))
    }

    // MARK: - G04 Starter-300 覆盖与词批

    public var allStarterItems: [StarterBatchItem] {
        starterBatchesSorted().flatMap(\.items)
    }

    public func starterBatchesSorted() -> [StarterBatch] {
        document.starterBatches.sorted { $0.order < $1.order }
    }

    public func starterCoverage(installedPackIDs: Set<String>, learnedWordIDs: Set<String>) -> StarterCoverage {
        let all = starterBatchesSorted().flatMap(\.items)
        let distinctWords = Set(all.map(\.wordId))
        let builtIn = all.filter(\.builtInGroup).count
        let ready = all.filter { installedPackIDs.contains($0.packId) }.count
        let learned = all.filter { learnedWordIDs.contains($0.wordId) }.count
        return StarterCoverage(
            totalDistinctWords: distinctWords.count,
            totalItems: all.count,
            builtInGroupCount: builtIn,
            extensionGroupCount: all.count - builtIn,
            installedReadyCount: ready,
            installedMissingCount: all.count - ready,
            learnedCount: learned,
            batchCount: starterBatchesSorted().count
        )
    }

    public func starterItemMatches(_ item: StarterBatchItem, filter: StarterFilter, installedPackIDs: Set<String>, learnedWordIDs: Set<String>) -> Bool {
        switch filter {
        case .all: return true
        case .builtIn: return item.builtInGroup || Self.defaultBuiltInPackIDs.contains(item.packId)
        case .missingPack: return !installedPackIDs.contains(item.packId)
        case .unlearned: return !learnedWordIDs.contains(item.wordId)
        case .readyOnly: return item.hasOfflineEntry || installedPackIDs.contains(item.packId)
        }
    }
}
