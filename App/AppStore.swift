import SwiftUI
import AppKit
import UniformTypeIdentifiers
import EnglishOSCore

enum AppPage: Hashable {
    case today
    case wordbook
    case customWordbook
    case listening(lessonId: String?, questionId: String?)
    case classroom(lessonId: String?, questionId: String?)
    case dictionary(query: String)
    case writing(lessonId: String?, questionId: String?)
    case reading(lessonId: String?, questionId: String?)
    case report
    case resources
    case models
    case backup
    case courses
    case courseDetail(String)
    case review
}

enum SidebarItem: String, CaseIterable, Identifiable {
    case today, wordbook, listening, classroom, dictionary, writing, report, resources, models, backup
    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: return "今天"
        case .wordbook: return "记单词"
        case .listening: return "听力训练"
        case .classroom: return "AI 课堂"
        case .dictionary: return "单词与词组"
        case .writing: return "写作练习"
        case .report: return "学习报告"
        case .resources: return "资源中心"
        case .models: return "模型与权限"
        case .backup: return "备份与恢复"
        }
    }

    var symbol: String {
        switch self {
        case .today: return "house"
        case .wordbook: return "rectangle.stack"
        case .listening: return "headphones"
        case .classroom: return "waveform"
        case .dictionary: return "book"
        case .writing: return "pencil"
        case .report: return "chart.bar"
        case .resources: return "shippingbox"
        case .models: return "slider.horizontal.3"
        case .backup: return "externaldrive"
        }
    }
}

struct UsageRow: Identifiable, Equatable {
    var id: Int64
    var requestId: String
    var service: String
    var task: String
    var day: String
    var inputUnits: Int
    var outputUnits: Int
    var estimatedCost: Double
    var status: String
    var createdAt: Double
}

struct BackupHistoryItem: Identifiable, Equatable {
    var id: Int64
    var fileName: String
    var kind: String
    var day: String
    var createdAt: Double
}

enum WordSessionPhase: Equatable {
    case front, quiz, result
}

struct WordSessionState: Equatable {
    var start: WordAttemptStart
    var phase: WordSessionPhase = .front
    var rating: String? = nil
    var spellingInput: String = ""
    var inputError: String? = nil
    var outcome: WordStudyOutcome? = nil
}

enum VocabularyRootTab: String, CaseIterable, Identifiable {
    case today, plan, library, notebook, growth
    var id: String { rawValue }
    var title: String {
        switch self {
        case .today: return "今日学习"
        case .plan: return "学习计划"
        case .library: return "词库分类"
        case .notebook: return "生词本"
        case .growth: return "成长记录"
        }
    }
    var symbol: String {
        switch self {
        case .today: return "sun.max"
        case .plan: return "list.bullet.clipboard"
        case .library: return "books.vertical"
        case .notebook: return "bookmark"
        case .growth: return "chart.line.uptrend.xyaxis"
        }
    }
}

struct VocabularyLibraryFilter: Equatable {
    var query: String = ""
    var domain: String? = nil
    var topic: String? = nil
    var stage: Int? = nil
    var status: String? = nil
}

enum VocabularyStudyPhase: Equatable {
    case question, result
}

struct VocabularyStudySession: Equatable {
    var task: VocabularyTask
    var start: VocabularyAttemptStart
    var phase: VocabularyStudyPhase = .question
    var selectedIndex: Int? = nil
    var answerText: String = ""
    var hintShown: Bool = false
    var helpUsed: Bool = false
    var inputError: String? = nil
    var outcome: VocabularyAttemptOutcome? = nil
}

enum VocabularyDiagnosisPhase: Equatable {
    case listening, reading, speaking, result
}

struct VocabularyDiagnosisState: Equatable {
    var session: VocabularyDiagnosisSession
    var index: Int = 0
    var phase: VocabularyDiagnosisPhase = .listening
    var selectedIndex: Int? = nil
    var listeningResults: [String: Bool] = [:]
    var readingResults: [String: Bool] = [:]
    var speakingResults: [String: String] = [:]
    var oralQueue: [String] = []
    var oralIndex: Int = 0
    var typedAnswer: String = ""
    var result: VocabularyDiagnosisResult? = nil
    var timedOut: Bool = false
}

struct VocabularyTutorState: Equatable {
    var title: String
    var meaning: String
    var response: String
    var source: String
    var isLoading: Bool
    var note: String? = nil
}

@MainActor
final class AppStore: ObservableObject {
    let engine: EnglishOSEngine
    let audioPlayer = AudioPlayerService()
    let recorder = RecordingService()
    let speech = SpeechService()
    let builtinPackURL: URL?
    let builtinDictionaryURL: URL?
    let vocabularyCatalogURL: URL?

    // MARK: Navigation
    @Published var pages: [AppPage] = [.today]
    @Published var forwardStack: [AppPage] = []
    @Published var quickQuery: String = ""
    @Published var quickFocusTick: Int = 0
    @Published var alertMessage: String?
    @Published var toastMessage: String?

    // MARK: Today
    @Published var plan: TodayPlan = TodayPlan(hero: nil, upcoming: [], currentLessonId: nil, currentLessonTitle: nil, dueReviewCount: 0, dueReviewMinutes: 0, todaySeconds: 0, dayBudgetMinutes: 60)
    @Published var sessionMinutes: Int = 5
    @Published var cannotSpeak: Bool = false
    @Published var cannotListen: Bool = false
    @Published var showMoreEntries: Bool = false
    @Published var todaySeconds: Int = 0
    @Published var dayBudgetMinutes: Int = 60
    @Published var showCustomMinutesSheet: Bool = false
    @Published var customMinutesText: String = ""
    @Published var customMinutesError: String? = nil

    // MARK: Audio
    @Published var audio = AudioState()

    // MARK: Sessions
    @Published var listening: ListeningSession?
    @Published var classroom: ClassroomSession?
    @Published var writing: WritingSession?
    @Published var reading: ReadingSession?
    @Published var recordingElapsed: Double = 0
    @Published var recordingIsActive: Bool = false
    @Published var recordingIsPlayingBack: Bool = false
    @Published var recordingSignalDetected: Bool = false
    var nextSessionKind: SessionKind = .check
    var nextReviewTaskId: Int64?

    // MARK: Dictionary
    @Published var lookupQuery: String = ""
    @Published var lookupResult: DictionaryLookupResult?
    @Published var favorites: [FavoriteRow] = []
    @Published var pendingLookups: [PendingLookupRow] = []
    @Published var dictionaryWordMastery: [Ability: MasteryRow] = [:]
    @Published var dictionaryNote: String = ""
    @Published var dictionaryNoteSaved: Bool = false
    @Published var reviewedWordIDs: Set<String> = []
    @Published var reviewedMeaningIDs: Set<String> = []
    @Published var dictionaryReturnLabel: String? = nil

    // MARK: Wordbook
    @Published var wordOverview: WordStudyOverview?
    @Published var wordStats: WordStudyStats?
    @Published var wordUserWords: [UserWordRow] = []
    @Published var wordSession: WordSessionState?
    @Published var wordImportPreview: WordImportPreview?
    @Published var wordImportSourceName: String = ""
    @Published var showWordImportSheet: Bool = false
    @Published var wordAddVisible: Bool = false
    @Published var wordAddLemma: String = ""
    @Published var wordAddPos: String = ""
    @Published var wordAddPhonetic: String = ""
    @Published var wordAddMeaning: String = ""
    @Published var wordAddExample: String = ""
    @Published var wordAddExampleZh: String = ""
    @Published var wordAddError: String?

    // MARK: Vocabulary v1.2.0
    @Published var vocabularyTab: VocabularyRootTab = .today
    @Published var vocabularyOverview: VocabularyDailyOverview?
    @Published var vocabularyGrowth: VocabularyGrowthReport?
    @Published var vocabularyPresets: [VocabularyPlanPresetInfo] = []
    @Published var vocabularyPlanPreviews: [String: VocabularyPlanPreview] = [:]
    @Published var vocabularyLatestDiagnosis: VocabularyDiagnosisResult?
    @Published var vocabularySession: VocabularyStudySession?
    @Published var vocabularyDiagnosis: VocabularyDiagnosisState?
    @Published var vocabularyFavorites: [VocabularyFavoriteRow] = []
    @Published var vocabularyNotes: [VocabularyNoteRow] = []
    @Published var vocabularyLibraryFilter = VocabularyLibraryFilter()
    @Published var vocabularyLibraryResults: [VocabularyCandidate] = []
    @Published var vocabularyLibraryTotal: Int = 0
    @Published var vocabularyDetail: VocabularyWordDetail?
    @Published var vocabularyDetailMeaningId: String?
    @Published var vocabularyDetailNote: String = ""
    @Published var vocabularyDetailFavorite: Bool = false
    @Published var vocabularyDetailReviewAbilities: Set<String> = []
    @Published var vocabularyTutor: VocabularyTutorState?
    @Published var dictionarySelectedMeaningID: String? = nil
    @Published var dictionaryMeaningFavorite: Bool = false
    @Published var dictionaryMeaningInReview: Bool = false
    @Published var dictionaryMeaningSources: [String] = []

    // MARK: Report
    @Published var reportDays: Int? = 7
    @Published var reportDifficulty: String? = "basic"
    @Published var report: WeeklyReport?
    @Published var evidenceAbility: Ability?
    @Published var evidenceItems: [ReportEvidence] = []

    // MARK: Resources
    @Published var offline: OfflineReadiness?
    @Published var installedPacks: [PackActivationRow] = []
    @Published var resourceMessage: String?
    @Published var isInstallingPack: Bool = false
    @Published var showPackImporter: Bool = false

    // MARK: Courses & review
    @Published var courses: [CourseInfo] = []
    @Published var courseDetailId: String?
    @Published var reviewItems: [ReviewQueueItem] = []
    @Published var lessonProgressByLesson: [String: LessonProgressInfo] = [:]

    // MARK: Models & permissions
    @Published var capabilities: AICapabilities?
    @Published var onlyLocal: Bool = true
    @Published var mode: RunMode = .basic
    @Published var ollamaEnabled: Bool = false
    @Published var ollamaEndpoint: String = "http://127.0.0.1:11434"
    @Published var localModels: [String] = []
    @Published var selectedLocalModel: String = ""
    @Published var probeDetail: String = ""
    @Published var isProbing: Bool = false
    @Published var onlineBaseURL: String = ""
    @Published var onlineModel: String = ""
    @Published var onlineAPIKeyInput: String = ""
    @Published var onlineKeyPresent: Bool = false
    @Published var priceInput: String = ""
    @Published var priceOutput: String = ""
    @Published var budgetDaily: String = ""
    @Published var budgetMonthly: String = ""
    @Published var permText: Bool = false
    @Published var permAudio: Bool = false
    @Published var permMaterial: Bool = false
    @Published var budget: BudgetStatus?
    @Published var usageRows: [UsageRow] = []

    // MARK: Backup
    @Published var backupPreview: BackupPreview?
    @Published var backupPreviewCopyURL: URL?
    @Published var backupPreviewSourceName: String?
    @Published var backupPreviewExpanded: Bool = false
    @Published var lastBackupSummary: BackupSummary?
    @Published var restoreResult: RestoreResult?
    @Published var backupMessage: String?
    @Published var backupHistory: [BackupHistoryItem] = []
    @Published var clearConfirmStage: Int = 0
    @Published var isRestoring: Bool = false
    @Published var showBackupImporter: Bool = false

    // MARK: Clock internals
    private var clockTimer: Timer?
    private var pendingSeconds: Int = 0
    private var pendingDay: String = ""
    private var lastInteraction = Date()
    private var isSleeping = false
    var clockSource: String = "lesson"
    var clockRefId: String?

    // MARK: Init

    init() throws {
        let bundleURL = Bundle.main.url(forResource: "StarterPack", withExtension: "eospack")
        let dictionaryURL = Bundle.main.url(forResource: "VocabularyCore", withExtension: "eospack")
        let catalogURL = Bundle.main.url(forResource: "vocabulary_catalog", withExtension: "json")
        self.builtinPackURL = bundleURL
        self.builtinDictionaryURL = dictionaryURL
        self.vocabularyCatalogURL = catalogURL
        self.engine = try EnglishOSEngine(builtinPackURL: bundleURL, builtinDictionaryURL: dictionaryURL, vocabularyCatalogURL: catalogURL)
        self.sessionMinutes = engine.selectedSessionMinutes
        self.cannotSpeak = engine.cannotSpeak
        self.cannotListen = engine.cannotListen
        self.audioPlayer.onState = { [weak self] state in
            self?.audio = state
        }
        self.recorder.onChange = { [weak self] in
            guard let self else { return }
            self.recordingElapsed = self.recorder.elapsed
            self.recordingIsActive = self.recorder.isRecording
            self.recordingIsPlayingBack = self.recorder.isPlayingBack
            self.recordingSignalDetected = self.recorder.detectedSignal
            self.objectWillChange.send()
        }
        // 清理异常退出残留的临时录音
        let tempRecordingDir = engine.packs.stagingDirectory.appendingPathComponent("recording-tmp", isDirectory: true)
        try? FileManager.default.removeItem(at: tempRecordingDir)
        refreshHome()
        loadModelsState()
        refreshFavoritesAndLookups()
        NotificationCenter.default.addObserver(forName: NSApplication.didResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.handleResignActive() }
        }
        NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshHome() }
        }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.isSleeping = true; self?.handleResignActive() }
        }
        NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.isSleeping = false }
        }
    }

    // MARK: Navigation

    var currentPage: AppPage { pages.last ?? .today }

    var sidebarSelection: SidebarItem {
        switch currentPage {
        case .today, .courses, .courseDetail, .review: return .today
        case .wordbook, .customWordbook: return .wordbook
        case .listening, .reading: return .listening
        case .classroom: return .classroom
        case .dictionary: return .dictionary
        case .writing: return .writing
        case .report: return .report
        case .resources: return .resources
        case .models: return .models
        case .backup: return .backup
        }
    }

    func breadcrumb() -> [String] {
        switch currentPage {
        case .today: return ["学习", "今天"]
        case .wordbook: return ["学习", "记单词"]
        case .customWordbook: return ["学习", "记单词", "我的词书"]
        case .listening(let lessonId, _):
            return ["练习", "听力训练"] + (lessonId.map { [$0] } ?? [])
        case .classroom(let lessonId, _):
            return ["练习", "AI 课堂"] + (lessonId.map { [$0] } ?? [])
        case .dictionary:
            return ["练习", "单词与词组"]
        case .writing(let lessonId, _):
            return ["练习", "写作练习"] + (lessonId.map { [$0] } ?? [])
        case .reading(let lessonId, _):
            return ["练习", "阅读训练"] + (lessonId.map { [$0] } ?? [])
        case .report: return ["我的", "学习报告"]
        case .resources: return ["我的", "资源中心", "离线准备"]
        case .models: return ["我的", "模型与权限"]
        case .backup: return ["我的", "备份与恢复"]
        case .courses: return ["课程", "系统课程"]
        case .courseDetail(let id): return ["课程", "系统课程", id]
        case .review: return ["巩固", "复习"]
        }
    }

    func sidebarPage(_ item: SidebarItem) -> AppPage {
        switch item {
        case .today: return .today
        case .wordbook: return .wordbook
        case .listening: return .listening(lessonId: nil, questionId: nil)
        case .classroom: return .classroom(lessonId: nil, questionId: nil)
        case .dictionary: return .dictionary(query: "")
        case .writing: return .writing(lessonId: nil, questionId: nil)
        case .report: return .report
        case .resources: return .resources
        case .models: return .models
        case .backup: return .backup
        }
    }

    func selectSidebar(_ item: SidebarItem) {
        let target = sidebarPage(item)
        if pages == [target] { handleAppear(target); return }
        goToRoot(target)
    }

    func navigate(to page: AppPage) {
        saveActiveBreakpointIfNeeded()
        stopAudioForNavigation(to: page)
        forwardStack.removeAll()
        handleAppear(page)
        if currentPage != page {
            pages.append(page)
        }
    }

    func goBack() {
        guard pages.count > 1 else { return }
        saveActiveBreakpointIfNeeded()
        let target = pages[pages.count - 2]
        stopAudioForNavigation(to: target)
        let popped = pages.removeLast()
        forwardStack.append(popped)
        handleAppear(currentPage)
    }

    func goForward() {
        guard let next = forwardStack.last else { return }
        saveActiveBreakpointIfNeeded()
        stopAudioForNavigation(to: next)
        forwardStack.removeLast()
        handleAppear(next)
        pages.append(next)
    }

    func goToRoot(_ page: AppPage) {
        saveActiveBreakpointIfNeeded()
        stopAudioForNavigation(to: page)
        forwardStack.removeAll()
        handleAppear(page)
        pages = [page]
    }

    private func stopAudioForNavigation(to page: AppPage) {
        if page != currentPage {
            stopAudio()
            flushClock()
            clockTimer?.invalidate()
            clockTimer = nil
            if case .customWordbook = currentPage, case .customWordbook = page {} else if case .customWordbook = currentPage {
                wordSession = nil
            }
            clearRecordingWhenLeavingClassroom(to: page)
        }
    }

    /// 离开 AI 课堂（切到其他页面）时立即删除未收藏的临时录音。
    private func clearRecordingWhenLeavingClassroom(to next: AppPage) {
        guard case .classroom = currentPage else { return }
        if case .classroom = next { return }
        guard recorder.currentURL != nil || recorder.isRecording else { return }
        recorder.clearSavedCurrentAfterLeave()
        updateClassroom { c in
            c.recordingURL = nil
            c.recordingDuration = 0
            c.recordingInterrupted = false
            c.recordingWasSilent = false
        }
    }

    func handleAppear(_ page: AppPage) {
        switch page {
        case .today:
            refreshHome()
        case .wordbook:
            openVocabulary()
        case .customWordbook:
            openWordbook()
        case .listening(let lessonId, let questionId):
            openListening(lessonId: lessonId, questionId: questionId)
        case .classroom(let lessonId, let questionId):
            openClassroom(lessonId: lessonId, questionId: questionId)
        case .dictionary(let query):
            lookupQuery = query
            performLookup()
        case .writing(let lessonId, let questionId):
            openWriting(lessonId: lessonId, questionId: questionId)
        case .reading(let lessonId, let questionId):
            openReading(lessonId: lessonId, questionId: questionId)
        case .report:
            refreshReport()
        case .resources:
            refreshResources()
        case .models:
            loadModelsState()
        case .backup:
            refreshBackupState()
        case .courses:
            refreshCourses()
        case .courseDetail(let id):
            refreshCourses()
            courseDetailId = id
        case .review:
            refreshReviewQueue()
        }
    }

    // MARK: Today

    func refreshHome() {
        _ = engine.vocabulary.ensureDefaultPlan()
        plan = engine.plan(availableMinutes: sessionMinutes)
        dayBudgetMinutes = engine.dayBudgetMinutes
        todaySeconds = engine.userDB.effectiveSeconds(day: DayClock.dayKey()) + pendingSeconds
        vocabularyOverview = engine.vocabulary.overview(catalog: engine.catalog)
    }

    func applySessionMinutes(_ minutes: Int) {
        sessionMinutes = max(5, min(180, minutes))
        engine.setSelectedSessionMinutes(sessionMinutes)
        refreshHome()
    }

    func applyCustomMinutes() {
        if let value = Int(customMinutesText.trimmingCharacters(in: .whitespaces)), value >= 5, value <= 180 {
            customMinutesError = nil
            applySessionMinutes(value)
            showCustomMinutesSheet = false
        } else {
            customMinutesError = "请输入 5–180 之间的分钟数"
        }
    }

    func toggleCannotSpeak() {
        cannotSpeak.toggle()
        engine.setSessionConditions(cannotSpeak: cannotSpeak, cannotListen: cannotListen)
        refreshHome()
    }

    func toggleCannotListen() {
        cannotListen.toggle()
        engine.setSessionConditions(cannotSpeak: cannotSpeak, cannotListen: cannotListen)
        refreshHome()
    }

    func openTask(_ task: NextTask) {
        nextSessionKind = task.sessionKind
        nextReviewTaskId = task.reviewTaskId
        switch task.route {
        case .listening(let lessonId, let questionId):
            navigate(to: .listening(lessonId: lessonId, questionId: questionId))
        case .classroom(let lessonId, let questionId):
            navigate(to: .classroom(lessonId: lessonId, questionId: questionId))
        case .writing(let lessonId, let questionId):
            navigate(to: .writing(lessonId: lessonId, questionId: questionId))
        case .reading(let lessonId, let questionId):
            navigate(to: .reading(lessonId: lessonId, questionId: questionId))
        case .comprehensive(let lessonId):
            navigate(to: .courseDetail(lessonId))
        case .dictionaryWord(let wordId):
            navigate(to: .dictionary(query: wordId))
        case .reviewQueue, .reviewTask, .none:
            navigate(to: .review)
        }
    }

    func openDictionaryFromTopBar() {
        let q = quickQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        quickQuery = ""
        if !q.isEmpty, vocabularySession?.phase == .question {
            vocabularySession?.helpUsed = true
        }
        navigate(to: .dictionary(query: q))
    }

    // MARK: Clock

    func sessionIsActive() -> Bool {
        listening != nil || classroom != nil || writing != nil || reading != nil || wordSession != nil || vocabularySession != nil
    }

    func noteInteraction() {
        lastInteraction = Date()
    }

    func startClockIfNeeded() {
        noteInteraction()
        guard clockTimer == nil else { return }
        pendingDay = DayClock.dayKey()
        let t = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tickClock() }
        }
        RunLoop.main.add(t, forMode: .common)
        clockTimer = t
    }

    private func tickClock() {
        guard sessionIsActive(), NSApp.isActive, !isSleeping, Date().timeIntervalSince(lastInteraction) < 60 else {
            flushClock()
            return
        }
        if pendingDay != DayClock.dayKey() {
            flushClock()
            pendingDay = DayClock.dayKey()
        }
        if pendingSeconds == 0 { pendingDay = DayClock.dayKey() }
        pendingSeconds += 1
        todaySeconds = engine.userDB.effectiveSeconds(day: pendingDay) + pendingSeconds
        if pendingSeconds >= 5 { flushClock() }
    }

    func flushClock() {
        guard pendingSeconds > 0 else { return }
        let end = Date()
        let start = end.addingTimeInterval(-Double(pendingSeconds))
        engine.userDB.addEffectiveSeconds(pendingSeconds, day: pendingDay, source: clockSource, refId: clockRefId, startAt: start, endAt: end)
        pendingSeconds = 0
        todaySeconds = engine.userDB.effectiveSeconds(day: pendingDay)
    }

    func stopClockTimer() {
        flushClock()
        clockTimer?.invalidate()
        clockTimer = nil
    }

    func handleResignActive() {
        flushClock()
        if recorder.isRecording {
            stopRecordingInterrupted()
        }
        if audio.isPlaying || speech.isSpeaking {
            stopAudio()
        }
    }

    // MARK: Audio helpers

    @discardableResult
    func playAudio(mediaId: String, rate: Float = 1.0, token: String, onFinish: (() -> Void)? = nil) -> Bool {
        noteInteraction()
        if let url = engine.catalog.mediaFileURL(id: mediaId) {
            do {
                try audioPlayer.play(url: url, token: token, rate: rate) { [weak self] in
                    Task { @MainActor in
                        onFinish?()
                        self?.objectWillChange.send()
                    }
                }
                return true
            } catch {
                alertMessage = "无法播放音频：\(error.localizedDescription)"
                return false
            }
        }
        // 无预录音频时退回已安装的本机合成语音，并明确标记为合成
        if let text = engine.catalog.media(id: mediaId)?.text, !text.isEmpty {
            speech.onStart = { [weak self] in self?.noteInteraction() }
            speech.onFinish = { onFinish?() }
            speech.speak(text, rate: 0.42 * rate)
            return true
        }
        return false
    }

    func playSentenceText(_ text: String, onFinish: (() -> Void)? = nil) {
        noteInteraction()
        speech.onStart = { [weak self] in self?.noteInteraction() }
        speech.onFinish = { onFinish?() }
        speech.speak(text)
    }

    func stopAudio() {
        audioPlayer.stop()
        speech.stop()
        audio = audioPlayer.state
    }

    // MARK: Toast & alerts

    func showToast(_ message: String) {
        toastMessage = message
        let current = message
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            if self.toastMessage == current { self.toastMessage = nil }
        }
    }

    // MARK: - Dictionary

    private var lookupToken = 0

    func setDictionaryQuery(_ query: String) {
        lookupQuery = query
        performLookup()
    }

    func performLookup() {
        let query = lookupQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            lookupResult = nil
            dictionaryWordMastery = [:]
            dictionaryNote = ""
            dictionarySelectedMeaningID = nil
            dictionaryMeaningFavorite = false
            dictionaryMeaningInReview = false
            dictionaryMeaningSources = []
            return
        }
        let result = engine.lookup(query)
        lookupResult = result
        favorites = engine.learning.favorites()
        pendingLookups = engine.learning.pendingLookups()
        reviewedWordIDs = Set(engine.learning.activeReviewTasks().filter { $0.targetKind == "word" }.map { $0.targetId })
        reviewedMeaningIDs = Set(engine.learning.activeReviewTasks().filter { $0.targetKind == "word_meaning" }.map { $0.targetId })
        if let word = result.entries.first {
            if dictionarySelectedMeaningID == nil || !word.meanings.contains(where: { $0.id == dictionarySelectedMeaningID }) {
                dictionarySelectedMeaningID = (word.meanings.first { $0.isPrimary } ?? word.meanings.first)?.id
            }
            loadDictionaryMeaningState()
        } else {
            dictionaryWordMastery = [:]
            dictionaryNote = ""
            dictionarySelectedMeaningID = nil
            dictionaryMeaningFavorite = false
            dictionaryMeaningInReview = false
            dictionaryMeaningSources = []
        }
    }

    func refreshFavoritesAndLookups() {
        favorites = engine.learning.favorites()
        pendingLookups = engine.learning.pendingLookups()
        reviewedWordIDs = Set(engine.learning.activeReviewTasks().filter { $0.targetKind == "word" }.map { $0.targetId })
        reviewedMeaningIDs = Set(engine.learning.activeReviewTasks().filter { $0.targetKind == "word_meaning" }.map { $0.targetId })
        if lookupResult != nil { loadDictionaryMeaningState() }
    }

    func dictionarySelectMeaning(_ meaningId: String) {
        dictionarySelectedMeaningID = meaningId
        loadDictionaryMeaningState()
    }

    private func selectedDictionaryMeaning(for word: WordEntry) -> WordMeaningInfo? {
        if let id = dictionarySelectedMeaningID, let match = word.meanings.first(where: { $0.id == id }) { return match }
        return word.meanings.first { $0.isPrimary } ?? word.meanings.first
    }

    private func loadDictionaryMeaningState() {
        guard let word = lookupResult?.entries.first else { return }
        if word.id.hasPrefix("uw.") {
            dictionaryWordMastery = engine.learning.masteryForWord(wordId: word.id)
            dictionaryNote = engine.learning.noteBody(refKind: "word", refId: word.id)
            dictionaryMeaningFavorite = favorites.contains { $0.kind == "word" && $0.refId == word.id }
            dictionaryMeaningInReview = reviewedWordIDs.contains(word.id)
            dictionaryMeaningSources = []
            dictionaryNoteSaved = false
            return
        }
        let meaning = selectedDictionaryMeaning(for: word)
        dictionarySelectedMeaningID = meaning?.id
        var merged: [Ability: MasteryRow] = [:]
        let wordRows = engine.learning.masteryForWord(wordId: word.id)
        for ability in Ability.wordMasteryOrder {
            if let mid = meaning?.id, let row = engine.learning.masteryRow(targetKind: "word_meaning", targetId: mid, ability: ability.rawValue) {
                merged[ability] = row
            } else if let row = wordRows[ability] {
                merged[ability] = row
            }
        }
        dictionaryWordMastery = merged
        if let mid = meaning?.id {
            dictionaryNote = engine.vocabulary.noteBody(meaningId: mid)
            dictionaryMeaningFavorite = engine.vocabulary.isFavoriteMeaning(mid)
            dictionaryMeaningInReview = reviewedMeaningIDs.contains(mid)
            dictionaryMeaningSources = engine.vocabulary.favoriteSources(meaningId: mid).map { "\($0.sourceKind)：\($0.sourceId)" }
        } else {
            dictionaryNote = ""
            dictionaryMeaningFavorite = false
            dictionaryMeaningInReview = false
            dictionaryMeaningSources = []
        }
        dictionaryNoteSaved = false
    }

    func dictionaryPlayWord() {
        guard let word = lookupResult?.entries.first else { return }
        if let audioId = word.audioId, playAudio(mediaId: audioId, token: "dict.word.\(word.id)") { return }
        playSentenceText(word.lemma)
    }

    func dictionaryPlayExample(_ example: WordExampleInfo) {
        if let audioId = example.audioId, playAudio(mediaId: audioId, token: "dict.ex.\(example.sentenceId)") { return }
        playSentenceText(example.en)
    }

    func dictionaryAddPending() {
        let q = lookupQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        if engine.learning.addPendingLookup(q) {
            showToast("已加入待查清单（不会自动上传）")
        } else {
            showToast("「\(q)」已在待查清单里")
        }
        pendingLookups = engine.learning.pendingLookups()
    }

    func dictionaryRemovePending(id: Int64) {
        engine.learning.removePendingLookup(id: id)
        pendingLookups = engine.learning.pendingLookups()
    }

    func dictionaryToggleFavorite() {
        guard let word = lookupResult?.entries.first else { return }
        if word.id.hasPrefix("uw.") {
            let meaning = word.meanings.first { $0.isPrimary }?.cn ?? word.meanings.first?.cn ?? ""
            let added = engine.learning.toggleFavorite(kind: "word", refId: word.id, title: word.lemma, subtitle: "\(word.pos) · \(meaning)", sourceLesson: word.sourceLessonId)
            showToast(added ? "已收藏 \(word.lemma)" : "已取消收藏")
            refreshFavoritesAndLookups()
            return
        }
        guard let meaning = selectedDictionaryMeaning(for: word) else { return }
        let title = word.lemma
        let subtitle = "\(meaning.pos.isEmpty ? "释义待完善" : meaning.pos) · \(meaning.cn)"
        let sourceKind = "pack"
        let sourceId = word.sourcePackIds.first ?? "catalog"
        let added = engine.vocabulary.toggleFavoriteMeaning(wordId: word.id, meaningId: meaning.id, title: title, subtitle: subtitle, sourceKind: sourceKind, sourceId: sourceId, sourceLesson: word.sourceLessonId)
        showToast(added ? "已收藏 \(title)（\(meaning.cn)）" : "已取消收藏")
        refreshFavoritesAndLookups()
    }

    func dictionaryAddReview() {
        guard let word = lookupResult?.entries.first else { return }
        if word.id.hasPrefix("uw.") {
            let meaning = word.meanings.first?.cn ?? ""
            let taskID = engine.learning.addManualWordReview(wordId: word.id, title: "\(word.lemma) \(meaning)")
            if taskID != nil { showToast("已加入复习：去「记单词」完成练习") }
            refreshFavoritesAndLookups()
            refreshHome()
            return
        }
        guard let meaning = selectedDictionaryMeaning(for: word) else { return }
        let taskID = engine.vocabulary.addMeaningReview(wordId: word.id, meaningId: meaning.id, title: "\(word.lemma) \(meaning.cn)", ability: .reading)
        if taskID != nil {
            showToast("已加入复习：在「记单词」里练认读")
        }
        refreshFavoritesAndLookups()
        refreshHome()
    }

    func dictionaryRemoveReview() {
        guard let word = lookupResult?.entries.first else { return }
        if word.id.hasPrefix("uw.") {
            let tasks = engine.learning.activeReviewTasks().filter { $0.targetKind == "word" && $0.targetId == word.id }
            for t in tasks { engine.learning.removeReviewTask(id: t.id) }
        } else if let meaning = selectedDictionaryMeaning(for: word) {
            engine.vocabulary.removeMeaningReview(meaningId: meaning.id)
        }
        refreshFavoritesAndLookups()
        refreshHome()
    }

    func saveDictionaryNote() {
        guard let word = lookupResult?.entries.first else { return }
        if word.id.hasPrefix("uw.") {
            engine.learning.saveNote(refKind: "word", refId: word.id, body: dictionaryNote)
        } else if let meaning = selectedDictionaryMeaning(for: word) {
            engine.vocabulary.saveNote(meaningId: meaning.id, body: dictionaryNote)
        }
        dictionaryNoteSaved = true
        showToast("笔记已保存到本机")
    }

    func openFavorite(_ fav: FavoriteRow) {
        if fav.kind == "word_meaning" {
            setDictionaryQuery(fav.title)
            dictionarySelectedMeaningID = fav.refId
            loadDictionaryMeaningState()
        } else {
            setDictionaryQuery(fav.title)
        }
    }

    // MARK: - Wordbook

    func openWordbook() {
        stopAudio()
        wordSession = nil
        refreshWordbook()
    }

    func refreshWordbook() {
        wordOverview = engine.wordbook.overview(catalog: engine.catalog)
        wordStats = engine.wordbook.weeklyStats(days: 7)
        wordUserWords = engine.wordbook.userWords()
    }

    func beginAddWordFromDictionary(_ query: String) {
        clearWordAddFields()
        wordAddLemma = query.trimmingCharacters(in: .whitespacesAndNewlines)
        wordAddVisible = true
        wordAddError = nil
        navigate(to: .customWordbook)
    }

    func toggleWordAddForm() {
        wordAddVisible.toggle()
        wordAddError = nil
        if !wordAddVisible { clearWordAddFields() }
    }

    func clearWordAddFields() {
        wordAddLemma = ""
        wordAddPos = ""
        wordAddPhonetic = ""
        wordAddMeaning = ""
        wordAddExample = ""
        wordAddExampleZh = ""
        wordAddError = nil
    }

    func submitWordAdd() {
        do {
            let row = try engine.wordbook.addUserWord(
                lemma: wordAddLemma, phonetic: wordAddPhonetic, meaning: wordAddMeaning,
                example: wordAddExample, exampleZh: wordAddExampleZh, pos: wordAddPos,
                source: "manual", catalog: engine.catalog
            )
            clearWordAddFields()
            wordAddVisible = false
            refreshWordbook()
            refreshHome()
            refreshReport()
            showToast("已加入我的词书：\(row.lemma)")
        } catch {
            wordAddError = error.localizedDescription
        }
    }

    func removeUserWord(_ wordId: String) {
        if wordSession?.start.card.wordId == wordId {
            wordSession = nil
            flushClock()
            clockTimer?.invalidate()
            clockTimer = nil
            stopAudio()
        }
        engine.wordbook.removeUserWord(wordId: wordId)
        refreshWordbook()
        refreshHome()
        refreshReport()
        showToast("已从我的词书移除")
    }

    func startWordStudy(wordId: String) {
        do {
            if wordSession == nil {
                let start = try engine.wordbook.startAttempt(wordId: wordId, catalog: engine.catalog)
                wordSession = WordSessionState(start: start)
                clockSource = "word"
                clockRefId = wordId
                startClockIfNeeded()
            }
        } catch {
            alertMessage = "无法开始单词练习：\(error.localizedDescription)"
        }
    }

    func wordPlay(_ card: WordStudyCard) {
        noteInteraction()
        if let audioId = card.audioId, playAudio(mediaId: audioId, token: "word.\(card.wordId)") { return }
        playSentenceText(card.lemma)
    }

    func wordRate(_ rating: String) {
        guard var session = wordSession, session.phase == .front else { return }
        session.rating = rating
        if rating == "know" {
            session.phase = .quiz
            session.inputError = nil
            wordSession = session
        } else {
            wordSession = session
            submitWordAttempt(selfRating: rating, answer: nil)
        }
    }

    func wordSelectOption(_ index: Int) {
        guard let session = wordSession, session.phase == .quiz, session.start.mode == .recognition,
              index >= 0, index < session.start.options.count else { return }
        submitWordAttempt(selfRating: "know", answer: session.start.options[index])
    }

    func wordSetSpellingInput(_ text: String) {
        guard var session = wordSession else { return }
        session.spellingInput = text
        session.inputError = nil
        wordSession = session
    }

    func wordSubmitSpelling() {
        guard var session = wordSession, session.phase == .quiz, session.start.mode == .spelling else { return }
        let text = session.spellingInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            session.inputError = "先拼出这个单词"
            wordSession = session
            return
        }
        submitWordAttempt(selfRating: "know", answer: text)
    }

    private func submitWordAttempt(selfRating: String, answer: String?) {
        guard var session = wordSession else { return }
        do {
            let outcome = try engine.wordbook.submitAttempt(attemptId: session.start.attemptId, selfRating: selfRating, answer: answer, catalog: engine.catalog)
            session.outcome = outcome
            session.phase = .result
            session.inputError = nil
            wordSession = session
            refreshWordbook()
            refreshHome()
        } catch {
            alertMessage = "单词练习提交失败：\(error.localizedDescription)"
        }
    }

    func finishWordSession() {
        wordSession = nil
        flushClock()
        clockTimer?.invalidate()
        clockTimer = nil
        stopAudio()
        refreshWordbook()
        refreshHome()
    }

    func selectWordImportFile(_ url: URL) {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url)
            guard data.count <= 2_000_000 else {
                alertMessage = "词表文件超过 2 MB，请拆分后再导入。"
                return
            }
            guard let text = decodeWordImportData(data) else {
                alertMessage = "无法读取词表编码，请另存为 UTF-8 的 CSV 或 TSV。"
                return
            }
            let preview = engine.wordbook.previewImport(text: text, catalog: engine.catalog)
            guard !preview.rows.isEmpty else {
                alertMessage = "没有读到可导入的行。请检查文件是否包含 word,meaning 等列。"
                return
            }
            wordImportPreview = preview
            wordImportSourceName = url.lastPathComponent
            showWordImportSheet = true
        } catch {
            alertMessage = "无法读取词表：\(error.localizedDescription)"
        }
    }

    private func decodeWordImportData(_ data: Data) -> String? {
        if let s = String(data: data, encoding: .utf8) { return s }
        if let s = String(data: data, encoding: .utf16) { return s }
        let gb = String.Encoding(rawValue: CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue)))
        return String(data: data, encoding: gb)
    }

    func cancelWordImport() {
        wordImportPreview = nil
        wordImportSourceName = ""
        showWordImportSheet = false
    }

    func confirmWordImport() {
        guard let preview = wordImportPreview else { return }
        let count = engine.wordbook.commitImport(preview, catalog: engine.catalog)
        wordImportPreview = nil
        wordImportSourceName = ""
        showWordImportSheet = false
        refreshWordbook()
        refreshHome()
        refreshReport()
        if count > 0 {
            showToast("已导入 \(count) 个新词")
        } else {
            alertMessage = "没有导入新词：可能词书中已有、教材已收录或格式有误。"
        }
    }

    // MARK: - Vocabulary v1.2.0

    func openVocabulary() {
        stopAudio()
        _ = engine.vocabulary.ensureDefaultPlan()
        if let session = vocabularySession {
            clockSource = "vocabulary"
            clockRefId = session.start.meaningId
            startClockIfNeeded()
        }
        refreshVocabulary()
    }

    func refreshVocabulary() {
        vocabularyOverview = engine.vocabulary.overview(catalog: engine.catalog)
        vocabularyGrowth = engine.vocabulary.growthReport(days: 7, catalog: engine.catalog)
        vocabularyLatestDiagnosis = engine.vocabulary.latestDiagnosis()
        vocabularyPresets = engine.vocabulary.presets()
        var previews: [String: VocabularyPlanPreview] = [:]
        for preset in vocabularyPresets {
            if let preview = engine.vocabulary.planPreview(presetId: preset.id) { previews[preset.id] = preview }
        }
        vocabularyPlanPreviews = previews
        vocabularyFavorites = engine.vocabulary.favoriteMeanings()
        vocabularyNotes = engine.vocabulary.noteRows()
        refreshVocabularyLibrary()
        refreshFavoritesAndLookups()
    }

    func setVocabularyTab(_ tab: VocabularyRootTab) {
        vocabularyTab = tab
        refreshVocabulary()
    }

    func refreshVocabularyLibrary() {
        let filter = vocabularyLibraryFilter
        let results = engine.vocabulary.catalog.filtered(query: filter.query, domain: filter.domain, topic: filter.topic, stage: filter.stage, status: filter.status)
        vocabularyLibraryTotal = results.count
        vocabularyLibraryResults = Array(results.prefix(120))
    }

    func vocabularySetPlan(presetId: String) {
        guard let plan = engine.vocabulary.activatePlan(presetId: presetId) else {
            alertMessage = "无法启用这个学习清单"
            return
        }
        refreshVocabulary()
        refreshHome()
        showToast("已切换到「\(plan.title)」")
    }

    func startVocabularyTask(_ task: VocabularyTask) {
        stopAudio()
        stopWordbookSessionIfNeeded()
        do {
            let start = try engine.vocabulary.startAttempt(task: task, catalog: engine.catalog)
            vocabularySession = VocabularyStudySession(task: task, start: start)
            vocabularyTutor = nil
            clockSource = "vocabulary"
            clockRefId = start.meaningId
            startClockIfNeeded()
        } catch {
            alertMessage = "无法开始这项练习：\(error.localizedDescription)"
        }
    }

    func startVocabularyPractice(meaningId: String, type: VocabularyTaskType) {
        guard let info = engine.vocabulary.catalog.meaningInfo(meaningId: meaningId) else {
            alertMessage = "找不到对应的词义"
            return
        }
        let task = engine.vocabulary.makeTask(candidate: info.candidate, sense: info.sense, taskType: type, kind: "practice", catalog: engine.catalog, isNew: false, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "自由练习：\(type.displayName)")
        vocabularyDetail = nil
        startVocabularyTask(task)
    }

    private func stopWordbookSessionIfNeeded() {
        if wordSession != nil {
            wordSession = nil
            flushClock()
            clockTimer?.invalidate()
            clockTimer = nil
        }
        if vocabularySession != nil {
            vocabularySession = nil
            flushClock()
            clockTimer?.invalidate()
            clockTimer = nil
        }
    }

    func vocabularyPlayAudio() {
        guard let session = vocabularySession, let audioId = session.start.audioId else { return }
        _ = playAudio(mediaId: audioId, token: "vocab.\(session.start.attemptId)")
    }

    func vocabularySelectOption(_ index: Int) {
        guard var session = vocabularySession, session.phase == .question, index >= 0, index < session.start.options.count else { return }
        session.selectedIndex = index
        session.inputError = nil
        vocabularySession = session
        noteInteraction()
    }

    func vocabularySetAnswerText(_ text: String) {
        guard var session = vocabularySession, session.phase == .question else { return }
        session.answerText = text
        session.inputError = nil
        vocabularySession = session
        noteInteraction()
    }

    func vocabularyRevealHint() {
        guard var session = vocabularySession, session.phase == .question else { return }
        session.hintShown = true
        session.helpUsed = true
        vocabularySession = session
    }

    func vocabularySubmit() {
        guard var session = vocabularySession, session.phase == .question else { return }
        let type = session.start.taskType
        let answer: String
        switch type {
        case .recognition, .listening, .collocation:
            guard let idx = session.selectedIndex, idx >= 0, idx < session.start.options.count else {
                session.inputError = "先选一个答案"
                vocabularySession = session
                return
            }
            answer = session.start.options[idx]
        case .spelling:
            let text = session.answerText.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else {
                session.inputError = "先拼出这个单词"
                vocabularySession = session
                return
            }
            answer = text
        case .speaking:
            return
        }
        do {
            let outcome = try engine.vocabulary.submitAttempt(attemptId: session.start.attemptId, answer: answer, helpUsed: session.helpUsed || session.hintShown, catalog: engine.catalog)
            session.phase = .result
            session.outcome = outcome
            session.inputError = nil
            vocabularySession = session
            refreshVocabulary()
            refreshHome()
            refreshReport()
        } catch {
            alertMessage = "提交失败：\(error.localizedDescription)"
        }
    }

    func vocabularySubmitSpeaking(rating: String) {
        guard var session = vocabularySession, session.phase == .question, session.start.taskType == .speaking else { return }
        do {
            let outcome = try engine.vocabulary.submitAttempt(attemptId: session.start.attemptId, answer: session.answerText, selfRating: rating, helpUsed: false, catalog: engine.catalog)
            session.phase = .result
            session.outcome = outcome
            vocabularySession = session
            refreshVocabulary()
            refreshHome()
            refreshReport()
        } catch {
            alertMessage = "提交失败：\(error.localizedDescription)"
        }
    }

    func finishVocabularySession() {
        vocabularySession = nil
        flushClock()
        clockTimer?.invalidate()
        clockTimer = nil
        stopAudio()
        refreshVocabulary()
        refreshHome()
        refreshReport()
    }

    // MARK: Vocabulary diagnosis

    func startVocabularyDiagnosis() {
        stopAudio()
        let session = engine.vocabulary.diagnosisSession(catalog: engine.catalog)
        vocabularyDiagnosis = VocabularyDiagnosisState(session: session)
    }

    func closeVocabularyDiagnosis() {
        vocabularyDiagnosis = nil
    }

    func vocabularyDiagnosisSelectOption(_ index: Int) {
        guard var state = vocabularyDiagnosis, state.phase == .listening || state.phase == .reading else { return }
        guard state.index < state.session.items.count else { return }
        let item = state.session.items[state.index]
        if state.phase == .listening {
            state.listeningResults[item.candidateId] = (item.listeningCorrectIndex == index)
            state.phase = .reading
            state.selectedIndex = nil
        } else {
            state.readingResults[item.candidateId] = (item.readingCorrectIndex == index)
            state.selectedIndex = nil
            if state.index + 1 < state.session.items.count {
                state.index += 1
                state.phase = .listening
            } else {
                let understood = state.session.items.filter { state.listeningResults[$0.candidateId] == true || state.readingResults[$0.candidateId] == true }.prefix(3).map { $0.candidateId }
                state.oralQueue = Array(understood)
                state.oralIndex = 0
                state.typedAnswer = ""
                if state.oralQueue.isEmpty {
                    finishVocabularyDiagnosisState(&state, timedOut: false)
                } else {
                    state.phase = .speaking
                }
            }
        }
        vocabularyDiagnosis = state
    }

    func vocabularyDiagnosisSkipCurrent() {
        guard var state = vocabularyDiagnosis, state.phase == .listening || state.phase == .reading else { return }
        state.selectedIndex = nil
        if state.index + 1 < state.session.items.count {
            state.index += 1
            state.phase = .listening
        } else {
            let understood = state.session.items.filter { state.listeningResults[$0.candidateId] == true || state.readingResults[$0.candidateId] == true }.prefix(3).map { $0.candidateId }
            state.oralQueue = Array(understood)
            state.oralIndex = 0
            state.typedAnswer = ""
            if state.oralQueue.isEmpty {
                finishVocabularyDiagnosisState(&state, timedOut: false)
            } else {
                state.phase = .speaking
            }
        }
        vocabularyDiagnosis = state
    }

    func vocabularyDiagnosisRateSpeaking(_ rating: String) {        guard var state = vocabularyDiagnosis, state.phase == .speaking, state.oralIndex < state.oralQueue.count else { return }
        let id = state.oralQueue[state.oralIndex]
        state.speakingResults[id] = rating
        state.oralIndex += 1
        state.typedAnswer = ""
        if state.oralIndex >= state.oralQueue.count {
            finishVocabularyDiagnosisState(&state, timedOut: false)
        }
        vocabularyDiagnosis = state
    }

    func vocabularyDiagnosisSubmitTyped() {
        guard var state = vocabularyDiagnosis, state.phase == .speaking, state.oralIndex < state.oralQueue.count else { return }
        let text = state.typedAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        state.speakingResults[state.oralQueue[state.oralIndex]] = "typed"
        state.oralIndex += 1
        state.typedAnswer = ""
        if state.oralIndex >= state.oralQueue.count {
            finishVocabularyDiagnosisState(&state, timedOut: false)
        }
        vocabularyDiagnosis = state
    }

    func vocabularyDiagnosisTimedOut() {
        guard var state = vocabularyDiagnosis, state.phase != .result else { return }
        finishVocabularyDiagnosisState(&state, timedOut: true)
        vocabularyDiagnosis = state
    }

    private func finishVocabularyDiagnosisState(_ state: inout VocabularyDiagnosisState, timedOut: Bool) {
        guard state.result == nil else { return }
        let result = engine.vocabulary.recordDiagnosis(items: state.session.items, listening: state.listeningResults, reading: state.readingResults, speakingSelfReports: state.speakingResults)
        state.result = result
        state.timedOut = timedOut
        state.phase = .result
        vocabularyLatestDiagnosis = result
        refreshVocabulary()
    }

    // MARK: Vocabulary detail, notebook & tutor

    func openVocabularyDetail(wordId: String) {
        guard let detail = engine.vocabulary.wordDetail(wordId: wordId, catalog: engine.catalog) else {
            alertMessage = "找不到词条详情"
            return
        }
        vocabularyDetail = detail
        vocabularyDetailMeaningId = detail.senses.first(where: { $0.isPrimary })?.meaningId ?? detail.senses.first?.meaningId
        loadVocabularyDetailState()
    }

    func openVocabularyDetail(meaningId: String) {
        guard let detail = engine.vocabulary.meaningDetail(meaningId: meaningId, catalog: engine.catalog),
              let word = engine.vocabulary.wordDetail(wordId: detail.wordId, catalog: engine.catalog) else {
            alertMessage = "找不到词条详情"
            return
        }
        vocabularyDetail = word
        vocabularyDetailMeaningId = meaningId
        loadVocabularyDetailState()
    }

    func closeVocabularyDetail() {
        vocabularyDetail = nil
        vocabularyTutor = nil
    }

    func vocabularyDetailSelectMeaning(_ meaningId: String) {
        vocabularyDetailMeaningId = meaningId
        loadVocabularyDetailState()
    }

    private func loadVocabularyDetailState() {
        guard let detail = vocabularyDetail, let mid = vocabularyDetailMeaningId else {
            vocabularyDetailNote = ""
            vocabularyDetailFavorite = false
            vocabularyDetailReviewAbilities = []
            return
        }
        _ = detail
        vocabularyDetailNote = engine.vocabulary.noteBody(meaningId: mid)
        vocabularyDetailFavorite = engine.vocabulary.isFavoriteMeaning(mid)
        vocabularyDetailReviewAbilities = Set(engine.vocabulary.activeTasks(forMeaningId: mid).map { $0.ability })
    }

    var vocabularyDetailCurrentSense: VocabularySense? {
        guard let detail = vocabularyDetail, let mid = vocabularyDetailMeaningId else { return nil }
        return detail.senses.first { $0.meaningId == mid } ?? detail.senses.first
    }

    func vocabularyDetailPlay() {
        guard let detail = vocabularyDetail, let audioId = detail.audioId else { return }
        _ = playAudio(mediaId: audioId, token: "vocab.detail.\(detail.wordId)")
    }

    func vocabularyDetailToggleFavorite() {
        guard let detail = vocabularyDetail, let mid = vocabularyDetailMeaningId, let sense = vocabularyDetailCurrentSense else { return }
        let subtitle = "\(sense.pos.isEmpty ? "释义待完善" : sense.pos) · \(sense.cn)"
        let added = engine.vocabulary.toggleFavoriteMeaning(wordId: detail.wordId, meaningId: mid, title: detail.lemma, subtitle: subtitle, sourceKind: "vocab", sourceId: detail.candidateId ?? detail.sourcePackIds.first ?? "catalog", sourceLesson: nil)
        loadVocabularyDetailState()
        refreshVocabulary()
        showToast(added ? "已收藏 \(detail.lemma)（\(sense.cn)）" : "已取消收藏")
    }

    func vocabularyDetailToggleReview(ability: Ability) {
        guard let detail = vocabularyDetail, let mid = vocabularyDetailMeaningId, let sense = vocabularyDetailCurrentSense else { return }
        if vocabularyDetailReviewAbilities.contains(ability.rawValue) {
            engine.vocabulary.removeMeaningReview(meaningId: mid, ability: ability)
            showToast("已移出手动复习：\(ability.masteryLabel)")
        } else {
            _ = engine.vocabulary.addMeaningReview(wordId: detail.wordId, meaningId: mid, title: "\(detail.lemma) \(sense.cn)", ability: ability)
            showToast("已加入复习：\(ability.masteryLabel)")
        }
        loadVocabularyDetailState()
        refreshVocabulary()
        refreshHome()
    }

    func vocabularyDetailSaveNote() {
        guard let mid = vocabularyDetailMeaningId else { return }
        engine.vocabulary.saveNote(meaningId: mid, body: vocabularyDetailNote)
        refreshVocabulary()
        showToast("笔记已保存到本机")
    }

    func vocabularyUnfavorite(_ fav: VocabularyFavoriteRow) {
        guard let detail = engine.vocabulary.meaningDetail(meaningId: fav.meaningId, catalog: engine.catalog) else { return }
        _ = engine.vocabulary.toggleFavoriteMeaning(wordId: detail.wordId, meaningId: fav.meaningId, title: fav.title, subtitle: fav.subtitle, sourceKind: "ui", sourceId: "unfavorite")
        refreshVocabulary()
        showToast("已取消收藏 \(fav.title)")
    }

    func vocabularyTutorFallback(meaningId: String, ability: Ability) -> String {
        guard let detail = engine.vocabulary.meaningDetail(meaningId: meaningId, catalog: engine.catalog) else { return "暂无词条讲解。" }
        let posText = detail.pos.isEmpty ? "词性待完善" : detail.pos
        let colloc = detail.collocations.first.map { "\($0.text)（\($0.cn)）" } ?? "搭配材料待完善"
        let sentence = detail.example.isEmpty ? "示范例句待完善" : "\(detail.example) \(detail.translation)"
        let status = detail.reviewStatus == "published" ? "" : "（\(detail.reviewStatus)）"
        return "\(detail.lemma)\(status) · \(posText) · \(detail.cn)\n场景：\(detail.domain) / \(detail.topic)\n搭配：\(colloc)\n例句：\(sentence)\n当前练习：\(ability.masteryLabel)。先听发音/朗读，再回忆中文场景；自评和跟读不计为独立通过。"
    }

    func askVocabularyTutor(meaningId: String, ability: Ability, lastOutcome: String? = nil) {
        guard let detail = engine.vocabulary.meaningDetail(meaningId: meaningId, catalog: engine.catalog) else { return }
        let prompt = engine.vocabulary.tutorPrompt(meaningId: meaningId, ability: ability, lastOutcome: lastOutcome, catalog: engine.catalog)
        let fallback = vocabularyTutorFallback(meaningId: meaningId, ability: ability)
        let caps = engine.ai.capabilities()
        let canCallModel = caps.mode != .basic && caps.chatReady
        vocabularyTutor = VocabularyTutorState(title: detail.lemma, meaning: detail.cn, response: fallback, source: canCallModel ? "正在请求模型…" : "内置讲解 · 离线可用", isLoading: canCallModel, note: nil)
        guard canCallModel else { return }
        Task { @MainActor in
            do {
                let reply = try await engine.ai.chat(system: prompt.system, user: prompt.user, maxOutputTokens: 220, task: "vocab_tutor")
                let trimmed = reply.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    vocabularyTutor?.response = trimmed
                    vocabularyTutor?.source = caps.chatSource == "online" ? "在线模型 · 仅作讲解建议" : (caps.chatSource == "local" ? "本机模型 · 仅作讲解建议" : "内置讲解")
                    vocabularyTutor?.isLoading = false
                } else {
                    vocabularyTutor?.isLoading = false
                    vocabularyTutor?.note = "模型未返回可用内容，已保留内置讲解。"
                    vocabularyTutor?.source = "内置讲解"
                }
            } catch {
                vocabularyTutor?.isLoading = false
                vocabularyTutor?.note = "AI 暂不可用（\(error.localizedDescription)），已保留内置讲解。"
                vocabularyTutor?.source = "内置讲解 · 离线可用"
            }
        }
    }

    func closeVocabularyTutor() {
        vocabularyTutor = nil
    }

    // MARK: - Report

    func refreshReport() {
        let value = engine.report(days: reportDays, difficulty: reportDifficulty)
        report = value
        wordStats = engine.wordbook.weeklyStats(days: reportDays)
        vocabularyGrowth = engine.vocabulary.growthReport(days: reportDays, catalog: engine.catalog)
        if let ability = evidenceAbility {
            evidenceItems = value.evidences.filter { $0.ability == ability }
        }
    }

    func setReportFilter(days: Int?, difficulty: String?) {
        reportDays = days
        reportDifficulty = difficulty
        refreshReport()
    }

    func openEvidence(for ability: Ability) {
        evidenceAbility = ability
        evidenceItems = (report?.evidences ?? []).filter { $0.ability == ability }
    }

    func closeEvidence() {
        evidenceAbility = nil
        evidenceItems = []
    }

    func disputeEvidence(_ item: ReportEvidence) {
        engine.learning.dispute(attemptId: item.attemptId, reason: "用户提出异议", catalog: engine.catalog)
        refreshReport()
        refreshHome()
        showToast("已暂停这条证据的效力，并重新计算该项进度")
    }

    func deleteEvidence(_ item: ReportEvidence) {
        engine.learning.deleteRecord(attemptId: item.attemptId, catalog: engine.catalog)
        refreshReport()
        refreshHome()
        showToast("已删除该条记录，并重新计算相关进度")
    }

    // MARK: - Resources

    func refreshResources() {
        offline = engine.offlineReadiness()
        installedPacks = engine.packs.activationRows()
        refreshCourses()
    }

    func importPacks(from urls: [URL]) {
        guard !urls.isEmpty, !isInstallingPack else { return }
        isInstallingPack = true
        resourceMessage = nil
        defer { isInstallingPack = false }
        var installed: [String] = []
        var failures: [String] = []
        // 各包单独提交。按文件名安装，保证 B02、B03 等课包的顺序可预测。
        for url in urls.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            do {
                let result = try engine.packs.installPack(from: url)
                installed.append("\(result.packId) 第 \(result.generation) 代")
            } catch {
                failures.append("\(url.lastPathComponent) — \(error.localizedDescription)")
            }
        }
        if !installed.isEmpty {
            resourceMessage = "已安装并激活 " + installed.joined(separator: "、")
            showToast("已安装 \(installed.count) 个资源包")
            refreshResources()
            refreshHome()
            loadModelsState()
        }
        if !failures.isEmpty {
            alertMessage = "以下资源包未能安装，成功的课包已保留。\n" + failures.joined(separator: "\n")
        }
    }

    func rollbackPack(packId: String) {
        if let result = engine.packs.rollbackLast(packId: packId) {
            resourceMessage = result.note
            showToast(result.note)
            refreshResources()
            refreshHome()
        } else {
            alertMessage = "没有可回退的上一完整版本"
        }
    }

    func repairBuiltinPack() {
        guard let builtinPackURL else {
            alertMessage = "应用包中找不到内置起步包"
            return
        }
        do {
            let result = try engine.packs.reinstallBuiltin(from: builtinPackURL)
            resourceMessage = result.note
            showToast("已从内置包修复 \(result.packId)")
            refreshResources()
            refreshHome()
        } catch {
            alertMessage = "修复失败：\(error.localizedDescription)"
        }
    }

    // MARK: - Courses & progress

    struct LessonProgressInfo: Equatable {
        var total: Int
        var formalCompleted: Int
        var independent: Int
        var remaining: Int
        var statusText: String
    }

    func refreshLessonProgress() {
        var result: [String: LessonProgressInfo] = [:]
        for course in engine.catalog.courseList() where course.installed {
            for lesson in course.lessons where lesson.installed {
                let questions = engine.catalog.questions(lessonId: lesson.id)
                let remaining = engine.learning.remainingQuestions(lessonId: lesson.id, catalog: engine.catalog)
                let completed = questions.count - remaining.count
                var independentCount = 0
                for q in questions {
                    if let row = engine.learning.masteryRow(targetKind: "intent", targetId: q.knowledgePointId, ability: q.ability.rawValue, difficulty: q.difficulty), row.level == .independent || row.level == .independent { independentCount += 1 }
                }
                let status: String
                if questions.isEmpty {
                    status = "暂无材料"
                } else if completed == 0 {
                    status = "未开始"
                } else if remaining.isEmpty {
                    status = "已完成"
                } else {
                    status = "进行中 \(completed)/\(questions.count)"
                }
                result[lesson.id] = LessonProgressInfo(total: questions.count, formalCompleted: completed, independent: independentCount, remaining: remaining.count, statusText: status)
            }
        }
        lessonProgressByLesson = result
    }

    func refreshCourses() {
        courses = engine.catalog.courseList()
        refreshLessonProgress()
    }

    func refreshReviewQueue() {
        reviewItems = engine.learning.reviewQueue(catalog: engine.catalog)
        refreshLessonProgress()
    }

    func startReviewItem(_ item: ReviewQueueItem) {
        if item.isVocabularyTask {
            guard let info = engine.vocabulary.catalog.meaningInfo(meaningId: item.task.targetId) else {
                showToast("这个词义暂时缺少学习材料")
                return
            }
            let type = VocabularyTaskType.fromAbility(item.task.ability)
            let task = engine.vocabulary.makeTask(candidate: info.candidate, sense: info.sense, taskType: type, kind: "review", catalog: engine.catalog, isNew: false, reviewTaskId: item.task.id, dueDay: item.task.dueDay, intervalDays: item.task.intervalDays, reason: item.task.reason)
            navigate(to: .wordbook)
            startVocabularyTask(task)
            return
        }
        if item.isWordTask {
            navigate(to: .wordbook)
            startWordStudy(wordId: item.task.targetId)
            return
        }
        if let task = engine.learning.resolveReviewTask(item.task, today: DayClock.dayKey(), catalog: engine.catalog) {
            openTask(task)
        } else {
            showToast("这个复习项暂时没有可用的新材料")
        }
    }

    // MARK: - Models & permissions

    func loadModelsState() {
        let udb = engine.userDB
        onlyLocal = udb.boolPreference("only_local", default: true)
        mode = RunMode(rawValue: udb.preference("mode") ?? "basic") ?? .basic
        ollamaEnabled = udb.boolPreference("ollama_enabled", default: false)
        ollamaEndpoint = udb.preference("ollama_endpoint") ?? "http://127.0.0.1:11434"
        selectedLocalModel = udb.preference("ollama_model") ?? ""
        let probe = engine.ai.storedProbe()
        localModels = probe?.models ?? []
        probeDetail = probe?.detail ?? "尚未检测"
        if selectedLocalModel.isEmpty, let first = localModels.first { selectedLocalModel = first }
        onlineBaseURL = udb.preference("online_base_url") ?? ""
        onlineModel = udb.preference("online_model") ?? ""
        onlineKeyPresent = engine.ai.onlineKeyPresent
        onlineAPIKeyInput = ""
        priceInput = formatNumber(udb.doublePreference("online_input_price_per_1k", default: 0))
        priceOutput = formatNumber(udb.doublePreference("online_output_price_per_1k", default: 0))
        budgetDaily = formatNumber(udb.doublePreference("budget_daily", default: 0))
        budgetMonthly = formatNumber(udb.doublePreference("budget_monthly", default: 0))
        permText = udb.permission("ai.text")?.value == "1"
        permAudio = udb.permission("ai.audio")?.value == "1"
        permMaterial = udb.permission("ai.material")?.value == "1"
        capabilities = engine.ai.capabilities()
        budget = engine.ai.broker.budgetStatus()
        loadUsageRows()
    }

    private func formatNumber(_ value: Double) -> String {
        if value == 0 { return "" }
        return String(format: "%g", value)
    }

    private func doubleValue(_ text: String) -> Double {
        Double(text.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
    }

    func refreshCapabilities() {
        capabilities = engine.ai.capabilities()
        budget = engine.ai.broker.budgetStatus()
    }

    func setOnlyLocal(_ value: Bool) {
        engine.userDB.setPreference("only_local", value ? "1" : "0")
        if value {
            engine.userDB.bumpAllPermissionGenerations()
            if mode == .onlineAI {
                mode = .basic
                engine.userDB.setPreference("mode", RunMode.basic.rawValue)
                onlyLocal = value
                refreshCapabilities()
                showToast("已开启仅本机：已切回基础离线，停止一切外部请求")
                return
            }
        }
        onlyLocal = value
        refreshCapabilities()
        showToast(value ? "已开启仅本机：停止一切外部请求" : "已关闭仅本机：仍需逐项授权才会联网")
    }

    func setMode(_ newMode: RunMode) {
        if newMode == .onlineAI && onlyLocal {
            alertMessage = "「仅本机」已开启，联网 AI 当前不可用。请先关闭仅本机，再开启在线服务并逐项授权。"
            return
        }
        mode = newMode
        engine.userDB.setPreference("mode", newMode.rawValue)
        refreshCapabilities()
    }

    func setOllamaEnabled(_ enabled: Bool) {
        ollamaEnabled = enabled
        engine.userDB.setPreference("ollama_enabled", enabled ? "1" : "0")
        if enabled && mode == .basic {
            mode = .localAI
            engine.userDB.setPreference("mode", RunMode.localAI.rawValue)
        }
        refreshCapabilities()
        if enabled {
            Task { await probeLocalModel() }
        } else {
            probeDetail = "尚未启用本机适配器"
            refreshCapabilities()
        }
    }

    func saveOllamaEndpoint() {
        engine.userDB.setPreference("ollama_endpoint", ollamaEndpoint.trimmingCharacters(in: .whitespaces))
        showToast("已保存本机服务地址")
    }

    func selectLocalModel(_ name: String) {
        selectedLocalModel = name
        engine.userDB.setPreference("ollama_model", name)
        refreshCapabilities()
    }

    func probeLocalModel() async {
        isProbing = true
        defer { isProbing = false }
        let result = await engine.ai.probeLocalModel()
        probeDetail = result.detail
        localModels = result.models
        if selectedLocalModel.isEmpty, let first = result.models.first {
            selectedLocalModel = first
            engine.userDB.setPreference("ollama_model", first)
        }
        refreshCapabilities()
    }

    func saveOnlineSettings() {
        let udb = engine.userDB
        udb.setPreference("online_base_url", onlineBaseURL.trimmingCharacters(in: .whitespaces))
        udb.setPreference("online_model", onlineModel.trimmingCharacters(in: .whitespaces))
        udb.setPreference("online_input_price_per_1k", String(doubleValue(priceInput)))
        udb.setPreference("online_output_price_per_1k", String(doubleValue(priceOutput)))
        udb.setPreference("budget_daily", String(doubleValue(budgetDaily)))
        udb.setPreference("budget_monthly", String(doubleValue(budgetMonthly)))
        if !onlineAPIKeyInput.isEmpty {
            if KeychainStore.set(onlineAPIKeyInput, account: KeychainStore.onlineAccount) {
                udb.setPreference("online_key_present", "1")
                onlineKeyPresent = true
                onlineAPIKeyInput = ""
            } else {
                alertMessage = "API 密钥写入系统钥匙串失败，未保存。"
            }
        }
        refreshCapabilities()
        loadUsageRows()
        showToast("在线服务设置已保存")
    }

    func deleteOnlineKey() {
        KeychainStore.delete(account: KeychainStore.onlineAccount)
        engine.userDB.setPreference("online_key_present", "0")
        onlineKeyPresent = false
        onlineAPIKeyInput = ""
        showToast("已删除保存的 API 密钥")
    }

    func setPermission(_ key: String, _ value: Bool) {
        _ = engine.userDB.setPermission(key, value: value ? "1" : "0")
        switch key {
        case "ai.text": permText = value
        case "ai.audio": permAudio = value
        case "ai.material": permMaterial = value
        default: break
        }
        refreshCapabilities()
    }

    func loadUsageRows() {
        usageRows = engine.ai.usageRows(limit: 20).map { row in
            UsageRow(id: row.id, requestId: row.requestId, service: row.service, task: row.task, day: row.day, inputUnits: row.inputUnits, outputUnits: row.outputUnits, estimatedCost: row.estimatedCost, status: row.status, createdAt: row.createdAt)
        }
    }

    // MARK: - Backup

    func refreshBackupState() {
        backupHistory = engine.backupHistory().map { item in
            BackupHistoryItem(id: item.id, fileName: item.path, kind: item.kind, day: item.day, createdAt: item.createdAt)
        }
    }

    func exportBackup() {
        do {
            let summary = try engine.exportBackup()
            lastBackupSummary = summary
            backupMessage = "已导出学习备份：\(summary.fileName)（含 \(summary.manifest.records) 条学习记录）"
            refreshBackupState()
            showToast("学习备份已导出")
        } catch {
            alertMessage = "导出失败：\(error.localizedDescription)"
        }
    }

    func revealBackupInFinder(_ summary: BackupSummary) {
        NSWorkspace.shared.activateFileViewerSelecting([summary.url])
    }

    func selectBackupFile(_ url: URL) {
        // 复制到应用管理的暂存位置，避免安全作用域失效；原文件不改动
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let copyURL = engine.packs.stagingDirectory.appendingPathComponent("pending-restore-\(UUID().uuidString.prefix(8)).englishbackup")
        do {
            try FileManager.default.createDirectory(at: engine.packs.stagingDirectory, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: copyURL.path) { try FileManager.default.removeItem(at: copyURL) }
            try FileManager.default.copyItem(at: url, to: copyURL)
        } catch {
            alertMessage = "无法读取所选备份：\(error.localizedDescription)"
            return
        }
        backupPreviewCopyURL = copyURL
        backupPreview = engine.previewBackup(url: copyURL)
        backupPreviewSourceName = url.lastPathComponent
        backupPreviewExpanded = false
        restoreResult = nil
    }

    func cancelBackupPreview() {
        if let copy = backupPreviewCopyURL { try? FileManager.default.removeItem(at: copy) }
        backupPreviewCopyURL = nil
        backupPreview = nil
        backupPreviewSourceName = nil
        backupPreviewExpanded = false
    }

    func confirmRestore() {
        guard let copy = backupPreviewCopyURL else { return }
        isRestoring = true
        defer { isRestoring = false }
        do {
            let result = try engine.restoreBackup(url: copy, sourceName: backupPreviewSourceName)
            // 恢复成功后回到管理页，清除预览与暂存副本
            try? FileManager.default.removeItem(at: copy)
            backupPreviewCopyURL = nil
            backupPreview = nil
            backupPreviewSourceName = nil
            backupPreviewExpanded = false
            resetTransientStateAfterDataChange()
            restoreResult = result
            backupMessage = result.message
            refreshHome()
            refreshReport()
            refreshResources()
            loadModelsState()
            refreshBackupState()
            showToast("学习备份已恢复")
        } catch {
            alertMessage = "恢复失败：\(error.localizedDescription)"
        }
    }

    func clearPersonalDataAndReset() {
        do {
            // 先停止计时并清空内存会话，再清空数据库，避免清空后又有计时落库
            resetTransientStateAfterDataChange()
            try engine.clearPersonalData()
            resetTransientStateAfterDataChange()
            refreshHome()
            refreshReport()
            refreshResources()
            loadModelsState()
            refreshBackupState()
            refreshFavoritesAndLookups()
            showToast("已清空个人数据，内置课包仍可使用")
        } catch {
            alertMessage = "清空失败：\(error.localizedDescription)"
        }
    }

    private func resetTransientStateAfterDataChange() {
        listening = nil
        classroom = nil
        writing = nil
        reading = nil
        recorder.discard()
        stopAudio()
        stopClockTimer()
        engine.learning.clearBreakpoint()
        evidenceAbility = nil
        evidenceItems = []
        lastBackupSummary = nil
        backupMessage = nil
        restoreResult = nil
        backupPreview = nil
        backupPreviewCopyURL = nil
        backupPreviewSourceName = nil
        backupPreviewExpanded = false
        lookupQuery = ""
        lookupResult = nil
        dictionaryNote = ""
        dictionaryWordMastery = [:]
        wordOverview = nil
        wordStats = nil
        wordUserWords = []
        wordSession = nil
        wordImportPreview = nil
        wordImportSourceName = ""
        showWordImportSheet = false
        wordAddVisible = false
        clearWordAddFields()
        vocabularySession = nil
        vocabularyDiagnosis = nil
        vocabularyDetail = nil
        vocabularyTutor = nil
        vocabularyOverview = nil
        vocabularyGrowth = nil
        vocabularyPresets = []
        vocabularyPlanPreviews = [:]
        vocabularyLatestDiagnosis = nil
        vocabularyFavorites = []
        vocabularyNotes = []
        vocabularyLibraryResults = []
        vocabularyLibraryTotal = 0
        dictionarySelectedMeaningID = nil
        dictionaryMeaningFavorite = false
        dictionaryMeaningInReview = false
        dictionaryMeaningSources = []
        resourceMessage = nil
        refreshFavoritesAndLookups()
        refreshCourses()
        refreshReviewQueue()
    }
}
