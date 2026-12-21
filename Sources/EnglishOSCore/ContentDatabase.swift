import Foundation
import GRDB

public struct PackDBInfo: Equatable, Sendable {
    public var packId: String
    public var packVersion: String
    public var formatVersion: Int
    public var minClientVersion: String
    public var title: String
    public var summary: String
    public var license: String
    public var attribution: String
    public var releasedAt: String
    public var contentVersionId: String
    public var ftsAvailable: Bool
    public var resourceType: String = "course"
}

public struct LessonInfo: Identifiable, Equatable, Sendable {
    public var id: String
    public var courseId: String
    public var seq: Int
    public var title: String
    public var goal: String
    public var objective: String
    public var minutes: Int
    public var kind: String
    public var primaryAbility: Ability
    public var prereq: [String]
    public var teaching: [TeachingItemRecord]
    public var explanation: String
    public var examTip: String
    public var nextHint: String
    public var installed: Bool
    public var isComprehensive: Bool { kind == "comprehensive" }
}

public struct CourseInfo: Identifiable, Equatable, Sendable {
    public var id: String
    public var stage: String
    public var seq: Int
    public var title: String
    public var summary: String
    public var installed: Bool
    public var kind: String
    public var lessons: [LessonInfo]
}

public struct QuestionInfo: Identifiable, Equatable, Sendable {
    public var id: String
    public var lessonId: String
    public var knowledgePointId: String
    public var ability: Ability
    public var kind: QuestionKind
    public var difficulty: String
    public var seq: Int
    public var sourceFamily: String
    public var variantRole: String
    public var status: String
    public var stem: String
    public var payload: QuestionPayload
    public var rubricVersion: String
}

public struct MediaInfo: Equatable, Sendable {
    public var id: String
    public var kind: String
    public var relPath: String
    public var voice: String?
    public var accent: String?
    public var durationMs: Int
    public var sha256: String
    public var bytes: Int
    public var mime: String
    public var text: String?
    public var sentenceId: String?
}

public struct KnowledgePointInfo: Equatable, Sendable {
    public var id: String
    public var lessonId: String
    public var ability: Ability
    public var title: String
    public var difficulty: String
    public var kind: String
    public var targetId: String?
}

public struct SentenceInfo: Equatable, Sendable {
    public var id: String
    public var text: String
    public var zh: String
    public var lessonId: String?
    public var role: String
    public var audioId: String?
    public var sourceId: String?
}

public struct WordMeaningInfo: Identifiable, Equatable, Sendable {
    public var id: String
    public var pos: String
    public var cn: String
    public var enGloss: String
    public var isPrimary: Bool
    public var reviewStatus: String? = nil
}

public struct WordFormInfo: Equatable, Sendable {
    public var form: String
    public var formType: String
    public var label: String {
        switch formType {
        case "past": return "过去式"
        case "past_participle": return "过去分词"
        case "gerund": return "现在分词"
        case "third_person": return "第三人称单数"
        case "plural": return "复数"
        case "comparative": return "比较级"
        case "superlative": return "最高级"
        default: return formType
        }
    }
}

public struct PhraseInfo: Identifiable, Equatable, Sendable {
    public var id: String
    public var text: String
    public var cn: String
    public var wordId: String?
    public var lessonId: String?
}

public struct WordExampleInfo: Equatable, Sendable {
    public var sentenceId: String
    public var en: String
    public var zh: String
    public var audioId: String?
    public var lessonId: String?
    public var role: String
}

public struct WordEntry: Identifiable, Equatable, Sendable {
    public var id: String
    public var lemma: String
    public var pos: String
    public var ipaUs: String
    public var ipaUk: String?
    public var audioId: String?
    public var meanings: [WordMeaningInfo]
    public var forms: [WordFormInfo]
    public var keywords: [String]
    public var phrases: [PhraseInfo]
    public var examples: [WordExampleInfo]
    public var sourceLessonId: String?
    public var sourcePackIds: [String] = []
    public var reviewStatus: String? = nil
}

public struct WordPoolItem: Equatable, Sendable {
    public var wordId: String
    public var lemma: String
    public var meaning: String
}

public struct DictionaryLookupResult: Equatable, Sendable {
    public var query: String
    public var normalized: String
    public var matchedForm: String?
    public var formExplanation: String?
    public var entries: [WordEntry]
    public var phrases: [PhraseInfo]
    public var sentenceMatches: [WordExampleInfo]
    public var suggestions: [String]
    public var pendingAvailable: Bool
}

public struct ContentDatabase: Sendable {
    public let queue: DatabaseQueue
    public let mediaRoot: URL
    public let info: PackDBInfo

    private func str(_ row: Row, _ col: String) -> String { let v: String? = row[col]; return v ?? "" }
    private func optStr(_ row: Row, _ col: String) -> String? { let v: String? = row[col]; return v }
    private func int(_ row: Row, _ col: String) -> Int { let v: Int? = row[col]; return v ?? 0 }

    public init(databaseURL: URL, mediaRoot: URL) throws {
        var config = Configuration()
        config.readonly = true
        let queue = try DatabaseQueue(path: databaseURL.path, configuration: config)
        self.queue = queue
        self.mediaRoot = mediaRoot
        func localStr(_ row: Row, _ col: String) -> String { let v: String? = row[col]; return v ?? "" }
        func localInt(_ row: Row, _ col: String) -> Int { let v: Int? = row[col]; return v ?? 0 }
        self.info = try queue.read { db in
            let rows = try Row.fetchAll(db, sql: "SELECT key, value FROM meta")
            var meta: [String: String] = [:]
            for r in rows { meta[localStr(r, "key")] = localStr(r, "value") }
            let packRows = try Row.fetchAll(db, sql: "SELECT * FROM resource_pack LIMIT 1")
            let p = packRows.first
            let resourceType: String
            if let p {
                resourceType = p.columnNames.contains("resource_type") ? localStr(p, "resource_type") : (meta["resource_type"] ?? "course")
            } else {
                resourceType = meta["resource_type"] ?? "course"
            }
            return PackDBInfo(
                packId: p.map { localStr($0, "pack_id") } ?? meta["pack_id"] ?? "",
                packVersion: p.map { localStr($0, "pack_version") } ?? meta["pack_version"] ?? "",
                formatVersion: p.map { localInt($0, "format_version") } ?? Int(meta["format_version"] ?? "1") ?? 1,
                minClientVersion: p.map { localStr($0, "min_client_version") } ?? "1.0.0",
                title: p.map { localStr($0, "title") } ?? "",
                summary: p.map { localStr($0, "summary") } ?? "",
                license: p.map { localStr($0, "license") } ?? "",
                attribution: p.map { localStr($0, "attribution") } ?? "",
                releasedAt: p.map { localStr($0, "released_at") } ?? "",
                contentVersionId: p.map { localStr($0, "content_version_id") } ?? "",
                ftsAvailable: (meta["fts5"] ?? "off") == "on",
                resourceType: resourceType.isEmpty ? "course" : resourceType
            )
        }
    }

    public func integrityCheck() throws -> Bool {
        try queue.read { db in
            let rows = try String.fetchAll(db, sql: "PRAGMA integrity_check")
            return rows == ["ok"]
        }
    }

    // MARK: - Courses & lessons

    private func lessonInfo(from row: Row) -> LessonInfo {
        let ability = Ability(rawValue: str(row, "primary_ability")) ?? .listening
        let prereq: [String] = optStr(row, "prereq_json").flatMap { JSONCoding.decode([String].self, fromString: $0) } ?? []
        let teaching: [TeachingItemRecord] = optStr(row, "teaching_json").flatMap { JSONCoding.decode([TeachingItemRecord].self, fromString: $0) } ?? []
        return LessonInfo(
            id: str(row, "id"), courseId: str(row, "course_id"), seq: int(row, "seq"), title: str(row, "title"),
            goal: str(row, "goal"), objective: str(row, "objective"), minutes: int(row, "minutes"),
            kind: str(row, "kind"), primaryAbility: ability, prereq: prereq, teaching: teaching,
            explanation: str(row, "explanation"), examTip: str(row, "exam_tip"), nextHint: str(row, "next_hint"),
            installed: int(row, "installed") != 0
        )
    }

    public func courseList() throws -> [CourseInfo] {
        try queue.read { db in
            let courses = try Row.fetchAll(db, sql: "SELECT * FROM course ORDER BY seq")
            let lessons = try Row.fetchAll(db, sql: "SELECT * FROM lesson ORDER BY course_id, seq")
            var grouped: [String: [LessonInfo]] = [:]
            for row in lessons {
                let lesson = self.lessonInfo(from: row)
                grouped[lesson.courseId, default: []].append(lesson)
            }
            return courses.map { row in
                let id = self.str(row, "id")
                return CourseInfo(id: id, stage: self.str(row, "stage"), seq: self.int(row, "seq"), title: self.str(row, "title"), summary: self.str(row, "summary"), installed: self.int(row, "installed") != 0, kind: self.str(row, "kind"), lessons: grouped[id] ?? [])
            }
        }
    }

    public func course(id: String) throws -> CourseInfo? {
        try courseList().first { $0.id == id }
    }

    public func lesson(id: String) throws -> LessonInfo? {
        try queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM lesson WHERE id = ?", arguments: [id]) else { return nil }
            return self.lessonInfo(from: row)
        }
    }

    public func installedCourses() throws -> [CourseInfo] {
        try courseList().filter { $0.installed }
    }

    // MARK: - Questions

    private func questionInfo(from row: Row) -> QuestionInfo {
        let payloadData = str(row, "payload_json")
        let payload = JSONCoding.decode(QuestionPayload.self, fromString: payloadData) ?? QuestionPayload()
        return QuestionInfo(
            id: str(row, "id"), lessonId: str(row, "lesson_id"), knowledgePointId: str(row, "knowledge_point_id"),
            ability: Ability(rawValue: str(row, "ability")) ?? .listening,
            kind: QuestionKind(rawValue: str(row, "kind")) ?? .listeningChoice,
            difficulty: str(row, "difficulty"), seq: int(row, "seq"), sourceFamily: str(row, "source_family"),
            variantRole: str(row, "variant_role"), status: str(row, "status"), stem: str(row, "stem"),
            payload: payload, rubricVersion: str(row, "rubric_version")
        )
    }

    public func question(id: String) throws -> QuestionInfo? {
        try queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM question WHERE id = ?", arguments: [id]) else { return nil }
            return self.questionInfo(from: row)
        }
    }

    public func questions(lessonId: String, kind: QuestionKind? = nil, variantRole: String = "check") throws -> [QuestionInfo] {
        try queue.read { db in
            var sql = "SELECT * FROM question WHERE lesson_id = ? AND variant_role = ? AND status = 'published'"
            var args: [DatabaseValueConvertible] = [lessonId, variantRole]
            if let kind {
                sql += " AND kind = ?"
                args.append(kind.rawValue)
            }
            sql += " ORDER BY kind, seq, id"
            return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(args)).map { self.questionInfo(from: $0) }
        }
    }

    public func allQuestions(kind: QuestionKind? = nil, variantRole: String = "check") throws -> [QuestionInfo] {
        try queue.read { db in
            var sql = "SELECT * FROM question WHERE variant_role = ? AND status = 'published'"
            var args: [DatabaseValueConvertible] = [variantRole]
            if let kind {
                sql += " AND kind = ?"
                args.append(kind.rawValue)
            }
            sql += " ORDER BY lesson_id, kind, seq, id"
            return try Row.fetchAll(db, sql: sql, arguments: StatementArguments(args)).map { self.questionInfo(from: $0) }
        }
    }

    public func knowledgePoint(id: String) throws -> KnowledgePointInfo? {
        try queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM knowledge_point WHERE id = ?", arguments: [id]) else { return nil }
            return KnowledgePointInfo(id: self.str(row, "id"), lessonId: self.str(row, "lesson_id"), ability: Ability(rawValue: self.str(row, "ability")) ?? .listening, title: self.str(row, "title"), difficulty: self.str(row, "difficulty"), kind: self.str(row, "kind"), targetId: self.optStr(row, "target_id"))
        }
    }

    public func knowledgePoints(lessonId: String) throws -> [KnowledgePointInfo] {
        try queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM knowledge_point WHERE lesson_id = ? ORDER BY id", arguments: [lessonId]).map { row in
                KnowledgePointInfo(id: self.str(row, "id"), lessonId: self.str(row, "lesson_id"), ability: Ability(rawValue: self.str(row, "ability")) ?? .listening, title: self.str(row, "title"), difficulty: self.str(row, "difficulty"), kind: self.str(row, "kind"), targetId: self.optStr(row, "target_id"))
            }
        }
    }

    // MARK: - Sentences & media

    public func sentence(id: String) throws -> SentenceInfo? {
        try queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM sentence WHERE id = ?", arguments: [id]) else { return nil }
            return SentenceInfo(id: self.str(row, "id"), text: self.str(row, "text"), zh: self.str(row, "zh"), lessonId: self.optStr(row, "lesson_id"), role: self.str(row, "role"), audioId: self.optStr(row, "audio_media_id"), sourceId: self.optStr(row, "source_id"))
        }
    }

    public func sentences(lessonId: String) throws -> [SentenceInfo] {
        try queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM sentence WHERE lesson_id = ? ORDER BY rowid", arguments: [lessonId]).map { row in
                SentenceInfo(id: self.str(row, "id"), text: self.str(row, "text"), zh: self.str(row, "zh"), lessonId: self.optStr(row, "lesson_id"), role: self.str(row, "role"), audioId: self.optStr(row, "audio_media_id"), sourceId: self.optStr(row, "source_id"))
            }
        }
    }

    public func media(id: String) throws -> MediaInfo? {
        try queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM media_resource WHERE id = ?", arguments: [id]) else { return nil }
            return MediaInfo(id: self.str(row, "id"), kind: self.str(row, "kind"), relPath: self.str(row, "rel_path"), voice: self.optStr(row, "voice"), accent: self.optStr(row, "accent"), durationMs: self.int(row, "duration_ms"), sha256: self.str(row, "sha256"), bytes: self.int(row, "bytes"), mime: self.str(row, "mime"), text: self.optStr(row, "text"), sentenceId: self.optStr(row, "sentence_id"))
        }
    }

    public func mediaFileURL(id: String) -> URL? {
        guard let media = try? self.media(id: id) else { return nil }
        let url = mediaRoot.appendingPathComponent(media.relPath)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    public func mediaFileURL(relPath: String) -> URL {
        mediaRoot.appendingPathComponent(relPath)
    }

    public func allMedia() throws -> [MediaInfo] {
        try queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM media_resource ORDER BY id").map { row in
                MediaInfo(id: self.str(row, "id"), kind: self.str(row, "kind"), relPath: self.str(row, "rel_path"), voice: self.optStr(row, "voice"), accent: self.optStr(row, "accent"), durationMs: self.int(row, "duration_ms"), sha256: self.str(row, "sha256"), bytes: self.int(row, "bytes"), mime: self.str(row, "mime"), text: self.optStr(row, "text"), sentenceId: self.optStr(row, "sentence_id"))
            }
        }
    }

    public func source(id: String) throws -> SourceRecord? {
        try queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM resource_source WHERE id = ?", arguments: [id]) else { return nil }
            return SourceRecord(id: self.str(row, "id"), title: self.str(row, "title"), organization: self.str(row, "organization"), url: self.str(row, "url"), license: self.str(row, "license"), attribution: self.str(row, "attribution"), notes: self.str(row, "notes"))
        }
    }

    public func allSources() throws -> [SourceRecord] {
        try queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM resource_source ORDER BY id").map { row in
                SourceRecord(id: self.str(row, "id"), title: self.str(row, "title"), organization: self.str(row, "organization"), url: self.str(row, "url"), license: self.str(row, "license"), attribution: self.str(row, "attribution"), notes: self.str(row, "notes"))
            }
        }
    }

    // MARK: - Dictionary

    public func wordEntry(id: String) throws -> WordEntry? {
        try queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM word WHERE id = ?", arguments: [id]) else { return nil }
            return try self.buildWordEntry(row: row, db: db)
        }
    }

    public func wordPool() throws -> [WordPoolItem] {
        try queue.read { db in
            try Row.fetchAll(db, sql: """
                SELECT w.id AS word_id, w.lemma AS lemma, m.cn AS cn
                FROM word w JOIN word_meaning m ON m.word_id = w.id
                WHERE m.is_primary = 1 ORDER BY w.id
                """).map { row in
                WordPoolItem(wordId: self.str(row, "word_id"), lemma: self.str(row, "lemma"), meaning: self.str(row, "cn"))
            }
        }
    }

    private func buildWordEntry(row: Row, db: Database) throws -> WordEntry {
        let id = str(row, "id")
        let meanings = try Row.fetchAll(db, sql: "SELECT * FROM word_meaning WHERE word_id = ? ORDER BY is_primary DESC, sense_order", arguments: [id]).map { r in
            WordMeaningInfo(id: self.str(r, "id"), pos: self.str(r, "pos"), cn: self.str(r, "cn"), enGloss: self.str(r, "en_gloss"), isPrimary: self.int(r, "is_primary") != 0, reviewStatus: r.columnNames.contains("review_status") ? self.optStr(r, "review_status") : nil)
        }
        let forms = try Row.fetchAll(db, sql: "SELECT * FROM word_form WHERE word_id = ? ORDER BY rowid", arguments: [id]).map { r in
            WordFormInfo(form: self.str(r, "form"), formType: self.str(r, "form_type"))
        }
        let keywords = try String.fetchAll(db, sql: "SELECT DISTINCT k.keyword FROM word_keyword k JOIN word_meaning m ON m.id = k.meaning_id WHERE m.word_id = ? ORDER BY k.weight DESC, k.keyword", arguments: [id])
        let phrases = try Row.fetchAll(db, sql: "SELECT * FROM phrase WHERE word_id = ? ORDER BY rowid", arguments: [id]).map { r in
            PhraseInfo(id: self.str(r, "id"), text: self.str(r, "text"), cn: self.str(r, "cn"), wordId: self.optStr(r, "word_id"), lessonId: self.optStr(r, "lesson_id"))
        }
        let examples = try Row.fetchAll(db, sql: """
            SELECT s.id AS sid, s.text AS text, s.zh AS zh, s.audio_media_id AS audio_id, s.lesson_id AS lesson_id, s.role AS role
            FROM word_example e JOIN sentence s ON s.id = e.sentence_id
            WHERE e.word_id = ? AND s.role IN ('teaching','example')
              AND s.id NOT GLOB 's.ex.model*' ORDER BY e.rowid
            """, arguments: [id]).map { r in
            WordExampleInfo(sentenceId: self.str(r, "sid"), en: self.str(r, "text"), zh: self.str(r, "zh"), audioId: self.optStr(r, "audio_id"), lessonId: self.optStr(r, "lesson_id"), role: self.str(r, "role"))
        }
        return WordEntry(
            id: id, lemma: str(row, "lemma"), pos: str(row, "pos"), ipaUs: str(row, "ipa_us"), ipaUk: optStr(row, "ipa_uk"),
            audioId: optStr(row, "audio_media_id"), meanings: meanings, forms: forms, keywords: keywords, phrases: phrases,
            examples: examples, sourceLessonId: examples.compactMap { $0.lessonId }.first,
            sourcePackIds: info.packId.isEmpty ? [] : [info.packId],
            reviewStatus: row.columnNames.contains("review_status") ? optStr(row, "review_status") : nil
        )
    }

    public func allWordEntries() throws -> [WordEntry] {
        try queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM word ORDER BY id").map { try self.buildWordEntry(row: $0, db: db) }
        }
    }

    public func lookup(_ rawQuery: String) throws -> DictionaryLookupResult {
        let normalized = WordNormalizer.normalize(rawQuery)
        var result = DictionaryLookupResult(query: rawQuery, normalized: normalized, matchedForm: nil, formExplanation: nil, entries: [], phrases: [], sentenceMatches: [], suggestions: [], pendingAvailable: false)
        guard !normalized.isEmpty else { return result }

        let hasCJK = normalized.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }

        try queue.read { db in
            if hasCJK {
                // 中文释义：优先直接命中关键词表，再回退到释义包含匹配
                var meaningIDs: [String] = []
                let exact = try String.fetchAll(db, sql: "SELECT meaning_id FROM word_keyword WHERE keyword = ? ORDER BY weight DESC", arguments: [normalized])
                meaningIDs.append(contentsOf: exact)
                if meaningIDs.isEmpty {
                    let prefix = try String.fetchAll(db, sql: "SELECT meaning_id FROM word_keyword WHERE keyword LIKE ? ORDER BY weight DESC, length(keyword) LIMIT 20", arguments: [normalized + "%"])
                    meaningIDs.append(contentsOf: prefix)
                }
                if meaningIDs.isEmpty && normalized.count >= 1 {
                    let contains = try String.fetchAll(db, sql: "SELECT meaning_id FROM word_keyword WHERE keyword LIKE ? ORDER BY weight DESC, length(keyword) LIMIT 20", arguments: ["%" + normalized + "%"])
                    meaningIDs.append(contentsOf: contains)
                }
                let wordIDsByMeaning = try String.fetchAll(db, sql: "SELECT word_id FROM word_meaning WHERE cn LIKE ? ORDER BY sense_order LIMIT 20", arguments: ["%" + normalized + "%"])
                var seen = Set<String>()
                var wordIDs: [String] = []
                for mid in meaningIDs {
                    if let wid = try String.fetchOne(db, sql: "SELECT word_id FROM word_meaning WHERE id = ?", arguments: [mid]), !seen.contains(wid) {
                        seen.insert(wid); wordIDs.append(wid)
                    }
                }
                for wid in wordIDsByMeaning where !seen.contains(wid) {
                    seen.insert(wid); wordIDs.append(wid)
                }
                for wid in wordIDs {
                    if let row = try Row.fetchOne(db, sql: "SELECT * FROM word WHERE id = ?", arguments: [wid]) {
                        result.entries.append(try self.buildWordEntry(row: row, db: db))
                    }
                }
                if result.entries.isEmpty {
                    result.suggestions = try self.suggestWords(db, prefix: normalized, limit: 6).map { self.lemmaOf($0, db: db) }
                }
            } else {
                let phraseRows = try Row.fetchAll(db, sql: "SELECT * FROM phrase WHERE lower(text) = ?", arguments: [normalized])
                for r in phraseRows {
                    result.phrases.append(PhraseInfo(id: self.str(r, "id"), text: self.str(r, "text"), cn: self.str(r, "cn"), wordId: self.optStr(r, "word_id"), lessonId: self.optStr(r, "lesson_id")))
                    if let wid = self.optStr(r, "word_id"), !result.entries.contains(where: { $0.id == wid }), let row = try Row.fetchOne(db, sql: "SELECT * FROM word WHERE id = ?", arguments: [wid]) {
                        result.entries.append(try self.buildWordEntry(row: row, db: db))
                    }
                }

                // 精确原形
                if let row = try Row.fetchOne(db, sql: "SELECT * FROM word WHERE lower(lemma) = ?", arguments: [normalized]) {
                    result.entries.append(try self.buildWordEntry(row: row, db: db))
                } else {
                    // 词形映射
                    let formRows = try Row.fetchAll(db, sql: "SELECT f.word_id, f.form, f.form_type, w.lemma FROM word_form f JOIN word w ON w.id = f.word_id WHERE lower(f.form) = ?", arguments: [normalized])
                    if let first = formRows.first {
                        let lemma = self.str(first, "lemma")
                        let types = formRows.filter { self.str($0, "word_id") == self.str(first, "word_id") }.map { self.str($0, "form_type") }
                        result.matchedForm = self.str(first, "form")
                        result.formExplanation = Self.formExplanation(form: self.str(first, "form"), lemma: lemma, types: types)
                        let wid = self.str(first, "word_id")
                        if let row = try Row.fetchOne(db, sql: "SELECT * FROM word WHERE id = ?", arguments: [wid]) {
                            result.entries.append(try self.buildWordEntry(row: row, db: db))
                        }
                    }
                }

                // 多词查询未命中短语时，尝试首词
                if result.entries.isEmpty && normalized.contains(" ") {
                    let tokens = normalized.split(separator: " ").map(String.init)
                    for token in tokens {
                        if let row = try Row.fetchOne(db, sql: "SELECT * FROM word WHERE lower(lemma) = ?", arguments: [token]) {
                            result.entries.append(try self.buildWordEntry(row: row, db: db))
                            break
                        }
                        if let row = try Row.fetchOne(db, sql: "SELECT f.word_id FROM word_form f WHERE lower(f.form) = ?", arguments: [token]),
                           let wid = self.optStr(row, "word_id"),
                           let wordRow = try Row.fetchOne(db, sql: "SELECT * FROM word WHERE id = ?", arguments: [wid]) {
                            result.entries.append(try self.buildWordEntry(row: wordRow, db: db))
                            break
                        }
                    }
                }

                // 前缀近似词
                if result.entries.isEmpty && result.phrases.isEmpty {
                    result.suggestions = try self.suggestWords(db, prefix: normalized, limit: 6).map { self.lemmaOf($0, db: db) }
                }

                // 例句辅助检索（较短查询）
                if normalized.count >= 3 {
                    var collected: [WordExampleInfo] = []
                    var seenSentences = Set<String>()
                    if self.info.ftsAvailable {
                        let terms = normalized.split(separator: " ").map { "\"\($0)\"*" }.joined(separator: " ")
                        if let ftsRows = try? Row.fetchAll(db, sql: "SELECT s.id AS sid, s.text AS text, s.zh AS zh, s.audio_media_id AS audio_id, s.lesson_id AS lesson_id, s.role AS role FROM sentence_fts f JOIN sentence s ON s.rowid = f.rowid WHERE sentence_fts MATCH ? AND s.role IN ('teaching','example') AND s.id NOT GLOB 's.ex.model*' LIMIT 4", arguments: [terms]) {
                            for r in ftsRows {
                                let sid = self.str(r, "sid")
                                if seenSentences.insert(sid).inserted {
                                    collected.append(WordExampleInfo(sentenceId: sid, en: self.str(r, "text"), zh: self.str(r, "zh"), audioId: self.optStr(r, "audio_id"), lessonId: self.optStr(r, "lesson_id"), role: self.str(r, "role")))
                                }
                            }
                        }
                    }
                    let likeRows = try Row.fetchAll(db, sql: "SELECT id, text, zh, audio_media_id, lesson_id, role FROM sentence WHERE role IN ('teaching','example') AND id NOT GLOB 's.ex.model*' AND lower(text) LIKE ? ORDER BY rowid LIMIT 4", arguments: ["%" + normalized + "%"])
                    for r in likeRows {
                        let sid = self.str(r, "id")
                        if seenSentences.insert(sid).inserted {
                            collected.append(WordExampleInfo(sentenceId: sid, en: self.str(r, "text"), zh: self.str(r, "zh"), audioId: self.optStr(r, "audio_id"), lessonId: self.optStr(r, "lesson_id"), role: self.str(r, "role")))
                        }
                    }
                    result.sentenceMatches = Array(collected.prefix(4))
                }
            }
        }
        result.pendingAvailable = result.entries.isEmpty && result.phrases.isEmpty
        return result
    }

    private func suggestWords(_ db: Database, prefix: String, limit: Int) throws -> [String] {
        try String.fetchAll(db, sql: "SELECT id FROM word WHERE lower(lemma) LIKE ? ORDER BY length(lemma), lemma LIMIT ?", arguments: [prefix + "%", limit])
    }

    private func lemmaOf(_ wordID: String, db: Database) -> String {
        (try? String.fetchOne(db, sql: "SELECT lemma FROM word WHERE id = ?", arguments: [wordID])) ?? wordID
    }

    public static func formExplanation(form: String, lemma: String, types: [String]) -> String {
        let labels: [String: String] = ["past": "过去式", "past_participle": "过去分词", "gerund": "现在分词", "third_person": "第三人称单数", "plural": "复数", "comparative": "比较级", "superlative": "最高级"]
        let ordered = ["third_person", "past", "past_participle", "gerund", "plural", "comparative", "superlative"].filter { types.contains($0) }.map { labels[$0] ?? $0 }
        let joined = ordered.isEmpty ? "变形" : ordered.joined(separator: "或")
        return "“\(form)” 是 \(lemma) 的\(joined)。"
    }
}
