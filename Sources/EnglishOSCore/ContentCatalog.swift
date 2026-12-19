import Foundation

public struct LoadedPack: Equatable {
    public var activation: PackActivationRow
    public var database: ContentDatabase

    public static func == (lhs: LoadedPack, rhs: LoadedPack) -> Bool {
        lhs.activation == rhs.activation
    }
}

/// 把多个活动课包的内容库合并为统一视图；B01 起步包与后续导入的主题包各自独立，
/// 安装/回退某个包不会影响其他包与个人学习记录。
public final class ContentCatalog {
    public private(set) var packs: [LoadedPack]

    public init(packs: [LoadedPack] = []) {
        self.packs = packs.sorted { $0.activation.packId < $1.activation.packId }
    }

    public var isEmpty: Bool { packs.isEmpty }

    public var versionSignature: String {
        packs.map { "\($0.activation.packId)@\($0.activation.packVersion)" }.joined(separator: "+")
    }

    public var packInfos: [PackDBInfo] { packs.map { $0.database.info } }

    private func databases() -> [ContentDatabase] { packs.map { $0.database } }

    public func courseList() -> [CourseInfo] {
        var order: [String] = []
        var merged: [String: CourseInfo] = [:]
        for db in databases() {
            guard let courses = try? db.courseList() else { continue }
            for c in courses {
                if var existing = merged[c.id] {
                    existing.installed = existing.installed || c.installed
                    if c.installed {
                        existing.summary = c.summary
                        existing.title = c.title
                        existing.stage = c.stage
                    } else if existing.summary.isEmpty {
                        existing.summary = c.summary
                    }
                    var lessonMap: [String: LessonInfo] = [:]
                    var lessonOrder: [String] = []
                    for l in existing.lessons { lessonMap[l.id] = l; lessonOrder.append(l.id) }
                    for l in c.lessons {
                        if let old = lessonMap[l.id] {
                            if l.installed && !old.installed { lessonMap[l.id] = l }
                        } else {
                            lessonMap[l.id] = l
                            lessonOrder.append(l.id)
                        }
                    }
                    existing.lessons = lessonOrder.compactMap { lessonMap[$0] }.sorted { $0.seq < $1.seq }
                    merged[c.id] = existing
                } else {
                    merged[c.id] = c
                    order.append(c.id)
                }
            }
        }
        return order.compactMap { merged[$0] }.sorted { $0.seq < $1.seq }
    }

    public func course(id: String) -> CourseInfo? {
        courseList().first { $0.id == id }
    }

    public func lesson(id: String) -> LessonInfo? {
        for db in databases() {
            if let lesson = try? db.lesson(id: id), lesson.installed { return lesson }
        }
        for db in databases() {
            if let lesson = try? db.lesson(id: id) { return lesson }
        }
        return nil
    }

    public func question(id: String) -> QuestionInfo? {
        for db in databases() {
            if let q = try? db.question(id: id) { return q }
        }
        return nil
    }

    public func questions(lessonId: String, kind: QuestionKind? = nil, variantRole: String = "check") -> [QuestionInfo] {
        var seen = Set<String>()
        var results: [QuestionInfo] = []
        for db in databases() {
            guard let list = try? db.questions(lessonId: lessonId, kind: kind, variantRole: variantRole) else { continue }
            for q in list where seen.insert(q.id).inserted { results.append(q) }
        }
        return results.sorted { ($0.kind.rawValue, $0.seq, $0.id) < ($1.kind.rawValue, $1.seq, $1.id) }
    }

    public func allQuestions(kind: QuestionKind? = nil, variantRole: String = "check") -> [QuestionInfo] {
        var seen = Set<String>()
        var results: [QuestionInfo] = []
        for db in databases() {
            guard let list = try? db.allQuestions(kind: kind, variantRole: variantRole) else { continue }
            for q in list where seen.insert(q.id).inserted { results.append(q) }
        }
        return results
    }

    public func knowledgePoint(id: String) -> KnowledgePointInfo? {
        for db in databases() {
            if let kp = try? db.knowledgePoint(id: id) { return kp }
        }
        return nil
    }

    public func knowledgePoints(lessonId: String) -> [KnowledgePointInfo] {
        for db in databases() {
            if let list = try? db.knowledgePoints(lessonId: lessonId), !list.isEmpty { return list }
        }
        return []
    }

    public func sentence(id: String) -> SentenceInfo? {
        for db in databases() {
            if let s = try? db.sentence(id: id) { return s }
        }
        return nil
    }

    public func sentences(lessonId: String) -> [SentenceInfo] {
        var results: [SentenceInfo] = []
        for db in databases() {
            if let list = try? db.sentences(lessonId: lessonId) { results.append(contentsOf: list) }
        }
        return results
    }

    public func media(id: String) -> MediaInfo? {
        for db in databases() {
            if let m = try? db.media(id: id) { return m }
        }
        return nil
    }

    public func mediaFileURL(id: String) -> URL? {
        for db in databases() {
            if let url = db.mediaFileURL(id: id) { return url }
        }
        return nil
    }

    public func allMedia() -> [MediaInfo] {
        var seen = Set<String>()
        var results: [MediaInfo] = []
        for db in databases() {
            guard let list = try? db.allMedia() else { continue }
            for m in list where seen.insert(m.id).inserted { results.append(m) }
        }
        return results
    }

    public func source(id: String) -> SourceRecord? {
        for db in databases() {
            if let s = try? db.source(id: id) { return s }
        }
        return nil
    }

    public func allSources() -> [SourceRecord] {
        var seen = Set<String>()
        var results: [SourceRecord] = []
        for db in databases() {
            guard let list = try? db.allSources() else { continue }
            for s in list where seen.insert(s.id).inserted { results.append(s) }
        }
        return results
    }

    public func wordEntry(id: String) -> WordEntry? {
        for db in databases() {
            if let w = try? db.wordEntry(id: id) { return w }
        }
        return nil
    }

    public func lookup(_ query: String) -> DictionaryLookupResult {
        var combined = DictionaryLookupResult(query: query, normalized: WordNormalizer.normalize(query), matchedForm: nil, formExplanation: nil, entries: [], phrases: [], sentenceMatches: [], suggestions: [], pendingAvailable: true)
        for db in databases() {
            guard let r = try? db.lookup(query) else { continue }
            if combined.formExplanation == nil { combined.formExplanation = r.formExplanation; combined.matchedForm = r.matchedForm }
            var entryIDs = Set(combined.entries.map { $0.id })
            for e in r.entries where entryIDs.insert(e.id).inserted { combined.entries.append(e) }
            var phraseIDs = Set(combined.phrases.map { $0.id })
            for p in r.phrases where phraseIDs.insert(p.id).inserted { combined.phrases.append(p) }
            var sentIDs = Set(combined.sentenceMatches.map { $0.sentenceId })
            for s in r.sentenceMatches where sentIDs.insert(s.sentenceId).inserted { combined.sentenceMatches.append(s) }
            for s in r.suggestions where !combined.suggestions.contains(s) { combined.suggestions.append(s) }
        }
        combined.pendingAvailable = combined.entries.isEmpty && combined.phrases.isEmpty
        return combined
    }
}
