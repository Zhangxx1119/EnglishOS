import Foundation
import GRDB

public enum WordbookError: Error, LocalizedError, Equatable {
    case emptyLemma
    case emptyMeaning
    case tooLong(String)
    case duplicateUserWord
    case duplicateBuiltinWord
    case wordNotFound
    case attemptNotFound
    case alreadySubmitted
    case emptyAnswer

    public var errorDescription: String? {
        switch self {
        case .emptyLemma: return "请填写单词"
        case .emptyMeaning: return "请填写中文释义"
        case .tooLong(let field): return "\(field)内容过长"
        case .duplicateUserWord: return "这个词已经在我的词书里了"
        case .duplicateBuiltinWord: return "教材词库已收录这个词，可在「单词与词组」里加入复习"
        case .wordNotFound: return "找不到对应的词卡"
        case .attemptNotFound: return "找不到这次单词练习"
        case .alreadySubmitted: return "这次单词练习已经提交"
        case .emptyAnswer: return "先写出或选出你的答案"
        }
    }
}

public struct UserWordRow: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var wordId: String
    public var lemma: String
    public var pos: String
    public var phonetic: String
    public var meaning: String
    public var example: String
    public var exampleZh: String
    public var source: String
    public var createdAt: Double
    public var updatedAt: Double
}

public struct WordStudyCard: Identifiable, Equatable, Sendable {
    public var wordId: String
    public var lemma: String
    public var pos: String
    public var phonetic: String
    public var meaning: String
    public var example: String
    public var exampleZh: String
    public var audioId: String?
    public var source: String
    public var id: String { wordId }
    public var isUserWord: Bool { source == "user" }
}

public enum WordQuizMode: String, Equatable, Sendable {
    case recognition
    case spelling

    public var displayName: String {
        switch self {
        case .recognition: return "看词选义"
        case .spelling: return "看义拼写"
        }
    }
}

public struct WordAttemptStart: Equatable, Sendable {
    public var attemptId: String
    public var card: WordStudyCard
    public var mode: WordQuizMode
    public var options: [String]
    public var correctIndex: Int?
    public var isNew: Bool
    public var isReview: Bool
}

public struct WordStudyOutcome: Equatable, Sendable {
    public var attemptId: String
    public var wordId: String
    public var card: WordStudyCard
    public var mode: WordQuizMode
    public var selfRating: String
    public var classification: Classification
    public var correct: Bool?
    public var answer: String
    public var headline: String
    public var body: String
    public var nextDueDay: String?
    public var intervalDays: Int
}

public struct WordReviewEntry: Identifiable, Equatable, Sendable {
    public var id: Int64 { task.id }
    public var task: ReviewTaskRow
    public var card: WordStudyCard
}

public struct WordStudyOverview: Equatable, Sendable {
    public var newCards: [WordStudyCard]
    public var dueEntries: [WordReviewEntry]
    public var totalNewWords: Int
    public var newLearnedToday: Int
    public var dailyNewLimit: Int
    public var dueCount: Int
    public var upcomingCount: Int
    public var activeWordCount: Int
    public var totalUserWords: Int
}

public struct WordStudyStats: Equatable, Sendable {
    public var attempts: Int
    public var independent: Int
    public var retry: Int
    public var wordsStudied: Int
    public var masteredWords: Int
    public var learningWords: Int
    public var dueToday: Int
    public var activeReviews: Int
}

public enum WordImportStatus: String, Equatable, Sendable {
    case new
    case duplicateInFile
    case duplicateExisting
    case duplicateBuiltin
    case invalid

    public var label: String {
        switch self {
        case .new: return "可导入"
        case .duplicateInFile: return "文件内重复"
        case .duplicateExisting: return "词书中已有"
        case .duplicateBuiltin: return "教材已收录"
        case .invalid: return "格式有误"
        }
    }
}

public struct WordImportRow: Identifiable, Equatable, Sendable {
    public var line: Int
    public var lemma: String
    public var pos: String
    public var phonetic: String
    public var meaning: String
    public var example: String
    public var exampleZh: String
    public var status: WordImportStatus
    public var note: String
    public var id: Int { line }
}

public struct WordImportPreview: Equatable, Sendable {
    public var rows: [WordImportRow]
    public var newCount: Int
    public var duplicateCount: Int
    public var invalidCount: Int
    public var totalRows: Int
}

/// 个人词书与记单词流程：用户词条存入个人学习库，内置词卡仍由课包提供。
/// 单词作答以 target_kind = "word" 写入 knowledge_mastery / review_task，复用同一套复习调度。
public final class WordbookService {
    public let userDB: UserDatabase

    public init(userDB: UserDatabase) {
        self.userDB = userDB
    }

    private static let wordAbility = "reading"
    private static let wordDifficulty = "basic"
    private static let defaultDailyNewLimit = 10

    private func str(_ row: Row, _ col: String) -> String { let v: String? = row[col]; return v ?? "" }
    private func optStr(_ row: Row, _ col: String) -> String? { let v: String? = row[col]; return v }
    private func int(_ row: Row, _ col: String) -> Int { let v: Int? = row[col]; return v ?? 0 }

    // MARK: - Normalization & ids

    public static func lemmaKey(_ raw: String) -> String {
        WordNormalizer.normalize(raw)
    }

    public static func canonicalWordId(for lemma: String) -> String {
        let key = lemmaKey(lemma)
        return "uw." + String(Hashing.sha256Hex(Data(key.utf8)).prefix(12))
    }

    private func row(from row: Row) -> UserWordRow {
        let id: Int64 = row["id"] ?? 0
        let created: Double = row["created_at"] ?? 0
        let updated: Double = row["updated_at"] ?? 0
        return UserWordRow(
            id: id, wordId: str(row, "word_id"), lemma: str(row, "lemma"), pos: str(row, "pos"),
            phonetic: str(row, "phonetic"), meaning: str(row, "meaning"), example: str(row, "example"),
            exampleZh: str(row, "example_zh"), source: str(row, "source"), createdAt: created, updatedAt: updated
        )
    }

    // MARK: - User word queries

    public func userWords() -> [UserWordRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM user_word ORDER BY created_at, id").map { self.row(from: $0) }
        }) ?? []
    }

    public func userWord(wordId: String) -> UserWordRow? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM user_word WHERE word_id = ?", arguments: [wordId]) else { return nil }
            return self.row(from: row)
        }
    }

    public func card(for row: UserWordRow) -> WordStudyCard {
        WordStudyCard(
            wordId: row.wordId, lemma: row.lemma, pos: row.pos, phonetic: row.phonetic, meaning: row.meaning,
            example: row.example, exampleZh: row.exampleZh, audioId: nil, source: "user"
        )
    }

    public func wordCard(for targetId: String, catalog: ContentCatalog) -> WordStudyCard? {
        if targetId.hasPrefix("uw.") {
            guard let row = userWord(wordId: targetId) else { return nil }
            return card(for: row)
        }
        guard let entry = catalog.wordEntry(id: targetId) else { return nil }
        let primary = entry.meanings.first { $0.isPrimary } ?? entry.meanings.first
        let example = entry.examples.first
        return WordStudyCard(
            wordId: entry.id, lemma: entry.lemma, pos: entry.pos, phonetic: entry.ipaUs,
            meaning: primary?.cn ?? "", example: example?.en ?? "", exampleZh: example?.zh ?? "",
            audioId: entry.audioId, source: "course"
        )
    }

    private func builtinLemmaKeys(_ catalog: ContentCatalog) -> Set<String> {
        Set(catalog.wordPool().map { Self.lemmaKey($0.lemma) })
    }

    private func validateFields(lemma: String, pos: String, phonetic: String, meaning: String, example: String, exampleZh: String) throws -> (lemma: String, pos: String, phonetic: String, meaning: String, example: String, exampleZh: String) {
        let lemma = lemma.trimmingCharacters(in: .whitespacesAndNewlines)
        let pos = pos.trimmingCharacters(in: .whitespacesAndNewlines)
        let phonetic = phonetic.trimmingCharacters(in: .whitespacesAndNewlines)
        let meaning = meaning.trimmingCharacters(in: .whitespacesAndNewlines)
        let example = example.trimmingCharacters(in: .whitespacesAndNewlines)
        let exampleZh = exampleZh.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !lemma.isEmpty else { throw WordbookError.emptyLemma }
        guard !meaning.isEmpty else { throw WordbookError.emptyMeaning }
        if lemma.count > 80 { throw WordbookError.tooLong("单词") }
        if meaning.count > 400 { throw WordbookError.tooLong("中文释义") }
        if phonetic.count > 120 { throw WordbookError.tooLong("音标") }
        if example.count > 600 { throw WordbookError.tooLong("例句") }
        if exampleZh.count > 600 { throw WordbookError.tooLong("例句翻译") }
        if pos.count > 30 { throw WordbookError.tooLong("词性") }
        return (lemma, pos, phonetic, meaning, example, exampleZh)
    }

    @discardableResult
    public func addUserWord(lemma: String, phonetic: String = "", meaning: String, example: String = "", exampleZh: String = "", pos: String = "", source: String = "manual", catalog: ContentCatalog, now: Date = Date()) throws -> UserWordRow {
        let clean = try validateFields(lemma: lemma, pos: pos, phonetic: phonetic, meaning: meaning, example: example, exampleZh: exampleZh)
        let key = Self.lemmaKey(clean.lemma)
        if builtinLemmaKeys(catalog).contains(key) { throw WordbookError.duplicateBuiltinWord }
        let existing = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM user_word WHERE lemma_key = ?", arguments: [key]) ?? 0
        }) ?? 0
        if existing > 0 { throw WordbookError.duplicateUserWord }
        let wordId = Self.canonicalWordId(for: clean.lemma)
        let ts = now.timeIntervalSince1970
        try userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO user_word(word_id, lemma, lemma_key, pos, phonetic, meaning, example, example_zh, source, created_at, updated_at)
                VALUES (?,?,?,?,?,?,?,?,?,?,?)
                """, arguments: [wordId, clean.lemma, key, clean.pos, clean.phonetic, clean.meaning, clean.example, clean.exampleZh, source, ts, ts])
        }
        guard let row = userWord(wordId: wordId) else { throw WordbookError.wordNotFound }
        return row
    }

    public func removeUserWord(wordId: String) {
        guard wordId.hasPrefix("uw.") else { return }
        try? userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM word_study_attempt WHERE word_id = ?", arguments: [wordId])
            try db.execute(sql: "DELETE FROM review_task WHERE target_kind = 'word' AND target_id = ?", arguments: [wordId])
            try db.execute(sql: "DELETE FROM knowledge_mastery WHERE target_kind = 'word' AND target_id = ?", arguments: [wordId])
            try db.execute(sql: "DELETE FROM favorite WHERE kind = 'word' AND ref_id = ?", arguments: [wordId])
            try db.execute(sql: "DELETE FROM note WHERE ref_kind = 'word' AND ref_id = ?", arguments: [wordId])
            try db.execute(sql: "DELETE FROM user_word WHERE word_id = ?", arguments: [wordId])
        }
    }

    // MARK: - Lookup

    public func lookupUserWords(_ rawQuery: String) -> [WordEntry] {
        let normalized = WordNormalizer.normalize(rawQuery)
        guard !normalized.isEmpty else { return [] }
        let hasCJK = normalized.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
        let words = userWords()
        let matched: [UserWordRow]
        if hasCJK {
            let lower = normalized.lowercased()
            let exact = words.filter { $0.meaning.lowercased() == lower }
            let contains = words.filter { $0.meaning.lowercased().contains(lower) && $0.meaning.lowercased() != lower }
            matched = exact + contains
        } else {
            let exact = words.filter { Self.lemmaKey($0.lemma) == normalized }
            let prefix = words.filter { Self.lemmaKey($0.lemma).hasPrefix(normalized) && Self.lemmaKey($0.lemma) != normalized }
            let contains = words.filter {
                let key = Self.lemmaKey($0.lemma)
                return key.contains(normalized) && !key.hasPrefix(normalized)
            }
            matched = exact + prefix + contains
        }
        return matched.map { entry(for: $0) }
    }

    private func entry(for w: UserWordRow) -> WordEntry {
        let examples: [WordExampleInfo]
        if !w.example.isEmpty {
            examples = [WordExampleInfo(sentenceId: "uw.ex.\(w.wordId)", en: w.example, zh: w.exampleZh, audioId: nil, lessonId: nil, role: "example")]
        } else {
            examples = []
        }
        let pos = w.pos.isEmpty ? "word" : w.pos
        return WordEntry(
            id: w.wordId, lemma: w.lemma, pos: pos, ipaUs: w.phonetic, ipaUk: nil, audioId: nil,
            meanings: [WordMeaningInfo(id: "wm.\(w.wordId).1", pos: pos, cn: w.meaning, enGloss: "", isPrimary: true)],
            forms: [], keywords: [], phrases: [], examples: examples, sourceLessonId: nil
        )
    }

    public func wordEntry(wordId: String) -> WordEntry? {
        guard let w = userWord(wordId: wordId) else { return nil }
        return entry(for: w)
    }

    // MARK: - Import parsing

    private static let headerAliases: [String: Set<String>] = [
        "lemma": ["word", "单词", "英文", "词汇", "单词/词组", "term"],
        "phonetic": ["phonetic", "音标", "ipa"],
        "meaning": ["meaning", "中文", "释义", "中文释义", "解释", "翻译", "词义"],
        "example": ["example", "例句"],
        "exampleZh": ["translation", "example_zh", "例句翻译", "例句中文", "例句译文", "译文"],
        "pos": ["pos", "词性"]
    ]

    private static func splitLine(_ line: String, delimiter: Character) -> [String] {
        if delimiter == "\t" { return line.components(separatedBy: "\t") }
        let chars = Array(line)
        var cells: [String] = []
        var current = ""
        var inQuotes = false
        var i = 0
        while i < chars.count {
            let c = chars[i]
            if inQuotes {
                if c == "\"" {
                    if i + 1 < chars.count, chars[i + 1] == "\"" {
                        current.append("\"")
                        i += 1
                    } else {
                        inQuotes = false
                    }
                } else {
                    current.append(c)
                }
            } else if c == "\"" && current.isEmpty {
                inQuotes = true
            } else if c == "," {
                cells.append(current)
                current = ""
            } else {
                current.append(c)
            }
            i += 1
        }
        cells.append(current)
        return cells
    }

    private static func headerMap(for cells: [String]) -> [String: Int]? {
        var map: [String: Int] = [:]
        for (idx, raw) in cells.enumerated() {
            let key = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().replacingOccurrences(of: " ", with: "")
            for (field, aliases) in headerAliases where aliases.contains(key) {
                if map[field] == nil { map[field] = idx }
            }
        }
        guard map["lemma"] != nil, map["meaning"] != nil else { return nil }
        return map
    }

    private static func cell(_ cells: [String], _ index: Int?) -> String {
        guard let index, index >= 0, index < cells.count else { return "" }
        return cells[index].trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public func previewImport(text: String, catalog: ContentCatalog) -> WordImportPreview {
        var cleaned = text
        while cleaned.hasPrefix("\u{FEFF}") { cleaned.removeFirst() }
        cleaned = cleaned.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
        let rawLines = cleaned.components(separatedBy: "\n")
        let delimiter: Character = rawLines.contains(where: { $0.contains("\t") }) ? "\t" : ","
        let builtinKeys = builtinLemmaKeys(catalog)
        let existingKeys = Set(userWords().map { Self.lemmaKey($0.lemma) })
        var seenKeys: [String: Int] = [:]
        var rows: [WordImportRow] = []
        var header: [String: Int]?
        var headerChecked = false

        for (idx, rawLine) in rawLines.enumerated() {
            let lineNo = idx + 1
            let cells = Self.splitLine(rawLine, delimiter: delimiter)
            if cells.allSatisfy({ $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) { continue }
            if !headerChecked {
                headerChecked = true
                if let map = Self.headerMap(for: cells) {
                    header = map
                    continue
                }
            }
            let lemmaRaw: String
            let posRaw: String
            let phoneticRaw: String
            let meaningRaw: String
            let exampleRaw: String
            let exampleZhRaw: String
            if let header {
                lemmaRaw = Self.cell(cells, header["lemma"])
                posRaw = Self.cell(cells, header["pos"])
                phoneticRaw = Self.cell(cells, header["phonetic"])
                meaningRaw = Self.cell(cells, header["meaning"])
                exampleRaw = Self.cell(cells, header["example"])
                exampleZhRaw = Self.cell(cells, header["exampleZh"])
            } else {
                lemmaRaw = Self.cell(cells, 0)
                posRaw = ""
                switch cells.count {
                case 0, 1:
                    phoneticRaw = ""
                    meaningRaw = ""
                    exampleRaw = ""
                    exampleZhRaw = ""
                case 2:
                    phoneticRaw = ""
                    meaningRaw = Self.cell(cells, 1)
                    exampleRaw = ""
                    exampleZhRaw = ""
                case 3:
                    phoneticRaw = Self.cell(cells, 1)
                    meaningRaw = Self.cell(cells, 2)
                    exampleRaw = ""
                    exampleZhRaw = ""
                case 4:
                    phoneticRaw = Self.cell(cells, 1)
                    meaningRaw = Self.cell(cells, 2)
                    exampleRaw = Self.cell(cells, 3)
                    exampleZhRaw = ""
                default:
                    phoneticRaw = Self.cell(cells, 1)
                    meaningRaw = Self.cell(cells, 2)
                    exampleRaw = Self.cell(cells, 3)
                    exampleZhRaw = Self.cell(cells, 4)
                }
            }
            if lemmaRaw.isEmpty && meaningRaw.isEmpty && phoneticRaw.isEmpty && exampleRaw.isEmpty { continue }

            let status: WordImportStatus
            let note: String
            if let issue = Self.validationIssue(lemma: lemmaRaw, pos: posRaw, phonetic: phoneticRaw, meaning: meaningRaw, example: exampleRaw, exampleZh: exampleZhRaw) {
                status = .invalid
                note = issue
            } else {
                let key = Self.lemmaKey(lemmaRaw)
                if let firstLine = seenKeys[key] {
                    status = .duplicateInFile
                    note = "与第 \(firstLine) 行重复"
                } else {
                    seenKeys[key] = lineNo
                    if existingKeys.contains(key) {
                        status = .duplicateExisting
                        note = "词书中已有"
                    } else if builtinKeys.contains(key) {
                        status = .duplicateBuiltin
                        note = "教材词库已收录，可在「单词与词组」加入复习"
                    } else {
                        status = .new
                        note = "可导入"
                    }
                }
            }
            rows.append(WordImportRow(line: lineNo, lemma: lemmaRaw, pos: posRaw, phonetic: phoneticRaw, meaning: meaningRaw, example: exampleRaw, exampleZh: exampleZhRaw, status: status, note: note))
        }

        let newCount = rows.filter { $0.status == .new }.count
        let invalidCount = rows.filter { $0.status == .invalid }.count
        let duplicateCount = rows.count - newCount - invalidCount
        return WordImportPreview(rows: rows, newCount: newCount, duplicateCount: duplicateCount, invalidCount: invalidCount, totalRows: rows.count)
    }

    private static func validationIssue(lemma: String, pos: String, phonetic: String, meaning: String, example: String, exampleZh: String) -> String? {
        if lemma.isEmpty { return "缺少单词" }
        if meaning.isEmpty { return "缺少中文释义" }
        if lemma.count > 80 { return "单词超过 80 个字符" }
        if meaning.count > 400 { return "中文释义超过 400 个字符" }
        if phonetic.count > 120 { return "音标超过 120 个字符" }
        if example.count > 600 { return "例句超过 600 个字符" }
        if exampleZh.count > 600 { return "例句翻译超过 600 个字符" }
        if pos.count > 30 { return "词性超过 30 个字符" }
        return nil
    }

    @discardableResult
    public func commitImport(_ preview: WordImportPreview, catalog: ContentCatalog, now: Date = Date()) -> Int {
        let builtinKeys = builtinLemmaKeys(catalog)
        let ts = now.timeIntervalSince1970
        var inserted = 0
        try? userDB.queue.write { db in
            for row in preview.rows where row.status == .new {
                guard Self.validationIssue(lemma: row.lemma, pos: row.pos, phonetic: row.phonetic, meaning: row.meaning, example: row.example, exampleZh: row.exampleZh) == nil else { continue }
                let key = Self.lemmaKey(row.lemma)
                if builtinKeys.contains(key) { continue }
                let existing = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM user_word WHERE lemma_key = ?", arguments: [key]) ?? 0
                if existing > 0 { continue }
                let wordId = Self.canonicalWordId(for: row.lemma)
                try db.execute(sql: """
                    INSERT OR IGNORE INTO user_word(word_id, lemma, lemma_key, pos, phonetic, meaning, example, example_zh, source, created_at, updated_at)
                    VALUES (?,?,?,?,?,?,?,?,?,?,?)
                    """, arguments: [wordId, row.lemma, key, row.pos, row.phonetic, row.meaning, row.example, row.exampleZh, "import", ts, ts])
                if db.changesCount > 0 { inserted += 1 }
            }
        }
        return inserted
    }

    // MARK: - Study flow

    private func masteryRow(wordId: String) -> MasteryRow? {
        try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: """
                SELECT m.*, r.due_day AS review_due_day, r.reason AS review_reason
                FROM knowledge_mastery m
                LEFT JOIN review_task r ON r.target_kind = m.target_kind AND r.target_id = m.target_id AND r.ability = m.ability AND r.difficulty = m.difficulty AND r.state IN ('active','suspended')
                WHERE m.target_kind = 'word' AND m.target_id = ? AND m.ability = ? AND m.difficulty = ?
                """, arguments: [wordId, Self.wordAbility, Self.wordDifficulty]) else { return nil }
            let level = MasteryLevel(rawValue: self.str(row, "level")) ?? .unseen
            let due: String? = self.optStr(row, "review_due_day")
            let reason: String = self.optStr(row, "review_reason") ?? ""
            return MasteryRow(
                targetKind: self.str(row, "target_kind"), targetId: self.str(row, "target_id"), ability: self.str(row, "ability"), difficulty: self.str(row, "difficulty"),
                level: level, intervalDays: self.int(row, "interval_days"), independentCount: self.int(row, "independent_count"), assistedCount: self.int(row, "assisted_count"),
                retryCount: self.int(row, "retry_count"), notEvaluatedCount: self.int(row, "not_evaluated_count"), lastEffectiveDay: self.optStr(row, "last_effective_day"),
                dueDay: due, reason: reason, lastScenario: self.optStr(row, "last_scenario")
            )
        }
    }

    private func hasActiveWordTask(wordId: String) -> Bool {
        let count = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task WHERE target_kind = 'word' AND target_id = ? AND state IN ('active','suspended')", arguments: [wordId]) ?? 0
        }) ?? 0
        return count > 0
    }

    private func hasSubmittedAttempts(wordId: String) -> Bool {
        let count = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM word_study_attempt WHERE word_id = ? AND submitted_at IS NOT NULL", arguments: [wordId]) ?? 0
        }) ?? 0
        return count > 0
    }

    public func recognitionOptions(for card: WordStudyCard, attemptId: String, catalog: ContentCatalog) -> (options: [String], correctIndex: Int) {
        let correct = card.meaning.trimmingCharacters(in: .whitespacesAndNewlines)
        var candidates: [String] = []
        var seen = Set<String>([correct])
        for item in catalog.wordPool() {
            let meaning = item.meaning.trimmingCharacters(in: .whitespacesAndNewlines)
            if !meaning.isEmpty, seen.insert(meaning).inserted { candidates.append(meaning) }
        }
        for word in userWords() where word.wordId != card.wordId {
            let meaning = word.meaning.trimmingCharacters(in: .whitespacesAndNewlines)
            if !meaning.isEmpty, seen.insert(meaning).inserted { candidates.append(meaning) }
        }
        let sorted = candidates.sorted { a, b in
            Hashing.sha256Hex(Data("\(attemptId):distractor:\(a)".utf8)) < Hashing.sha256Hex(Data("\(attemptId):distractor:\(b)".utf8))
        }
        let distractors = Array(sorted.prefix(3))
        let raw = [correct] + distractors
        let order = ChoiceOrder.indices(count: raw.count, attemptID: attemptId)
        let shuffled = order.map { raw[$0] }
        let correctIndex = order.firstIndex(of: 0) ?? 0
        return (shuffled, correctIndex)
    }

    public func startAttempt(wordId: String, catalog: ContentCatalog, now: Date = Date()) throws -> WordAttemptStart {
        guard let card = wordCard(for: wordId, catalog: catalog) else { throw WordbookError.wordNotFound }
        let existingMastery = masteryRow(wordId: wordId)
        let mode: WordQuizMode = (existingMastery?.level.isPositive ?? false) ? .spelling : .recognition
        let isNew = !hasSubmittedAttempts(wordId: wordId) && !hasActiveWordTask(wordId: wordId)
        let day = DayClock.dayKey(for: now)
        let attemptId = "watt_\(Int(now.timeIntervalSince1970 * 1000))_\(String(UUID().uuidString.prefix(8)).lowercased())"
        try userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM word_study_attempt WHERE word_id = ? AND submitted_at IS NULL", arguments: [wordId])
            try db.execute(sql: """
                INSERT INTO word_study_attempt(attempt_id, word_id, ability, difficulty, session_kind, quiz_mode, is_new, local_day, started_at)
                VALUES (?,?,?,?,?,?,?,?,?)
                """, arguments: [attemptId, wordId, Self.wordAbility, Self.wordDifficulty, isNew ? "new" : "review", mode.rawValue, isNew ? 1 : 0, day, now.timeIntervalSince1970])
        }
        var options: [String] = []
        var correctIndex: Int?
        if mode == .recognition {
            let generated = recognitionOptions(for: card, attemptId: attemptId, catalog: catalog)
            options = generated.options
            correctIndex = generated.correctIndex
        }
        return WordAttemptStart(attemptId: attemptId, card: card, mode: mode, options: options, correctIndex: correctIndex, isNew: isNew, isReview: !isNew)
    }

    public func submitAttempt(attemptId: String, selfRating: String, answer: String?, catalog: ContentCatalog, now: Date = Date()) throws -> WordStudyOutcome {
        let record: (wordId: String, mode: String, submittedAt: Double?) = try {
            try userDB.queue.read { db in
                guard let row = try Row.fetchOne(db, sql: "SELECT word_id, quiz_mode, submitted_at FROM word_study_attempt WHERE attempt_id = ?", arguments: [attemptId]) else {
                    throw WordbookError.attemptNotFound
                }
                let submitted: Double? = row["submitted_at"]
                return (self.str(row, "word_id"), self.str(row, "quiz_mode"), submitted)
            }
        }()
        guard record.submittedAt == nil else { throw WordbookError.alreadySubmitted }
        guard let card = wordCard(for: record.wordId, catalog: catalog) else { throw WordbookError.wordNotFound }
        let mode = WordQuizMode(rawValue: record.mode) ?? .recognition
        let rating: String
        switch selfRating {
        case "know", "fuzzy", "unknown": rating = selfRating
        default: rating = "unknown"
        }
        let trimmedAnswer = (answer ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let classification: Classification
        var correct: Bool?
        if rating == "know" {
            guard !trimmedAnswer.isEmpty else { throw WordbookError.emptyAnswer }
            let isCorrect: Bool
            if mode == .spelling {
                isCorrect = Self.lemmaKey(trimmedAnswer) == Self.lemmaKey(card.lemma)
            } else {
                isCorrect = trimmedAnswer == card.meaning.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            correct = isCorrect
            classification = isCorrect ? .independent : .retry
        } else {
            correct = nil
            classification = .retry
        }
        let day = DayClock.dayKey(for: now)
        try userDB.queue.write { db in
            try db.execute(sql: """
                UPDATE word_study_attempt SET submitted_at = ?, local_day = ?, self_rating = ?, answer = ?, correct = ?, classification = ?
                WHERE attempt_id = ?
                """, arguments: [now.timeIntervalSince1970, day, rating, trimmedAnswer, correct.map { $0 ? 1 : 0 }, classification.rawValue, attemptId])
        }
        userDB.incrementAttempts(day: day)
        userDB.incrementCompletedTasks(day: day)
        recomputeWordTarget(wordId: record.wordId, catalog: catalog, now: now)
        let task: (due: String?, interval: Int) = (try? userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT due_day, interval_days FROM review_task WHERE target_kind = 'word' AND target_id = ? AND ability = ? AND difficulty = ? AND state IN ('active','suspended') ORDER BY id DESC LIMIT 1", arguments: [record.wordId, Self.wordAbility, Self.wordDifficulty]) else { return (nil, 0) }
            return (self.optStr(row, "due_day"), self.int(row, "interval_days"))
        }) ?? (nil, 0)

        let headline: String
        let body: String
        if classification == .independent {
            headline = mode == .spelling ? "拼写正确，换一种练法也认对了。" : "认对了，这个词先记住了。"
            if task.interval > 0 {
                body = "已记为独立完成，\(task.interval) 天后会再安排复习。"
            } else {
                body = "已记为独立完成。"
            }
        } else if rating == "know" {
            headline = mode == .spelling ? "拼写还差一点。" : "释义选错了。"
            body = "正确意思是「\(card.meaning)」，下一学习日再试一次。"
        } else {
            headline = "没关系，明天再复习这个词。"
            body = "已记为待复练，下一学习日会再出现。"
        }
        return WordStudyOutcome(
            attemptId: attemptId, wordId: record.wordId, card: card, mode: mode, selfRating: rating,
            classification: classification, correct: correct, answer: trimmedAnswer,
            headline: headline, body: body, nextDueDay: task.due, intervalDays: task.interval
        )
    }

    private func wordReason(_ computed: ReviewComputation) -> String {
        switch computed.level {
        case .unseen: return ""
        case .needsRetrain, .needsHelp, .practiced: return "上次没想起来，下一学习日再复习这个词"
        case .initialIndependent:
            let days = computed.intervalDays > 0 ? computed.intervalDays : 3
            return "首次认对，\(days) 天后换一种练法复查"
        case .independent:
            let days = computed.intervalDays > 0 ? computed.intervalDays : 7
            return "已隔日换练法认对，\(days) 天后复查"
        }
    }

    private func wordTitle(for card: WordStudyCard) -> String {
        let meaning = card.meaning.count > 28 ? String(card.meaning.prefix(28)) + "…" : card.meaning
        return "\(card.lemma) \(meaning)"
    }

    public func recomputeWordTarget(wordId: String, catalog: ContentCatalog, now: Date = Date()) {
        let rows: [Row] = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM word_study_attempt WHERE word_id = ? AND ability = ? AND difficulty = ? AND submitted_at IS NOT NULL ORDER BY submitted_at, id", arguments: [wordId, Self.wordAbility, Self.wordDifficulty])
        }) ?? []
        var evidence: [EvidencePoint] = []
        var lastAttemptId: String?
        for row in rows {
            guard let cls = optStr(row, "classification").flatMap({ Classification(rawValue: $0) }) else { continue }
            let mode = str(row, "quiz_mode")
            evidence.append(EvidencePoint(classification: cls, day: str(row, "local_day"), scenario: mode == "spelling" ? "word.spelling" : "word.recognition", attemptId: str(row, "attempt_id")))
            lastAttemptId = str(row, "attempt_id")
        }
        let computed = ReviewScheduler.compute(evidence: evidence)
        let nowTS = now.timeIntervalSince1970
        let title = wordCard(for: wordId, catalog: catalog).map { wordTitle(for: $0) } ?? wordId
        let reason = wordReason(computed)
        try? userDB.queue.write { db in
            if computed.level == .unseen {
                try db.execute(sql: "DELETE FROM knowledge_mastery WHERE target_kind = 'word' AND target_id = ? AND ability = ? AND difficulty = ?", arguments: [wordId, Self.wordAbility, Self.wordDifficulty])
                try db.execute(sql: "DELETE FROM review_task WHERE target_kind = 'word' AND target_id = ? AND ability = ? AND difficulty = ? AND origin = 'auto' AND state IN ('active','suspended')", arguments: [wordId, Self.wordAbility, Self.wordDifficulty])
                return
            }
            if let existing = try Row.fetchOne(db, sql: "SELECT id FROM knowledge_mastery WHERE target_kind = 'word' AND target_id = ? AND ability = ? AND difficulty = ?", arguments: [wordId, Self.wordAbility, Self.wordDifficulty]) {
                let id: Int64 = existing["id"]
                try db.execute(sql: """
                    UPDATE knowledge_mastery SET level = ?, interval_days = ?, independent_count = ?, assisted_count = ?, retry_count = ?, not_evaluated_count = ?,
                    last_effective_day = ?, last_advanced_day = ?, independent_days_json = ?, independent_scenarios_json = ?, last_scenario = ?, updated_at = ?
                    WHERE id = ?
                    """, arguments: [computed.level.rawValue, computed.intervalDays, computed.independentCount, computed.assistedCount, computed.retryCount, computed.notEvaluatedCount, computed.lastEffectiveDay, computed.lastAdvancedDay, JSONCoding.encodeString(computed.independentDays), JSONCoding.encodeString(computed.independentScenarios), computed.lastScenario, nowTS, id])
            } else {
                try db.execute(sql: """
                    INSERT INTO knowledge_mastery(target_kind, target_id, ability, difficulty, level, interval_days, independent_count, assisted_count, retry_count, not_evaluated_count, last_effective_day, last_advanced_day, independent_days_json, independent_scenarios_json, last_scenario, updated_at)
                    VALUES ('word', ?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
                    """, arguments: [wordId, Self.wordAbility, Self.wordDifficulty, computed.level.rawValue, computed.intervalDays, computed.independentCount, computed.assistedCount, computed.retryCount, computed.notEvaluatedCount, computed.lastEffectiveDay, computed.lastAdvancedDay, JSONCoding.encodeString(computed.independentDays), JSONCoding.encodeString(computed.independentScenarios), computed.lastScenario, nowTS])
            }
            if let due = computed.dueDay {
                if let existing = try Row.fetchOne(db, sql: "SELECT id FROM review_task WHERE target_kind = 'word' AND target_id = ? AND ability = ? AND difficulty = ? AND state IN ('active','suspended')", arguments: [wordId, Self.wordAbility, Self.wordDifficulty]) {
                    let id: Int64 = existing["id"]
                    try db.execute(sql: "UPDATE review_task SET due_day = ?, interval_days = ?, state = 'active', reason = ?, question_hint = ?, source_attempt_id = ?, updated_at = ? WHERE id = ?", arguments: [due, computed.intervalDays, reason, title, lastAttemptId, nowTS, id])
                } else {
                    try db.execute(sql: """
                        INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, question_hint, source_attempt_id, created_at, updated_at)
                        VALUES ('word', ?, ?, ?, ?, ?, 'active', 'auto', ?, ?, ?, ?, ?)
                        """, arguments: [wordId, Self.wordAbility, Self.wordDifficulty, due, computed.intervalDays, reason, title, lastAttemptId, nowTS, nowTS])
                }
            }
        }
    }

    // MARK: - Overview & stats

    private func reviewTask(from row: Row) -> ReviewTaskRow {
        let id: Int64 = row["id"] ?? 0
        return ReviewTaskRow(
            id: id, targetKind: str(row, "target_kind"), targetId: str(row, "target_id"), ability: str(row, "ability"), difficulty: str(row, "difficulty"),
            dueDay: str(row, "due_day"), intervalDays: int(row, "interval_days"), state: ReviewState(rawValue: str(row, "state")) ?? .active,
            origin: ReviewOrigin(rawValue: str(row, "origin")) ?? .auto, reason: str(row, "reason"), knowledgePointId: optStr(row, "knowledge_point_id"),
            lessonId: optStr(row, "lesson_id"), questionHint: optStr(row, "question_hint"), sourceAttemptId: optStr(row, "source_attempt_id")
        )
    }

    private func activeWordTasks() -> [ReviewTaskRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM review_task WHERE target_kind = 'word' AND state = 'active' ORDER BY due_day, id").map { self.reviewTask(from: $0) }
        }) ?? []
    }

    public func dailyNewLimit() -> Int {
        let value = userDB.intPreference("wordbook_daily_new", default: Self.defaultDailyNewLimit)
        return max(1, min(100, value))
    }

    public func overview(catalog: ContentCatalog, now: Date = Date()) -> WordStudyOverview {
        let today = DayClock.dayKey(for: now)
        let words = userWords()
        let limit = dailyNewLimit()
        let newLearnedToday = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(DISTINCT word_id) FROM word_study_attempt WHERE local_day = ? AND is_new = 1 AND submitted_at IS NOT NULL", arguments: [today]) ?? 0
        }) ?? 0
        let masteryIDs: Set<String> = Set((try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT target_id FROM knowledge_mastery WHERE target_kind = 'word' AND ability = ? AND difficulty = ?", arguments: [Self.wordAbility, Self.wordDifficulty])
        }) ?? [])
        let tasks = activeWordTasks()
        let activeTaskIDs = Set(tasks.map { $0.targetId })
        let candidates = words.filter { !masteryIDs.contains($0.wordId) && !activeTaskIDs.contains($0.wordId) }.map { card(for: $0) }
        let allowance = max(0, limit - newLearnedToday)
        let dueEntries: [WordReviewEntry] = tasks.compactMap { task in
            guard task.dueDay <= today, let card = wordCard(for: task.targetId, catalog: catalog) else { return nil }
            return WordReviewEntry(task: task, card: card)
        }
        let futureTasks = tasks.filter { $0.dueDay > today && wordCard(for: $0.targetId, catalog: catalog) != nil }
        return WordStudyOverview(
            newCards: Array(candidates.prefix(allowance)),
            dueEntries: dueEntries,
            totalNewWords: candidates.count,
            newLearnedToday: newLearnedToday,
            dailyNewLimit: limit,
            dueCount: dueEntries.count,
            upcomingCount: futureTasks.count,
            activeWordCount: dueEntries.count + futureTasks.count,
            totalUserWords: words.count
        )
    }

    public func weeklyStats(days: Int? = 7, now: Date = Date()) -> WordStudyStats {
        let today = DayClock.dayKey(for: now)
        let fromDay = days.map { DayClock.addDays(-($0 - 1), to: today) } ?? "0000-01-01"
        let attemptStats: (total: Int, independent: Int, retry: Int, words: Int) = (try? userDB.queue.read { db in
            let total = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM word_study_attempt WHERE submitted_at IS NOT NULL AND local_day >= ? AND local_day <= ?", arguments: [fromDay, today]) ?? 0
            let independent = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM word_study_attempt WHERE submitted_at IS NOT NULL AND local_day >= ? AND local_day <= ? AND classification = 'independent'", arguments: [fromDay, today]) ?? 0
            let retry = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM word_study_attempt WHERE submitted_at IS NOT NULL AND local_day >= ? AND local_day <= ? AND classification = 'retry'", arguments: [fromDay, today]) ?? 0
            let words = try Int.fetchOne(db, sql: "SELECT COUNT(DISTINCT word_id) FROM word_study_attempt WHERE submitted_at IS NOT NULL AND local_day >= ? AND local_day <= ?", arguments: [fromDay, today]) ?? 0
            return (total, independent, retry, words)
        }) ?? (0, 0, 0, 0)
        let masteryStats: (mastered: Int, learning: Int) = (try? userDB.queue.read { db in
            let mastered = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM knowledge_mastery WHERE target_kind = 'word' AND ability = ? AND difficulty = ? AND level IN ('initial_independent','independent')", arguments: [Self.wordAbility, Self.wordDifficulty]) ?? 0
            let learning = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM knowledge_mastery WHERE target_kind = 'word' AND ability = ? AND difficulty = ?", arguments: [Self.wordAbility, Self.wordDifficulty]) ?? 0
            return (mastered, learning)
        }) ?? (0, 0)
        let taskStats: (due: Int, active: Int) = (try? userDB.queue.read { db in
            let due = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task WHERE target_kind = 'word' AND state = 'active' AND due_day <= ?", arguments: [today]) ?? 0
            let active = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task WHERE target_kind = 'word' AND state = 'active'") ?? 0
            return (due, active)
        }) ?? (0, 0)
        return WordStudyStats(
            attempts: attemptStats.total, independent: attemptStats.independent, retry: attemptStats.retry,
            wordsStudied: attemptStats.words, masteredWords: masteryStats.mastered, learningWords: masteryStats.learning,
            dueToday: taskStats.due, activeReviews: taskStats.active
        )
    }
}
