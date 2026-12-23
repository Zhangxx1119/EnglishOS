import Foundation

public struct V2ContentStatus: Sendable {
    fileprivate let activations: [PackActivationRow]
    public let packInstalled: Bool
    public let issues: [String]

    public func isCurrent(in catalog: ContentCatalog) -> Bool {
        activations == catalog.packs.map(\.activation)
    }
}

/// 2.0 预览清单的只读结构。清单与预览课包由 Tools/build_v2_preview_pack.py 一起生成；
/// 应用侧只做结构校验与查询。内容本体在课包里，题目必须能在已安装课包中解析，
/// 否则该步骤按「未安装」处理，不得用占位内容顶替。
public struct V2WordLink: Codable, Equatable, Sendable {
    public var candidateId: String
    public var wordId: String
    public var meaningId: String
}

public struct V2Expression: Codable, Equatable, Sendable {
    public var en: String
    public var zh: String
    public var focusWord: String?

    public init(en: String, zh: String, focusWord: String? = nil) {
        self.en = en
        self.zh = zh
        self.focusWord = focusWord
    }
}

public struct V2WritingGate: Codable, Equatable, Sendable {
    public var requiresLatin: Bool
    public var patterns: [String]
}

public struct V2Step: Codable, Equatable, Sendable, Identifiable {
    public var stepKey: String
    public var questionID: String
    public var objectiveID: String
    /// 2.0 训练能力标签（听辨、重音、词义、语法、组句等），与核心证据能力分开记录。
    public var ability: String
    /// 核心库用于证据归属的能力，必须与课包题目的 ability 一致。
    public var evidenceAbility: String
    public var interaction: String
    public var minutes: Int
    public var prompt: String
    public var title: String?
    public var abilityLabel: String?
    public var family: String
    public var variantGroup: String
    public var evidencePolicy: String
    public var reviewStatus: String
    public var topicsInModule: [String]
    public var hints: [String]
    public var teacherNote: String
    public var audioLine: Int?
    public var audioID: String?
    public var audioText: String?
    public var audioZh: String?
    public var wordLinks: [V2WordLink]?
    public var chunks: [String]?
    public var correctOrder: [Int]?
    public var gate: V2WritingGate?
    public var checklist: [String]?
    public var substitutesFor: String?
    public var variantOf: String?

    public var id: String { stepKey }

    public static let interactions: Set<String> = ["choice", "assembly", "speaking", "writing"]
    public static let evidencePolicies: Set<String> = ["demo", "assistedOnly", "independentEligible", "selfCheck"]

    /// 交互方式与证据能力共同决定课包题目类型。
    public var expectedQuestionKind: QuestionKind? {
        switch interaction {
        case "choice":
            switch evidenceAbility {
            case Ability.listening.rawValue: return .listeningChoice
            case Ability.reading.rawValue: return .readingChoice
            default: return nil
            }
        case "assembly", "writing":
            return evidenceAbility == Ability.writing.rawValue ? .writingPrompt : nil
        case "speaking":
            return evidenceAbility == Ability.speaking.rawValue ? .speakingResponse : nil
        default:
            return nil
        }
    }

    public var evidenceAbilityValue: Ability? { Ability(rawValue: evidenceAbility) }

    /// 仅教学用途：不能产生独立证据，重复出现也不受同族曝光过滤。
    public var isTeachingOnly: Bool { evidencePolicy != "independentEligible" }

    public var requiresSelfAssessment: Bool { evidencePolicy == "selfCheck" }

    /// 只有已审校且允许独立证据的步骤才可能计入正式成绩。
    public var isIndependentEligible: Bool { evidencePolicy == "independentEligible" && reviewStatus == "reviewed" }

    public var requiresAudio: Bool { audioID != nil }

    public var isObjective: Bool { interaction == "choice" }
}

public struct V2Lesson: Codable, Equatable, Sendable {
    public var lessonID: String
    public var courseID: String
    public var unitID: String?
    public var title: String
    public var objective: String
    public var level: String
    public var intent: String
    public var prerequisites: [String]
    public var budgetMinutes: Int
    public var wordLinks: [V2WordLink]
    public var expression: V2Expression?
    public var steps: [V2Step]
    public var silentSubstitute: V2Step
    public var supplementary: [V2Step]
    public var budgets: [String: [String]]?
    public var variants: [String: String]?
    public var silentSubstitutes: [String: String]?
}

public struct V2SceneRound: Codable, Equatable, Sendable {
    public var prompt: String
    public var promptZh: String
    public var options: [String]
    public var correct: Int
    public var explanationZh: String
    public var audioID: String?
}

public struct V2Scene: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var moduleID: String
    public var category: String
    public var title: String
    public var context: String
    public var note: String
    public var rounds: [V2SceneRound]
}

public struct V2Level: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var title: String
    public var focus: String
    public var task: String
    public var startStep: String?
}

public struct V2Unit: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var task: String
    public var key: String
    public var grammar: String
    public var transfer: String
    public var status: String
    public var lessonID: String?
}

public struct V2Placement: Codable, Equatable, Sendable {
    public var steps: [String]
    public var note: String
}

public struct V2PreviewManifest: Codable, Equatable, Sendable {
    public var schema: String
    public var version: String
    public var packId: String
    public var packVersion: String
    public var contentVersionId: String
    public var status: String
    public var reviewStatus: String
    public var evidenceNote: String
    public var lesson: V2Lesson
    public var lessons: [V2Lesson]?
    public var variants: [String: String]
    public var budgets: [String: [String]]
    public var silentSubstitutes: [String: String]
    public var placement: V2Placement
    public var levels: [V2Level]
    public var units: [V2Unit]
    public var scenes: [V2Scene]
}

/// 校验通过后的只读课程视图。按 stepKey 精确查询，不按数组下标推断结构。
public struct V2Curriculum: Equatable, Sendable {
    public let manifest: V2PreviewManifest
    public let signature: String

    private let stepByKey: [String: V2Step]
    private let sceneByID: [String: V2Scene]
    private let levelByID: [String: V2Level]
    private let lessonByID: [String: V2Lesson]
    private let variantMap: [String: String]
    private let silentMap: [String: String]

    public init(manifest: V2PreviewManifest, signature: String) throws {
        try V2Curriculum.validate(manifest)
        self.manifest = manifest
        self.signature = signature
        var steps: [String: V2Step] = [:]
        for step in V2Curriculum.allSteps(of: manifest) { steps[step.stepKey] = step }
        self.stepByKey = steps
        self.sceneByID = Dictionary(uniqueKeysWithValues: manifest.scenes.map { ($0.id, $0) })
        self.levelByID = Dictionary(uniqueKeysWithValues: manifest.levels.map { ($0.id, $0) })
        var lessons: [String: V2Lesson] = [:]
        var variants: [String: String] = [:]
        var silents: [String: String] = [:]
        for (index, lesson) in V2Curriculum.allLessons(of: manifest).enumerated() {
            lessons[lesson.lessonID] = lesson
            for (key, value) in V2Curriculum.effectiveVariants(lesson, index: index, manifest: manifest) {
                variants[key] = value
            }
            for (key, value) in V2Curriculum.effectiveSilentSubstitutes(lesson, index: index, manifest: manifest) {
                silents[key] = value
            }
        }
        self.lessonByID = lessons
        self.variantMap = variants
        self.silentMap = silents
    }

    public init(manifestURL: URL) throws {
        guard let data = try? Data(contentsOf: manifestURL) else {
            throw V2MapError.unreadable(manifestURL.lastPathComponent)
        }
        guard let manifest = JSONCoding.decode(V2PreviewManifest.self, from: data) else {
            throw V2MapError.unreadable("预览清单不是可解析的 JSON")
        }
        try self.init(manifest: manifest, signature: Hashing.sha256Hex(data))
    }

    private static func allLessons(of manifest: V2PreviewManifest) -> [V2Lesson] {
        if let lessons = manifest.lessons, !lessons.isEmpty { return lessons }
        return [manifest.lesson]
    }

    private static func effectiveBudgets(_ lesson: V2Lesson, index: Int, manifest: V2PreviewManifest) -> [String: [String]] {
        if let budgets = lesson.budgets { return budgets }
        return index == 0 ? manifest.budgets : [:]
    }

    private static func effectiveVariants(_ lesson: V2Lesson, index: Int, manifest: V2PreviewManifest) -> [String: String] {
        if let variants = lesson.variants { return variants }
        return index == 0 ? manifest.variants : [:]
    }

    private static func effectiveSilentSubstitutes(_ lesson: V2Lesson, index: Int, manifest: V2PreviewManifest) -> [String: String] {
        if let substitutes = lesson.silentSubstitutes { return substitutes }
        return index == 0 ? manifest.silentSubstitutes : [:]
    }

    private static func allSteps(of manifest: V2PreviewManifest) -> [V2Step] {
        allLessons(of: manifest).flatMap { $0.steps + [$0.silentSubstitute] + $0.supplementary }
    }

    public var lessons: [V2Lesson] { V2Curriculum.allLessons(of: manifest) }
    public var lesson: V2Lesson { manifest.lesson }
    public var lessonSteps: [V2Step] { manifest.lesson.steps }
    public var supplementarySteps: [V2Step] { manifest.lesson.supplementary }
    public var silentSubstitute: V2Step { manifest.lesson.silentSubstitute }
    public var allSteps: [V2Step] { V2Curriculum.allSteps(of: manifest) }
    public var scenes: [V2Scene] { manifest.scenes }
    public var levels: [V2Level] { manifest.levels }
    public var units: [V2Unit] { manifest.units }

    /// 清单自述的审校状态。未审内容只能在编辑预览中出现，且不能计入正式成绩。
    public var isReviewed: Bool { manifest.status == "published" && manifest.reviewStatus == "reviewed" }

    public func step(_ key: String) -> V2Step? { stepByKey[key] }
    public func scene(_ id: String) -> V2Scene? { sceneByID[id] }
    public func level(_ id: String) -> V2Level? { levelByID[id] }
    public func lesson(id: String) -> V2Lesson? { lessonByID[id] }

    public func lesson(forUnit unitID: String) -> V2Lesson? {
        if let unit = manifest.units.first(where: { $0.id == unitID }), let lessonID = unit.lessonID {
            return lessonByID[lessonID]
        }
        return lessons.first { $0.unitID == unitID }
    }

    public func lessonSteps(of lessonID: String) -> [V2Step] { lessonByID[lessonID]?.steps ?? [] }
    public func supplementarySteps(of lessonID: String) -> [V2Step] { lessonByID[lessonID]?.supplementary ?? [] }
    public func silentSubstitute(of lessonID: String) -> V2Step? { lessonByID[lessonID]?.silentSubstitute }

    /// 同族换题：原题答案已暴露后，用未见过的换题验证迁移。
    public func variant(of stepKey: String) -> V2Step? {
        guard let key = variantMap[stepKey] else { return nil }
        return stepByKey[key]
    }

    public func silentSubstitute(for stepKey: String) -> V2Step? {
        guard let key = silentMap[stepKey] else { return nil }
        return stepByKey[key]
    }

    /// 预算档位对应的课内步骤。档位缺失时返回空数组，由调用方按「无可用步骤」处理。
    public func steps(forBudget minutes: Int) -> [V2Step] {
        steps(forBudget: minutes, lessonID: lesson.lessonID)
    }

    public func steps(forBudget minutes: Int, lessonID: String) -> [V2Step] {
        guard let lesson = lessonByID[lessonID] else { return [] }
        let index = lessons.firstIndex { $0.lessonID == lessonID } ?? 0
        let table = V2Curriculum.effectiveBudgets(lesson, index: index, manifest: manifest)
        return (table[String(minutes)] ?? []).compactMap { stepByKey[$0] }
    }

    public var placementSteps: [V2Step] { manifest.placement.steps.compactMap { stepByKey[$0] } }

    public func previewStartingLevel(results: [Classification], hasSeenAnswers: Bool) -> String? {
        let suggestions = ["L0", "A1", "A2", "B1"]
        guard !hasSeenAnswers, results.count == placementSteps.count, results.count == suggestions.count - 1,
              !results.contains(.notEvaluated) else { return nil }
        return suggestions[results.firstIndex { $0 != .independent } ?? results.count]
    }

    public var supportedBudgets: [Int] { supportedBudgets(forLessonID: lesson.lessonID) }

    public func supportedBudgets(forLessonID lessonID: String) -> [Int] {
        guard let lesson = lessonByID[lessonID] else { return [] }
        let index = lessons.firstIndex { $0.lessonID == lessonID } ?? 0
        return V2Curriculum.effectiveBudgets(lesson, index: index, manifest: manifest).keys.compactMap { Int($0) }.sorted()
    }

    /// 与已安装课包和知识地图交叉核对。返回问题列表；空数组表示全部可解析。
    /// 未安装的题目、缺失的音频和未登记的知识点都必须如实报告，不能用占位内容代替。
    public func issues(catalog: ContentCatalog, graph: V2SkillGraph? = nil) -> [String] {
        var found: [String] = []
        for step in allSteps {
            guard let question = catalog.question(id: step.questionID) else {
                found.append("步骤 \(step.stepKey) 的题目 \(step.questionID) 未安装")
                continue
            }
            if let expected = step.expectedQuestionKind, question.kind != expected {
                found.append("步骤 \(step.stepKey) 的题型与交互方式不一致")
            }
            if question.ability.rawValue != step.evidenceAbility {
                found.append("步骤 \(step.stepKey) 的证据能力与题目不一致")
            }
            if step.isIndependentEligible && question.status != "published" {
                found.append("步骤 \(step.stepKey) 允许独立证据，但题目状态为 \(question.status)")
            }
            if let audioID = step.audioID {
                if catalog.media(id: audioID) == nil {
                    found.append("步骤 \(step.stepKey) 的音频 \(audioID) 未登记")
                } else if catalog.mediaFileURL(id: audioID) == nil {
                    found.append("步骤 \(step.stepKey) 的音频文件缺失")
                }
            }
            if let graph {
                for topic in step.topicsInModule where graph.topic(id: topic) == nil {
                    found.append("步骤 \(step.stepKey) 引用了知识地图中不存在的知识点 \(topic)")
                }
            }
        }
        for scene in manifest.scenes {
            if let graph, graph.submodule(id: scene.moduleID) == nil, graph.module(id: scene.moduleID) == nil {
                found.append("场景 \(scene.id) 引用了不存在的模块 \(scene.moduleID)")
            }
            for (index, round) in scene.rounds.enumerated() {
                if let audioID = round.audioID, catalog.media(id: audioID) == nil {
                    found.append("场景 \(scene.id) 第 \(index + 1) 轮的音频 \(audioID) 未登记")
                }
            }
        }
        return found
    }

    public func contentStatus(catalog: ContentCatalog, graph: V2SkillGraph?) -> V2ContentStatus {
        let activations = catalog.packs.map(\.activation)
        return V2ContentStatus(
            activations: activations,
            packInstalled: activations.contains { $0.packId == manifest.packId },
            issues: issues(catalog: catalog, graph: graph)
        )
    }

    static func validate(_ manifest: V2PreviewManifest) throws {
        guard manifest.schema == "englishos.v2-preview/1" || manifest.schema == "englishos.v2-preview/2" else {
            throw V2MapError.invalid("未知的清单版本 \(manifest.schema)")
        }
        guard !manifest.packId.isEmpty, !manifest.packVersion.isEmpty else {
            throw V2MapError.invalid("清单缺少课包标识")
        }
        let lessons: [V2Lesson]
        if let declared = manifest.lessons {
            guard !declared.isEmpty else { throw V2MapError.invalid("课程列表为空") }
            guard declared[0] == manifest.lesson else {
                throw V2MapError.invalid("清单默认课程与课程列表不一致")
            }
            lessons = declared
        } else {
            lessons = [manifest.lesson]
        }

        var keys = Set<String>()
        var questionIDs = Set<String>()
        for step in allSteps(of: manifest) {
            guard keys.insert(step.stepKey).inserted else { throw V2MapError.invalid("步骤重复：\(step.stepKey)") }
            guard questionIDs.insert(step.questionID).inserted else { throw V2MapError.invalid("题目重复：\(step.questionID)") }
            guard !step.questionID.isEmpty, !step.objectiveID.isEmpty else { throw V2MapError.invalid("步骤缺少题目或目标：\(step.stepKey)") }
            guard V2Step.interactions.contains(step.interaction) else { throw V2MapError.invalid("交互方式非法：\(step.stepKey)") }
            guard V2Step.evidencePolicies.contains(step.evidencePolicy) else { throw V2MapError.invalid("证据策略非法：\(step.stepKey)") }
            guard step.evidenceAbilityValue != nil else { throw V2MapError.invalid("证据能力非法：\(step.stepKey)") }
            guard step.expectedQuestionKind != nil else { throw V2MapError.invalid("交互方式与证据能力不匹配：\(step.stepKey)") }
            guard step.minutes > 0 else { throw V2MapError.invalid("步骤时长非法：\(step.stepKey)") }
            guard !step.prompt.isEmpty, !step.family.isEmpty, !step.variantGroup.isEmpty else {
                throw V2MapError.invalid("步骤缺少提示、题族或暴露组：\(step.stepKey)")
            }
            if step.interaction == "assembly" {
                guard let chunks = step.chunks, let order = step.correctOrder,
                      chunks.count == order.count, Set(order) == Set(0..<chunks.count) else {
                    throw V2MapError.invalid("组句步骤的词块或顺序非法：\(step.stepKey)")
                }
            }
            if step.requiresSelfAssessment {
                guard !(step.checklist ?? []).isEmpty else { throw V2MapError.invalid("自评步骤缺少核对清单：\(step.stepKey)") }
            }
        }

        var lessonIDs = Set<String>()
        for (index, lesson) in lessons.enumerated() {
            guard !lesson.lessonID.isEmpty else { throw V2MapError.invalid("课程缺少标识") }
            guard lessonIDs.insert(lesson.lessonID).inserted else { throw V2MapError.invalid("课程重复：\(lesson.lessonID)") }
            guard !lesson.steps.isEmpty else { throw V2MapError.invalid("课程没有步骤：\(lesson.lessonID)") }
            guard lesson.budgetMinutes > 0 else { throw V2MapError.invalid("课程预算非法：\(lesson.lessonID)") }
            let local = Dictionary(uniqueKeysWithValues: (lesson.steps + [lesson.silentSubstitute] + lesson.supplementary)
                .map { ($0.stepKey, $0) })
            guard !lesson.steps.contains(where: { $0.stepKey == lesson.silentSubstitute.stepKey }) else {
                throw V2MapError.invalid("静默替代步骤不能同时出现在正课步骤中")
            }
            guard lesson.silentSubstitute.interaction != "speaking" else {
                throw V2MapError.invalid("静默替代步骤不能是口语题")
            }

            for (original, variant) in effectiveVariants(lesson, index: index, manifest: manifest) {
                guard let originalStep = local[original], let variantStep = local[variant] else {
                    throw V2MapError.invalid("换题引用了不存在的步骤：\(original) → \(variant)")
                }
                guard variantStep.variantOf == originalStep.stepKey else {
                    throw V2MapError.invalid("换题 \(variant) 没有指回原题 \(original)")
                }
                guard variantStep.variantGroup != originalStep.variantGroup else {
                    throw V2MapError.invalid("换题 \(variant) 与原题处于同一答案暴露组，不能用于迁移检查")
                }
            }
            for (original, substitute) in effectiveSilentSubstitutes(lesson, index: index, manifest: manifest) {
                guard local[original] != nil, local[substitute] != nil else {
                    throw V2MapError.invalid("静默替代引用了不存在的步骤：\(original) → \(substitute)")
                }
            }
            for (budget, list) in effectiveBudgets(lesson, index: index, manifest: manifest) {
                guard Int(budget) != nil else { throw V2MapError.invalid("预算档位非法：\(budget)") }
                guard !list.isEmpty else { throw V2MapError.invalid("预算档位 \(budget) 没有步骤") }
                for key in list where local[key] == nil {
                    throw V2MapError.invalid("预算档位 \(budget) 引用了不存在的步骤 \(key)")
                }
            }
        }
        guard !manifest.placement.steps.isEmpty else { throw V2MapError.invalid("起点自测没有题目") }
        for key in manifest.placement.steps {
            guard let step = stepByKey(key, manifest) else { throw V2MapError.invalid("起点自测引用了不存在的步骤 \(key)") }
            guard step.isObjective else { throw V2MapError.invalid("起点自测只能使用客观题：\(key)") }
        }
        guard !manifest.levels.isEmpty else { throw V2MapError.invalid("缺少级别列表") }
        var levelIDs = Set<String>()
        for level in manifest.levels {
            guard levelIDs.insert(level.id).inserted else { throw V2MapError.invalid("级别重复：\(level.id)") }
            if let start = level.startStep, stepByKey(start, manifest) == nil {
                throw V2MapError.invalid("级别 \(level.id) 的起点步骤不存在：\(start)")
            }
        }
        var unitIDs = Set<String>()
        for unit in manifest.units {
            guard unitIDs.insert(unit.id).inserted else { throw V2MapError.invalid("单元重复：\(unit.id)") }
            if let lessonID = unit.lessonID, !lessonIDs.contains(lessonID) {
                throw V2MapError.invalid("单元 \(unit.id) 指向了不存在的课程")
            }
        }
        var sceneIDs = Set<String>()
        for scene in manifest.scenes {
            guard sceneIDs.insert(scene.id).inserted else { throw V2MapError.invalid("场景重复：\(scene.id)") }
            guard !scene.rounds.isEmpty else { throw V2MapError.invalid("场景没有轮次：\(scene.id)") }
            for (index, round) in scene.rounds.enumerated() {
                guard round.options.count >= 2 else { throw V2MapError.invalid("场景 \(scene.id) 第 \(index + 1) 轮选项不足") }
                guard round.options.indices.contains(round.correct) else { throw V2MapError.invalid("场景 \(scene.id) 第 \(index + 1) 轮正确答案越界") }
            }
        }
    }

    private static func stepByKey(_ key: String, _ manifest: V2PreviewManifest) -> V2Step? {
        allSteps(of: manifest).first { $0.stepKey == key }
    }
}
