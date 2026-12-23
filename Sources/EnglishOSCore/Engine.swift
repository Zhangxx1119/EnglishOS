import Foundation
import GRDB

public final class EnglishOSEngine {
    public let root: URL
    public let userDB: UserDatabase
    public let packs: PackManager
    public let learning: LearningService
    public let notes: NoteService
    public let wordbook: WordbookService
    public let vocabulary: VocabularyService
    public let week1: Week1Service
    public let ai: AICoordinator

    public init(root: URL = AppPaths.defaultRoot(), builtinPackURL: URL? = nil, builtinDictionaryURL: URL? = nil, vocabularyCatalogURL: URL? = nil, builtinWeek1URL: URL? = nil, builtinPlusURL: URL? = nil) throws {
        self.root = root
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let dbURL = root.appendingPathComponent("database/english_user.db")
        self.userDB = try UserDatabase(url: dbURL)
        self.learning = LearningService(userDB: userDB)
        self.notes = NoteService(userDB: userDB)
        self.wordbook = WordbookService(userDB: userDB)
        let vocabularyCatalog: VocabularyCatalog
        if let vocabularyCatalogURL, let data = try? Data(contentsOf: vocabularyCatalogURL), let loaded = try? VocabularyCatalog(data: data) {
            vocabularyCatalog = loaded
        } else {
            vocabularyCatalog = try VocabularyCatalog(data: Data("[]".utf8))
        }
        self.vocabulary = VocabularyService(userDB: userDB, catalog: vocabularyCatalog)
        self.week1 = Week1Service(userDB: userDB, vocabulary: vocabulary)
        self.ai = AICoordinator(userDB: userDB)
        self.packs = PackManager(root: root, userDB: userDB)
        self.packs.bootstrap(builtinZipURL: builtinPackURL)
        if let builtinDictionaryURL {
            self.packs.activateBundledIfNeeded(from: builtinDictionaryURL)
        }
        if let builtinPlusURL {
            self.packs.activateBundledIfNeeded(from: builtinPlusURL)
        }
        if let builtinWeek1URL {
            self.packs.activateBundledIfNeeded(from: builtinWeek1URL)
        }
    }

    public var catalog: ContentCatalog { packs.catalog }
    public var contentVersion: String { catalog.versionSignature.isEmpty ? "none" : catalog.versionSignature }

    // MARK: - Preferences

    public var dayBudgetMinutes: Int { userDB.intPreference("day_budget_minutes", default: 60) }
    public func setDayBudget(_ minutes: Int) { userDB.setPreference("day_budget_minutes", String(max(5, minutes))) }

    public var selectedSessionMinutes: Int { userDB.intPreference("session_minutes", default: 5) }
    public func setSelectedSessionMinutes(_ minutes: Int) { userDB.setPreference("session_minutes", String(minutes)) }

    public var cannotSpeak: Bool { userDB.boolPreference("cannot_speak", default: false) }
    public var cannotListen: Bool { userDB.boolPreference("cannot_listen", default: false) }

    public func setSessionConditions(cannotSpeak: Bool, cannotListen: Bool) {
        userDB.setPreference("cannot_speak", cannotSpeak ? "1" : "0")
        userDB.setPreference("cannot_listen", cannotListen ? "1" : "0")
    }

    public var appearance: String { userDB.preference("appearance") ?? "system" }

    // MARK: - High level

    public func plan(availableMinutes: Int? = nil, now: Date = Date()) -> TodayPlan {
        learning.todayPlan(catalog: catalog, availableMinutes: availableMinutes ?? selectedSessionMinutes, cannotSpeak: cannotSpeak, cannotListen: cannotListen, now: now)
    }

    public func report(days: Int? = 7, difficulty: String? = "basic", now: Date = Date()) -> WeeklyReport {
        ReportService.weeklyReport(learning: learning, catalog: catalog, days: days, difficulty: difficulty, now: now)
    }

    public func offlineReadiness(now: Date = Date()) -> OfflineReadiness {
        let caps = ai.capabilities()
        let detail: String
        let ready: Bool
        switch caps.mode {
        case .basic:
            ready = true
            detail = "可用内置讲解与规则批改，不影响课包完整性"
        case .localAI:
            ready = caps.chatReady
            detail = caps.chatReady ? "可用于文字答疑和语音练习，不影响课包完整性" : "本机模型未就绪，仍可使用内置课堂与录音回放"
        case .onlineAI:
            ready = caps.chatReady
            detail = caps.chatReady ? "已授权在线服务，断网时自动回退内置课堂" : "在线服务当前不可用，断网时使用内置课堂"
        }
        return OfflineChecker.check(catalog: catalog, learning: learning, packs: packs, aiReady: ready, aiDetail: detail, now: now)
    }

    public func lookup(_ query: String) -> DictionaryLookupResult {
        var combined = catalog.lookup(query)
        let userEntries = wordbook.lookupUserWords(query)
        if !userEntries.isEmpty {
            var seen = Set(combined.entries.map { $0.id })
            for entry in userEntries where seen.insert(entry.id).inserted {
                combined.entries.append(entry)
            }
            combined.pendingAvailable = combined.entries.isEmpty && combined.phrases.isEmpty
        }
        combined.entries = combined.entries.map { vocabulary.correctedEntry($0) }
        return combined
    }

    public func wordEntry(id: String) -> WordEntry? {
        guard let entry = catalog.wordEntry(id: id) ?? wordbook.wordEntry(wordId: id) else { return nil }
        return vocabulary.correctedEntry(entry)
    }

    // MARK: - Actions

    public func startAttempt(questionId: String, sessionKind: SessionKind, now: Date = Date()) throws -> (StartInfo, QuestionInfo) {
        guard let question = catalog.question(id: questionId) else { throw LearningError.questionMissing(questionId) }
        let started = try learning.startAttempt(question: question, sessionKind: sessionKind, contentVersion: contentVersion, now: now)
        let info = StartInfo(started: started, question: question, lesson: catalog.lesson(id: question.lessonId), knowledgePoint: catalog.knowledgePoint(id: question.knowledgePointId))
        return (info, question)
    }

    public func submit(attemptId: String, answer: AttemptAnswer, asRevision: Bool = false, now: Date = Date()) throws -> AttemptReceipt {
        try learning.submit(attemptId: attemptId, answer: answer, asRevision: asRevision, catalog: catalog, now: now)
    }

    public func recordHelp(attemptId: String, kind: HelpKind, ability: Ability, detail: String? = nil) -> Bool {
        learning.recordHelp(attemptId: attemptId, kind: kind, ability: ability, detail: detail)
    }

    public func exportBackup(now: Date = Date()) throws -> BackupSummary {
        try BackupService.exportBackup(userDB: userDB, packs: packs, now: now)
    }

    public func previewBackup(url: URL) -> BackupPreview {
        BackupService.previewBackup(url: url, packs: packs)
    }

    public func restoreBackup(url: URL, sourceName: String? = nil, now: Date = Date()) throws -> RestoreResult {
        try BackupService.restoreBackup(url: url, sourceName: sourceName, userDB: userDB, packs: packs, now: now)
    }

    public func clearPersonalData(now: Date = Date()) throws {
        try BackupService.clearPersonalData(userDB: userDB, packs: packs, now: now)
    }

    public func backupHistory(limit: Int = 20) -> [(id: Int64, path: String, kind: String, day: String, createdAt: Double)] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM backup_ledger ORDER BY id DESC LIMIT ?", arguments: [limit]).map { row in
                let id: Int64 = row["id"] ?? 0
                let createdAt: Double = row["created_at"] ?? 0
                let path: String = row["path"] ?? ""
                let kind: String = row["kind"] ?? ""
                let day: String = row["local_day"] ?? ""
                return (id, path, kind, day, createdAt)
            }
        }) ?? []
    }
}

public struct StartInfo: Equatable, Sendable {
    public var started: StartedAttempt
    public var question: QuestionInfo
    public var lesson: LessonInfo?
    public var knowledgePoint: KnowledgePointInfo?
}
