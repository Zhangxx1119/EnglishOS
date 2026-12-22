import Foundation
import GRDB

public enum Week1Error: Error, LocalizedError, Equatable {
    case contentMissing
    case dayLocked(Int)
    case familyNotFound(String)
    case sessionNotFound(String)
    case audioNotPlayed
    case bindingMismatch(String)
    case dayMismatch(expected: Int, actual: Int)

    public var errorDescription: String? {
        switch self {
        case .contentMissing: return "首周课程包尚未安装，请在资源中心导入"
        case .dayLocked(let day): return "第 \(day) 天尚未解锁，请先完成前一天的全部听辨材料"
        case .familyNotFound(let family): return "找不到复测材料或听辨材料 \(family)"
        case .sessionNotFound(let id): return "找不到复测会话 \(id)"
        case .audioNotPlayed: return "请先播放复测音频并确认播放成功后，再提交"
        case .bindingMismatch(let detail): return "作答绑定校验失败：\(detail)"
        case .dayMismatch(let expected, let actual): return "材料日序不匹配：应为 D\(expected)，实际传入 D\(actual)"
        }
    }
}

public enum Week1OralEvidenceSource: String, Codable, Equatable, Sendable {
    case recognition
    case humanReview
}

public struct Week1OralEvidence: Codable, Equatable, Sendable {
    public var attemptId: String
    public var recordingVersion: Int
    public var recognizedText: String
    public var source: Week1OralEvidenceSource
    public var manuallyEdited: Bool

    public init(attemptId: String, recordingVersion: Int, recognizedText: String, source: Week1OralEvidenceSource, manuallyEdited: Bool = false) {
        self.attemptId = attemptId
        self.recordingVersion = recordingVersion
        self.recognizedText = recognizedText
        self.source = source
        self.manuallyEdited = manuallyEdited
    }
}

public enum Week1Evaluation: String, Codable, Equatable, Sendable {
    case accepted
    case incorrect
    case pending
    case notEvaluated

    public var displayName: String {
        switch self {
        case .accepted: return "通过"
        case .incorrect: return "未通过"
        case .pending: return "待确认"
        case .notEvaluated: return "未评估"
        }
    }
}

public struct Week1DayProgress: Identifiable, Equatable, Sendable {
    public var id: Int { day }
    public var day: Int
    public var unlocked: Bool
    public var completed: Bool
    public var listeningDone: Int
    public var listeningSkipped: Int
    public var listeningTotal: Int
    public var cardsStudied: Int
    public var cardTotal: Int
    public var dialogueHeard: Bool
    public var remainingListening: Int { max(0, listeningTotal - listeningDone - listeningSkipped) }
    /// 真正完成全部听辨（不含跳过/文字替代）才为 true；`completed` 仅表示材料已处理、可继续。
    public var fullyDone: Bool { listeningTotal > 0 && listeningDone >= listeningTotal }
}

public struct Week1ProgressSummary: Equatable, Sendable {
    public var hasContent: Bool
    public var days: [Week1DayProgress]
    public var currentDay: Int
    public var allDaysCompleted: Bool
    public var d7Unlocked: Bool
    public var d7SubmittedFamilies: [String]
}

public struct Week1CardMediaInfo: Equatable, Sendable {
    public var wordAudioId: String?
    public var wordAudioAvailable: Bool
    public var exampleAudioId: String?
    public var exampleAudioAvailable: Bool
    public var wordSourcePack: String?
    public var missingWordAudioHint: String?
}

public struct Week1AudioDependency: Identifiable, Equatable, Sendable {
    public var id: String { pack }
    public var pack: String
    public var words: [String]
    public var candidateIds: [String]
}

public struct Week1AudioCoverage: Equatable, Sendable {
    public var wordAvailable: Int
    public var totalWords: Int
    public var exampleAvailable: Int
    public var totalExamples: Int
    public var missingGroups: [Week1AudioDependency]
    public var isComplete: Bool { totalWords > 0 && wordAvailable == totalWords && exampleAvailable == totalExamples }
    public var missingWordCount: Int { max(0, totalWords - wordAvailable) }
}

public struct Week1ListeningBreakpoint: Equatable, Sendable {
    public var day: Int
    public var family: String
    public var meaningId: String
    public var remainingListening: Int
    public var openAttempt: VocabularyActiveAttempt?
}

public struct Week1TransferOverview: Equatable, Sendable {
    public var unlocked: Bool
    public var formalAvailable: Bool
    public var totalFamilies: Int
    public var unseenFamilies: [String]
    public var submittedFamilies: [String]
    public var previewedFamilies: [String]
    public var reason: String
    public var openSessionId: String?
    public var openSessionMode: String?
}

public struct Week1TransferSessionInfo: Equatable, Sendable {
    public var sessionId: String
    public var mode: String
    public var families: [String]
    public var completedFamilies: [String]
    public var startedAt: Double
    public var isResumed: Bool
    public var isFormal: Bool { mode == "formal" }
}

public struct Week1TransferStart: Equatable, Sendable {
    public var attemptId: String
    public var family: String
    public var sessionId: String
    public var mode: String
    public var isUnseen: Bool
    public var fromDay: Int
    public var prompt: String
    public var audioId: String
    public var oralText: String
    public var messageText: String
    public var hintShown: Bool
    public var audioPlayed: Bool
    public var startedAt: Double
    public var isResumed: Bool
}

public struct Week1TransferResult: Equatable, Sendable {
    public var attemptId: String
    public var family: String
    public var sessionId: String
    public var mode: String
    public var isUnseen: Bool
    public var classification: Week1Evaluation
    public var oralStatus: Week1Evaluation
    public var oralMatchStatus: Week1Evaluation
    public var messageStatus: Week1Evaluation
    public var statusNote: String
    public var oralText: String
    public var messageText: String
    public var script: String
    public var prompt: String
    public var message: String
    public var reject: String
    public var why: String
    public var must: [String]
    public var oralAccepted: [String]
    public var alreadyExisted: Bool
    public var oralExplanation: String = ""
    public var messageExplanation: String = ""
    public var reliableOralEvidence: Bool = false
}

/// 首周 6 天课程与第 7 天综合复测：课程只从独立 WEEK1 内容库读取，个人进度写入 english_user.db。
public final class Week1Service {
    public let userDB: UserDatabase
    public let vocabulary: VocabularyService

    private struct StoredDetail: Codable {
        var oralStatus: String
        var oralMatchStatus: String
        var messageStatus: String
        var recordingAvailable: Bool
        var statusNote: String
        var oralExplanation: String? = nil
        var messageExplanation: String? = nil
        var reliableOralEvidence: Bool? = nil
    }

    private struct ProgressRow {
        var day: Int
        var kind: String
        var itemId: String
        var state: String
    }

    public init(userDB: UserDatabase, vocabulary: VocabularyService) {
        self.userDB = userDB
        self.vocabulary = vocabulary
    }

    private func str(_ row: Row, _ col: String) -> String { let v: String? = row[col]; return v ?? "" }
    private func optStr(_ row: Row, _ col: String) -> String? { row[col] as String? }
    private func int(_ row: Row, _ col: String) -> Int { let v: Int? = row[col]; return v ?? 0 }
    private func optInt(_ row: Row, _ col: String) -> Int? { row[col] as Int? }
    private func optDouble(_ row: Row, _ col: String) -> Double? { row[col] as Double? }

    // MARK: - Content access

    public func hasContent(catalog: ContentCatalog) -> Bool {
        !catalog.week1Lessons().isEmpty && !catalog.week1Cards().isEmpty
    }

    public func lesson(day: Int, catalog: ContentCatalog) -> Week1LessonRecord? {
        catalog.week1Lessons().first { $0.day == day }
    }

    public func cards(forDay day: Int, catalog: ContentCatalog) -> [Week1CardRecord] {
        catalog.week1Cards(day: day).sorted { $0.candidateId < $1.candidateId }
    }

    public func dialogue(forDay day: Int, catalog: ContentCatalog) -> [Week1DialogueRecord] {
        catalog.week1Dialogues(day: day).sorted { $0.line < $1.line }
    }

    public func listeningItems(forDay day: Int, catalog: ContentCatalog) -> [Week1ListeningRecord] {
        let dayCards = cards(forDay: day, catalog: catalog)
        let all = catalog.week1Listening()
        let grouped = Dictionary(grouping: all, by: { $0.meaningId })
        return dayCards.flatMap { card in
            (grouped[card.meaningId] ?? []).sorted { $0.family < $1.family }
        }
    }

    public func listeningRecord(family: String, catalog: ContentCatalog) -> Week1ListeningRecord? {
        catalog.week1Listening().first { $0.family == family }
    }

    public func transferRecords(catalog: ContentCatalog) -> [Week1TransferRecord] {
        catalog.week1Transfers().sorted { $0.family < $1.family }
    }

    public func mediaAvailable(id: String?, catalog: ContentCatalog) -> Bool {
        guard let id, !id.isEmpty else { return false }
        return catalog.mediaFileURL(id: id) != nil
    }

    public func cardMedia(card: Week1CardRecord, catalog: ContentCatalog) -> Week1CardMediaInfo {
        let entry = catalog.wordEntry(id: card.wordId)
        let candidate = vocabulary.catalog.candidate(byWordId: card.wordId)
        let availableWordAudio = entry?.audioId.flatMap { catalog.mediaFileURL(id: $0) != nil ? $0 : nil }
        let exampleId = card.exampleAudioId
        let exampleAvailable = exampleId.flatMap { catalog.mediaFileURL(id: $0) != nil } ?? false
        var hint: String?
        if availableWordAudio == nil {
            if let pack = candidate?.sourcePack, !pack.isEmpty {
                hint = "词条发音来自课包 \(pack)，请到资源中心导入后可用；缺少时可用例句发音与文字跟读。"
            } else if candidate?.isLegacy == true {
                hint = "词条发音来自既有核心课包，请到资源中心导入后可用；缺少时可用例句发音与文字跟读。"
            } else {
                hint = "词条发音暂不可用；可先使用例句发音与文字跟读。"
            }
        }
        return Week1CardMediaInfo(
            wordAudioId: availableWordAudio,
            wordAudioAvailable: availableWordAudio != nil,
            exampleAudioId: exampleId,
            exampleAudioAvailable: exampleAvailable,
            wordSourcePack: candidate?.sourcePack,
            missingWordAudioHint: hint
        )
    }

    /// 词头发音与例句发音分开统计；缺失词头按来源课包分组列出，供资源中心补装。
    public func audioCoverage(catalog: ContentCatalog) -> Week1AudioCoverage {
        let allCards = catalog.week1Cards()
        var wordAvailable = 0
        var exampleAvailable = 0
        var grouped: [String: (words: [String], ids: [String])] = [:]
        for card in allCards {
            let media = cardMedia(card: card, catalog: catalog)
            if media.wordAudioAvailable {
                wordAvailable += 1
            } else {
                let pack = (media.wordSourcePack?.isEmpty == false) ? media.wordSourcePack! : "VOCAB-CORE"
                var entry = grouped[pack] ?? ([], [])
                entry.words.append(card.lemma)
                entry.ids.append(card.candidateId)
                grouped[pack] = entry
            }
            if media.exampleAudioAvailable {
                exampleAvailable += 1
            }
        }
        let groups = grouped.keys.sorted().map { pack in
            let value = grouped[pack] ?? ([], [])
            return Week1AudioDependency(pack: pack, words: value.words, candidateIds: value.ids)
        }
        return Week1AudioCoverage(
            wordAvailable: wordAvailable, totalWords: allCards.count,
            exampleAvailable: exampleAvailable, totalExamples: allCards.count,
            missingGroups: groups
        )
    }

    private func week1Version(catalog: ContentCatalog) -> String {
        if let info = catalog.week1Database?.info {
            return "\(info.packId)@\(info.packVersion)"
        }
        return "WEEK1"
    }

    // MARK: - Progress

    private func progressRows() -> [ProgressRow] {
        let rows: [Row] = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT day, item_kind, item_id, state FROM week1_progress")
        }) ?? []
        return rows.map { ProgressRow(day: int($0, "day"), kind: str($0, "item_kind"), itemId: str($0, "item_id"), state: str($0, "state")) }
    }

    private func upsertProgress(day: Int, kind: String, itemId: String, state: String, now: Date) throws {
        let dayKey = DayClock.dayKey(for: now)
        try userDB.queue.write { db in
            try Self.upsertProgress(db: db, day: day, kind: kind, itemId: itemId, state: state, dayKey: dayKey, now: now)
        }
    }

    private static func upsertProgress(db: Database, day: Int, kind: String, itemId: String, state: String, dayKey: String, now: Date) throws {
        try db.execute(sql: """
            INSERT INTO week1_progress(day, item_kind, item_id, state, first_day, last_day, updated_at)
            VALUES (?,?,?,?,?,?,?)
            ON CONFLICT(day, item_kind, item_id) DO UPDATE SET
              state = excluded.state,
              first_day = COALESCE(week1_progress.first_day, excluded.first_day),
              last_day = excluded.last_day,
              updated_at = excluded.updated_at
            """, arguments: [day, kind, itemId, state, dayKey, dayKey, now.timeIntervalSince1970])
    }

    public func overview(catalog: ContentCatalog, now: Date = Date()) -> Week1ProgressSummary {
        let lessons = catalog.week1Lessons().sorted { $0.day < $1.day }
        guard !lessons.isEmpty else {
            return Week1ProgressSummary(hasContent: false, days: [], currentDay: 1, allDaysCompleted: false, d7Unlocked: false, d7SubmittedFamilies: [])
        }
        let progress = progressRows()
        let listeningStates = Dictionary(grouping: progress.filter { $0.kind == "listening" }, by: { "\($0.day)|\($0.itemId)" }).mapValues { Set($0.map { $0.state }) }
        let cardStates = Dictionary(grouping: progress.filter { $0.kind == "card" }, by: { "\($0.day)|\($0.itemId)" }).mapValues { Set($0.map { $0.state }) }
        let dialogueStates = Set(progress.filter { $0.kind == "dialogue" && $0.state == "heard" }.map { "\($0.day)|\($0.itemId)" })
        let cardsByDay = Dictionary(grouping: catalog.week1Cards(), by: { $0.day })
        let listeningAll = catalog.week1Listening()
        let listeningByMeaning = Dictionary(grouping: listeningAll, by: { $0.meaningId })
        var completedDays = Set<Int>()
        var built: [Week1DayProgress] = []
        for lesson in lessons where (1...6).contains(lesson.day) {
            let day = lesson.day
            let dayCards = (cardsByDay[day] ?? []).sorted { $0.candidateId < $1.candidateId }
            let listenItems = dayCards.flatMap { (listeningByMeaning[$0.meaningId] ?? []).sorted { $0.family < $1.family } }
            let done = listenItems.filter { listeningStates["\(day)|\($0.family)"]?.contains("done") == true }.count
            let skipped = listenItems.filter { listeningStates["\(day)|\($0.family)"]?.contains("skipped") == true && listeningStates["\(day)|\($0.family)"]?.contains("done") != true }.count
            let total = listenItems.count
            let completed = total > 0 && done + skipped >= total
            if completed { completedDays.insert(day) }
            let cardsDone = dayCards.filter { cardStates["\(day)|\($0.meaningId)"]?.contains("studied") == true }.count
            let heard = dialogueStates.contains("\(day)|D\(day)") || dialogueStates.contains("\(day)|dialogue")
            let unlocked = day == 1 || completedDays.contains(day - 1)
            built.append(Week1DayProgress(day: day, unlocked: unlocked, completed: completed, listeningDone: done, listeningSkipped: skipped, listeningTotal: total, cardsStudied: cardsDone, cardTotal: dayCards.count, dialogueHeard: heard))
        }
        let allCompleted = !built.isEmpty && built.allSatisfy { $0.completed }
        let current = built.first(where: { !$0.completed })?.day ?? 7
        let submittedTransfers = (try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT DISTINCT family FROM week1_transfer_attempt WHERE submitted_at IS NOT NULL ORDER BY family")
        }) ?? []
        return Week1ProgressSummary(hasContent: true, days: built, currentDay: current, allDaysCompleted: allCompleted, d7Unlocked: allCompleted, d7SubmittedFamilies: submittedTransfers)
    }

    public func markDialogueHeard(day: Int, now: Date = Date()) {
        try? upsertProgress(day: day, kind: "dialogue", itemId: "D\(day)", state: "heard", now: now)
    }

    public func markCardStudied(day: Int, meaningId: String, now: Date = Date()) {
        try? upsertProgress(day: day, kind: "card", itemId: meaningId, state: "studied", now: now)
    }

    public func listeningState(day: Int, family: String) -> String? {
        let states = progressRows().filter { $0.kind == "listening" && $0.day == day && $0.itemId == family }.map { $0.state }
        if states.contains("done") { return "done" }
        if states.contains("skipped") { return "skipped" }
        return nil
    }

    public func recordListeningDone(day: Int, family: String, now: Date = Date()) {
        try? upsertProgress(day: day, kind: "listening", itemId: family, state: "done", now: now)
    }

    public func skipListening(day: Int, family: String, now: Date = Date()) {
        if listeningState(day: day, family: family) == "done" { return }
        try? upsertProgress(day: day, kind: "listening", itemId: family, state: "skipped", now: now)
    }

    /// 五分钟断点：不改动天数推进，只返回当天第一个未完成听辨及已有草稿。
    public func breakpoint(day: Int, catalog: ContentCatalog, now: Date = Date()) -> Week1ListeningBreakpoint? {
        let items = listeningItems(forDay: day, catalog: catalog)
        guard !items.isEmpty else { return nil }
        let progress = progressRows().filter { $0.kind == "listening" && $0.day == day }
        var resolved = Set<String>()
        for row in progress where row.state == "done" || row.state == "skipped" { resolved.insert(row.itemId) }
        guard let next = items.first(where: { !resolved.contains($0.family) }) else { return nil }
        let open: VocabularyActiveAttempt? = try? userDB.queue.read { db in
            let key = "week1|\(next.family)|\(next.meaningId)|listening"
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE draft_key = ? AND submitted_at IS NULL ORDER BY updated_at DESC LIMIT 1", arguments: [key]) else { return nil }
            return VocabularyActiveAttempt(
                attemptId: str(row, "attempt_id"), wordId: str(row, "word_id"), meaningId: str(row, "meaning_id"),
                ability: str(row, "ability"), taskType: str(row, "task_type"), isNew: int(row, "is_new") != 0,
                startedAt: optDouble(row, "started_at") ?? 0, localDay: str(row, "local_day"),
                planId: optStr(row, "plan_id"), materialFamily: optStr(row, "material_family"),
                options: JSONCoding.decode([String].self, fromString: str(row, "options_json")) ?? [],
                selectedIndex: optInt(row, "selected_index"), draftText: str(row, "draft_text"),
                hintShown: int(row, "hint_shown") != 0, helpUsed: int(row, "help_used") != 0,
                audioPlayed: int(row, "audio_played") != 0, prompt: str(row, "prompt"),
                contentVersion: str(row, "content_version"), promptVersion: str(row, "prompt_version"),
                updatedAt: optDouble(row, "updated_at") ?? 0
            )
        }
        return Week1ListeningBreakpoint(day: day, family: next.family, meaningId: next.meaningId, remainingListening: items.count - resolved.count, openAttempt: open)
    }

    // MARK: - Listening attempts (shared vocabulary attempt storage)

    private func listeningDay(for record: Week1ListeningRecord, catalog: ContentCatalog) -> Int? {
        catalog.week1Cards().first { $0.meaningId == record.meaningId }?.day
    }

    private func hasListeningExposure(family: String) -> Bool {
        progressRows().contains { $0.kind == "listening_exposure" && $0.itemId == family && $0.state == "revealed" }
    }

    public func startListeningAttempt(family: String, day: Int, catalog: ContentCatalog, now: Date = Date()) throws -> VocabularyAttemptStart {
        guard let record = listeningRecord(family: family, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        guard let expectedDay = listeningDay(for: record, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        guard expectedDay == day else { throw Week1Error.dayMismatch(expected: expectedDay, actual: day) }
        guard let info = vocabulary.catalog.meaningInfo(meaningId: record.meaningId) else { throw VocabularyError.meaningNotFound(record.meaningId) }
        let candidate = info.candidate
        let sense = info.sense
        let task = VocabularyTask(
            id: "week1:\(family)", kind: "week1", wordId: candidate.wordId, meaningId: record.meaningId,
            lemma: candidate.headword, pos: sense.pos, cn: sense.cn, phonetic: "", audioId: record.audioId,
            topic: candidate.topic, domain: candidate.domain, reviewStatus: candidate.reviewStatus,
            taskType: .listening, ability: .listening, isNew: false, isReview: false,
            reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "首周 D\(day) 听辨"
        )
        let forceExposure = hasListeningExposure(family: family)
        return try vocabulary.startAttempt(
            task: task, catalog: catalog, now: now, planId: "week1", materialFamily: family,
            promptVersion: "w1-listening-p1", contentVersion: week1Version(catalog: catalog),
            customCorrectAnswer: record.correctZh, customWrongAnswers: [record.distractorZh],
            customPrompt: "这句话表达了什么？", customScenario: family, audioIdOverride: record.audioId,
            forceExposure: forceExposure
        )
    }

    public func markListeningAudioPlayed(attemptId: String, now: Date = Date()) {
        vocabulary.markAudioPlayed(attemptId: attemptId, now: now)
    }

    /// 展示原文前调用：把暴露事件与材料记录写入同一事务；失败时调用方不得展示原文。
    @discardableResult
    public func recordListeningTextExposure(attemptId: String, family: String, catalog: ContentCatalog, now: Date = Date()) throws -> Int {
        guard let record = listeningRecord(family: family, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        guard let day = listeningDay(for: record, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        struct ExposureEvent: Codable { var kind: String; var detail: String?; var at: Double }
        let dayKey = DayClock.dayKey(for: now)
        let nowTS = now.timeIntervalSince1970
        return try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE attempt_id = ?", arguments: [attemptId]) else {
                throw VocabularyError.attemptNotFound(attemptId)
            }
            guard optDouble(row, "submitted_at") == nil else {
                throw Week1Error.bindingMismatch("作答已提交，不能再记录原文暴露")
            }
            guard str(row, "plan_id") == "week1", str(row, "material_family") == family, str(row, "task_type") == VocabularyTaskType.listening.rawValue else {
                throw Week1Error.bindingMismatch("attempt \(attemptId) 不属于材料 \(family)")
            }
            var events = JSONCoding.decode([ExposureEvent].self, fromString: str(row, "help_json")) ?? []
            if !events.contains(where: { $0.kind == "text_revealed" }) {
                events.append(ExposureEvent(kind: "text_revealed", detail: family, at: nowTS))
            }
            try db.execute(sql: "UPDATE vocabulary_attempt SET help_json = ?, help_used = 1, hint_shown = 1, updated_at = ? WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [JSONCoding.encodeString(events), nowTS, attemptId])
            guard db.changesCount == 1 else {
                throw Week1Error.bindingMismatch("作答状态已变化，原文暴露未记录")
            }
            try Self.upsertProgress(db: db, day: day, kind: "listening_exposure", itemId: family, state: "revealed", dayKey: dayKey, now: now)
            return day
        }
    }

    public func isListeningTextExposed(attemptId: String, family: String? = nil) -> Bool {
        let exposedInAttempt: Bool = (try? userDB.queue.read { db -> Bool in
            guard let help = try String.fetchOne(db, sql: "SELECT help_json FROM vocabulary_attempt WHERE attempt_id = ?", arguments: [attemptId]) else { return false }
            return help.contains("\"text_revealed\"")
        }) ?? false
        if exposedInAttempt { return true }
        if let family {
            return hasListeningExposure(family: family)
        }
        return false
    }

    public func submitListeningAttempt(attemptId: String, family: String, day: Int, answer: String?, helpUsed: Bool = false, catalog: ContentCatalog, now: Date = Date()) throws -> VocabularyAttemptOutcome {
        guard let record = listeningRecord(family: family, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        guard let expectedDay = listeningDay(for: record, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        guard expectedDay == day else { throw Week1Error.dayMismatch(expected: expectedDay, actual: day) }
        let attemptRow: Row = try userDB.queue.read { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM vocabulary_attempt WHERE attempt_id = ?", arguments: [attemptId]) else {
                throw VocabularyError.attemptNotFound(attemptId)
            }
            return row
        }
        guard str(attemptRow, "plan_id") == "week1",
              str(attemptRow, "material_family") == family,
              str(attemptRow, "task_type") == VocabularyTaskType.listening.rawValue else {
            throw Week1Error.bindingMismatch("attempt \(attemptId) 与 family \(family) 不匹配")
        }
        let dayKey = DayClock.dayKey(for: now)
        return try vocabulary.submitAttempt(
            attemptId: attemptId, answer: answer, helpUsed: helpUsed, catalog: catalog, now: now,
            transactionHook: { db in
                try Self.upsertProgress(db: db, day: day, kind: "listening", itemId: family, state: "done", dayKey: dayKey, now: now)
            }
        )
    }

    public func listeningFeedback(outcome: VocabularyAttemptOutcome, catalog: ContentCatalog) -> String {
        guard let family = outcome.materialFamily, let record = listeningRecord(family: family, catalog: catalog) else {
            return outcome.body
        }
        let chosen = outcome.answer.isEmpty ? "（未选择）" : outcome.answer
        if outcome.classification == .independent || outcome.classification == .assisted {
            return "你选了「\(chosen)」，理解正确：\(record.correctZh)。易混项「\(record.distractorZh)」可以再听一遍核对。"
        }
        return "你选了「\(chosen)」，正确理解是「\(record.correctZh)」，容易混淆的是「\(record.distractorZh)」。原句：\(record.script)"
    }

    /// 音频不可用时的文字替代练习：写入一条未评估记录，不计听力证据，但把该材料标为已处理以便继续。
    @discardableResult
    public func submitListeningTextPractice(day: Int, family: String, answer: String, catalog: ContentCatalog, now: Date = Date()) throws -> Bool {
        guard let record = listeningRecord(family: family, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        guard let expectedDay = listeningDay(for: record, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        guard expectedDay == day else { throw Week1Error.dayMismatch(expected: expectedDay, actual: day) }
        guard let info = vocabulary.catalog.meaningInfo(meaningId: record.meaningId) else { throw VocabularyError.meaningNotFound(record.meaningId) }
        let candidate = info.candidate
        let sense = info.sense
        let trimmed = answer.trimmingCharacters(in: .whitespacesAndNewlines)
        let isCorrect = trimmed == record.correctZh
        let attemptId = "w1p_\(Int(now.timeIntervalSince1970 * 1000))_\(String(UUID().uuidString.prefix(6)).lowercased())"
        let nowTS = now.timeIntervalSince1970
        let dayKey = DayClock.dayKey(for: now)
        let version = week1Version(catalog: catalog)
        try userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO vocabulary_attempt(attempt_id, meaning_id, word_id, ability, difficulty, session_kind, task_type, source_scenario, is_new, answer, correct, self_rating, help_used, classification, local_day, started_at, submitted_at, plan_id, material_family, content_version, prompt_version, prompt, options_json, correct_index, expected_answer, selected_index, draft_text, hint_shown, help_json, audio_played, updated_at, review_auto)
                VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,NULL,'',0,'[]',0,?,0)
                """, arguments: [attemptId, sense.meaningId, candidate.wordId, Ability.listening.rawValue, "basic", "practice", VocabularyTaskType.listening.rawValue, family, 0, trimmed, isCorrect ? 1 : 0, "", 0, Classification.notEvaluated.rawValue, dayKey, nowTS, nowTS, "week1", family, version, "w1-text-practice-p1", "这句话表达了什么？（文字替代练习）", "[]", NSNull(), record.correctZh, nowTS])
            try db.execute(sql: "INSERT INTO daily_statistics(local_day, effective_seconds, completed_tasks, attempts_count, updated_at) VALUES (?, 0, 0, 1, ?) ON CONFLICT(local_day) DO UPDATE SET attempts_count = attempts_count + 1, updated_at = excluded.updated_at", arguments: [dayKey, nowTS])
            try Self.upsertProgress(db: db, day: day, kind: "listening", itemId: family, state: "skipped", dayKey: dayKey, now: now)
        }
        vocabulary.recomputeMeaningTarget(candidate: candidate, sense: sense, ability: Ability.listening.rawValue, catalog: catalog, now: now)
        return isCorrect
    }

    // MARK: - Day 7 transfer

    private func previewedFamilies() -> [String] {
        let rows = progressRows().filter { $0.kind == "transfer_preview" && $0.state == "previewed" }
        return Array(Set(rows.map { $0.itemId })).sorted()
    }

    private func allTransferAttemptFamilies() -> Set<String> {
        let rows: [Row] = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT DISTINCT family FROM week1_transfer_attempt")
        }) ?? []
        return Set(rows.map { str($0, "family") })
    }

    public func recordTransferPreview(family: String, catalog: ContentCatalog? = nil, now: Date = Date()) {
        var day = 7
        if let catalog, let record = transferRecords(catalog: catalog).first(where: { $0.family == family }) {
            day = record.fromDay
        }
        try? upsertProgress(day: day, kind: "transfer_preview", itemId: family, state: "previewed", now: now)
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE week1_transfer_session SET completed_at = ? WHERE mode = 'formal' AND completed_at IS NULL", arguments: [now.timeIntervalSince1970])
        }
    }

    public func transferOverview(catalog: ContentCatalog, now: Date = Date()) -> Week1TransferOverview {
        let records = transferRecords(catalog: catalog)
        let summary = overview(catalog: catalog, now: now)
        let used = allTransferAttemptFamilies()
        let previewed = Set(previewedFamilies())
        let unseen = records.map { $0.family }.filter { !used.contains($0) && !previewed.contains($0) }
        let audioOK = records.allSatisfy { mediaAvailable(id: $0.audioId, catalog: catalog) }
        let openSession: Row? = try? userDB.queue.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_session WHERE completed_at IS NULL ORDER BY started_at DESC LIMIT 1")
        }
        let formal = summary.d7Unlocked && records.count == 6 && unseen.count == records.count && audioOK
        let reason: String
        if !summary.hasContent || records.isEmpty {
            reason = "首周课程包未就绪"
        } else if !summary.d7Unlocked {
            reason = "完成 D1–D6 后解锁第 7 天综合复测"
        } else if !audioOK {
            reason = "复测音频缺失或损坏，请先修复课包；当前仅可做普通练习"
        } else if unseen.count < records.count {
            reason = "已有材料被预览或使用，不再是六组未见题；本次改做练习，不计首次复测"
        } else {
            reason = "六组未见材料可用"
        }
        let submitted = Set((try? userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT DISTINCT family FROM week1_transfer_attempt WHERE submitted_at IS NOT NULL")
        }) ?? [])
        return Week1TransferOverview(
            unlocked: summary.d7Unlocked, formalAvailable: formal, totalFamilies: records.count,
            unseenFamilies: unseen,
            submittedFamilies: records.map { $0.family }.filter { submitted.contains($0) },
            previewedFamilies: Array(previewed).sorted(), reason: reason,
            openSessionId: openSession.map { str($0, "id") }, openSessionMode: openSession.map { str($0, "mode") }
        )
    }

    public func startTransferSession(catalog: ContentCatalog, now: Date = Date()) throws -> Week1TransferSessionInfo {
        let records = transferRecords(catalog: catalog)
        guard !records.isEmpty else { throw Week1Error.contentMissing }
        let summary = overview(catalog: catalog, now: now)
        guard summary.d7Unlocked else { throw Week1Error.dayLocked(7) }
        let total = records.count
        let mode: String
        let families: [String]
        if let open = try userDB.queue.read({ db in try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_session WHERE completed_at IS NULL ORDER BY started_at DESC LIMIT 1") }) {
            let list = JSONCoding.decode([String].self, fromString: str(open, "family_list_json")) ?? []
            let sid = str(open, "id")
            let done: [String] = (try? userDB.queue.read { db in
                try String.fetchAll(db, sql: "SELECT DISTINCT family FROM week1_transfer_attempt WHERE session_id = ? AND submitted_at IS NOT NULL ORDER BY family", arguments: [sid])
            }) ?? []
            return Week1TransferSessionInfo(sessionId: sid, mode: str(open, "mode"), families: list, completedFamilies: done, startedAt: optDouble(open, "started_at") ?? 0, isResumed: true)
        }
        let used = allTransferAttemptFamilies()
        let previewed = Set(previewedFamilies())
        let unseen = records.map { $0.family }.filter { !used.contains($0) && !previewed.contains($0) }
        let audioOK = records.allSatisfy { mediaAvailable(id: $0.audioId, catalog: catalog) }
        if total == 6 && unseen.count == total && audioOK {
            mode = "formal"
            families = records.map { $0.family }
        } else {
            mode = "practice"
            families = records.map { $0.family }
        }
        let sessionId = "w1ts_\(Int(now.timeIntervalSince1970 * 1000))_\(String(UUID().uuidString.prefix(6)).lowercased())"
        let dayKey = DayClock.dayKey(for: now)
        try userDB.queue.write { db in
            try db.execute(sql: "INSERT INTO week1_transfer_session(id, mode, started_day, started_at, family_list_json) VALUES (?,?,?,?,?)", arguments: [sessionId, mode, dayKey, now.timeIntervalSince1970, JSONCoding.encodeString(families)])
        }
        return Week1TransferSessionInfo(sessionId: sessionId, mode: mode, families: families, completedFamilies: [], startedAt: now.timeIntervalSince1970, isResumed: false)
    }

    private func transferRecord(family: String, catalog: ContentCatalog) -> Week1TransferRecord? {
        transferRecords(catalog: catalog).first { $0.family == family }
    }

    private func transferRow(attemptId: String) -> Row? {
        try? userDB.queue.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_attempt WHERE attempt_id = ?", arguments: [attemptId])
        }
    }

    private func transferStart(from row: Row, record: Week1TransferRecord, isResumed: Bool) -> Week1TransferStart {
        Week1TransferStart(
            attemptId: str(row, "attempt_id"), family: str(row, "family"), sessionId: str(row, "session_id"),
            mode: str(row, "mode"), isUnseen: int(row, "is_unseen") != 0, fromDay: int(row, "from_day"),
            prompt: record.prompt, audioId: record.audioId, oralText: str(row, "oral_text"),
            messageText: str(row, "message_text"), hintShown: int(row, "hint_shown") != 0,
            audioPlayed: int(row, "audio_played") != 0, startedAt: optDouble(row, "started_at") ?? 0,
            isResumed: isResumed
        )
    }

    public func startTransfer(family: String, sessionId: String, catalog: ContentCatalog, now: Date = Date()) throws -> Week1TransferStart {
        guard let record = transferRecord(family: family, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        let session: Row? = try userDB.queue.read { db in
            try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_session WHERE id = ?", arguments: [sessionId])
        }
        guard let session else { throw Week1Error.sessionNotFound(sessionId) }
        let families = JSONCoding.decode([String].self, fromString: str(session, "family_list_json")) ?? []
        guard families.contains(family) else { throw Week1Error.familyNotFound(family) }
        guard mediaAvailable(id: record.audioId, catalog: catalog) else { throw VocabularyError.materialMissing("复测音频") }
        let mode = str(session, "mode")
        if let existing = try userDB.queue.read({ db in
            try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_attempt WHERE session_id = ? AND family = ? AND submitted_at IS NULL ORDER BY started_at DESC LIMIT 1", arguments: [sessionId, family])
        }) {
            return transferStart(from: existing, record: record, isResumed: true)
        }
        let occurrence = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM week1_transfer_attempt WHERE family = ?", arguments: [family]) ?? 0
        }) ?? 0
        let attemptId = "w1t_\(Int(now.timeIntervalSince1970 * 1000))_\(String(UUID().uuidString.prefix(6)).lowercased())"
        let unseen = mode == "formal" ? 1 : 0
        let dayKey = DayClock.dayKey(for: now)
        try userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO week1_transfer_attempt(attempt_id, family, from_day, occurrence, session_id, mode, is_unseen, started_at, local_day)
                VALUES (?,?,?,?,?,?,?,?,?)
                """, arguments: [attemptId, family, record.fromDay, occurrence + 1, sessionId, mode, unseen, now.timeIntervalSince1970, dayKey])
            try db.execute(sql: "UPDATE week1_transfer_session SET current_family = ? WHERE id = ?", arguments: [family, sessionId])
        }
        guard let row = transferRow(attemptId: attemptId) else { throw Week1Error.familyNotFound(family) }
        return transferStart(from: row, record: record, isResumed: false)
    }

    public func saveTransferDraft(attemptId: String, oralText: String, messageText: String, hintShown: Bool, now: Date = Date()) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE week1_transfer_attempt SET oral_text = ?, message_text = ?, hint_shown = ? WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [oralText, messageText, hintShown ? 1 : 0, attemptId])
        }
    }

    public func markTransferAudioPlayed(attemptId: String, now: Date = Date()) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE week1_transfer_attempt SET audio_played = 1 WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [attemptId])
        }
    }

    public func abandonTransfer(attemptId: String, now: Date = Date()) {
        try? userDB.queue.write { db in
            if let row = try Row.fetchOne(db, sql: "SELECT family, from_day, session_id FROM week1_transfer_attempt WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [attemptId]) {
                let family = str(row, "family")
                let fromDay = int(row, "from_day")
                let sessionId = str(row, "session_id")
                try db.execute(sql: "DELETE FROM week1_transfer_attempt WHERE attempt_id = ? AND submitted_at IS NULL", arguments: [attemptId])
                try Self.upsertProgress(db: db, day: fromDay, kind: "transfer_preview", itemId: family, state: "previewed", dayKey: DayClock.dayKey(for: now), now: now)
                if !sessionId.isEmpty {
                    try db.execute(sql: "UPDATE week1_transfer_session SET completed_at = ? WHERE id = ? AND mode = 'formal' AND completed_at IS NULL", arguments: [now.timeIntervalSince1970, sessionId])
                }
            }
        }
    }

    public func submitTransfer(attemptId: String, oralText: String?, messageText: String?, oralSkipped: Bool = false, recordingAvailable: Bool = false, oralEvidence: Week1OralEvidence? = nil, catalog: ContentCatalog, now: Date = Date()) throws -> Week1TransferResult {
        let initial = transferRow(attemptId: attemptId)
        guard let initialRow = initial else { throw Week1Error.familyNotFound(attemptId) }
        let family = str(initialRow, "family")
        guard let record = transferRecord(family: family, catalog: catalog) else { throw Week1Error.familyNotFound(family) }
        var result: Week1TransferResult?
        try userDB.queue.write { db in
            guard let row = try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_attempt WHERE attempt_id = ?", arguments: [attemptId]) else {
                throw Week1Error.familyNotFound(attemptId)
            }
            if let submittedAt = optDouble(row, "submitted_at"), submittedAt > 0 {
                result = self.makeTransferResult(row: row, record: record, alreadyExisted: true)
                return
            }
            guard int(row, "audio_played") != 0 else { throw Week1Error.audioNotPlayed }
            let storedOral = oralText ?? str(row, "oral_text")
            let storedMessage = messageText ?? str(row, "message_text")
            let trimmedOral = oralSkipped ? "" : storedOral.trimmingCharacters(in: .whitespacesAndNewlines)
            let trimmedMessage = storedMessage.trimmingCharacters(in: .whitespacesAndNewlines)
            let oralTypedDetail = Self.evaluateOralDetailed(text: trimmedOral, record: record)
            let messageDetail = Self.evaluateMessageDetailed(text: trimmedMessage, record: record)
            let oralMatch = oralTypedDetail.evaluation
            let messageStatus = messageDetail.evaluation
            // 录音文件、识别证据和手打文字分列：没有可靠识别或人工核听时，口语一律未评估。
            var reliableEvidence = false
            var evidenceFailure: String?
            var oralStatus: Week1Evaluation = .notEvaluated
            var oralExplanation = oralTypedDetail.explanation
            if oralSkipped {
                evidenceFailure = "口语已跳过"
            } else if let evidence = oralEvidence {
                if !recordingAvailable {
                    evidenceFailure = "识别证据缺少录音文件"
                } else if evidence.attemptId != attemptId {
                    evidenceFailure = "识别证据 attemptId 与本题不匹配"
                } else if evidence.recordingVersion <= 0 {
                    evidenceFailure = "识别证据缺少录音版本"
                } else if evidence.manuallyEdited {
                    evidenceFailure = "人工修改后失去独立口语资格"
                } else if evidence.recognizedText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    evidenceFailure = "识别证据没有可校验文本"
                } else {
                    let recognizedDetail = Self.evaluateOralDetailed(text: evidence.recognizedText, record: record)
                    reliableEvidence = true
                    oralStatus = recognizedDetail.evaluation
                    oralExplanation = "可靠\(evidence.source == .recognition ? "识别" : "人工核听")证据：\(recognizedDetail.explanation)"
                }
            } else if recordingAvailable {
                evidenceFailure = "仅有录音文件，未提供可靠识别或人工核听证据"
            } else {
                evidenceFailure = "未提供可靠识别或人工核听证据"
            }
            if !reliableEvidence { oralStatus = .notEvaluated }
            let overall: Week1Evaluation
            if oralStatus == .notEvaluated {
                overall = .notEvaluated
            } else if oralStatus == .accepted && messageStatus == .accepted {
                overall = .accepted
            } else if oralStatus == .incorrect || messageStatus == .incorrect {
                overall = .incorrect
            } else {
                overall = .pending
            }
            let note: String
            if reliableEvidence {
                if oralStatus == .pending || messageStatus == .pending {
                    note = "口语与短消息事实核对后仍有待确认字段；已保留原始作答。"
                } else {
                    note = "口语依据可靠识别/人工核听证据与短消息分别判定；请对照 must、oral、message 与 reject。"
                }
            } else if oralSkipped || trimmedOral.isEmpty {
                note = "口语未评估：未作答或跳过，不能用写作替代。\(evidenceFailure.map { "（\($0)）" } ?? "")"
            } else if recordingAvailable {
                note = "口语未评估：\(evidenceFailure ?? "缺少可靠证据")；文字反馈单列，整体不能显示为通过。"
            } else {
                note = "口语未评估：\(evidenceFailure ?? "缺少可靠证据")；文字反馈仅作参考。"
            }
            let detail = StoredDetail(
                oralStatus: oralStatus.rawValue, oralMatchStatus: oralMatch.rawValue, messageStatus: messageStatus.rawValue,
                recordingAvailable: recordingAvailable, statusNote: note,
                oralExplanation: oralExplanation, messageExplanation: messageDetail.explanation,
                reliableOralEvidence: reliableEvidence
            )
            let dayKey = DayClock.dayKey(for: now)
            let nowTS = now.timeIntervalSince1970
            try db.execute(sql: """
                UPDATE week1_transfer_attempt
                SET oral_text = ?, message_text = ?, oral_skipped = ?, submitted_at = ?, local_day = ?, classification = ?, detail_json = ?
                WHERE attempt_id = ? AND submitted_at IS NULL
                """, arguments: [trimmedOral, trimmedMessage, oralSkipped ? 1 : 0, nowTS, dayKey, overall.rawValue, JSONCoding.encodeString(detail), attemptId])
            guard db.changesCount == 1 else {
                throw Week1Error.familyNotFound(attemptId)
            }
            let sessionId = str(row, "session_id")
            try db.execute(sql: "INSERT INTO week1_progress(day, item_kind, item_id, state, first_day, last_day, updated_at) VALUES (?,?,?,?,?,?,?) ON CONFLICT(day, item_kind, item_id) DO UPDATE SET state = excluded.state, last_day = excluded.last_day, updated_at = excluded.updated_at", arguments: [record.fromDay, "transfer", family, "done", dayKey, dayKey, nowTS])
            if !sessionId.isEmpty, let session = try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_session WHERE id = ?", arguments: [sessionId]) {
                let families = JSONCoding.decode([String].self, fromString: str(session, "family_list_json")) ?? []
                let completed = try Int.fetchOne(db, sql: "SELECT COUNT(DISTINCT family) FROM week1_transfer_attempt WHERE session_id = ? AND submitted_at IS NOT NULL", arguments: [sessionId]) ?? 0
                if completed >= families.count {
                    try db.execute(sql: "UPDATE week1_transfer_session SET completed_at = ? WHERE id = ? AND completed_at IS NULL", arguments: [nowTS, sessionId])
                }
            }
            guard let updated = try Row.fetchOne(db, sql: "SELECT * FROM week1_transfer_attempt WHERE attempt_id = ?", arguments: [attemptId]) else {
                throw Week1Error.familyNotFound(attemptId)
            }
            result = self.makeTransferResult(row: updated, record: record, alreadyExisted: false)
        }
        guard let result else { throw Week1Error.familyNotFound(attemptId) }
        return result
    }

    public func transferResult(attemptId: String, catalog: ContentCatalog) -> Week1TransferResult? {
        guard let row = transferRow(attemptId: attemptId), optDouble(row, "submitted_at") != nil else { return nil }
        guard let record = transferRecords(catalog: catalog).first(where: { $0.family == str(row, "family") }) else { return nil }
        return makeTransferResult(row: row, record: record, alreadyExisted: false)
    }

    private func makeTransferResult(row: Row, record: Week1TransferRecord, alreadyExisted: Bool) -> Week1TransferResult {
        let detail = JSONCoding.decode(StoredDetail.self, fromString: str(row, "detail_json")) ?? StoredDetail(
            oralStatus: Week1Evaluation.notEvaluated.rawValue,
            oralMatchStatus: Week1Evaluation.notEvaluated.rawValue,
            messageStatus: Week1Evaluation.pending.rawValue,
            recordingAvailable: false, statusNote: ""
        )
        let oralText = str(row, "oral_text")
        let messageText = str(row, "message_text")
        let reliable = detail.reliableOralEvidence ?? false
        let storedOral = Week1Evaluation(rawValue: detail.oralStatus) ?? .notEvaluated
        let storedOverall = Week1Evaluation(rawValue: str(row, "classification")) ?? .notEvaluated
        let oralStatus: Week1Evaluation = reliable ? storedOral : .notEvaluated
        let overall: Week1Evaluation = reliable ? storedOverall : .notEvaluated
        let oralExplanation = detail.oralExplanation ?? Self.evaluateOralDetailed(text: oralText, record: record).explanation
        let messageExplanation = detail.messageExplanation ?? Self.evaluateMessageDetailed(text: messageText, record: record).explanation
        let statusNote: String
        if reliable {
            statusNote = detail.statusNote
        } else if detail.reliableOralEvidence != nil {
            statusNote = detail.statusNote.isEmpty ? "口语未评估：未提供可靠识别或人工核听证据。" : detail.statusNote
        } else if detail.recordingAvailable || !oralText.isEmpty {
            statusNote = "口语未评估：历史记录没有可靠识别或人工核听证据，文字反馈单列，保留原始作答。"
        } else {
            statusNote = detail.statusNote.isEmpty ? "口语未评估：未作答或跳过。" : detail.statusNote
        }
        return Week1TransferResult(
            attemptId: str(row, "attempt_id"), family: record.family, sessionId: str(row, "session_id"),
            mode: str(row, "mode"), isUnseen: int(row, "is_unseen") != 0,
            classification: overall,
            oralStatus: oralStatus,
            oralMatchStatus: Week1Evaluation(rawValue: detail.oralMatchStatus) ?? .notEvaluated,
            messageStatus: Week1Evaluation(rawValue: detail.messageStatus) ?? .pending,
            statusNote: statusNote, oralText: oralText, messageText: messageText,
            script: record.script, prompt: record.prompt, message: record.message, reject: record.reject,
            why: record.why, must: record.must, oralAccepted: record.oral, alreadyExisted: alreadyExisted,
            oralExplanation: oralExplanation, messageExplanation: messageExplanation,
            reliableOralEvidence: reliable
        )
    }

    // MARK: - Structured fact evaluation

    public static func normalizedTokens(_ text: String) -> [String] {
        Week1TextNormalizer.normalizedTokens(text)
    }

    public static func evaluateOralDetailed(text: String, record: Week1TransferRecord) -> Week1EvaluationDetail {
        TransferFactEvaluator.evaluate(text: text, record: record, mode: .oral)
    }

    public static func evaluateMessageDetailed(text: String, record: Week1TransferRecord) -> Week1EvaluationDetail {
        TransferFactEvaluator.evaluate(text: text, record: record, mode: .message)
    }

    public static func evaluateOral(text: String, record: Week1TransferRecord) -> Week1Evaluation {
        evaluateOralDetailed(text: text, record: record).evaluation
    }

    public static func evaluateMessage(text: String, record: Week1TransferRecord) -> Week1Evaluation {
        evaluateMessageDetailed(text: text, record: record).evaluation
    }
}
