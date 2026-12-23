import Foundation

public struct StageBudget: Codable, Equatable, Sendable {
    public var minutes: Int
    public var review: Int
    public var vocab: Int
    public var teaching: Int
    public var practice: Int
    public var wrapUp: Int

    public init(minutes: Int, review: Int, vocab: Int, teaching: Int, practice: Int, wrapUp: Int) {
        self.minutes = minutes
        self.review = review
        self.vocab = vocab
        self.teaching = teaching
        self.practice = practice
        self.wrapUp = wrapUp
    }

    public static let defaults: [StageBudget] = [
        StageBudget(minutes: 5, review: 0, vocab: 0, teaching: 1, practice: 3, wrapUp: 1),
        StageBudget(minutes: 15, review: 2, vocab: 3, teaching: 4, practice: 5, wrapUp: 1),
        StageBudget(minutes: 30, review: 5, vocab: 5, teaching: 9, practice: 8, wrapUp: 3),
        StageBudget(minutes: 60, review: 10, vocab: 15, teaching: 20, practice: 10, wrapUp: 5)
    ]
}

public struct StageStage: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var order: Int
    public var name: String
    public var objective: String
    public var suggestedWeeks: String
    public var gateIds: [String]

    public init(id: String, order: Int, name: String, objective: String, suggestedWeeks: String, gateIds: [String]) {
        self.id = id
        self.order = order
        self.name = name
        self.objective = objective
        self.suggestedWeeks = suggestedWeeks
        self.gateIds = gateIds
    }
}

public struct StageExample: Codable, Equatable, Sendable {
    public var en: String
    public var zh: String
    public var note: String?

    public init(en: String, zh: String, note: String? = nil) {
        self.en = en
        self.zh = zh
        self.note = note
    }
}

public struct StageContrast: Codable, Equatable, Sendable {
    public var wrong: String
    public var right: String
    public var why: String

    public init(wrong: String, right: String, why: String) {
        self.wrong = wrong
        self.right = right
        self.why = why
    }
}

public struct StageMistake: Codable, Equatable, Sendable {
    public var error: String
    public var reason: String
    public var avoid: String

    public init(error: String, reason: String, avoid: String) {
        self.error = error
        self.reason = reason
        self.avoid = avoid
    }
}

public struct StageDemo: Codable, Equatable, Sendable {
    public var id: String
    public var type: String
    public var prompt: String
    public var options: [String: String]
    public var correct: String
    public var explanation: String
    public var requiresAudio: Bool
    public var audioId: String?
    public var audioScript: String

    public init(id: String, type: String, prompt: String, options: [String: String], correct: String, explanation: String, requiresAudio: Bool = false, audioId: String? = nil, audioScript: String = "") {
        self.id = id
        self.type = type
        self.prompt = prompt
        self.options = options
        self.correct = correct
        self.explanation = explanation
        self.requiresAudio = requiresAudio
        self.audioId = audioId
        self.audioScript = audioScript
    }

    private enum CodingKeys: String, CodingKey {
        case id, type, prompt, options, correct, explanation, requiresAudio, audioId, audioScript
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? ""
        type = try c.decodeIfPresent(String.self, forKey: .type) ?? "choice"
        prompt = try c.decodeIfPresent(String.self, forKey: .prompt) ?? ""
        options = try c.decodeIfPresent([String: String].self, forKey: .options) ?? [:]
        correct = try c.decodeIfPresent(String.self, forKey: .correct) ?? ""
        explanation = try c.decodeIfPresent(String.self, forKey: .explanation) ?? ""
        requiresAudio = try c.decodeIfPresent(Bool.self, forKey: .requiresAudio) ?? false
        audioId = try c.decodeIfPresent(String.self, forKey: .audioId)
        audioScript = try c.decodeIfPresent(String.self, forKey: .audioScript) ?? ""
    }
}

public struct StageOption: Codable, Equatable, Sendable, Hashable {
    public var id: String
    public var text: String

    public init(id: String, text: String) {
        self.id = id
        self.text = text
    }
}

public struct StageDiagnosticRule: Codable, Equatable, Sendable {
    public var pattern: String
    public var message: String

    public init(pattern: String, message: String) {
        self.pattern = pattern
        self.message = message
    }
}

public struct StageItem: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var type: String
    public var prompt: String
    public var passage: String
    public var options: [StageOption]
    public var correctOptionIds: [String]
    public var tokens: [String]
    public var acceptedAnswers: [String]
    public var sampleAnswer: String
    public var rubric: [String]
    public var gradingMode: String
    public var keyPoint: String
    public var explanation: String
    public var hint: String
    public var avoidTip: String
    public var wrongAnswers: [String: String]
    public var diagnosticRules: [StageDiagnosticRule]
    public var isKeyApplication: Bool
    public var difficulty: Int
    public var requiresAudio: Bool
    public var audioId: String?
    public var audioScript: String
    public var reviewStatus: String
    public var formalEvidence: Bool
    public var sectionId: String
    public var itemFamilyId: String
    public var exposureGroup: String

    public init(
        id: String,
        type: String,
        prompt: String,
        passage: String = "",
        options: [StageOption] = [],
        correctOptionIds: [String] = [],
        tokens: [String] = [],
        acceptedAnswers: [String] = [],
        sampleAnswer: String = "",
        rubric: [String] = [],
        gradingMode: String = "objective",
        keyPoint: String = "",
        explanation: String = "",
        hint: String = "",
        avoidTip: String = "",
        wrongAnswers: [String: String] = [:],
        diagnosticRules: [StageDiagnosticRule] = [],
        isKeyApplication: Bool = false,
        difficulty: Int = 1,
        requiresAudio: Bool = false,
        audioId: String? = nil,
        audioScript: String = "",
        reviewStatus: String = "editorial-preview",
        formalEvidence: Bool = false,
        sectionId: String = "",
        itemFamilyId: String? = nil,
        exposureGroup: String? = nil
    ) {
        self.id = id
        self.type = type
        self.prompt = prompt
        self.passage = passage
        self.options = options
        self.correctOptionIds = correctOptionIds
        self.tokens = tokens
        self.acceptedAnswers = acceptedAnswers
        self.sampleAnswer = sampleAnswer
        self.rubric = rubric
        self.gradingMode = gradingMode
        self.keyPoint = keyPoint
        self.explanation = explanation
        self.hint = hint
        self.avoidTip = avoidTip
        self.wrongAnswers = wrongAnswers
        self.diagnosticRules = diagnosticRules
        self.isKeyApplication = isKeyApplication
        self.difficulty = difficulty
        self.requiresAudio = requiresAudio
        self.audioId = audioId
        self.audioScript = audioScript
        self.reviewStatus = reviewStatus
        self.formalEvidence = formalEvidence
        self.sectionId = sectionId
        self.itemFamilyId = itemFamilyId ?? sectionId
        self.exposureGroup = exposureGroup ?? "eg.\(id)"
    }

    private enum CodingKeys: String, CodingKey {
        case id, type, prompt, passage, options, correctOptionIds, tokens, acceptedAnswers
        case sampleAnswer, rubric, gradingMode, keyPoint, explanation, hint, avoidTip
        case wrongAnswers, diagnosticRules, isKeyApplication, difficulty, requiresAudio
        case audioId, audioScript, reviewStatus, formalEvidence, sectionId, itemFamilyId, exposureGroup
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(String.self, forKey: .id) ?? ""
        type = try c.decodeIfPresent(String.self, forKey: .type) ?? ""
        prompt = try c.decodeIfPresent(String.self, forKey: .prompt) ?? ""
        passage = try c.decodeIfPresent(String.self, forKey: .passage) ?? ""
        options = try c.decodeIfPresent([StageOption].self, forKey: .options) ?? []
        correctOptionIds = try c.decodeIfPresent([String].self, forKey: .correctOptionIds) ?? []
        tokens = try c.decodeIfPresent([String].self, forKey: .tokens) ?? []
        acceptedAnswers = try c.decodeIfPresent([String].self, forKey: .acceptedAnswers) ?? []
        sampleAnswer = try c.decodeIfPresent(String.self, forKey: .sampleAnswer) ?? ""
        rubric = try c.decodeIfPresent([String].self, forKey: .rubric) ?? []
        gradingMode = try c.decodeIfPresent(String.self, forKey: .gradingMode) ?? "objective"
        keyPoint = try c.decodeIfPresent(String.self, forKey: .keyPoint) ?? ""
        explanation = try c.decodeIfPresent(String.self, forKey: .explanation) ?? ""
        hint = try c.decodeIfPresent(String.self, forKey: .hint) ?? ""
        avoidTip = try c.decodeIfPresent(String.self, forKey: .avoidTip) ?? ""
        wrongAnswers = try c.decodeIfPresent([String: String].self, forKey: .wrongAnswers) ?? [:]
        diagnosticRules = try c.decodeIfPresent([StageDiagnosticRule].self, forKey: .diagnosticRules) ?? []
        isKeyApplication = try c.decodeIfPresent(Bool.self, forKey: .isKeyApplication) ?? false
        difficulty = try c.decodeIfPresent(Int.self, forKey: .difficulty) ?? 1
        requiresAudio = try c.decodeIfPresent(Bool.self, forKey: .requiresAudio) ?? false
        audioId = try c.decodeIfPresent(String.self, forKey: .audioId)
        audioScript = try c.decodeIfPresent(String.self, forKey: .audioScript) ?? ""
        reviewStatus = try c.decodeIfPresent(String.self, forKey: .reviewStatus) ?? "editorial-preview"
        formalEvidence = try c.decodeIfPresent(Bool.self, forKey: .formalEvidence) ?? false
        sectionId = try c.decodeIfPresent(String.self, forKey: .sectionId) ?? ""
        itemFamilyId = try c.decodeIfPresent(String.self, forKey: .itemFamilyId) ?? sectionId
        exposureGroup = try c.decodeIfPresent(String.self, forKey: .exposureGroup) ?? "eg.\(id)"
    }
}

public extension StageItem {
    /// 已审、可出正式证据的客观题；教师预览草稿一律不可作正式未见检查。
    var isApprovedForFormalCheck: Bool {
        formalEvidence && reviewStatus == "approved" && gradingMode == "objective" && type != "freeSentence"
    }

    var requiresListeningEvidence: Bool {
        requiresAudio || type == "audioChoice"
    }

    /// 音频资源确实已交付（audioId 非空）。只有标识、没有音频文件时不得当作听力成功。
    var isAudioDelivered: Bool {
        !(audioId ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

public struct StageSection: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var gateId: String
    public var stageId: String
    public var order: Int
    public var slug: String
    public var topic: String
    public var title: String
    public var isRequired: Bool
    public var objective: String
    public var explanation: String
    public var why: String
    public var scenarios: [String]
    public var rules: [String]
    public var examples: [StageExample]
    public var contrasts: [StageContrast]
    public var mistakes: [StageMistake]
    public var summary: String
    public var reviewTip: String
    public var prerequisite: String
    public var practice: [StageItem]
    public var transfer: [StageItem]

    public init(
        id: String, gateId: String, stageId: String, order: Int, slug: String, topic: String, title: String,
        isRequired: Bool = true, objective: String = "", explanation: String = "", why: String = "",
        scenarios: [String] = [], rules: [String] = [], examples: [StageExample] = [], contrasts: [StageContrast] = [],
        mistakes: [StageMistake] = [], summary: String = "", reviewTip: String = "", prerequisite: String = "",
        practice: [StageItem] = [], transfer: [StageItem] = []
    ) {
        self.id = id
        self.gateId = gateId
        self.stageId = stageId
        self.order = order
        self.slug = slug
        self.topic = topic
        self.title = title
        self.isRequired = isRequired
        self.objective = objective
        self.explanation = explanation
        self.why = why
        self.scenarios = scenarios
        self.rules = rules
        self.examples = examples
        self.contrasts = contrasts
        self.mistakes = mistakes
        self.summary = summary
        self.reviewTip = reviewTip
        self.prerequisite = prerequisite
        self.practice = practice
        self.transfer = transfer
    }

    public var allItems: [StageItem] { practice + transfer }
}

public struct StageGate: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var stageId: String
    public var order: Int
    public var previous: String?
    public var title: String
    public var focus: String
    public var topics: [String]
    public var rule: String
    public var example: StageExample
    public var application: String
    public var relatedSkillIds: [String]
    public var wordSet: String?
    public var demo: StageDemo
    public var prerequisiteText: String
    public var prerequisiteGateIds: [String]
    public var focusNote: String
    public var sections: [StageSection]
    public var checkItems: [StageItem]

    public init(
        id: String, stageId: String, order: Int, previous: String? = nil, title: String, focus: String = "foundation",
        topics: [String] = [], rule: String = "", example: StageExample = StageExample(en: "", zh: ""), application: String = "",
        relatedSkillIds: [String] = [], wordSet: String? = nil, demo: StageDemo? = nil,
        prerequisiteText: String = "", prerequisiteGateIds: [String] = [], focusNote: String = "",
        sections: [StageSection] = [], checkItems: [StageItem] = []
    ) {
        self.id = id
        self.stageId = stageId
        self.order = order
        self.previous = previous
        self.title = title
        self.focus = focus
        self.topics = topics
        self.rule = rule
        self.example = example
        self.application = application
        self.relatedSkillIds = relatedSkillIds
        self.wordSet = wordSet
        self.demo = demo ?? StageDemo(id: "\(id).demo.01", type: "choice", prompt: rule, options: [:], correct: "", explanation: "")
        self.prerequisiteText = prerequisiteText
        self.prerequisiteGateIds = prerequisiteGateIds
        self.focusNote = focusNote
        self.sections = sections
        self.checkItems = checkItems
    }

    public var requiredSections: [StageSection] { sections.filter { $0.isRequired } }
    public var isFoundationFocus: Bool { focus == "foundation" }
}

public struct StageStarterLexicon: Codable, Equatable, Sendable {
    public var gloss: String
    public var pos: String
    public var ipaUs: String
    public var forms: String
    public var exampleEn: String
    public var exampleZh: String
    public var collocationEn: String
    public var collocationZh: String
    public var exampleSource: String

    public init(
        gloss: String = "", pos: String = "", ipaUs: String = "", forms: String = "",
        exampleEn: String = "", exampleZh: String = "",
        collocationEn: String = "", collocationZh: String = "", exampleSource: String = ""
    ) {
        self.gloss = gloss
        self.pos = pos
        self.ipaUs = ipaUs
        self.forms = forms
        self.exampleEn = exampleEn
        self.exampleZh = exampleZh
        self.collocationEn = collocationEn
        self.collocationZh = collocationZh
        self.exampleSource = exampleSource
    }
}

public struct StarterBatchItem: Codable, Equatable, Sendable, Identifiable {
    public var position: Int
    public var candidateId: String
    public var wordId: String
    public var meaningId: String
    public var headword: String
    public var packId: String
    public var builtInGroup: Bool
    public var lexicon: StageStarterLexicon?

    public var id: String { wordId }
    public var hasOfflineEntry: Bool { lexicon != nil }

    public init(position: Int, candidateId: String, wordId: String, meaningId: String, headword: String, packId: String, builtInGroup: Bool, lexicon: StageStarterLexicon? = nil) {
        self.position = position
        self.candidateId = candidateId
        self.wordId = wordId
        self.meaningId = meaningId
        self.headword = headword
        self.packId = packId
        self.builtInGroup = builtInGroup
        self.lexicon = lexicon
    }
}

public enum StageSectionEntryTarget: String, Equatable, Sendable {
    case teaching
    case practice
}

public enum StageLearningFlow {
    /// 新知小节统一先讲解后练习；复习、快练、检查与起步词回忆本身属于操练/测验，直接做题。
    public static func initialTarget(context: StageContext, teachingCompleted: Bool) -> StageSectionEntryTarget {
        switch context {
        case .review, .quick, .check, .starter:
            return .practice
        case .teaching, .practice, .plan:
            return .teaching
        }
    }
}

public struct StarterBatch: Codable, Equatable, Sendable, Identifiable {
    public var batchId: String
    public var order: Int
    public var theme: String
    public var items: [StarterBatchItem]

    public var id: String { batchId }

    public init(batchId: String, order: Int, theme: String, items: [StarterBatchItem]) {
        self.batchId = batchId
        self.order = order
        self.theme = theme
        self.items = items
    }
}

public struct StageCatalogDocument: Codable, Equatable, Sendable {
    public var schema: String
    public var routeId: String
    public var revision: Int
    public var contentVersion: String
    public var status: String
    public var formalEvidence: Bool
    public var reviewNote: String
    public var sourceHashes: [String: String]
    public var budgets: [StageBudget]
    public var stages: [StageStage]
    public var gates: [StageGate]
    public var starterBatches: [StarterBatch]

    public init(
        schema: String = "englishos.stage-content/1",
        routeId: String = "englishos.foundation",
        revision: Int = 1,
        contentVersion: String,
        status: String = "editorial-preview",
        formalEvidence: Bool = false,
        reviewNote: String = "",
        sourceHashes: [String: String] = [:],
        budgets: [StageBudget] = StageBudget.defaults,
        stages: [StageStage] = [],
        gates: [StageGate] = [],
        starterBatches: [StarterBatch] = []
    ) {
        self.schema = schema
        self.routeId = routeId
        self.revision = revision
        self.contentVersion = contentVersion
        self.status = status
        self.formalEvidence = formalEvidence
        self.reviewNote = reviewNote
        self.sourceHashes = sourceHashes
        self.budgets = budgets
        self.stages = stages
        self.gates = gates
        self.starterBatches = starterBatches
    }

    private enum CodingKeys: String, CodingKey {
        case schema, routeId, revision, contentVersion, status, formalEvidence, reviewNote, sourceHashes, budgets, stages, gates, starterBatches
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        schema = try c.decodeIfPresent(String.self, forKey: .schema) ?? ""
        routeId = try c.decodeIfPresent(String.self, forKey: .routeId) ?? ""
        if let intRev = try? c.decode(Int.self, forKey: .revision) {
            revision = intRev
        } else if let strRev = try c.decodeIfPresent(String.self, forKey: .revision), let parsed = Int(strRev) {
            revision = parsed
        } else {
            revision = 0
        }
        contentVersion = try c.decodeIfPresent(String.self, forKey: .contentVersion) ?? ""
        status = try c.decodeIfPresent(String.self, forKey: .status) ?? ""
        formalEvidence = try c.decodeIfPresent(Bool.self, forKey: .formalEvidence) ?? false
        reviewNote = try c.decodeIfPresent(String.self, forKey: .reviewNote) ?? ""
        sourceHashes = try c.decodeIfPresent([String: String].self, forKey: .sourceHashes) ?? [:]
        budgets = try c.decodeIfPresent([StageBudget].self, forKey: .budgets) ?? StageBudget.defaults
        stages = try c.decodeIfPresent([StageStage].self, forKey: .stages) ?? []
        gates = try c.decodeIfPresent([StageGate].self, forKey: .gates) ?? []
        starterBatches = try c.decodeIfPresent([StarterBatch].self, forKey: .starterBatches) ?? []
    }
}
