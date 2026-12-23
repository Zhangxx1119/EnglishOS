import Foundation
import GRDB

public enum VocabularyError: Error, LocalizedError, Equatable {
    case catalogMissing
    case meaningNotFound(String)
    case attemptNotFound(String)
    case materialMissing(String)
    case invalidPreset(String)
    case audioNotPlayed
    case submissionConflict(String)

    public var errorDescription: String? {
        switch self {
        case .catalogMissing: return "词汇清单尚未加载"
        case .meaningNotFound(let id): return "找不到词义 \(id)"
        case .attemptNotFound(let id): return "找不到词汇练习 \(id)"
        case .materialMissing(let what): return "缺少可用的\(what)，暂不能开始这项练习"
        case .invalidPreset(let id): return "找不到学习清单 \(id)"
        case .audioNotPlayed: return "请先播放听力音频并确认播放成功后，再提交答案"
        case .submissionConflict(let detail): return "作答提交冲突：\(detail)"
        }
    }
}

public struct VocabularyLegacySense: Equatable, Sendable {
    public var id: String
    public var cn: String
    public var posRaw: String
    public var pos: String
}

public struct VocabularyCollocation: Equatable, Sendable {
    public var text: String
    public var cn: String
}

public struct VocabularySense: Equatable, Sendable {
    public var meaningId: String
    public var wordId: String
    public var pos: String
    public var cn: String
    public var enGloss: String
    public var isPrimary: Bool
    public var reviewStatus: String
}

public struct VocabularyCandidate: Identifiable, Equatable, Sendable {
    public var rank: Int
    public var candidateId: String
    public var headword: String
    public var domain: String
    public var topic: String
    public var stage: Int
    public var gloss: String
    public var sourcePack: String
    public var legacyId: String
    public var legacySenses: [VocabularyLegacySense]
    public var collocations: [VocabularyCollocation]
    public var example: String
    public var translation: String
    public var status: String

    public var id: String { candidateId }
    public var isLegacy: Bool { !legacyId.isEmpty }
    public var wordId: String { isLegacy ? legacyId : "w." + candidateId.lowercased() }
    public var primaryMeaningId: String {
        if let first = legacySenses.first { return first.id }
        return "m." + candidateId.lowercased() + ".1"
    }
    public var reviewStatus: String { isLegacy ? "待复核" : "待完善" }
    public var hasGloss: Bool { isLegacy ? !legacySenses.isEmpty : !gloss.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    public var senses: [VocabularySense] {
        if isLegacy {
            return legacySenses.enumerated().map { index, item in
                VocabularySense(meaningId: item.id, wordId: wordId, pos: item.pos, cn: item.cn, enGloss: "", isPrimary: index == 0, reviewStatus: reviewStatus)
            }
        }
        guard !gloss.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return [] }
        return [VocabularySense(meaningId: primaryMeaningId, wordId: wordId, pos: "", cn: gloss.trimmingCharacters(in: .whitespacesAndNewlines), enGloss: "", isPrimary: true, reviewStatus: reviewStatus)]
    }
}

private struct RawVocabularyCandidate: Decodable {
    var rank: Int
    var candidateId: String
    var headword: String
    var domain: String
    var topic: String
    var stage: Int
    var gloss: String
    var sourcePack: String?
    var legacyId: String?
    var legacySenses: [[String]]?
    var collocations: [[String]]?
    var example: String?
    var translation: String?
    var status: String?
}

public final class VocabularyCatalog {
    public let candidates: [VocabularyCandidate]
    private let candidateIndex: [String: Int]
    private let wordIndex: [String: [Int]]
    private let meaningIndex: [String: (candidate: Int, sense: Int)]
    private let searchFields: [(headword: String, details: [String])]

    public static let posFixes: [String: String] = ["m.update.2": "v.", "m.work.2": "n."]
    private static let posMap: [String: String] = [
        "名词": "n.", "不可数名词": "n.", "动词": "v.", "形容词": "adj.", "副词": "adv.",
        "数词": "num.", "感叹词": "interj.", "介词": "prep.", "代词": "pron.", "限定词": "det.",
        "连词": "conj.", "冠词": "art.", "情态动词": "modal", "短语": "phrase"
    ]

    public init(data: Data) throws {
        let raw = try JSONDecoder().decode([RawVocabularyCandidate].self, from: data)
        var items: [VocabularyCandidate] = []
        items.reserveCapacity(raw.count)
        for r in raw {
            let legacySenses: [VocabularyLegacySense] = (r.legacySenses ?? []).compactMap { parts in
                guard parts.count >= 3 else { return nil }
                let id = parts[0]
                let cn = parts[1]
                let posRaw = parts[2]
                let pos = Self.posFixes[id] ?? Self.posMap[posRaw.trimmingCharacters(in: .whitespacesAndNewlines)] ?? posRaw
                return VocabularyLegacySense(id: id, cn: cn, posRaw: posRaw, pos: pos)
            }
            let collocations = (r.collocations ?? []).compactMap { parts -> VocabularyCollocation? in
                guard parts.count >= 2 else { return nil }
                return VocabularyCollocation(text: parts[0], cn: parts[1])
            }
            items.append(VocabularyCandidate(
                rank: r.rank, candidateId: r.candidateId, headword: r.headword, domain: r.domain, topic: r.topic,
                stage: r.stage, gloss: r.gloss, sourcePack: r.sourcePack ?? "", legacyId: r.legacyId ?? "",
                legacySenses: legacySenses, collocations: collocations, example: r.example ?? "",
                translation: r.translation ?? "", status: r.status ?? ""
            ))
        }
        self.candidates = items.sorted { $0.rank < $1.rank }
        var ci: [String: Int] = [:]
        var wi: [String: [Int]] = [:]
        var mi: [String: (Int, Int)] = [:]
        for (idx, candidate) in self.candidates.enumerated() {
            ci[candidate.candidateId] = idx
            wi[candidate.wordId, default: []].append(idx)
            for (sIdx, sense) in candidate.senses.enumerated() where mi[sense.meaningId] == nil {
                mi[sense.meaningId] = (idx, sIdx)
            }
        }
        self.candidateIndex = ci
        self.wordIndex = wi
        self.meaningIndex = mi

        var normalizedTerms: [String: String] = [:]
        func normalized(_ text: String) -> String {
            if let cached = normalizedTerms[text] { return cached }
            let value = WordNormalizer.normalize(text)
            normalizedTerms[text] = value
            return value
        }
        self.searchFields = self.candidates.map { candidate in
            var details = [candidate.gloss, candidate.topic, candidate.domain, candidate.candidateId, candidate.example, candidate.translation]
            for collocation in candidate.collocations { details.append(contentsOf: [collocation.text, collocation.cn]) }
            return (normalized(candidate.headword), details.filter { !$0.isEmpty }.map(normalized))
        }
    }

    public var isEmpty: Bool { candidates.isEmpty }
    public var domains: [String] { Self.uniqueOrdered(candidates.map { $0.domain }) }
    public var topics: [String] { Self.uniqueOrdered(candidates.map { $0.topic }) }
    public var stages: [Int] { Array(Set(candidates.map { $0.stage })).sorted() }
    public var statuses: [String] { Self.uniqueOrdered(candidates.map { $0.status }) }

    private static func uniqueOrdered(_ values: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for value in values where seen.insert(value).inserted { result.append(value) }
        return result
    }

    public func candidate(candidateId: String) -> VocabularyCandidate? {
        guard let idx = candidateIndex[candidateId] else { return nil }
        return candidates[idx]
    }

    public func candidate(byCandidateId candidateId: String) -> VocabularyCandidate? {
        candidate(candidateId: candidateId)
    }

    public func candidate(byWordId wordId: String) -> VocabularyCandidate? {
        guard let idx = wordIndex[wordId]?.first else { return nil }
        return candidates[idx]
    }

    public func candidates(wordId: String) -> [VocabularyCandidate] {
        (wordIndex[wordId] ?? []).map { candidates[$0] }
    }

    public func candidate(byMeaningId meaningId: String) -> VocabularyCandidate? {
        guard let entry = meaningIndex[meaningId] else { return nil }
        return candidates[entry.candidate]
    }

    public func meaningInfo(meaningId: String) -> (candidate: VocabularyCandidate, sense: VocabularySense)? {
        guard let entry = meaningIndex[meaningId] else { return nil }
        let candidate = candidates[entry.candidate]
        let senses = candidate.senses
        guard entry.sense < senses.count else { return nil }
        return (candidate, senses[entry.sense])
    }

    fileprivate func matchingCandidates(
        query: String, domain: String?, topic: String?, stage: Int?, status: String?,
        installedMatches: Set<String>, exactHeadwordFirst: Bool
    ) -> [VocabularyCandidate] {
        var matches: [VocabularyCandidate] = []
        var exact: [VocabularyCandidate] = []
        for (index, candidate) in candidates.enumerated() {
            if let domain, !domain.isEmpty, candidate.domain != domain { continue }
            if let topic, !topic.isEmpty, candidate.topic != topic { continue }
            if let stage, candidate.stage != stage { continue }
            if let status, !status.isEmpty, candidate.status != status { continue }
            if !query.isEmpty {
                let fields = searchFields[index]
                if exactHeadwordFirst && fields.headword == query {
                    exact.append(candidate)
                    continue
                }
                guard fields.headword.contains(query) || fields.details.contains(where: { $0.contains(query) })
                    || installedMatches.contains(candidate.wordId) else { continue }
            }
            matches.append(candidate)
        }
        return exact.isEmpty ? matches : exact + matches
    }

    public func filtered(query: String = "", domain: String? = nil, topic: String? = nil, stage: Int? = nil, status: String? = nil) -> [VocabularyCandidate] {
        let q = WordNormalizer.normalize(query)
        return candidates.filter { c in
            if let domain, !domain.isEmpty, c.domain != domain { return false }
            if let topic, !topic.isEmpty, c.topic != topic { return false }
            if let stage, c.stage != stage { return false }
            if let status, !status.isEmpty, c.status != status { return false }
            if q.isEmpty { return true }
            if WordNormalizer.normalize(c.headword).contains(q) { return true }
            if WordNormalizer.normalize(c.gloss).contains(q) { return true }
            if WordNormalizer.normalize(c.topic).contains(q) { return true }
            if WordNormalizer.normalize(c.domain).contains(q) { return true }
            return WordNormalizer.normalize(c.candidateId).contains(q)
        }
    }
}

public enum VocabularyTaskType: String, CaseIterable, Equatable, Sendable {
    case recognition
    case listening
    case spelling
    case speaking
    case collocation

    public var ability: Ability {
        switch self {
        case .recognition: return .reading
        case .listening: return .listening
        case .spelling: return .spelling
        case .speaking: return .speaking
        case .collocation: return .writing
        }
    }

    public var displayName: String {
        switch self {
        case .recognition: return "看词识义"
        case .listening: return "听音识义"
        case .spelling: return "单词拼写"
        case .speaking: return "主动口语"
        case .collocation: return "场景搭配"
        }
    }

    public static func fromAbility(_ ability: String) -> VocabularyTaskType {
        switch ability {
        case Ability.listening.rawValue: return .listening
        case Ability.spelling.rawValue: return .spelling
        case Ability.speaking.rawValue: return .speaking
        case Ability.writing.rawValue: return .collocation
        default: return .recognition
        }
    }
}

public struct VocabularyTask: Identifiable, Equatable, Sendable {
    public var id: String
    public var kind: String
    public var wordId: String
    public var meaningId: String
    public var lemma: String
    public var pos: String
    public var cn: String
    public var phonetic: String
    public var audioId: String?
    public var topic: String
    public var domain: String
    public var reviewStatus: String
    public var taskType: VocabularyTaskType
    public var ability: Ability
    public var isNew: Bool
    public var isReview: Bool
    public var reviewTaskId: Int64?
    public var dueDay: String?
    public var intervalDays: Int
    public var reason: String
}

public struct VocabularyWordDetail: Equatable, Sendable {
    public var wordId: String
    public var lemma: String
    public var phonetic: String
    public var audioId: String?
    public var audioAvailable: Bool
    public var forms: [WordFormInfo]
    public var senses: [VocabularySense]
    public var collocations: [VocabularyCollocation]
    public var example: String
    public var translation: String
    public var reviewStatus: String
    public var topic: String
    public var domain: String
    public var sourcePackIds: [String]
    public var candidateId: String?
    public var rank: Int?
    public var availableInContent: Bool = false
    public var status: String = ""
}

public struct VocabularyMeaningDetail: Equatable, Sendable {
    public var wordId: String
    public var meaningId: String
    public var lemma: String
    public var pos: String
    public var cn: String
    public var enGloss: String
    public var phonetic: String
    public var audioId: String?
    public var audioAvailable: Bool
    public var collocations: [VocabularyCollocation]
    public var example: String
    public var translation: String
    public var reviewStatus: String
    public var topic: String
    public var domain: String
    public var sourcePackIds: [String]
    public var candidateId: String?
    public var rank: Int?
    public var isLegacy: Bool
    public var availableInContent: Bool = false
    public var status: String = ""
}

public struct VocabularyPlanPresetInfo: Identifiable, Equatable, Sendable {
    public var id: String
    public var title: String
    public var subtitle: String
    public var count: Int
}

public struct VocabularyPlanInfo: Equatable, Sendable {
    public var planId: String
    public var planVersion: String
    public var title: String
    public var totalItems: Int
    public var activeItems: Int
    public var pausedItems: Int
    public var completedItems: Int
}

public struct VocabularyPlanItemRow: Equatable, Sendable {
    public var planId: String
    public var planVersion: String
    public var meaningId: String
    public var wordId: String
    public var ordinal: Int
    public var state: String
}

public struct VocabularyPlanPreview: Equatable, Sendable {
    public var presetId: String
    public var title: String
    public var total: Int
    public var mastered: Int
    public var learning: Int
    public var newItems: Int
    public var senseCount: Int
    public var pendingCount: Int
    public var initialIndependent: Int = 0
    public var stable: Int = 0
    public var installedCount: Int = 0
    public var trainableCount: Int = 0
}

public struct VocabularySentencePattern: Identifiable, Equatable, Sendable {
    public var id: Int
    public var day: Int
    public var promptFrame: String
    public var followFrame: String
    public var collocations: [String]
    public var example: String
    public var exampleZh: String
}

public struct VocabularyCollocationSuggestion: Identifiable, Equatable, Sendable {
    public var id: String
    public var wordId: String
    public var meaningId: String
    public var word: String
    public var text: String
    public var cn: String
}

public struct VocabularyDailyOverview: Equatable, Sendable {
    public var planTitle: String
    public var planTotal: Int
    public var planMastered: Int
    public var planLearning: Int
    public var planNew: Int
    public var newTasks: [VocabularyTask]
    public var dueTasks: [VocabularyTask]
    public var unresolvedDueCount: Int
    public var upcomingCount: Int
    public var activeReviewCount: Int
    public var dailyNewLimit: Int
    public var newIntroducedToday: Int
    public var collocations: [VocabularyCollocationSuggestion]
    public var sentencePatterns: [VocabularySentencePattern]
    public var weekDay: Int
    public var weekDayTitle: String
    public var resumeTask: VocabularyTask?
    public var dueCount: Int { dueTasks.count }
    public var planInitialIndependent: Int = 0
    public var planStable: Int = 0
    public var autoReviewMinutesAvailable: Int = 0
    public var autoReviewRemainingMinutes: Int = 0
    public var deferredAutoReviewCount: Int = 0
}

public struct VocabularyAttemptStart: Equatable, Sendable {
    public var attemptId: String
    public var wordId: String
    public var meaningId: String
    public var lemma: String
    public var pos: String
    public var cn: String
    public var phonetic: String
    public var audioId: String?
    public var taskType: VocabularyTaskType
    public var ability: Ability
    public var isNew: Bool
    public var isReview: Bool
    public var reviewStatus: String
    public var topic: String
    public var domain: String
    public var options: [String]
    public var correctIndex: Int?
    public var prompt: String
    public var example: String
    public var translation: String
    public var collocations: [VocabularyCollocation]
    public var startedAt: Double
    public var isResumed: Bool = false
    public var selectedIndex: Int? = nil
    public var draftText: String = ""
    public var hintShown: Bool = false
    public var helpUsed: Bool = false
    public var audioPlayed: Bool = false
    public var planId: String? = nil
    public var materialFamily: String? = nil
    public var contentVersion: String = ""
    public var promptVersion: String = ""
    public var textExposed: Bool = false
}

public struct VocabularyAttemptOutcome: Equatable, Sendable {
    public var attemptId: String
    public var wordId: String
    public var meaningId: String
    public var lemma: String
    public var pos: String
    public var cn: String
    public var phonetic: String
    public var audioId: String?
    public var taskType: VocabularyTaskType
    public var ability: Ability
    public var classification: Classification
    public var correct: Bool?
    public var answer: String
    public var selfRating: String
    public var headline: String
    public var body: String
    public var example: String
    public var translation: String
    public var collocationText: String?
    public var collocationZh: String?
    public var reviewStatus: String
    public var nextDueDay: String?
    public var intervalDays: Int
    public var alreadyExisted: Bool
    public var expectedAnswer: String = ""
    public var materialFamily: String? = nil
    public var planId: String? = nil
}

public struct VocabularyActiveAttempt: Equatable, Sendable {
    public var attemptId: String
    public var wordId: String
    public var meaningId: String
    public var ability: String
    public var taskType: String
    public var isNew: Bool
    public var startedAt: Double
    public var localDay: String
    public var planId: String? = nil
    public var materialFamily: String? = nil
    public var options: [String] = []
    public var selectedIndex: Int? = nil
    public var draftText: String = ""
    public var hintShown: Bool = false
    public var helpUsed: Bool = false
    public var audioPlayed: Bool = false
    public var prompt: String = ""
    public var contentVersion: String = ""
    public var promptVersion: String = ""
    public var updatedAt: Double = 0
}

public struct VocabularyDiagnosisItem: Identifiable, Equatable, Sendable {
    public var id: String { candidateId }
    public var candidateId: String
    public var wordId: String
    public var meaningId: String
    public var lemma: String
    public var cn: String
    public var domain: String
    public var topic: String
    public var audioId: String?
    public var listeningOptions: [String]
    public var listeningCorrectIndex: Int?
    public var readingOptions: [String]
    public var readingCorrectIndex: Int?
}

public struct VocabularyDiagnosisSession: Equatable, Sendable {
    public var sessionId: String
    public var startedAt: Double
    public var deadlineSeconds: Int
    public var items: [VocabularyDiagnosisItem]
}

public struct VocabularyDiagnosisResult: Codable, Equatable, Sendable {
    public var id: Int64?
    public var takenAt: Double
    public var localDay: String
    public var totalItems: Int
    public var testedItems: Int
    public var listeningUnderstood: Int
    public var readingUnderstood: Int
    public var speakingTested: Int
    public var untestedItems: Int
    public var weakListening: [String]
    public var weakReading: [String]
    public var advice: String
    public var details: [String: String]
    public var listeningTested: Int? = nil
    public var readingTested: Int? = nil
    public var effectiveListeningTested: Int { listeningTested ?? testedItems }
    public var effectiveReadingTested: Int { readingTested ?? testedItems }
}

public struct VocabularyGrowthEvidence: Identifiable, Equatable, Sendable {
    public var id: String { attemptId }
    public var attemptId: String
    public var wordId: String
    public var meaningId: String
    public var lemma: String
    public var cn: String
    public var ability: Ability
    public var taskType: VocabularyTaskType
    public var classification: Classification
    public var day: String
    public var selfAssessed: Bool
}

public struct VocabularyGrowthRow: Identifiable, Equatable, Sendable {
    public var id: String
    public var label: String
    public var abilities: [Ability]
    public var independent: Int
    public var assisted: Int
    public var retry: Int
    public var notEvaluated: Int
    public var selfAssessed: Int
    public var evidences: [VocabularyGrowthEvidence]
    public var initialIndependent: Int = 0
    public var stable: Int = 0
    public var valid: Int { independent + assisted + retry }
    public var showsRate: Bool { valid >= 5 }
    public var rateText: String? { showsRate ? "\(independent)/\(valid)" : nil }
}

public struct VocabularyGrowthReport: Equatable, Sendable {
    public var fromDay: String
    public var toDay: String
    public var rows: [VocabularyGrowthRow]
    public var totalValid: Int
    public var totalNotEvaluated: Int
    public var totalCandidates: Int
    public var glossCandidates: Int
    public var resolvedCandidates: Int
    public var trainableCandidates: Int
    public var masteredMeanings: Int
    public var learningMeanings: Int
    public var dueToday: Int
    public var activeReviews: Int
}

public struct VocabularyFavoriteRow: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var meaningId: String
    public var title: String
    public var subtitle: String
    public var sourceLesson: String?
    public var createdAt: Double
}

public struct VocabularyNoteRow: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var meaningId: String
    public var body: String
    public var updatedAt: Double
}

/// v1.2.0 单词学习核心服务：候选目录、学习计划、义项级作答与调度、摸底、成长统计、收藏与笔记。
/// 候选清单 5,000 条保存在只读资源里；个人数据只写入 english_user.db。
public final class VocabularyService {
    public let userDB: UserDatabase
    public let catalog: VocabularyCatalog

    public static let targetKind = "word_meaning"
    private static let difficulty = "basic"

    public init(userDB: UserDatabase, catalog: VocabularyCatalog) {
        self.userDB = userDB
        self.catalog = catalog
    }

    private func str(_ row: Row, _ col: String) -> String { let v: String? = row[col]; return v ?? "" }
    private func optStr(_ row: Row, _ col: String) -> String? { let v: String? = row[col]; return v }
    private func int(_ row: Row, _ col: String) -> Int { let v: Int? = row[col]; return v ?? 0 }
    private func optInt(_ row: Row, _ col: String) -> Int? { row[col] as Int? }

    // MARK: - Detail resolution

    public func correctedEntry(_ entry: WordEntry) -> WordEntry {
        var copy = entry
        var touched = false
        copy.meanings = entry.meanings.map { meaning in
            var m = meaning
            if let fix = VocabularyCatalog.posFixes[m.id] {
                m.pos = fix
                touched = true
            }
            if let candidate = catalog.candidate(byMeaningId: m.id) {
                m.reviewStatus = candidate.reviewStatus
                touched = true
            }
            return m
        }
        if let candidate = catalog.candidate(byWordId: entry.id), !candidate.isLegacy {
            copy.reviewStatus = candidate.reviewStatus
            touched = true
        }
        if touched { return copy }
        return entry
    }

    /// 候选清单的义项通常不含词性/英文释义；展示与任务统一合并内容库字段。
    public func mergedSense(candidate: VocabularyCandidate, sense: VocabularySense, entry: WordEntry?) -> VocabularySense {
        var merged = sense
        if let m = entry?.meanings.first(where: { $0.id == sense.meaningId }) {
            if merged.pos.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { merged.pos = m.pos }
            if merged.enGloss.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { merged.enGloss = m.enGloss }
            if merged.cn.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { merged.cn = m.cn }
        }
        return merged
    }

    public func mergedSenses(candidate: VocabularyCandidate, entry: WordEntry?) -> [VocabularySense] {
        candidate.senses.map { mergedSense(candidate: candidate, sense: $0, entry: entry) }
    }

    private func preferredExample(candidate: VocabularyCandidate, entry: WordEntry?) -> (en: String, zh: String) {
        if !candidate.example.isEmpty || !candidate.translation.isEmpty { return (candidate.example, candidate.translation) }
        if let first = entry?.examples.first { return (first.en, first.zh) }
        return ("", "")
    }

    public func wordDetail(wordId: String, catalog content: ContentCatalog) -> VocabularyWordDetail? {
        let candidate = self.catalog.candidate(byWordId: wordId)
        let entry = content.wordEntry(id: wordId)
        guard candidate != nil || entry != nil else { return nil }
        let senses = candidate.map { mergedSenses(candidate: $0, entry: entry) } ?? []
        let audioId = entry?.audioId
        let audioAvailable = audioId.flatMap { content.mediaFileURL(id: $0) != nil } ?? false
        let example = candidate.map { preferredExample(candidate: $0, entry: entry) } ?? (entry?.examples.first.map { ($0.en, $0.zh) } ?? ("", ""))
        return VocabularyWordDetail(
            wordId: wordId, lemma: candidate?.headword ?? entry?.lemma ?? wordId,
            phonetic: entry?.ipaUs ?? "", audioId: audioId, audioAvailable: audioAvailable,
            forms: entry?.forms ?? [], senses: senses,
            collocations: candidate?.collocations ?? [],
            example: example.0, translation: example.1,
            reviewStatus: candidate?.reviewStatus ?? entry?.reviewStatus ?? "published",
            topic: candidate?.topic ?? "", domain: candidate?.domain ?? "",
            sourcePackIds: entry?.sourcePackIds ?? (candidate?.sourcePack.isEmpty == false ? [candidate!.sourcePack] : []),
            candidateId: candidate?.candidateId, rank: candidate?.rank,
            availableInContent: entry != nil, status: candidate?.status ?? ""
        )
    }

    public func meaningDetail(meaningId: String, catalog content: ContentCatalog) -> VocabularyMeaningDetail? {
        if let info = self.catalog.meaningInfo(meaningId: meaningId) {
            let candidate = info.candidate
            let entry = content.wordEntry(id: candidate.wordId)
            let sense = mergedSense(candidate: candidate, sense: info.sense, entry: entry)
            let audioId = entry?.audioId
            let audioAvailable = audioId.flatMap { content.mediaFileURL(id: $0) != nil } ?? false
            let example = preferredExample(candidate: candidate, entry: entry)
            return VocabularyMeaningDetail(
                wordId: candidate.wordId, meaningId: sense.meaningId, lemma: candidate.headword,
                pos: sense.pos, cn: sense.cn, enGloss: sense.enGloss,
                phonetic: entry?.ipaUs ?? "", audioId: audioId, audioAvailable: audioAvailable,
                collocations: candidate.collocations, example: example.en, translation: example.zh,
                reviewStatus: candidate.reviewStatus, topic: candidate.topic, domain: candidate.domain,
                sourcePackIds: entry?.sourcePackIds ?? (candidate.sourcePack.isEmpty ? [] : [candidate.sourcePack]),
                candidateId: candidate.candidateId, rank: candidate.rank, isLegacy: candidate.isLegacy,
                availableInContent: entry != nil, status: candidate.status
            )
        }
        // 兼容既有词包中未进入候选清单的义项（例如自定义词不在此列）
        for entry in content.allWordEntries() where entry.meanings.contains(where: { $0.id == meaningId }) {
            guard let meaning = entry.meanings.first(where: { $0.id == meaningId }) else { continue }
            let audioId = entry.audioId
            let audioAvailable = audioId.flatMap { content.mediaFileURL(id: $0) != nil } ?? false
            return VocabularyMeaningDetail(
                wordId: entry.id, meaningId: meaningId, lemma: entry.lemma, pos: meaning.pos, cn: meaning.cn,
                enGloss: meaning.enGloss, phonetic: entry.ipaUs, audioId: audioId, audioAvailable: audioAvailable,
                collocations: [], example: entry.examples.first?.en ?? "", translation: entry.examples.first?.zh ?? "",
                reviewStatus: meaning.reviewStatus ?? entry.reviewStatus ?? "published", topic: "", domain: "",
                sourcePackIds: entry.sourcePackIds, candidateId: nil, rank: nil, isLegacy: true,
                availableInContent: true, status: ""
            )
        }
        return nil
    }

    public func searchCandidates(
        query: String = "", domain: String? = nil, topic: String? = nil, stage: Int? = nil,
        status: String? = nil, exactHeadwordFirst: Bool = false, catalog content: ContentCatalog
    ) -> [VocabularyCandidate] {
        let normalized = WordNormalizer.normalize(query)
        let installedMatches = normalized.isEmpty ? [] : Set(content.lookup(query).entries.map(\.id))
        return catalog.matchingCandidates(
            query: normalized, domain: domain, topic: topic, stage: stage, status: status,
            installedMatches: installedMatches, exactHeadwordFirst: exactHeadwordFirst
        )
    }

    // MARK: - Plans

    public static let sentencePatterns: [VocabularySentencePattern] = [
        VocabularySentencePattern(id: 1, day: 1, promptFrame: "Could you ___?", followFrame: "Do you mean ___?", collocations: ["repeat the last part", "speak more slowly", "say that again"], example: "Could you speak more slowly? Do you mean the last two files?", exampleZh: "你能说慢一点吗？你是指最后两个文件吗？"),
        VocabularySentencePattern(id: 2, day: 2, promptFrame: "Should I include ___?", followFrame: "Do you need it by ___?", collocations: ["confirm the scope", "include the chart", "meet the deadline"], example: "Should I include the chart? Do you need it by Friday?", exampleZh: "我要把图表也包含进去吗？你周五前需要吗？"),
        VocabularySentencePattern(id: 3, day: 3, promptFrame: "I'm still working on ___.", followFrame: "I'll give you an update by ___.", collocations: ["make progress", "be ready", "give an update"], example: "I'm still working on the report. I'll give you an update by four.", exampleZh: "我还在处理报告，最晚四点同步进展。"),
        VocabularySentencePattern(id: 4, day: 4, promptFrame: "When did ___ start?", followFrame: "Does it only happen on ___?", collocations: ["reproduce the issue", "affect users", "get an error"], example: "When did the issue start? Does it only happen on one server?", exampleZh: "这个问题什么时候开始的？只在某一台服务器上发生吗？"),
        VocabularySentencePattern(id: 5, day: 5, promptFrame: "Could you try ___?", followFrame: "We'll monitor it for ___.", collocations: ["check the logs", "restart the service", "monitor the system"], example: "Could you try restarting the service? We'll monitor it for ten minutes.", exampleZh: "你能试着重启一下服务吗？我们会观察十分钟。"),
        VocabularySentencePattern(id: 6, day: 6, promptFrame: "Did you receive ___?", followFrame: "I'll send it after ___.", collocations: ["share a file", "send a link", "reply to a message"], example: "Did you receive the file? I'll send the link after lunch.", exampleZh: "你收到文件了吗？午饭后我会把链接发过去。"),
        VocabularySentencePattern(id: 7, day: 7, promptFrame: "I'll send ___ by ___ and ___ tomorrow.", followFrame: "The main point is ___.", collocations: ["transfer the practice", "change the object", "change the time"], example: "Please send the order list by three. You can send the chart tomorrow.", exampleZh: "请在三点前发订单清单，图表可以明天发。")
    ]

    public func presets() -> [VocabularyPlanPresetInfo] {
        guard !catalog.isEmpty else { return [] }
        let total = catalog.candidates.count
        var result: [VocabularyPlanPresetInfo] = [
            VocabularyPlanPresetInfo(id: "week1", title: "首周 60 词", subtitle: "请求重说、对齐需求、汇报进度、描述故障、排查恢复、消息交接", count: min(60, total)),
            VocabularyPlanPresetInfo(id: "core500", title: "首批 500 词", subtitle: "208 个课包旧词 + 292 个新增词（目录与资源分别就绪）", count: min(500, total))
        ]
        if total > 500 {
            let cumulative: [(String, String, Int)] = [
                ("core1000", "累计 1,000 词", 1000),
                ("core2000", "累计 2,000 词", 2000),
                ("core3000", "累计 3,000 词", 3000),
                ("core5000", "累计 5,000 词", 5000)
            ]
            for (id, title, limit) in cumulative where total >= limit {
                result.append(VocabularyPlanPresetInfo(id: id, title: title, subtitle: "按排名累计前 \(limit) 词；新词按当前已安装资源就绪状态选择", count: limit))
            }
            let newItems = catalog.candidates.filter { $0.rank > 500 }
            if !newItems.isEmpty {
                result.append(VocabularyPlanPresetInfo(id: "new4500", title: "V0501 起新增 4,500 词", subtitle: "仅 V0501–V5000 增量词汇，可单独安排新词学习", count: newItems.count))
            }
        }
        for domain in catalog.domains {
            let count = catalog.candidates.filter { $0.domain == domain }.count
            if domain != "电商业务" || count > 0 {
                result.append(VocabularyPlanPresetInfo(id: "domain:\(domain)", title: domain, subtitle: "全部 \(total) 词中的\(domain)领域", count: count))
            }
        }
        return result.filter { $0.count > 0 }
    }

    public func presetCandidates(id: String) -> [VocabularyCandidate] {
        switch id {
        case "week1":
            return Array(catalog.candidates.prefix(60))
        case "core500":
            return Array(catalog.candidates.prefix(500))
        case "core1000":
            return Array(catalog.candidates.prefix(1000))
        case "core2000":
            return Array(catalog.candidates.prefix(2000))
        case "core3000":
            return Array(catalog.candidates.prefix(3000))
        case "core5000":
            return Array(catalog.candidates.prefix(5000))
        case "new4500", "plus4500":
            return catalog.candidates.filter { $0.rank > 500 }
        default:
            if id.hasPrefix("domain:") {
                let domain = String(id.dropFirst("domain:".count))
                return catalog.candidates.filter { $0.domain == domain }
            }
            return []
        }
    }

    public func planPreview(presetId: String, catalog content: ContentCatalog? = nil, now: Date = Date()) -> VocabularyPlanPreview? {
        let items = presetCandidates(id: presetId)
        guard !items.isEmpty else { return nil }
        let title = presets().first(where: { $0.id == presetId })?.title ?? presetId
        let mastered = masteredMeaningIDs()
        let learning = learningMeaningIDs()
        let levels = masteryMeaningLevels()
        var masteredCount = 0
        var learningCount = 0
        var newCount = 0
        var initialCount = 0
        var stableCount = 0
        var installedCount = 0
        var trainableCount = 0
        for c in items {
            let mid = c.primaryMeaningId
            if mastered.contains(mid) { masteredCount += 1 }
            else if learning.contains(mid) { learningCount += 1 }
            else { newCount += 1 }
            if levels.initial.contains(mid) { initialCount += 1 }
            if levels.stable.contains(mid) { stableCount += 1 }
            if let content, let entry = content.wordEntry(id: c.wordId) {
                installedCount += 1
                if let audioId = entry.audioId, content.mediaFileURL(id: audioId) != nil { trainableCount += 1 }
            }
        }
        let pending = items.filter { !$0.hasGloss }.count
        return VocabularyPlanPreview(presetId: presetId, title: title, total: items.count, mastered: masteredCount, learning: learningCount, newItems: newCount, senseCount: items.reduce(0) { $0 + max($1.senses.count, 1) }, pendingCount: pending, initialIndependent: initialCount, stable: stableCount, installedCount: installedCount, trainableCount: trainableCount)
    }

    /// 初次独立与稳定通过分列：初次独立不计入稳定掌握。
    private func masteryMeaningLevels() -> (initial: Set<String>, stable: Set<String>) {
        var initial = Set<String>()
        var stable = Set<String>()
        let rows: [Row] = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT DISTINCT target_id, level FROM knowledge_mastery WHERE target_kind = 'word_meaning'")
        }) ?? []
        for row in rows {
            let id = str(row, "target_id")
            switch str(row, "level") {
            case MasteryLevel.initialIndependent.rawValue: initial.insert(id)
            case MasteryLevel.independent.rawValue: stable.insert(id)
            default: break
            }
        }
        return (initial, stable)
    }

    @discardableResult
    public func activatePlan(presetId: String, now: Date = Date()) -> VocabularyPlanInfo? {
        let items = presetCandidates(id: presetId)
        guard !items.isEmpty else { return nil }
        let title = presets().first(where: { $0.id == presetId })?.title ?? presetId
        let version = "v1"
        do {
            try userDB.queue.write { db in
                try db.execute(sql: "DELETE FROM vocabulary_plan_item WHERE plan_id = ? AND plan_version = ?", arguments: [presetId, version])
                for (idx, c) in items.enumerated() {
                    try db.execute(sql: "INSERT INTO vocabulary_plan_item(plan_id, plan_version, meaning_id, word_id, ordinal, state) VALUES (?,?,?,?,?, 'active')", arguments: [presetId, version, c.primaryMeaningId, c.wordId, idx + 1])
                }
            }
        } catch {
            return nil
        }
        userDB.setPreference("vocab_plan_id", presetId)
        userDB.setPreference("vocab_plan_version", version)
        userDB.setPreference("vocab_plan_title", title)
        return currentPlanInfo()
    }

    public func ensureDefaultPlan() -> VocabularyPlanInfo? {
        if let current = currentPlanInfo() { return current }
        return activatePlan(presetId: "week1")
    }

    public func currentPlanInfo() -> VocabularyPlanInfo? {
        guard let id = userDB.preference("vocab_plan_id"), let version = userDB.preference("vocab_plan_version") else { return nil }
        let title = userDB.preference("vocab_plan_title") ?? id
        let rows = planItems(planId: id, planVersion: version)
        guard !rows.isEmpty else { return nil }
        return VocabularyPlanInfo(
            planId: id, planVersion: version, title: title, totalItems: rows.count,
            activeItems: rows.filter { $0.state == "active" }.count,
            pausedItems: rows.filter { $0.state == "paused" }.count,
            completedItems: rows.filter { $0.state == "completed" }.count
        )
    }

    public func planItems(planId: String, planVersion: String) -> [VocabularyPlanItemRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM vocabulary_plan_item WHERE plan_id = ? AND plan_version = ? ORDER BY ordinal", arguments: [planId, planVersion]).map { row in
                VocabularyPlanItemRow(planId: self.str(row, "plan_id"), planVersion: self.str(row, "plan_version"), meaningId: self.str(row, "meaning_id"), wordId: self.str(row, "word_id"), ordinal: self.int(row, "ordinal"), state: self.str(row, "state"))
            }
        }) ?? []
    }

    private func masteredMeaningIDs() -> Set<String> {
        Set((try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT DISTINCT target_id FROM knowledge_mastery WHERE target_kind = 'word_meaning' AND level IN ('initial_independent','independent')")
        }) ?? [])
    }

    private func learningMeaningIDs() -> Set<String> {
        var ids = Set((try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT DISTINCT target_id FROM knowledge_mastery WHERE target_kind = 'word_meaning'")
        }) ?? [])
        let attempted = (try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT DISTINCT meaning_id FROM vocabulary_attempt WHERE submitted_at IS NOT NULL")
        }) ?? []
        ids.formUnion(attempted)
        return ids
    }

    public func dailyNewLimit() -> Int {
        let value = userDB.intPreference("vocab_daily_new", default: 10)
        return max(1, min(20, value))
    }

    // MARK: - Overview & tasks

    private func rowsToAttempts(limit: Int = 30) -> [Row] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM vocabulary_attempt WHERE submitted_at IS NOT NULL ORDER BY submitted_at DESC LIMIT ?", arguments: [limit])
        }) ?? []
    }

    public func activeMeaningReviewTasks() -> [ReviewTaskRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM review_task WHERE target_kind = 'word_meaning' AND state = 'active' ORDER BY due_day, id").map { row in
                ReviewTaskRow(
                    id: row["id"] ?? 0, targetKind: self.str(row, "target_kind"), targetId: self.str(row, "target_id"), ability: self.str(row, "ability"), difficulty: self.str(row, "difficulty"),
                    dueDay: self.str(row, "due_day"), intervalDays: self.int(row, "interval_days"), state: ReviewState(rawValue: self.str(row, "state")) ?? .active,
                    origin: ReviewOrigin(rawValue: self.str(row, "origin")) ?? .auto, reason: self.str(row, "reason"), knowledgePointId: self.optStr(row, "knowledge_point_id"),
                    lessonId: self.optStr(row, "lesson_id"), questionHint: self.optStr(row, "question_hint"), sourceAttemptId: self.optStr(row, "source_attempt_id")
                )
            }
        }) ?? []
    }

    public func loadActiveAttempt() -> VocabularyActiveAttempt? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE submitted_at IS NULL ORDER BY updated_at DESC, started_at DESC LIMIT 1") else { return nil }
            return self.activeAttempt(from: row)
        }
    }

    public func activeAttempt(attemptId: String) -> VocabularyActiveAttempt? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE attempt_id = ?", arguments: [attemptId]) else { return nil }
            return self.activeAttempt(from: row)
        }
    }

    private func activeAttempt(from row: Row) -> VocabularyActiveAttempt {
        let started: Double = optDouble(row, "started_at") ?? 0
        let updated: Double = optDouble(row, "updated_at") ?? 0
        return VocabularyActiveAttempt(
            attemptId: str(row, "attempt_id"), wordId: str(row, "word_id"), meaningId: str(row, "meaning_id"),
            ability: str(row, "ability"), taskType: str(row, "task_type"), isNew: int(row, "is_new") != 0,
            startedAt: started, localDay: str(row, "local_day"),
            planId: optStr(row, "plan_id"), materialFamily: optStr(row, "material_family"),
            options: JSONCoding.decode([String].self, fromString: str(row, "options_json")) ?? [],
            selectedIndex: optInt(row, "selected_index"), draftText: str(row, "draft_text"),
            hintShown: int(row, "hint_shown") != 0 || !str(row, "help_json").isEmpty && str(row, "help_json") != "[]",
            helpUsed: !str(row, "help_json").isEmpty && str(row, "help_json") != "[]",
            audioPlayed: int(row, "audio_played") != 0, prompt: str(row, "prompt"),
            contentVersion: str(row, "content_version"), promptVersion: str(row, "prompt_version"), updatedAt: updated
        )
    }

    private func optDouble(_ row: Row, _ col: String) -> Double? { row[col] as Double? }

    public func makeTask(candidate: VocabularyCandidate, sense: VocabularySense, taskType: VocabularyTaskType, kind: String, catalog content: ContentCatalog, isNew: Bool, reviewTaskId: Int64?, dueDay: String?, intervalDays: Int, reason: String) -> VocabularyTask {
        let entry = content.wordEntry(id: candidate.wordId)
        let merged = mergedSense(candidate: candidate, sense: sense, entry: entry)
        let audioId = entry?.audioId.flatMap { content.mediaFileURL(id: $0) != nil ? $0 : nil }
        let id: String
        if let reviewTaskId { id = "review:\(reviewTaskId):\(merged.meaningId):\(taskType.rawValue)" }
        else if kind == "continue" { id = "continue:\(merged.meaningId):\(taskType.rawValue)" }
        else { id = "\(kind):\(merged.meaningId):\(taskType.rawValue)" }
        return VocabularyTask(
            id: id, kind: kind, wordId: candidate.wordId, meaningId: merged.meaningId, lemma: candidate.headword, pos: merged.pos,
            cn: merged.cn, phonetic: entry?.ipaUs ?? "", audioId: audioId, topic: candidate.topic, domain: candidate.domain,
            reviewStatus: candidate.reviewStatus, taskType: taskType, ability: taskType.ability, isNew: isNew,
            isReview: reviewTaskId != nil || kind == "review", reviewTaskId: reviewTaskId, dueDay: dueDay,
            intervalDays: intervalDays, reason: reason
        )
    }

    public func overview(catalog content: ContentCatalog, now: Date = Date()) -> VocabularyDailyOverview {
        let today = DayClock.dayKey(for: now)
        let planInfo = currentPlanInfo()
        let planItems = planInfo.map { planItems(planId: $0.planId, planVersion: $0.planVersion).filter { $0.state == "active" } } ?? []
        let planCandidates: [VocabularyCandidate] = planItems.compactMap { item in
            guard let candidate = catalog.candidate(byMeaningId: item.meaningId) else { return nil }
            return candidate
        }
        let limit = dailyNewLimit()
        let newIntroducedToday = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(DISTINCT meaning_id) FROM vocabulary_attempt WHERE local_day = ? AND is_new = 1 AND submitted_at IS NOT NULL", arguments: [today]) ?? 0
        }) ?? 0
        let introducedTotal = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(DISTINCT meaning_id) FROM vocabulary_attempt WHERE is_new = 1 AND submitted_at IS NOT NULL") ?? 0
        }) ?? 0
        let learningIDs = learningMeaningIDs()
        let masteredIDs = masteredMeaningIDs()
        let tasks = activeMeaningReviewTasks()
        let activeTaskMeaningIDs = Set(tasks.map { $0.targetId })
        let allowance = max(0, limit - newIntroducedToday)
        let requiresInstalled = planInfo.map { $0.planId != "week1" } ?? false
        var newTasks: [VocabularyTask] = []
        for candidate in planCandidates {
            if newTasks.count >= allowance { break }
            if requiresInstalled && content.wordEntry(id: candidate.wordId) == nil { continue }
            guard let rawSense = candidate.senses.first(where: { $0.meaningId == candidate.primaryMeaningId }) ?? candidate.senses.first else { continue }
            let mid = rawSense.meaningId
            if learningIDs.contains(mid) || activeTaskMeaningIDs.contains(mid) || masteredIDs.contains(mid) { continue }
            newTasks.append(makeTask(candidate: candidate, sense: rawSense, taskType: .recognition, kind: "learn", catalog: content, isNew: true, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "新词：先看词回忆释义，再完成一道辨认题"))
        }
        var dueTasks: [VocabularyTask] = []
        var unresolved = 0
        var upcoming = 0
        let reviewBudget = LearningService(userDB: userDB).dailyReviewBudget(now: now)
        let autoAllowance = reviewBudget.availableForAutoReviewMinutes
        let maxAutoDue = autoAllowance / 3
        var autoDueUsed = 0
        var deferredAuto = 0
        for task in tasks {
            guard let info = catalog.meaningInfo(meaningId: task.targetId) else {
                if task.dueDay <= today { unresolved += 1 } else { upcoming += 1 }
                continue
            }
            if task.dueDay <= today {
                if task.origin == .auto {
                    if autoDueUsed >= maxAutoDue {
                        deferredAuto += 1
                        continue
                    }
                    autoDueUsed += 1
                }
                let type = VocabularyTaskType.fromAbility(task.ability)
                let built = makeTask(candidate: info.candidate, sense: info.sense, taskType: type, kind: "review", catalog: content, isNew: false, reviewTaskId: task.id, dueDay: task.dueDay, intervalDays: task.intervalDays, reason: task.reason.isEmpty ? "到期复查" : task.reason)
                dueTasks.append(built)
            } else {
                upcoming += 1
            }
        }
        var collocations: [VocabularyCollocationSuggestion] = []
        for candidate in planCandidates {
            for (idx, item) in candidate.collocations.enumerated() {
                collocations.append(VocabularyCollocationSuggestion(id: "\(candidate.candidateId).\(idx)", wordId: candidate.wordId, meaningId: candidate.primaryMeaningId, word: candidate.headword, text: item.text, cn: item.cn))
                if collocations.count >= 3 { break }
            }
            if collocations.count >= 3 { break }
        }
        let weekDay = min(7, introducedTotal / 10 + 1)
        let pattern = Self.sentencePatterns.first(where: { $0.day == weekDay }) ?? Self.sentencePatterns[0]
        let weekTitle: String
        switch weekDay {
        case 7: weekTitle = "第 7 天 · 迁移复测"
        default: weekTitle = "第 \(weekDay) 天 · 新词学习"
        }
        var resume: VocabularyTask?
        let activeRow = try? userDB.queue.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE submitted_at IS NULL AND (plan_id IS NULL OR plan_id <> 'week1') ORDER BY updated_at DESC, started_at DESC LIMIT 1")
        }
        if let activeRow, let info = catalog.meaningInfo(meaningId: str(activeRow, "meaning_id")) {
            let type = VocabularyTaskType(rawValue: str(activeRow, "task_type")) ?? .recognition
            let activeTask = tasks.first { $0.targetId == info.sense.meaningId && $0.ability == type.ability.rawValue }
            resume = makeTask(candidate: info.candidate, sense: info.sense, taskType: type, kind: "continue", catalog: content, isNew: int(activeRow, "is_new") != 0, reviewTaskId: activeTask?.id, dueDay: activeTask?.dueDay, intervalDays: activeTask?.intervalDays ?? 0, reason: "上次停在这一题，已保留本次作答进度")
            resume?.id = "continue:\(str(activeRow, "attempt_id"))"
        }
        let levels = masteryMeaningLevels()
        let masteredInPlan = planCandidates.filter { masteredIDs.contains($0.primaryMeaningId) }.count
        let learningInPlan = planCandidates.filter { learningIDs.contains($0.primaryMeaningId) && !masteredIDs.contains($0.primaryMeaningId) }.count
        let initialInPlan = planCandidates.filter { levels.initial.contains($0.primaryMeaningId) }.count
        let stableInPlan = planCandidates.filter { levels.stable.contains($0.primaryMeaningId) }.count
        return VocabularyDailyOverview(
            planTitle: planInfo?.title ?? "尚未选择清单",
            planTotal: planCandidates.count, planMastered: masteredInPlan, planLearning: learningInPlan,
            planNew: max(0, planCandidates.count - masteredInPlan - learningInPlan),
            newTasks: newTasks, dueTasks: dueTasks, unresolvedDueCount: unresolved, upcomingCount: upcoming,
            activeReviewCount: dueTasks.count + upcoming + unresolved, dailyNewLimit: limit, newIntroducedToday: newIntroducedToday,
            collocations: collocations, sentencePatterns: [pattern], weekDay: weekDay, weekDayTitle: weekTitle, resumeTask: resume,
            planInitialIndependent: initialInPlan, planStable: stableInPlan,
            autoReviewMinutesAvailable: autoAllowance, autoReviewRemainingMinutes: reviewBudget.autoReviewRemainingMinutes,
            deferredAutoReviewCount: deferredAuto
        )
    }

    // MARK: - Options

    private func meaningPool() -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for c in catalog.candidates {
            for sense in c.senses {
                let cn = sense.cn.trimmingCharacters(in: .whitespacesAndNewlines)
                if !cn.isEmpty, seen.insert(cn).inserted { result.append(cn) }
            }
        }
        return result
    }

    private func collocationPool() -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for c in catalog.candidates {
            for item in c.collocations {
                let text = item.text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !text.isEmpty, seen.insert(text).inserted { result.append(text) }
            }
        }
        return result
    }

    private func shuffleOptions(correct: String, pool: [String], seed: String, count: Int = 4) -> (options: [String], correctIndex: Int) {
        let candidates = pool.filter { $0 != correct }.map { text in
            (text, Hashing.sha256Hex(Data("\(seed):distractor:\(text)".utf8)))
        }.sorted { $0.1 < $1.1 }
        let raw = [correct] + candidates.prefix(max(0, count - 1)).map { $0.0 }
        let order = ChoiceOrder.indices(count: raw.count, attemptID: seed)
        let options = order.map { raw[$0] }
        let correctIndex = order.firstIndex(of: 0) ?? 0
        return (options, correctIndex)
    }

    private func collocationChoice(candidate: VocabularyCandidate, attemptId: String) -> (collocation: VocabularyCollocation, options: [String], correctIndex: Int) {
        let collocations = candidate.collocations
        let hash = Hashing.sha256Hex(Data(attemptId.utf8))
        let prefix = String(hash.prefix(8))
        let idx = Int(prefix, radix: 16) ?? 0
        let chosen = collocations[idx % max(1, collocations.count)]
        let generated = shuffleOptions(correct: chosen.text, pool: collocationPool(), seed: attemptId, count: 4)
        return (chosen, generated.options, generated.correctIndex)
    }

    // MARK: - Attempts

    private struct VocabularyReceipt: Codable {
        var classification: String
        var correct: Bool?
        var answer: String
        var selfRating: String
        var nextDueDay: String?
        var intervalDays: Int
    }

    private func openDraftKey(planId: String?, materialFamily: String?, meaningId: String, taskType: VocabularyTaskType) -> String {
        "\(planId ?? "")|\(materialFamily ?? "")|\(meaningId)|\(taskType.rawValue)"
    }

    private func defaultPrompt(taskType: VocabularyTaskType, candidate: VocabularyCandidate, attemptId: String, collocation: VocabularyCollocation? = nil) -> String {
        switch taskType {
        case .recognition: return "选出正确的中文释义"
        case .listening: return "听发音，选出正确的中文释义"
        case .spelling: return "根据中文释义拼出英文单词"
        case .speaking: return "看中文，用英语说出这个词"
        case .collocation:
            let chosen = collocation ?? collocationChoice(candidate: candidate, attemptId: attemptId).collocation
            return "「\(chosen.cn)」的英文搭配是？"
        }
    }

    private func startFromStored(_ row: Row, candidate: VocabularyCandidate, sense: VocabularySense, audioId: String?, phonetic: String, isResumed: Bool) -> VocabularyAttemptStart {
        let taskType = VocabularyTaskType(rawValue: str(row, "task_type")) ?? .recognition
        let ability = Ability(rawValue: str(row, "ability")) ?? taskType.ability
        let options = JSONCoding.decode([String].self, fromString: str(row, "options_json")) ?? []
        let helpJSON = str(row, "help_json")
        let hasHelp = !helpJSON.isEmpty && helpJSON != "[]"
        let storedPrompt = str(row, "prompt")
        let prompt = storedPrompt.isEmpty ? defaultPrompt(taskType: taskType, candidate: candidate, attemptId: str(row, "attempt_id")) : storedPrompt
        let textExposed = helpJSON.contains("\"text_revealed\"")
        return VocabularyAttemptStart(
            attemptId: str(row, "attempt_id"), wordId: candidate.wordId, meaningId: sense.meaningId,
            lemma: candidate.headword, pos: sense.pos, cn: sense.cn, phonetic: phonetic, audioId: audioId,
            taskType: taskType, ability: ability, isNew: int(row, "is_new") != 0,
            isReview: str(row, "session_kind") == "review", reviewStatus: candidate.reviewStatus,
            topic: candidate.topic, domain: candidate.domain, options: options,
            correctIndex: optInt(row, "correct_index"), prompt: prompt,
            example: candidate.example, translation: candidate.translation, collocations: candidate.collocations,
            startedAt: optDouble(row, "started_at") ?? 0, isResumed: isResumed,
            selectedIndex: optInt(row, "selected_index"), draftText: str(row, "draft_text"),
            hintShown: int(row, "hint_shown") != 0 || hasHelp, helpUsed: int(row, "help_used") != 0 || hasHelp,
            audioPlayed: int(row, "audio_played") != 0, planId: optStr(row, "plan_id"),
            materialFamily: optStr(row, "material_family"), contentVersion: str(row, "content_version"),
            promptVersion: str(row, "prompt_version"), textExposed: textExposed
        )
    }

    public func startAttempt(task: VocabularyTask, catalog content: ContentCatalog, now: Date = Date()) throws -> VocabularyAttemptStart {
        try startAttempt(task: task, catalog: content, now: now, planId: nil, materialFamily: nil, promptVersion: "p1", contentVersion: nil, customCorrectAnswer: nil, customWrongAnswers: [], customPrompt: nil, customScenario: nil)
    }

    /// 开始或恢复一次词汇作答：同一 plan/材料族/义项/能力 的未提交草稿恢复原 attemptId、选项、输入与提示。
    public func startAttempt(task: VocabularyTask, catalog content: ContentCatalog, now: Date = Date(), planId: String?, materialFamily: String?, promptVersion: String = "p1", contentVersion: String? = nil, customCorrectAnswer: String? = nil, customWrongAnswers: [String] = [], customPrompt: String? = nil, customScenario: String? = nil, audioIdOverride: String? = nil, forceExposure: Bool = false) throws -> VocabularyAttemptStart {
        guard let info = self.catalog.meaningInfo(meaningId: task.meaningId) else { throw VocabularyError.meaningNotFound(task.meaningId) }
        let candidate = info.candidate
        let entry = content.wordEntry(id: candidate.wordId)
        let sense = mergedSense(candidate: candidate, sense: info.sense, entry: entry)
        let wordAudioId = entry?.audioId.flatMap { content.mediaFileURL(id: $0) != nil ? $0 : nil }
        let audioId: String?
        if let override = audioIdOverride {
            audioId = content.mediaFileURL(id: override) != nil ? override : nil
        } else {
            audioId = wordAudioId
        }
        if task.taskType == .listening && audioId == nil { throw VocabularyError.materialMissing("听力音频") }
        if task.taskType == .collocation && candidate.collocations.isEmpty { throw VocabularyError.materialMissing("搭配材料") }
        let draftKey = openDraftKey(planId: planId, materialFamily: materialFamily, meaningId: sense.meaningId, taskType: task.taskType)
        let resolvedContentVersion = contentVersion ?? (content.versionSignature.isEmpty ? "content" : content.versionSignature)
        var savedRow: Row?
        var resumed = false
        try userDB.queue.write { db in
            if let existing = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE draft_key = ? AND submitted_at IS NULL ORDER BY updated_at DESC, started_at DESC LIMIT 1", arguments: [draftKey]) {
                savedRow = existing
                resumed = true
                return
            }
            let attemptId = "vatt_\(Int(now.timeIntervalSince1970 * 1000))_\(String(UUID().uuidString.prefix(8)).lowercased())"
            let submittedCount = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM vocabulary_attempt WHERE meaning_id = ? AND submitted_at IS NOT NULL", arguments: [sense.meaningId]) ?? 0
            let isNew = submittedCount == 0
            let isReview = task.reviewTaskId != nil || task.kind == "review"
            let sessionKind = isReview ? "review" : (isNew ? "learn" : "practice")
            var reviewAuto = 0
            if isReview {
                if let rid = task.reviewTaskId, let sourceRow = try Row.fetchOne(db, sql: "SELECT origin FROM review_task WHERE id = ?", arguments: [rid]) {
                    reviewAuto = str(sourceRow, "origin") == "auto" ? 1 : 0
                } else if task.reviewTaskId == nil {
                    reviewAuto = 1
                }
            }
            let day = DayClock.dayKey(for: now)
            let scenario = customScenario ?? "\(task.taskType.rawValue):\(candidate.topic)"
            var options: [String] = []
            var correctIndex: Int?
            var prompt: String
            var expectedAnswer: String
            switch task.taskType {
            case .recognition, .listening:
                let correct = customCorrectAnswer ?? sense.cn
                let pool = customWrongAnswers.isEmpty ? meaningPool() : customWrongAnswers
                let count = customWrongAnswers.isEmpty ? 4 : max(2, customWrongAnswers.count + 1)
                let generated = shuffleOptions(correct: correct, pool: pool, seed: attemptId, count: count)
                options = generated.options
                correctIndex = generated.correctIndex
                expectedAnswer = correct
                prompt = customPrompt ?? (task.taskType == .recognition ? "选出正确的中文释义" : "听发音，选出正确的中文释义")
            case .spelling:
                expectedAnswer = candidate.headword
                prompt = customPrompt ?? defaultPrompt(taskType: .spelling, candidate: candidate, attemptId: attemptId)
            case .speaking:
                expectedAnswer = candidate.headword
                prompt = customPrompt ?? defaultPrompt(taskType: .speaking, candidate: candidate, attemptId: attemptId)
            case .collocation:
                let choice = collocationChoice(candidate: candidate, attemptId: attemptId)
                options = choice.options
                correctIndex = choice.correctIndex
                expectedAnswer = choice.collocation.text
                prompt = customPrompt ?? defaultPrompt(taskType: .collocation, candidate: candidate, attemptId: attemptId, collocation: choice.collocation)
            }
            let initialHelpJSON: String
            if forceExposure {
                let event: [String: Any] = ["kind": "text_revealed", "detail": materialFamily ?? "", "at": now.timeIntervalSince1970]
                if let data = try? JSONSerialization.data(withJSONObject: [event], options: []), let json = String(data: data, encoding: .utf8) {
                    initialHelpJSON = json
                } else {
                    initialHelpJSON = "[]"
                }
            } else {
                initialHelpJSON = "[]"
            }
            try db.execute(sql: """
                INSERT INTO vocabulary_attempt(attempt_id, meaning_id, word_id, ability, difficulty, session_kind, task_type, source_scenario, is_new, local_day, started_at, draft_key, plan_id, material_family, content_version, prompt_version, prompt, options_json, correct_index, expected_answer, selected_index, draft_text, hint_shown, help_used, help_json, audio_played, updated_at, review_auto)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,NULL,'',?,?,?,0,?,?)
                """, arguments: [attemptId, sense.meaningId, candidate.wordId, task.taskType.ability.rawValue, Self.difficulty, sessionKind, task.taskType.rawValue, scenario, isNew ? 1 : 0, day, now.timeIntervalSince1970, draftKey, planId, materialFamily, resolvedContentVersion, promptVersion, prompt, JSONCoding.encodeString(options), correctIndex, expectedAnswer, forceExposure ? 1 : 0, forceExposure ? 1 : 0, initialHelpJSON, now.timeIntervalSince1970, reviewAuto])
            savedRow = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE attempt_id = ?", arguments: [attemptId])
        }
        guard let row = savedRow else { throw VocabularyError.attemptNotFound("draft") }
        return startFromStored(row, candidate: candidate, sense: sense, audioId: audioId, phonetic: entry?.ipaUs ?? "", isResumed: resumed)
    }

    /// 保存当前选项与输入，退出后重进能恢复同一 attempt 的作答现场。
    public func saveDraft(attemptId: String, selectedIndex: Int?, draftText: String, now: Date = Date()) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE vocabulary_attempt SET selected_index = ?, draft_text = ?, updated_at = ? WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [selectedIndex, draftText, now.timeIntervalSince1970, attemptId])
        }
    }

    /// 记录提示或查词帮助事件，供提交时判定辅助完成并留存证据。
    public func recordHelpEvent(attemptId: String, kind: String, detail: String? = nil, now: Date = Date()) {
        struct HelpEvent: Codable { var kind: String; var detail: String?; var at: Double }
        try? userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT help_json FROM vocabulary_attempt WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [attemptId]) else { return }
            var events = JSONCoding.decode([HelpEvent].self, fromString: str(row, "help_json")) ?? []
            events.append(HelpEvent(kind: kind, detail: detail, at: now.timeIntervalSince1970))
            try db.execute(sql: "UPDATE vocabulary_attempt SET help_json = ?, help_used = 1, hint_shown = CASE WHEN ? = 'hint' THEN 1 ELSE hint_shown END, updated_at = ? WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [JSONCoding.encodeString(events), kind, now.timeIntervalSince1970, attemptId])
        }
    }

    /// 标记当前 attempt 的听力音频已成功播放。
    public func markAudioPlayed(attemptId: String, now: Date = Date()) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE vocabulary_attempt SET audio_played = 1, updated_at = ? WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [now.timeIntervalSince1970, attemptId])
        }
    }

    /// 用户显式放弃当前草稿；不会影响同义项其他能力的草稿。
    public func abandonAttempt(attemptId: String) {
        try? userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM vocabulary_attempt WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [attemptId])
        }
    }

    public func submitAttempt(attemptId: String, answer: String?, selfRating: String? = nil, helpUsed: Bool = false, catalog content: ContentCatalog, now: Date = Date(), transactionHook: ((Database) throws -> Void)? = nil) throws -> VocabularyAttemptOutcome {
        let initialRow: Row = try userDB.queue.read { db in
            guard let r = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE attempt_id = ?", arguments: [attemptId]) else {
                throw VocabularyError.attemptNotFound(attemptId)
            }
            return r
        }
        let meaningId = str(initialRow, "meaning_id")
        guard let info = catalog.meaningInfo(meaningId: meaningId) else { throw VocabularyError.meaningNotFound(meaningId) }
        let candidate = info.candidate
        let entry = content.wordEntry(id: candidate.wordId)
        let sense = mergedSense(candidate: candidate, sense: info.sense, entry: entry)
        let initialType = VocabularyTaskType(rawValue: str(initialRow, "task_type")) ?? .recognition
        let initialAbility = Ability(rawValue: str(initialRow, "ability")) ?? initialType.ability
        var wasAlready = false
        var classification: Classification = .retry
        var correct: Bool?
        var storedAnswer = ""
        var storedRating = ""
        var storedExpected = ""
        var storedPlanId: String? = optStr(initialRow, "plan_id")
        var storedFamily: String? = optStr(initialRow, "material_family")
        var hasReceipt = false
        var receiptDue: String?
        var receiptInterval = 0
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE attempt_id = ?", arguments: [attemptId]) else {
                throw VocabularyError.attemptNotFound(attemptId)
            }
            let storedType = VocabularyTaskType(rawValue: str(row, "task_type")) ?? initialType
            let storedAbility = Ability(rawValue: str(row, "ability")) ?? initialAbility
            storedExpected = str(row, "expected_answer")
            storedPlanId = optStr(row, "plan_id")
            storedFamily = optStr(row, "material_family")
            if optDouble(row, "submitted_at") != nil {
                wasAlready = true
                classification = Classification(rawValue: str(row, "classification")) ?? .notEvaluated
                correct = optInt(row, "correct").map { $0 != 0 }
                storedAnswer = str(row, "answer")
                storedRating = str(row, "self_rating")
                if let receiptJSON = optStr(row, "receipt_json"), let receipt = JSONCoding.decode(VocabularyReceipt.self, fromString: receiptJSON) {
                    hasReceipt = true
                    receiptDue = receipt.nextDueDay
                    receiptInterval = receipt.intervalDays
                }
                return
            }
            if storedType == .listening && int(row, "audio_played") == 0 {
                throw VocabularyError.audioNotPlayed
            }
            let trimmedAnswer = (answer ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let rating = selfRating ?? ""
            let helpJSON = str(row, "help_json")
            let storedHelp = int(row, "hint_shown") != 0 || int(row, "help_used") != 0 || (!helpJSON.isEmpty && helpJSON != "[]")
            let effectiveHelp = helpUsed || storedHelp
            if storedType == .speaking {
                classification = .notEvaluated
                correct = nil
            } else {
                let isCorrect: Bool
                switch storedType {
                case .recognition, .listening:
                    let target = storedExpected.isEmpty ? sense.cn.trimmingCharacters(in: .whitespacesAndNewlines) : storedExpected
                    isCorrect = trimmedAnswer == target
                case .spelling:
                    isCorrect = WordNormalizer.normalize(trimmedAnswer) == WordNormalizer.normalize(candidate.headword)
                case .collocation:
                    let target = storedExpected.isEmpty ? collocationChoice(candidate: candidate, attemptId: attemptId).collocation.text : storedExpected
                    isCorrect = WordNormalizer.normalize(trimmedAnswer) == WordNormalizer.normalize(target)
                case .speaking:
                    isCorrect = false
                }
                correct = isCorrect
                classification = isCorrect ? (effectiveHelp ? .assisted : .independent) : .retry
            }
            let day = DayClock.dayKey(for: now)
            let nowTS = now.timeIntervalSince1970
            try db.execute(sql: """
                UPDATE vocabulary_attempt SET submitted_at = ?, local_day = ?, answer = ?, correct = ?, self_rating = ?, help_used = ?, classification = ?, updated_at = ?
                WHERE attempt_id = ? AND submitted_at IS NULL
                """, arguments: [nowTS, day, trimmedAnswer, correct.map { $0 ? 1 : 0 }, rating, effectiveHelp ? 1 : 0, classification.rawValue, nowTS, attemptId])
            guard db.changesCount == 1 else {
                throw VocabularyError.submissionConflict("作答状态已变化，请重试")
            }
            storedAnswer = trimmedAnswer
            storedRating = rating
            let completedDelta = classification == .notEvaluated ? 0 : 1
            try db.execute(sql: "INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at) VALUES (?, 0, ?, 1, ?) ON CONFLICT(local_day) DO UPDATE SET completed_tasks = completed_tasks + excluded.completed_tasks, attempts_count = attempts_count + 1, updated_at = excluded.updated_at", arguments: [day, completedDelta, nowTS])
            var dueDay: String?
            var intervalDays = 0
            if classification != .notEvaluated {
                let computed = try self.recomputeMeaningTarget(db: db, candidate: candidate, sense: sense, ability: storedAbility.rawValue, now: now)
                dueDay = computed.dueDay
                intervalDays = computed.intervalDays
            } else if let review = try Row.fetchOne(db, sql: "SELECT due_day, interval_days FROM review_task WHERE target_kind = 'word_meaning' AND target_id = ? AND ability = ? AND difficulty = ? AND state IN ('active','suspended')", arguments: [sense.meaningId, storedAbility.rawValue, Self.difficulty]) {
                dueDay = str(review, "due_day")
                intervalDays = int(review, "interval_days")
            }
            let receipt = VocabularyReceipt(classification: classification.rawValue, correct: correct, answer: trimmedAnswer, selfRating: rating, nextDueDay: dueDay, intervalDays: intervalDays)
            try db.execute(sql: "UPDATE vocabulary_attempt SET receipt_json = ? WHERE attempt_id = ?", arguments: [JSONCoding.encodeString(receipt), attemptId])
            try transactionHook?(db)
            receiptDue = dueDay
            receiptInterval = intervalDays
            hasReceipt = true
        }
        let storedType = VocabularyTaskType(rawValue: str(initialRow, "task_type")) ?? initialType
        let storedAbility = Ability(rawValue: str(initialRow, "ability")) ?? initialAbility
        return buildOutcome(
            attemptId: attemptId, candidate: candidate, sense: sense, taskType: storedType, ability: storedAbility,
            classification: classification, correct: correct, answer: storedAnswer, selfRating: storedRating,
            catalog: content, alreadyExisted: wasAlready, expectedAnswer: storedExpected,
            materialFamily: storedFamily, planId: storedPlanId,
            nextDueDayOverride: receiptDue, intervalDaysOverride: hasReceipt ? receiptInterval : nil, overrideDue: hasReceipt
        )
    }

    private func buildOutcome(attemptId: String, candidate: VocabularyCandidate, sense rawSense: VocabularySense, taskType: VocabularyTaskType, ability: Ability, classification: Classification, correct: Bool?, answer: String, selfRating: String, catalog content: ContentCatalog, alreadyExisted: Bool, expectedAnswer: String = "", materialFamily: String? = nil, planId: String? = nil, nextDueDayOverride: String? = nil, intervalDaysOverride: Int? = nil, overrideDue: Bool = false) -> VocabularyAttemptOutcome {
        let entry = content.wordEntry(id: candidate.wordId)
        let sense = mergedSense(candidate: candidate, sense: rawSense, entry: entry)
        let audioId = entry?.audioId.flatMap { content.mediaFileURL(id: $0) != nil ? $0 : nil }
        let task = self.activeMeaningReviewTasks().first { $0.targetId == sense.meaningId && $0.ability == ability.rawValue }
        let dueDay = overrideDue ? nextDueDayOverride : task?.dueDay
        let intervalDays = intervalDaysOverride ?? task?.intervalDays ?? 0
        let displayAnswer = expectedAnswer.isEmpty ? sense.cn : expectedAnswer
        let headline: String
        let body: String
        switch classification {
        case .independent:
            headline = "答对了，已记为独立完成。"
            if intervalDays > 0, let due = dueDay {
                body = "下次复习安排在 \(due)（间隔 \(intervalDays) 天）。"
            } else {
                body = "已记录这项能力的独立证据。"
            }
        case .assisted:
            headline = "借助提示答对了，记为辅助完成。"
            body = "下一学习日会再安排一次，不覆盖首次结果。"
        case .retry:
            if taskType == .speaking {
                headline = "已记录这次口语练习。"
                body = "口语自评不计入独立口语成绩，也不会生成发音分数。"
            } else {
                headline = taskType == .spelling ? "拼写还差一点。" : (taskType == .collocation ? "搭配没选对。" : "答案不对，已记为待复练。")
                body = "正确意思是「\(displayAnswer)」，下一学习日再练一次。"
            }
        case .notEvaluated:
            if selfRating == "said" {
                headline = "已记录自评：说出来了。"
            } else {
                headline = "没关系，先看答案再练一次。"
            }
            body = "自评不计入独立或有效检查，不生成发音分数。答案：\(candidate.headword) — \(sense.cn)"
        }
        var chosenColloc: VocabularyCollocation?
        if taskType == .collocation {
            let text = expectedAnswer.isEmpty ? collocationChoice(candidate: candidate, attemptId: attemptId).collocation.text : expectedAnswer
            if let match = candidate.collocations.first(where: { $0.text == text }) {
                chosenColloc = match
            } else {
                chosenColloc = VocabularyCollocation(text: text, cn: "")
            }
        }
        return VocabularyAttemptOutcome(
            attemptId: attemptId, wordId: candidate.wordId, meaningId: sense.meaningId, lemma: candidate.headword,
            pos: sense.pos, cn: sense.cn, phonetic: entry?.ipaUs ?? "", audioId: audioId, taskType: taskType,
            ability: ability, classification: classification, correct: correct, answer: answer, selfRating: selfRating,
            headline: headline, body: body, example: candidate.example, translation: candidate.translation,
            collocationText: chosenColloc?.text, collocationZh: chosenColloc?.cn, reviewStatus: candidate.reviewStatus,
            nextDueDay: dueDay, intervalDays: intervalDays, alreadyExisted: alreadyExisted,
            expectedAnswer: expectedAnswer, materialFamily: materialFamily, planId: planId
        )
    }

    private func buildOutcome(attemptId: String, candidate: VocabularyCandidate, sense rawSense: VocabularySense, taskType: VocabularyTaskType, ability: Ability, classification: Classification, correct: Bool?, answer: String, selfRating: String, catalog content: ContentCatalog, alreadyExisted: Bool) -> VocabularyAttemptOutcome {
        let entry = content.wordEntry(id: candidate.wordId)
        let sense = mergedSense(candidate: candidate, sense: rawSense, entry: entry)
        let audioId = entry?.audioId.flatMap { content.mediaFileURL(id: $0) != nil ? $0 : nil }
        let task = self.activeMeaningReviewTasks().first { $0.targetId == sense.meaningId && $0.ability == ability.rawValue }
        let headline: String
        let body: String
        switch classification {
        case .independent:
            headline = "答对了，已记为独立完成。"
            if let interval = task?.intervalDays, interval > 0, let due = task?.dueDay {
                body = "下次复习安排在 \(due)（间隔 \(interval) 天）。"
            } else {
                body = "已记录这项能力的独立证据。"
            }
        case .assisted:
            headline = "借助提示答对了，记为辅助完成。"
            body = "下一学习日会再安排一次，不覆盖首次结果。"
        case .retry:
            if taskType == .speaking {
                headline = "已记录这次口语练习。"
                body = "口语自评不计入独立口语成绩，也不会生成发音分数。"
            } else {
                headline = taskType == .spelling ? "拼写还差一点。" : (taskType == .collocation ? "搭配没选对。" : "答案不对，已记为待复练。")
                body = "正确意思是「\(sense.cn)」，下一学习日再练一次。"
            }
        case .notEvaluated:
            if selfRating == "said" {
                headline = "已记录自评：说出来了。"
            } else {
                headline = "没关系，先看答案再练一次。"
            }
            body = "自评不计入独立或有效检查，不生成发音分数。答案：\(candidate.headword) — \(sense.cn)"
        }
        let chosenColloc = taskType == .collocation ? collocationChoice(candidate: candidate, attemptId: attemptId).collocation : nil
        return VocabularyAttemptOutcome(
            attemptId: attemptId, wordId: candidate.wordId, meaningId: sense.meaningId, lemma: candidate.headword,
            pos: sense.pos, cn: sense.cn, phonetic: entry?.ipaUs ?? "", audioId: audioId, taskType: taskType,
            ability: ability, classification: classification, correct: correct, answer: answer, selfRating: selfRating,
            headline: headline, body: body, example: candidate.example, translation: candidate.translation,
            collocationText: chosenColloc?.text, collocationZh: chosenColloc?.cn, reviewStatus: candidate.reviewStatus,
            nextDueDay: task?.dueDay, intervalDays: task?.intervalDays ?? 0, alreadyExisted: alreadyExisted
        )
    }

    private func wordReason(_ computed: ReviewComputation, candidate: VocabularyCandidate) -> String {
        switch computed.level {
        case .unseen: return ""
        case .needsRetrain: return "上次没答对，下一学习日换一个情景再练「\(candidate.headword)」"
        case .needsHelp: return "上次用了提示，下一学习日再试一次"
        case .practiced: return "下一学习日再练"
        case .initialIndependent:
            let days = computed.intervalDays > 0 ? computed.intervalDays : 3
            return "首次独立答对，\(days) 天后复查"
        case .independent:
            let days = computed.intervalDays > 0 ? computed.intervalDays : 7
            return "已跨学习日独立答对，\(days) 天后复查"
        }
    }

    public func recomputeMeaningTarget(candidate: VocabularyCandidate, sense: VocabularySense, ability: String, catalog content: ContentCatalog, now: Date = Date()) {
        try? userDB.queue.write { db in
            _ = try self.recomputeMeaningTarget(db: db, candidate: candidate, sense: sense, ability: ability, now: now)
        }
        _ = content
    }

    @discardableResult
    private func recomputeMeaningTarget(db: Database, candidate: VocabularyCandidate, sense: VocabularySense, ability: String, now: Date) throws -> ReviewComputation {
        let rows = try Row.fetchAll(db, sql: "SELECT * FROM vocabulary_attempt WHERE meaning_id = ? AND ability = ? AND difficulty = ? AND submitted_at IS NOT NULL AND disputed = 0 ORDER BY submitted_at, id", arguments: [sense.meaningId, ability, Self.difficulty])
        var evidence: [EvidencePoint] = []
        var lastAttemptId: String?
        for row in rows {
            guard let cls = optStr(row, "classification").flatMap({ Classification(rawValue: $0) }) else { continue }
            evidence.append(EvidencePoint(classification: cls, day: str(row, "local_day"), scenario: str(row, "source_scenario"), attemptId: str(row, "attempt_id")))
            lastAttemptId = str(row, "attempt_id")
        }
        let computed = ReviewScheduler.compute(evidence: evidence)
        let nowTS = now.timeIntervalSince1970
        let reason = wordReason(computed, candidate: candidate)
        let title = "\(candidate.headword) \(sense.cn.count > 24 ? String(sense.cn.prefix(24)) + "…" : sense.cn)"
        if computed.level == .unseen {
            try db.execute(sql: "DELETE FROM knowledge_mastery WHERE target_kind = 'word_meaning' AND target_id = ? AND ability = ? AND difficulty = ?", arguments: [sense.meaningId, ability, Self.difficulty])
            try db.execute(sql: "DELETE FROM review_task WHERE target_kind = 'word_meaning' AND target_id = ? AND ability = ? AND difficulty = ? AND origin = 'auto' AND state IN ('active','suspended')", arguments: [sense.meaningId, ability, Self.difficulty])
            return computed
        }
        if let existing = try Row.fetchOne(db, sql: "SELECT id FROM knowledge_mastery WHERE target_kind = 'word_meaning' AND target_id = ? AND ability = ? AND difficulty = ?", arguments: [sense.meaningId, ability, Self.difficulty]) {
            let id: Int64 = existing["id"]
            try db.execute(sql: """
                UPDATE knowledge_mastery SET level = ?, interval_days = ?, independent_count = ?, assisted_count = ?, retry_count = ?, not_evaluated_count = ?,
                last_effective_day = ?, last_advanced_day = ?, independent_days_json = ?, independent_scenarios_json = ?, last_scenario = ?, updated_at = ?
                WHERE id = ?
                """, arguments: [computed.level.rawValue, computed.intervalDays, computed.independentCount, computed.assistedCount, computed.retryCount, computed.notEvaluatedCount, computed.lastEffectiveDay, computed.lastAdvancedDay, JSONCoding.encodeString(computed.independentDays), JSONCoding.encodeString(computed.independentScenarios), computed.lastScenario, nowTS, id])
        } else {
            try db.execute(sql: """
                INSERT INTO knowledge_mastery(target_kind, target_id, ability, difficulty, level, interval_days, independent_count, assisted_count, retry_count, not_evaluated_count, last_effective_day, last_advanced_day, independent_days_json, independent_scenarios_json, last_scenario, updated_at)
                VALUES ('word_meaning', ?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                """, arguments: [sense.meaningId, ability, Self.difficulty, computed.level.rawValue, computed.intervalDays, computed.independentCount, computed.assistedCount, computed.retryCount, computed.notEvaluatedCount, computed.lastEffectiveDay, computed.lastAdvancedDay, JSONCoding.encodeString(computed.independentDays), JSONCoding.encodeString(computed.independentScenarios), computed.lastScenario, nowTS])
        }
        if let due = computed.dueDay {
            if let existing = try Row.fetchOne(db, sql: "SELECT id FROM review_task WHERE target_kind = 'word_meaning' AND target_id = ? AND ability = ? AND difficulty = ? AND state IN ('active','suspended')", arguments: [sense.meaningId, ability, Self.difficulty]) {
                let id: Int64 = existing["id"]
                try db.execute(sql: "UPDATE review_task SET due_day = ?, interval_days = ?, state = 'active', reason = ?, question_hint = ?, source_attempt_id = ?, updated_at = ? WHERE id = ?", arguments: [due, computed.intervalDays, reason, title, lastAttemptId, nowTS, id])
            } else {
                try db.execute(sql: """
                    INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, question_hint, source_attempt_id, created_at, updated_at)
                    VALUES ('word_meaning', ?, ?, ?, ?, ?, 'active', 'auto', ?, ?, ?, ?, ?)
                    """, arguments: [sense.meaningId, ability, Self.difficulty, due, computed.intervalDays, reason, title, lastAttemptId, nowTS, nowTS])
            }
        }
        return computed
    }

    // MARK: - Reviews for meaning targets

    @discardableResult
    public func addMeaningReview(wordId: String, meaningId: String, title: String, ability: Ability = .reading, now: Date = Date()) -> Int64? {
        let day = DayClock.dayKey(for: now)
        var taskID: Int64?
        try? userDB.queue.write { db in
            if let existing = try Row.fetchOne(db, sql: "SELECT id FROM review_task WHERE target_kind = 'word_meaning' AND target_id = ? AND ability = ? AND difficulty = ? AND state IN ('active','suspended')", arguments: [meaningId, ability.rawValue, Self.difficulty]) {
                taskID = existing["id"] as Int64
                return
            }
            try db.execute(sql: "INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, question_hint, created_at, updated_at) VALUES ('word_meaning', ?, ?, ?, ?, 0, 'active', 'manual', ?, ?, ?, ?)", arguments: [meaningId, ability.rawValue, Self.difficulty, day, "已加入复习：先在「单词学习」里练\(ability.masteryLabel)", title, now.timeIntervalSince1970, now.timeIntervalSince1970])
            taskID = db.lastInsertedRowID
        }
        return taskID
    }

    public func activeTasks(forMeaningId meaningId: String) -> [ReviewTaskRow] {
        activeMeaningReviewTasks().filter { $0.targetId == meaningId }
    }

    public func removeMeaningReview(meaningId: String, ability: Ability? = nil) {
        try? userDB.queue.write { db in
            if let ability {
                try db.execute(sql: "DELETE FROM review_task WHERE target_kind = 'word_meaning' AND target_id = ? AND ability = ? AND origin IN ('manual','favorite')", arguments: [meaningId, ability.rawValue])
            } else {
                try db.execute(sql: "DELETE FROM review_task WHERE target_kind = 'word_meaning' AND target_id = ? AND origin IN ('manual','favorite')", arguments: [meaningId])
            }
        }
    }

    // MARK: - Favorites, sources, notes

    public func isFavoriteMeaning(_ meaningId: String) -> Bool {
        let count = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM favorite WHERE kind = 'word_meaning' AND ref_id = ?", arguments: [meaningId]) ?? 0
        }) ?? 0
        return count > 0
    }

    /// 同一义项可从多个材料/来源收藏：合并为一张卡并保留全部来源绑定。
    @discardableResult
    public func addFavoriteMeaning(wordId: String, meaningId: String, title: String, subtitle: String, sourceKind: String, sourceId: String, sourceLesson: String? = nil, now: Date = Date()) -> Bool {
        var inserted = false
        try? userDB.queue.write { db in
            let existing = try Int64.fetchOne(db, sql: "SELECT id FROM favorite WHERE kind = 'word_meaning' AND ref_id = ?", arguments: [meaningId])
            if existing == nil {
                try db.execute(sql: "INSERT INTO favorite(kind, ref_id, title, subtitle, source_lesson, created_at) VALUES ('word_meaning', ?, ?, ?, ?, ?)", arguments: [meaningId, title, subtitle, sourceLesson, now.timeIntervalSince1970])
                inserted = true
            }
            try db.execute(sql: "INSERT OR IGNORE INTO vocabulary_source(meaning_id, source_kind, source_id, created_at) VALUES (?,?,?,?)", arguments: [meaningId, sourceKind, sourceId, now.timeIntervalSince1970])
        }
        return inserted
    }

    public func toggleFavoriteMeaning(wordId: String, meaningId: String, title: String, subtitle: String, sourceKind: String, sourceId: String, sourceLesson: String? = nil, now: Date = Date()) -> Bool {
        if isFavoriteMeaning(meaningId) {
            try? userDB.queue.write { db in
                try db.execute(sql: "DELETE FROM favorite WHERE kind = 'word_meaning' AND ref_id = ?", arguments: [meaningId])
                try db.execute(sql: "DELETE FROM vocabulary_source WHERE meaning_id = ?", arguments: [meaningId])
            }
            return false
        }
        _ = addFavoriteMeaning(wordId: wordId, meaningId: meaningId, title: title, subtitle: subtitle, sourceKind: sourceKind, sourceId: sourceId, sourceLesson: sourceLesson, now: now)
        return true
    }

    public func favoriteSources(meaningId: String) -> [(sourceKind: String, sourceId: String)] {
        let rows = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT source_kind, source_id FROM vocabulary_source WHERE meaning_id = ? ORDER BY created_at, source_kind, source_id", arguments: [meaningId])
        }) ?? []
        return rows.map { (str($0, "source_kind"), str($0, "source_id")) }
    }

    public func favoriteMeanings() -> [VocabularyFavoriteRow] {
        let rows = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM favorite WHERE kind = 'word_meaning' ORDER BY created_at DESC")
        }) ?? []
        return rows.map { row in
            let id: Int64 = row["id"] ?? 0
            let created: Double = row["created_at"] ?? 0
            return VocabularyFavoriteRow(id: id, meaningId: str(row, "ref_id"), title: str(row, "title"), subtitle: str(row, "subtitle"), sourceLesson: optStr(row, "source_lesson"), createdAt: created)
        }
    }

    public func noteBody(meaningId: String) -> String {
        (try? userDB.queue.read { db in
            try String.fetchOne(db, sql: "SELECT body FROM note WHERE ref_kind = 'word_meaning' AND ref_id = ? ORDER BY id DESC LIMIT 1", arguments: [meaningId])
        }) ?? ""
    }

    public func saveNote(meaningId: String, body: String, now: Date = Date()) {
        try? userDB.queue.write { db in
            if let existing = try Int64.fetchOne(db, sql: "SELECT id FROM note WHERE ref_kind = 'word_meaning' AND ref_id = ? ORDER BY id DESC LIMIT 1", arguments: [meaningId]) {
                try db.execute(sql: "UPDATE note SET body = ?, updated_at = ? WHERE id = ?", arguments: [body, now.timeIntervalSince1970, existing])
            } else {
                try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word_meaning',?,?,?,?)", arguments: [meaningId, body, now.timeIntervalSince1970, now.timeIntervalSince1970])
            }
        }
    }

    public func noteRows() -> [VocabularyNoteRow] {
        let rows = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM note WHERE ref_kind = 'word_meaning' ORDER BY updated_at DESC")
        }) ?? []
        return rows.map { row in
            let id: Int64 = row["id"] ?? 0
            let updated: Double = row["updated_at"] ?? 0
            return VocabularyNoteRow(id: id, meaningId: str(row, "ref_id"), body: str(row, "body"), updatedAt: updated)
        }
    }

    // MARK: - Diagnosis

    private func playableAudioId(for candidate: VocabularyCandidate, content: ContentCatalog) -> String? {
        guard let entry = content.wordEntry(id: candidate.wordId),
              let audioId = entry.audioId,
              content.mediaFileURL(id: audioId) != nil else { return nil }
        return audioId
    }

    /// 摸底只从真实可播条目中按 6/3/2/1 领域比例补位；资源不全时缩短题量并如实统计有效题数。
    public func diagnosisSession(catalog content: ContentCatalog, now: Date = Date()) -> VocabularyDiagnosisSession {
        let groups: [(String, Int)] = [("基础沟通", 6), ("职场商务", 3), ("软件开发", 2), ("电商业务", 1)]
        var items: [VocabularyDiagnosisItem] = []
        let sessionId = "diag_\(Int(now.timeIntervalSince1970 * 1000))_\(String(UUID().uuidString.prefix(6)).lowercased())"
        var used = Set<String>()
        for (domain, count) in groups {
            var picked: [(VocabularyCandidate, VocabularySense, String)] = []
            let primary = catalog.candidates.filter { $0.domain == domain && $0.rank <= 500 && $0.hasGloss && !$0.senses.isEmpty }
            for c in primary {
                if picked.count >= count { break }
                guard let sense = c.senses.first, let audioId = playableAudioId(for: c, content: content) else { continue }
                picked.append((c, sense, audioId))
                used.insert(c.candidateId)
            }
            if picked.count < count {
                let fallback = catalog.candidates.filter { $0.domain == domain && $0.hasGloss && !$0.senses.isEmpty && !used.contains($0.candidateId) }
                for c in fallback {
                    if picked.count >= count { break }
                    guard let sense = c.senses.first, let audioId = playableAudioId(for: c, content: content) else { continue }
                    picked.append((c, sense, audioId))
                    used.insert(c.candidateId)
                }
            }
            for (c, sense, audioId) in picked {
                let listening = shuffleOptions(correct: sense.cn, pool: meaningPool(), seed: "\(sessionId):\(c.candidateId):l")
                let reading = shuffleOptions(correct: sense.cn, pool: meaningPool(), seed: "\(sessionId):\(c.candidateId):r")
                items.append(VocabularyDiagnosisItem(candidateId: c.candidateId, wordId: c.wordId, meaningId: sense.meaningId, lemma: c.headword, cn: sense.cn, domain: domain, topic: c.topic, audioId: audioId, listeningOptions: listening.options, listeningCorrectIndex: listening.correctIndex, readingOptions: reading.options, readingCorrectIndex: reading.correctIndex))
            }
        }
        return VocabularyDiagnosisSession(sessionId: sessionId, startedAt: now.timeIntervalSince1970, deadlineSeconds: 300, items: items)
    }

    @discardableResult
    public func recordDiagnosis(items: [VocabularyDiagnosisItem], listening: [String: Bool], reading: [String: Bool], speakingSelfReports: [String: String] = [:], now: Date = Date()) -> VocabularyDiagnosisResult {
        let testedListening = items.filter { listening[$0.candidateId] != nil && $0.audioId != nil }
        let testedReading = items.filter { reading[$0.candidateId] != nil }
        let testedIDs = Set(testedListening.map { $0.candidateId } + testedReading.map { $0.candidateId })
        let tested = testedIDs.count
        let listeningTested = testedListening.count
        let readingTested = testedReading.count
        let listeningUnderstood = testedListening.filter { listening[$0.candidateId] == true }.count
        let readingUnderstood = testedReading.filter { reading[$0.candidateId] == true }.count
        let weakListening = testedListening.filter { listening[$0.candidateId] == false }.map { $0.lemma }
        let weakReading = testedReading.filter { reading[$0.candidateId] == false }.map { $0.lemma }
        let untested = max(0, items.count - tested)
        var advice: String
        if tested == 0 {
            advice = "还没有完成任何题目；可以直接从「请求重说」开始第一组词，或稍后重做摸底。"
        } else if listeningTested == 0 {
            advice = "本次有效听辨 0 题（音频未播放或已跳过），看懂 \(readingUnderstood) 个。"
            if !weakReading.isEmpty {
                advice += "下次先看 \(weakReading.prefix(3).joined(separator: "、"))。"
            } else if untested > 0 {
                advice += "还有 \(untested) 个词未测，下次可以补测。"
            } else {
                advice += "阅读部分已完成，听辨待音频可用后补测。"
            }
            if untested > 0 && tested > 0 {
                advice += " 未完成项按未测记录，不外推词汇量。"
            }
        } else {
            advice = "看懂 \(readingUnderstood) 个，听懂 \(listeningUnderstood) 个。"
            if listeningTested < items.count || readingTested < items.count {
                advice += "有效听辨 \(listeningTested) 题，有效阅读 \(readingTested) 题。"
            }
            if !weakListening.isEmpty {
                advice += "下次先听 \(weakListening.prefix(3).joined(separator: "、"))。"
            } else if !weakReading.isEmpty {
                advice += "下次先看 \(weakReading.prefix(3).joined(separator: "、"))。"
            } else if untested > 0 {
                advice += "还有 \(untested) 个词未测，下次可以补测。"
            } else {
                advice += "全部完成，可以进入首周学习计划。"
            }
            if untested > 0 && tested > 0 {
                advice += " 未完成项按未测记录，不外推词汇量。"
            }
        }
        let speakingTested = items.filter { speakingSelfReports[$0.candidateId] != nil }.count
        if speakingTested > 0 {
            advice += " 口头回应自评 \(speakingTested) 个，自评不计入独立口语成绩。"
        }
        var details: [String: String] = [:]
        for item in items {
            var parts: [String] = []
            if let l = listening[item.candidateId], item.audioId != nil { parts.append("听:\(l ? "对" : "错")") }
            if let r = reading[item.candidateId] { parts.append("看:\(r ? "对" : "错")") }
            if let s = speakingSelfReports[item.candidateId] { parts.append("说:\(s)") }
            details[item.candidateId] = parts.isEmpty ? "未测" : parts.joined(separator: ",")
        }
        let day = DayClock.dayKey(for: now)
        let result = VocabularyDiagnosisResult(id: nil, takenAt: now.timeIntervalSince1970, localDay: day, totalItems: items.count, testedItems: tested, listeningUnderstood: listeningUnderstood, readingUnderstood: readingUnderstood, speakingTested: speakingTested, untestedItems: untested, weakListening: weakListening, weakReading: weakReading, advice: advice, details: details, listeningTested: listeningTested, readingTested: readingTested)
        try? userDB.queue.write { db in
            try db.execute(sql: "INSERT INTO vocabulary_diagnosis(taken_at, local_day, total_items, tested_items, listening_understood, reading_understood, speaking_tested, summary_json) VALUES (?,?,?,?,?,?,?,?)", arguments: [now.timeIntervalSince1970, day, result.totalItems, result.testedItems, result.listeningUnderstood, result.readingUnderstood, result.speakingTested, JSONCoding.encodeString(result)])
        }
        return result
    }

    public func latestDiagnosis() -> VocabularyDiagnosisResult? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT id, summary_json FROM vocabulary_diagnosis ORDER BY id DESC LIMIT 1") else { return nil }
            let json = str(row, "summary_json")
            guard var result = JSONCoding.decode(VocabularyDiagnosisResult.self, fromString: json) else { return nil }
            result.id = row["id"] as Int64?
            return result
        }
    }

    // MARK: - Growth report

    public func growthReport(days: Int? = 7, catalog content: ContentCatalog, now: Date = Date()) -> VocabularyGrowthReport {
        let today = DayClock.dayKey(for: now)
        let fromDay = days.map { DayClock.addDays(-($0 - 1), to: today) } ?? "0000-01-01"
        let rows: [Row] = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM vocabulary_attempt WHERE submitted_at IS NOT NULL AND disputed = 0 AND local_day >= ? AND local_day <= ? ORDER BY submitted_at, id", arguments: [fromDay, today])
        }) ?? []
        var evidences: [VocabularyGrowthEvidence] = []
        for row in rows {
            guard let cls = optStr(row, "classification").flatMap({ Classification(rawValue: $0) }) else { continue }
            let meaningId = str(row, "meaning_id")
            let info = self.catalog.meaningInfo(meaningId: meaningId)
            let ability = Ability(rawValue: str(row, "ability")) ?? .reading
            let type = VocabularyTaskType(rawValue: str(row, "task_type")) ?? .recognition
            let selfAssessed = !str(row, "self_rating").isEmpty && cls == .notEvaluated
            evidences.append(VocabularyGrowthEvidence(attemptId: str(row, "attempt_id"), wordId: str(row, "word_id"), meaningId: meaningId, lemma: info?.candidate.headword ?? str(row, "word_id"), cn: info?.sense.cn ?? "", ability: ability, taskType: type, classification: cls, day: str(row, "local_day"), selfAssessed: selfAssessed))
        }
        let entries = content.allWordEntries()
        let entryByWord = Dictionary(entries.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        var resolved = 0
        var trainable = 0
        for c in catalog.candidates where c.hasGloss {
            guard let entry = entryByWord[c.wordId] else { continue }
            resolved += 1
            if let audioId = entry.audioId, content.mediaFileURL(id: audioId) != nil { trainable += 1 }
        }
        let masteryRows: [Row] = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT target_id, ability, level FROM knowledge_mastery WHERE target_kind = 'word_meaning'")
        }) ?? []
        let masteredIDs = Set(masteryRows.filter { str($0, "level") == MasteryLevel.independent.rawValue || str($0, "level") == MasteryLevel.initialIndependent.rawValue }.map { str($0, "target_id") })
        var initialByAbility: [String: Set<String>] = [:]
        var stableByAbility: [String: Set<String>] = [:]
        for row in masteryRows {
            let ability = str(row, "ability")
            let target = str(row, "target_id")
            switch str(row, "level") {
            case MasteryLevel.initialIndependent.rawValue: initialByAbility[ability, default: []].insert(target)
            case MasteryLevel.independent.rawValue: stableByAbility[ability, default: []].insert(target)
            default: break
            }
        }
        func initialCount(_ abilities: [Ability]) -> Int {
            Set(abilities.flatMap { initialByAbility[$0.rawValue] ?? [] }).count
        }
        func stableCount(_ abilities: [Ability]) -> Int {
            Set(abilities.flatMap { stableByAbility[$0.rawValue] ?? [] }).count
        }
        func makeRow(id: String, label: String, abilities: [Ability]) -> VocabularyGrowthRow {
            let list = evidences.filter { abilities.contains($0.ability) }
            return VocabularyGrowthRow(
                id: id, label: label, abilities: abilities,
                independent: list.filter { $0.classification == .independent }.count,
                assisted: list.filter { $0.classification == .assisted }.count,
                retry: list.filter { $0.classification == .retry }.count,
                notEvaluated: list.filter { $0.classification == .notEvaluated }.count,
                selfAssessed: list.filter { $0.selfAssessed }.count,
                evidences: Array(list.reversed().prefix(80)),
                initialIndependent: initialCount(abilities), stable: stableCount(abilities)
            )
        }
        let growthRows: [VocabularyGrowthRow] = [
            makeRow(id: "reading", label: "能看懂", abilities: [.reading]),
            makeRow(id: "listening", label: "能听懂", abilities: [.listening]),
            makeRow(id: "speaking", label: "能说出", abilities: [.speaking]),
            makeRow(id: "writing", label: "能写出", abilities: [.writing, .spelling])
        ]
        let learningIDs = Set(masteryRows.map { str($0, "target_id") }).union(evidences.map { $0.meaningId })
        let tasks = activeMeaningReviewTasks()
        let dueToday = tasks.filter { $0.dueDay <= today }.count
        let totalValid = growthRows.reduce(0) { $0 + $1.valid }
        let totalNotEvaluated = growthRows.reduce(0) { $0 + $1.notEvaluated }
        return VocabularyGrowthReport(
            fromDay: fromDay, toDay: today, rows: growthRows, totalValid: totalValid, totalNotEvaluated: totalNotEvaluated,
            totalCandidates: catalog.candidates.count, glossCandidates: catalog.candidates.filter { $0.hasGloss }.count,
            resolvedCandidates: resolved, trainableCandidates: trainable,
            masteredMeanings: masteredIDs.count, learningMeanings: learningIDs.count,
            dueToday: dueToday, activeReviews: tasks.count
        )
    }

    // MARK: - Recommending next ability (for weak-skill focus)

    /// 同一词读懂但听不出时，下一轮优先推荐听辨；其余情况返回尚未独立的能力。
    public func recommendedPracticeAbility(meaningId: String) -> Ability {
        let rows = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT ability, level, last_effective_day FROM knowledge_mastery WHERE target_kind = 'word_meaning' AND target_id = ? ORDER BY updated_at DESC", arguments: [meaningId])
        }) ?? []
        var levels: [Ability: MasteryLevel] = [:]
        for row in rows {
            if let ability = Ability(rawValue: str(row, "ability")) {
                levels[ability] = MasteryLevel(rawValue: str(row, "level")) ?? .unseen
            }
        }
        let positive: (Ability) -> Bool = { ability in
            guard let level = levels[ability] else { return false }
            return level == .initialIndependent || level == .independent
        }
        if positive(.reading) && !positive(.listening) { return .listening }
        if levels[.listening] == .needsRetrain || levels[.listening] == .needsHelp { return .listening }
        if positive(.listening) && !positive(.reading) { return .reading }
        if positive(.reading) && positive(.listening) && levels[.speaking] == nil { return .speaking }
        for ability in [Ability.spelling, .writing, .listening, .speaking] where !positive(ability) { return ability }
        return .spelling
    }

    // MARK: - AI tutor prompt (offline-safe)

    public func tutorPrompt(meaningId: String, ability: Ability, lastOutcome: String? = nil, catalog content: ContentCatalog) -> (system: String, user: String) {
        let detail = meaningDetail(meaningId: meaningId, catalog: content)
        let lemma = detail?.lemma ?? ""
        let cn = detail?.cn ?? ""
        let example = detail?.example ?? ""
        let colloc = detail?.collocations.first.map { "\($0.text)（\($0.cn)）" } ?? "暂无"
        let system = "你是 EnglishOS 的词汇老师。只解释词义、搭配、例句和记忆方法，用简体中文简短回答；不要修改成绩，不要虚构发音分数，不要声称用户已经掌握。"
        var user = "单词：\(lemma)\n目标义项：\(cn)\n场景：\(detail?.domain ?? "") / \(detail?.topic ?? "")；当前练习能力：\(ability.masteryLabel)\n搭配：\(colloc)\n示范例句：\(example.isEmpty ? "暂无" : example) \(detail?.translation ?? "")\n"
        if let lastOutcome, !lastOutcome.isEmpty { user += "最近一次作答反馈：\(lastOutcome)\n" }
        user += "请给出 2-3 句简明讲解，并给一个与示范不同的可用搭配或提醒。"
        return (system, user)
    }
}
