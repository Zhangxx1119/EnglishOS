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
    private let cacheLock = NSLock()
    private var cachedWordEntries: [WordEntry]?
    private var cachedWordEntriesByID: [String: WordEntry]?
    private var cachedAllMedia: [MediaInfo]?
    private var cachedMediaURLs: [String: [URL]]?

    public init(packs: [LoadedPack] = []) {
        self.packs = packs.sorted { $0.activation.packId < $1.activation.packId }
    }

    public var isEmpty: Bool { packs.isEmpty }

    public var versionSignature: String {
        packs.map { "\($0.activation.packId)@\($0.activation.packVersion)" }.joined(separator: "+")
    }

    public var packInfos: [PackDBInfo] { packs.map { $0.database.info } }

    /// 首周课程只来自显式声明的 WEEK1 课程包，避免与普通课程/词典混用。
    public var week1Database: ContentDatabase? {
        packs.first(where: { $0.activation.packId == PackManager.week1PackId && $0.database.hasWeek1 })?.database
            ?? packs.first(where: { $0.database.hasWeek1 })?.database
    }

    public var hasWeek1: Bool { week1Database != nil }
    public func week1Lessons() -> [Week1LessonRecord] { guard let db = week1Database else { return [] }; return (try? db.week1Lessons()) ?? [] }
    public func week1Dialogues(day: Int? = nil) -> [Week1DialogueRecord] { guard let db = week1Database else { return [] }; return (try? db.week1Dialogues(day: day)) ?? [] }
    public func week1Cards(day: Int? = nil) -> [Week1CardRecord] { guard let db = week1Database else { return [] }; return (try? db.week1Cards(day: day)) ?? [] }
    public func week1Listening(meaningId: String? = nil) -> [Week1ListeningRecord] { guard let db = week1Database else { return [] }; return (try? db.week1Listening(meaningId: meaningId)) ?? [] }
    public func week1Transfers() -> [Week1TransferRecord] { guard let db = week1Database else { return [] }; return (try? db.week1Transfers()) ?? [] }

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
        ensureMediaCache().list.first { $0.id == id }
    }

    private func ensureMediaCache() -> (list: [MediaInfo], urls: [String: [URL]]) {
        cacheLock.lock()
        if let cachedAllMedia, let cachedMediaURLs {
            cacheLock.unlock()
            return (cachedAllMedia, cachedMediaURLs)
        }
        cacheLock.unlock()
        var seen = Set<String>()
        var list: [MediaInfo] = []
        var urls: [String: [URL]] = [:]
        for db in databases() {
            guard let items = try? db.allMedia() else { continue }
            for m in items {
                urls[m.id, default: []].append(db.mediaRoot.appendingPathComponent(m.relPath))
                if seen.insert(m.id).inserted { list.append(m) }
            }
        }
        cacheLock.lock()
        cachedAllMedia = list
        cachedMediaURLs = urls
        cacheLock.unlock()
        return (list, urls)
    }

    public func mediaFileURL(id: String) -> URL? {
        guard let candidates = ensureMediaCache().urls[id] else { return nil }
        return candidates.first { FileManager.default.fileExists(atPath: $0.path) }
    }

    public func allMedia() -> [MediaInfo] {
        ensureMediaCache().list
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

    private func ensureWordCache() -> ([WordEntry], [String: WordEntry]) {
        cacheLock.lock()
        if let cachedWordEntries, let cachedWordEntriesByID {
            cacheLock.unlock()
            return (cachedWordEntries, cachedWordEntriesByID)
        }
        cacheLock.unlock()
        var order: [String] = []
        var merged: [String: WordEntry] = [:]
        for db in databases() {
            guard let entries = try? db.allWordEntries() else { continue }
            for entry in entries {
                if merged[entry.id] == nil {
                    order.append(entry.id)
                    merged[entry.id] = entry
                } else {
                    var existing = merged[entry.id]!
                    Self.merge(entry: entry, into: &existing)
                    merged[entry.id] = existing
                }
            }
        }
        let list = order.compactMap { merged[$0] }
        cacheLock.lock()
        cachedWordEntries = list
        cachedWordEntriesByID = merged
        cacheLock.unlock()
        return (list, merged)
    }

    public func wordEntry(id: String) -> WordEntry? {
        ensureWordCache().1[id]
    }

    public func allWordEntries() -> [WordEntry] {
        ensureWordCache().0
    }

    public func entry(containingMeaningId meaningId: String) -> WordEntry? {
        for entry in allWordEntries() where entry.meanings.contains(where: { $0.id == meaningId }) {
            return entry
        }
        return nil
    }

    private static func merge(entry incoming: WordEntry, into existing: inout WordEntry) {
        for packId in incoming.sourcePackIds where !existing.sourcePackIds.contains(packId) {
            existing.sourcePackIds.append(packId)
        }
        if existing.audioId == nil { existing.audioId = incoming.audioId }
        if existing.ipaUs.isEmpty { existing.ipaUs = incoming.ipaUs }
        if existing.ipaUk == nil { existing.ipaUk = incoming.ipaUk }
        if existing.lemma.isEmpty { existing.lemma = incoming.lemma }
        let existingMeaningIDs = Set(existing.meanings.map { $0.id })
        var meanings = existing.meanings
        for m in incoming.meanings {
            if let idx = meanings.firstIndex(where: { $0.id == m.id }) {
                if meanings[idx].pos.isEmpty { meanings[idx].pos = m.pos }
                if meanings[idx].cn.isEmpty { meanings[idx].cn = m.cn }
                if meanings[idx].enGloss.isEmpty { meanings[idx].enGloss = m.enGloss }
                if meanings[idx].reviewStatus == nil { meanings[idx].reviewStatus = m.reviewStatus }
            } else if !existingMeaningIDs.contains(m.id) {
                meanings.append(m)
            }
        }
        existing.meanings = meanings
        for form in incoming.forms where !existing.forms.contains(where: { $0.form == form.form && $0.formType == form.formType }) {
            existing.forms.append(form)
        }
        for keyword in incoming.keywords where !existing.keywords.contains(keyword) {
            existing.keywords.append(keyword)
        }
        for phrase in incoming.phrases where !existing.phrases.contains(where: { $0.id == phrase.id }) {
            existing.phrases.append(phrase)
        }
        for example in incoming.examples where !existing.examples.contains(where: { $0.sentenceId == example.sentenceId }) {
            existing.examples.append(example)
        }
        if existing.sourceLessonId == nil { existing.sourceLessonId = incoming.sourceLessonId }
        if existing.reviewStatus == nil || existing.reviewStatus == "published" {
            if let status = incoming.reviewStatus, status != "published" { existing.reviewStatus = status }
        }
    }

    public func wordPool() -> [WordPoolItem] {
        var seen = Set<String>()
        var result: [WordPoolItem] = []
        for db in databases() {
            guard let items = try? db.wordPool() else { continue }
            for item in items where seen.insert(item.wordId).inserted {
                result.append(item)
            }
        }
        return result
    }

    public func lookup(_ query: String) -> DictionaryLookupResult {
        var combined = DictionaryLookupResult(query: query, normalized: WordNormalizer.normalize(query), matchedForm: nil, formExplanation: nil, entries: [], phrases: [], sentenceMatches: [], suggestions: [], pendingAvailable: true)
        for db in databases() {
            guard let r = try? db.lookup(query) else { continue }
            if combined.formExplanation == nil { combined.formExplanation = r.formExplanation; combined.matchedForm = r.matchedForm }
            for e in r.entries {
                if let idx = combined.entries.firstIndex(where: { $0.id == e.id }) {
                    Self.merge(entry: e, into: &combined.entries[idx])
                } else {
                    combined.entries.append(e)
                }
            }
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
