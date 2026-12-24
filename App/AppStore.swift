import SwiftUI
import AppKit
import UniformTypeIdentifiers
import EnglishOSCore

enum AppPage: Hashable {
    case guided(GuidedPage)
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
    // 2.0 七入口
    case v2Today
    case v2Courses
    case v2Unit(String)
    case v2Specialty
    case v2Scenes
    case v2Scene(String)
    case v2Teacher
    case v2Center
    case v2Settings
    case v2Step(String)
    case v2Practice(String)
    case v2Placement
    case v2Summary
    // v2.1 阶段学习
    case stageLearning
    case stageGate(String)
    case stageSection(String)
    case stageCheck(String)
    case stageQuick
}

/// 导航模式：2.0 七入口或原有经典视图。经典视图的入口与页面全部保留。
enum NavMode: String, CaseIterable {
    case v2
    case classic

    var title: String {
        switch self {
        case .v2: return "2.0 导航"
        case .classic: return "经典视图"
        }
    }
}

enum V2Section: String, CaseIterable, Identifiable {
    case start, path, words, mistakes, library, history
    static let visible: [Self] = [.start, .path, .words, .mistakes, .library, .teacher, .history]
    case today, courses, specialty, scenes, teacher, stageLearning, center, settings
    var id: String { rawValue }

    var title: String {
        switch self {
        case .start: return "今日学习"
        case .path: return "我的课程"
        case .words: return "单词学习"
        case .mistakes: return "复习与错题"
        case .library: return "学习资料"
        case .history: return "学习记录"
        case .today: return "原学习计划"
        case .courses: return "系统课程"
        case .specialty: return "专项训练"
        case .scenes: return "场景实战"
        case .teacher: return "AI 教师"
        case .stageLearning: return "阶段学习"
        case .center: return "学习中心"
        case .settings: return "设置"
        }
    }

    var symbol: String {
        switch self {
        case .start: return "house"
        case .path: return "list.number"
        case .words: return "character.book.closed"
        case .mistakes: return "arrow.counterclockwise"
        case .library: return "books.vertical"
        case .history: return "chart.bar.xaxis"
        case .today: return "house"
        case .courses: return "book"
        case .specialty: return "square.grid.2x2"
        case .scenes: return "bubble.left.and.bubble.right"
        case .teacher: return "sparkles"
        case .stageLearning: return "list.number"
        case .center: return "chart.bar.xaxis"
        case .settings: return "slider.horizontal.3"
        }
    }

    var page: AppPage {
        switch self {
        case .start: return .guided(.home)
        case .path: return .guided(.course)
        case .words: return .wordbook
        case .mistakes: return .guided(.review)
        case .library: return .guided(.library)
        case .history: return .guided(.history)
        case .today: return .v2Today
        case .courses: return .v2Courses
        case .specialty: return .v2Specialty
        case .scenes: return .v2Scenes
        case .teacher: return .v2Teacher
        case .stageLearning: return .stageLearning
        case .center: return .v2Center
        case .settings: return .v2Settings
        }
    }
}

enum V2Phase: Equatable {
    case idle
    case loading
    case ready
    case failed(String)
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
    case today, week1, plan, library, notebook, growth
    var id: String { rawValue }
    var title: String {
        switch self {
        case .today: return "今日学习"
        case .week1: return "首周课程"
        case .plan: return "学习计划"
        case .library: return "词库分类"
        case .notebook: return "生词本"
        case .growth: return "成长记录"
        }
    }
    var symbol: String {
        switch self {
        case .today: return "sun.max"
        case .week1: return "calendar.badge.clock"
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
    var audioPlayed: Bool = false
    var audioFailed: Bool = false
}

enum Week1ListeningPhase: Equatable {
    case question, result
}

struct Week1ListeningSession: Equatable {
    var day: Int
    var record: Week1ListeningRecord
    var start: VocabularyAttemptStart
    var selectedIndex: Int? = nil
    var phase: Week1ListeningPhase = .question
    var audioError: String? = nil
    var inputError: String? = nil
    var outcome: VocabularyAttemptOutcome? = nil
    var feedback: String? = nil
    var textPracticeMode: Bool = false
    var textPracticeSelected: Int? = nil
    var textPracticeResult: Bool? = nil
    var itemIndex: Int = 1
    var itemTotal: Int = 1
}

struct VocabularyTutorState: Equatable {
    var title: String
    var meaning: String
    var response: String
    var source: String
    var isLoading: Bool
    var note: String? = nil
}

struct PackResourceInfo: Identifiable, Equatable {
    var id: Int64
    var packId: String
    var packVersion: String
    var generation: Int
    var status: String
    var resourceBytes: Int64
    var typeLabel: String
    var dependenciesText: String
    var missingDependencies: [String]
    var bundledVersion: String?
    var updateAvailable: Bool
    var rollbackAvailable: Bool
    var uninstallImpact: String
    var isBuiltin: Bool
}

@MainActor
final class AppStore: ObservableObject {
    let engine: EnglishOSEngine
    let audioPlayer = AudioPlayerService()
    let recorder = RecordingService()
    let speech = SpeechService()
    let builtinPackURL: URL?
    let builtinDictionaryURL: URL?
    let builtinPlusURL: URL?
    let builtinWeek1URL: URL?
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
    @Published var vocabularyInstalledWordIDs: Set<String> = []
    @Published var vocabularyDetail: VocabularyWordDetail?
    @Published var vocabularyDetailMeaningId: String?
    @Published var vocabularyDetailNote: String = ""
    @Published var vocabularyDetailFavorite: Bool = false
    @Published var vocabularyDetailReviewAbilities: Set<String> = []
    @Published var vocabularyTutor: VocabularyTutorState?

    // MARK: Week 1 v1.2.1
    @Published var week1Overview: Week1ProgressSummary?
    @Published var week1SelectedDay: Int? = nil
    @Published var week1DialogueRevealed: Bool = false
    @Published var week1DialoguePlayingLine: Int? = nil
    @Published var week1StudiedCards: Set<String> = []
    @Published var week1ListeningSession: Week1ListeningSession? = nil
    @Published var week1AudioIssue: String? = nil
    @Published var week1TransferOverview: Week1TransferOverview?
    @Published var week1TransferSession: Week1TransferSessionInfo? = nil
    @Published var week1TransferAttempt: Week1TransferStart? = nil
    @Published var week1TransferResult: Week1TransferResult? = nil
    @Published var week1TransferOralText: String = ""
    @Published var week1TransferMessageText: String = ""
    @Published var week1TransferAudioError: String? = nil
    @Published var week1TransferInputError: String? = nil
    @Published var week1RecordingURL: URL? = nil
    @Published var week1RecordingElapsed: Double = 0
    @Published var week1RecordingDenied: Bool = false
    @Published var week1RecordingInterrupted: Bool = false
    @Published var week1RecordingSilent: Bool = false
    @Published var week1TransferBusy: Bool = false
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
    @Published var packResourceInfos: [PackResourceInfo] = []
    @Published var week1AudioCoverage: Week1AudioCoverage?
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

    // MARK: 2.0
    @Published var navMode: NavMode = .v2
    @Published var v2Phase: V2Phase = .idle
    @Published var v2Warnings: [String] = []
    @Published var v2Plan: V2Plan?
    @Published var v2LessonID: String = "eos2.work.u02.l01"
    @Published var v2Budget: Int = 60
    @Published var v2ShowBudget = false
    @Published var v2ShowQuick = false
    @Published var v2Focus = false
    @Published var v2LargeText = false
    @Published var v2Rate: Float = 1
    @Published var appearance: String = "system"
    @Published var v2PracticeKey: String?
    @Published var v2RecordingURL: URL?
    @Published var v2PlacementIndex: Int?
    @Published var v2PlacementResults: [Classification] = []
    @Published var v2SuggestedLevel: String?
    var v2PlacementPreviouslySeen = false
    @Published var v2TeacherMessages: [V2TeacherMessage] = []
    @Published var v2Quiet: Bool = false
    @Published var v2PlanMessage: String?
    @Published var v2Step: V2StepSession?
    @Published var v2SceneID: String?
    @Published var v2SceneProgress: V2SceneProgress?
    @Published var v2SceneOutcome: V2SceneRoundOutcome?
    @Published var v2SceneMessage: String?
    @Published var v2TeacherQuestion: String = ""
    @Published var v2TeacherGeneration = 0
    @Published var v2MicrophoneRequest: UUID?
    @Published var v2TeacherAIEnabled: Bool = false
    @Published var v2TeacherSendsText: Bool = false
    @Published var v2ObjectiveProgress: [V2ObjectiveProgress] = []
    @Published var v2LinkedAttempts: Int = 0
    @Published var v2CenterTab: V2CenterTab = .history
    @Published var v2BrowseLevel = "A1"
    @Published var v2MapModuleID = "K01"
    @Published var v2Exposures: [V2ExposureRow] = []
    @Published var v2Notes: [V2NoteItem] = []
    @Published var v2NoteEditor: V2NoteTarget?
    @Published var v2NoteSearch: String = ""
    @Published var v2NoteFilter: V2NoteFilter = .all
    @Published var v2: V2Services?

    // MARK: v2.1 阶段学习状态
    let stageCatalog: StageCatalog?
    let stageProgress: StageProgressService?
    let stageChecks: StageCheckSessionService?
    let stagePlanAdapter: StagePlanAdapter?
    let stageLoadError: String?
    @Published var stageProfile: StageProfileState?
    @Published var stageSummary: StageOverviewSummary?
    @Published var stageTick: Int = 0
    @Published var stageSwitchPreview: StageSwitchPreview?
    @Published var showStageSwitchPreview: Bool = false
    @Published var showStageSwitchBackConfirm: Bool = false
    @Published var stageQuickBatch: StageQuickPracticeBatch?
    @Published var stagePlayer: StagePlayerController?
    /// 从「今日学习」或计划行进入小节时指定的计划步骤（只消费一次）。
    var stagePendingPlanStepID: String?
    /// 阶段页正在使用的临时录音文件（用于切页/退后台安全停止与回听提示）。
    var stageRecordingURL: URL?

    // MARK: Clock internals
    private var clockTimer: Timer?
    private var pendingSeconds: Int = 0
    private var pendingDay: String = ""
    private var lastInteraction = Date()
    private var isSleeping = false
    var clockSource: String = "lesson"
    var clockRefId: String?

    // MARK: Init

    /// 引擎与课包在后台线程构造，避免大词库初始化阻塞首窗。
    nonisolated static func makeEngine() throws -> EnglishOSEngine {
        try EnglishOSEngine(
            builtinPackURL: Bundle.main.url(forResource: "StarterPack", withExtension: "eospack"),
            builtinDictionaryURL: Bundle.main.url(forResource: "VocabularyCore", withExtension: "eospack"),
            vocabularyCatalogURL: Bundle.main.url(forResource: "vocabulary_catalog", withExtension: "json"),
            builtinWeek1URL: Bundle.main.url(forResource: "Week1", withExtension: "eospack"),
            builtinPlusURL: Bundle.main.url(forResource: "VocabularyPlus", withExtension: "eospack")
        )
    }

    init(engine: EnglishOSEngine) throws {
        self.builtinPackURL = Bundle.main.url(forResource: "StarterPack", withExtension: "eospack")
        self.builtinDictionaryURL = Bundle.main.url(forResource: "VocabularyCore", withExtension: "eospack")
        self.builtinPlusURL = Bundle.main.url(forResource: "VocabularyPlus", withExtension: "eospack")
        self.builtinWeek1URL = Bundle.main.url(forResource: "Week1", withExtension: "eospack")
        self.vocabularyCatalogURL = Bundle.main.url(forResource: "vocabulary_catalog", withExtension: "json")
        self.engine = engine
        if let loadedStageCatalog = try? StageCatalog.loadBundled() {
            let stageProgressService = StageProgressService(
                userDB: engine.userDB, catalog: loadedStageCatalog,
                notes: engine.notes, vocabularyCatalog: engine.vocabulary.catalog
            )
            self.stageCatalog = loadedStageCatalog
            self.stageProgress = stageProgressService
            self.stageChecks = StageCheckSessionService(userDB: engine.userDB, catalog: loadedStageCatalog, progress: stageProgressService)
            self.stagePlanAdapter = StagePlanAdapter(userDB: engine.userDB, catalog: loadedStageCatalog, progress: stageProgressService)
            self.stageLoadError = nil
        } else {
            self.stageCatalog = nil
            self.stageProgress = nil
            self.stageChecks = nil
            self.stagePlanAdapter = nil
            self.stageLoadError = "阶段学习课程内容未能载入（stage_learning_content.json 缺失或损坏）。其他学习模块不受影响。"
        }
        self.stageProfile = self.stageProgress?.profile()
        self.stageSummary = self.stageProgress?.overviewSummary()
        if !engine.packs.startupWarnings.isEmpty {
            self.resourceMessage = engine.packs.startupWarnings.joined(separator: "；")
        }
        self.sessionMinutes = engine.selectedSessionMinutes
        self.cannotSpeak = engine.cannotSpeak
        self.cannotListen = engine.cannotListen
        self.appearance = engine.appearance
        self.audioPlayer.onState = { [weak self] state in
            self?.audio = state
        }
        self.recorder.onChange = { [weak self] in
            guard let self else { return }
            self.recordingElapsed = self.recorder.elapsed
            self.recordingIsActive = self.recorder.isRecording
            self.recordingIsPlayingBack = self.recorder.isPlayingBack
            self.recordingSignalDetected = self.recorder.detectedSignal
        }
        self.recorder.onRecordingFailure = { [weak self] url in
            guard let self else { return }
            if self.stageRecordingURL == url {
                self.stageRecordingURL = nil
                self.stagePlayer?.handleRecordingInterrupted()
            } else if self.v2RecordingURL == url {
                self.v2RecordingURL = nil
                self.updateV2Step { $0.message = "录音中断，未保留片段。可以重录、自评或改写。" }
            } else if self.classroom?.recordingURL == url {
                self.updateClassroom { $0.recordingURL = nil; $0.recordingInterrupted = true }
            } else if self.week1RecordingURL == url {
                self.week1RecordingURL = nil
                self.week1RecordingInterrupted = true
            }
        }
        // 清理异常退出残留的临时录音
        let tempRecordingDir = engine.packs.stagingDirectory.appendingPathComponent("recording-tmp", isDirectory: true)
        try? FileManager.default.removeItem(at: tempRecordingDir)
        if let saved = engine.userDB.preference("nav_mode"), let mode = NavMode(rawValue: saved) {
            self.navMode = mode
        }
        loadV2Preferences()
        self.pages = [navMode == .v2 ? .guided(.home) : .today]
        refreshHome()
        loadModelsState()
        refreshFavoritesAndLookups()
        loadV2()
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
        case .guided: return .today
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
        case .v2Today, .v2Courses, .v2Unit, .v2Specialty, .v2Scenes, .v2Scene, .v2Teacher, .v2Center, .v2Settings, .v2Step, .v2Practice, .v2Placement, .v2Summary,
             .stageLearning, .stageGate, .stageSection, .stageCheck, .stageQuick:
            return .today
        }
    }

    var v2SectionSelection: V2Section {
        switch currentPage {
        case .guided(let page): return page.section
        case .stageLearning, .stageGate, .stageSection, .stageCheck, .stageQuick: return .stageLearning
        case .v2Courses, .v2Unit: return .courses
        case .v2Specialty: return .specialty
        case .v2Scenes, .v2Scene: return .scenes
        case .v2Teacher: return .teacher
        case .v2Center: return .center
        case .v2Settings: return .settings
        case .v2Practice: return .specialty
        case .v2Placement: return .courses
        case .dictionary, .wordbook, .customWordbook: return .words
        case .resources, .models, .backup: return .settings
        case .v2Step, .v2Summary: return .today
        default: return .today
        }
    }

    /// 当前页面是否属于经典视图。2.0 页面与经典页面共用侧栏时用它避免双高亮。
    var isClassicPage: Bool {
        switch currentPage {
        case .guided: return false
        case .v2Today, .v2Courses, .v2Unit, .v2Specialty, .v2Scenes, .v2Scene, .v2Teacher, .v2Center, .v2Settings, .v2Step, .v2Practice, .v2Placement, .v2Summary,
             .stageLearning, .stageGate, .stageSection, .stageCheck, .stageQuick:
            return false
        default:
            return true
        }
    }

    func breadcrumb() -> [String] {
        switch currentPage {
        case .guided(let page): return [page.section.title]
        case .today: return ["学习", "今天"]
        case .wordbook: return ["学习", "记单词"]
        case .customWordbook: return ["学习", "记单词", "我的词书"]
        case .listening(let lessonId, _):
            return ["练习", "听力训练"] + (lessonId.map { [$0] } ?? [])
        case .classroom(let lessonId, _):
            return ["练习", "AI 课堂"] + (lessonId.map { [$0] } ?? [])
        case .dictionary:
            return navMode == .v2 ? ["离线词库"] : ["练习", "单词与词组"]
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
        case .v2Today: return ["原学习计划"]
        case .v2Courses: return ["系统课程"]
        case .v2Unit(let id): return ["系统课程", id]
        case .v2Specialty: return ["专项训练"]
        case .v2Scenes: return ["场景实战"]
        case .v2Scene(let id): return ["场景实战", id]
        case .v2Teacher: return ["AI 教师"]
        case .v2Center: return ["学习中心"]
        case .v2Settings: return ["设置"]
        case .v2Step: return ["学习课堂"]
        case .v2Practice: return ["专项练习"]
        case .v2Placement: return ["起点自测"]
        case .v2Summary: return ["学习小结"]
        case .stageLearning: return ["阶段学习"]
        case .stageGate: return ["阶段学习", "关卡详情"]
        case .stageSection(let id):
            guard let sec = stageCatalog?.section(id: id) else { return ["阶段学习", "小节学习"] }
            return ["阶段学习", sec.title]
        case .stageCheck: return ["阶段学习", "关卡与阶段检查"]
        case .stageQuick: return ["阶段学习", "5 分钟快练"]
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
            stagePlayer?.prepareForLeave()
            v2Focus = false
            if v2Step != nil || v2RecordingURL != nil { v2DiscardRecording() }
            v2Step = nil
            stopAudio()
            flushClock()
            clockTimer?.invalidate()
            clockTimer = nil
            if case .customWordbook = currentPage, case .customWordbook = page {} else if case .customWordbook = currentPage {
                wordSession = nil
            }
            clearRecordingWhenLeavingClassroom(to: page)
            if case .wordbook = currentPage, page != .wordbook {
                if recorder.isRecording || week1RecordingURL != nil || recorder.isPlayingBack || week1SelectedDay != nil {
                    week1DiscardRecording()
                }
            }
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
        case .guided: refreshV2Notes()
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
        case .v2Today:
            refreshV2Today()
            refreshV2Notes()
        case .v2Courses, .v2Unit:
            refreshV2Notes()
        case .v2Specialty:
            break
        case .v2Scenes:
            refreshV2Scenes()
        case .v2Scene(let id):
            openV2Scene(id)
        case .v2Teacher:
            refreshV2Teacher()
        case .v2Center:
            refreshV2Center()
        case .v2Settings:
            refreshV2Teacher()
        case .v2Step(let stepID):
            v2PracticeKey = nil
            v2PlacementIndex = nil
            refreshV2Notes()
            openV2Step(stepID: stepID)
        case .v2Practice(let key):
            v2PlacementIndex = nil
            refreshV2Notes()
            openV2Practice(key)
        case .v2Placement:
            v2PlacementResults = []
            v2PlacementIndex = 0
            v2PlacementPreviouslySeen = v2.map { service in
                service.curriculum.placementSteps.contains { service.planner.isExposed(family: $0.family, variantGroup: $0.variantGroup, eventKind: "answer") }
            } ?? false
            openV2PlacementStep()
        case .v2Summary:
            refreshV2Today()
            refreshV2Center()
        case .stageLearning:
            refreshStageState()
            refreshV2Notes()
        case .stageGate:
            refreshStageState()
            refreshV2Notes()
        case .stageSection:
            refreshStageState()
            refreshV2Notes()
        case .stageCheck:
            refreshStageState()
        case .stageQuick:
            refreshStageState()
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
        if navMode == .v2 { refreshV2Today() }
    }

    func toggleCannotListen() {
        cannotListen.toggle()
        engine.setSessionConditions(cannotSpeak: cannotSpeak, cannotListen: cannotListen)
        refreshHome()
        if navMode == .v2 { refreshV2Today() }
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
        if let session = vocabularySession, session.phase == .question {
            vocabularySession?.helpUsed = true
            engine.vocabulary.recordHelpEvent(attemptId: session.start.attemptId, kind: "dictionary", detail: q)
        }
        if let session = week1ListeningSession, session.phase == .question {
            engine.vocabulary.recordHelpEvent(attemptId: session.start.attemptId, kind: "dictionary", detail: q)
            week1ListeningSession?.start.helpUsed = true
        }
        navigate(to: .dictionary(query: q))
    }

    // MARK: Clock

    func sessionIsActive() -> Bool {
        if case .guided(.lesson) = currentPage { return true }
        return v2Step.map { $0.submission == nil } == true || listening != nil || classroom != nil || writing != nil || reading != nil || wordSession != nil || vocabularySession != nil || week1SelectedDay != nil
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
        stagePlayer?.handleAppResign()
        if recorder.isRecording {
            if v2Step != nil, v2RecordingURL != nil {
                _ = recorder.stop()
                updateV2Step { $0.message = "录音已因离开应用而停止，可以回听片段或重录。" }
            } else {
                stopRecordingInterrupted()
            }
        }
        recorder.stopPlayback()
        if audio.isPlaying || speech.isSpeaking {
            stopAudio()
        }
    }

    // MARK: Audio helpers

    @discardableResult
    func playAudio(mediaId: String, rate: Float = 1.0, token: String, allowsSynthesis: Bool = true, onFinish: (() -> Void)? = nil) -> Bool {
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
        if allowsSynthesis, let text = engine.catalog.media(id: mediaId)?.text, !text.isEmpty {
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
        let kind: NoteKind
        let refID: String
        if word.id.hasPrefix("uw.") {
            kind = .word
            refID = word.id
        } else if let meaning = selectedDictionaryMeaning(for: word) {
            kind = .wordMeaning
            refID = meaning.id
        } else {
            return
        }
        if let error = saveNote(kind: kind, refID: refID, body: dictionaryNote, toast: false) {
            dictionaryNoteSaved = false
            alertMessage = error
            return
        }
        dictionaryNoteSaved = true
        let cleared = dictionaryNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        showToast(cleared ? "笔记已清除" : "笔记已保存到本机")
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
            if let preview = engine.vocabulary.planPreview(presetId: preset.id, catalog: engine.catalog) { previews[preset.id] = preview }
        }
        vocabularyPlanPreviews = previews
        vocabularyInstalledWordIDs = Set(engine.catalog.allWordEntries().map { $0.id })
        vocabularyFavorites = engine.vocabulary.favoriteMeanings()
        vocabularyNotes = engine.vocabulary.noteRows()
        refreshVocabularyLibrary()
        refreshFavoritesAndLookups()
        refreshWeek1()
    }

    func setVocabularyTab(_ tab: VocabularyRootTab) {
        vocabularyTab = tab
        refreshVocabulary()
    }

    func refreshVocabularyLibrary() {
        let filter = vocabularyLibraryFilter
        let results = engine.vocabulary.searchCandidates(query: filter.query, domain: filter.domain, topic: filter.topic, stage: filter.stage, status: filter.status, catalog: engine.catalog)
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
        do {
            let start = try engine.vocabulary.startAttempt(task: task, catalog: engine.catalog)
            stopWordbookSessionIfNeeded()
            var session = VocabularyStudySession(task: task, start: start)
            if start.isResumed {
                session.selectedIndex = start.selectedIndex
                session.answerText = start.draftText
                session.hintShown = start.hintShown
                session.helpUsed = start.helpUsed
            }
            vocabularySession = session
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
        guard var session = vocabularySession, let audioId = session.start.audioId else { return }
        if engine.catalog.mediaFileURL(id: audioId) == nil {
            session.inputError = "音频缺失，请到资源中心检查或修复课包"
            vocabularySession = session
            return
        }
        let ok = playAudio(mediaId: audioId, token: "vocab.\(session.start.attemptId)")
        if ok && session.start.taskType == .listening {
            session.start.audioPlayed = true
            session.inputError = nil
            engine.vocabulary.markAudioPlayed(attemptId: session.start.attemptId)
            vocabularySession = session
        } else if !ok {
            session.inputError = "音频播放失败，请检查系统声音输出或稍后重试"
            vocabularySession = session
        }
    }

    func vocabularySelectOption(_ index: Int) {
        guard var session = vocabularySession, session.phase == .question, index >= 0, index < session.start.options.count else { return }
        session.selectedIndex = index
        session.inputError = nil
        vocabularySession = session
        engine.vocabulary.saveDraft(attemptId: session.start.attemptId, selectedIndex: index, draftText: session.answerText)
        noteInteraction()
    }

    func vocabularySetAnswerText(_ text: String) {
        guard var session = vocabularySession, session.phase == .question else { return }
        session.answerText = text
        session.inputError = nil
        vocabularySession = session
        engine.vocabulary.saveDraft(attemptId: session.start.attemptId, selectedIndex: session.selectedIndex, draftText: text)
        noteInteraction()
    }

    func vocabularyRevealHint() {
        guard var session = vocabularySession, session.phase == .question else { return }
        session.hintShown = true
        session.helpUsed = true
        vocabularySession = session
        engine.vocabulary.recordHelpEvent(attemptId: session.start.attemptId, kind: "hint")
        engine.vocabulary.saveDraft(attemptId: session.start.attemptId, selectedIndex: session.selectedIndex, draftText: session.answerText)
    }

    func vocabularySubmit() {
        guard var session = vocabularySession, session.phase == .question else { return }
        let type = session.start.taskType
        if type == .listening && !session.start.audioPlayed {
            session.inputError = "请先播放听力音频并确认播放成功后，再提交答案"
            vocabularySession = session
            return
        }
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
            if let vocabError = error as? VocabularyError, case .audioNotPlayed = vocabError {
                session.inputError = vocabError.errorDescription
                vocabularySession = session
            } else {
                alertMessage = "提交失败：\(error.localizedDescription)"
            }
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

    // MARK: - Week 1 v1.2.1

    func refreshWeek1() {
        week1Overview = engine.week1.overview(catalog: engine.catalog)
        week1TransferOverview = engine.week1.transferOverview(catalog: engine.catalog)
        if let day = week1SelectedDay, day <= 6, let info = week1Overview?.days.first(where: { $0.day == day }), !info.unlocked {
            week1SelectedDay = nil
            week1ListeningSession = nil
        }
    }

    func week1Lesson(day: Int) -> Week1LessonRecord? {
        engine.week1.lesson(day: day, catalog: engine.catalog)
    }

    func week1Cards(day: Int) -> [Week1CardRecord] {
        engine.week1.cards(forDay: day, catalog: engine.catalog)
    }

    func week1Dialogue(day: Int) -> [Week1DialogueRecord] {
        engine.week1.dialogue(forDay: day, catalog: engine.catalog)
    }

    func week1ListeningItems(day: Int) -> [Week1ListeningRecord] {
        engine.week1.listeningItems(forDay: day, catalog: engine.catalog)
    }

    func week1CardMedia(_ card: Week1CardRecord) -> Week1CardMediaInfo {
        engine.week1.cardMedia(card: card, catalog: engine.catalog)
    }

    func week1ListeningState(day: Int, family: String) -> String? {
        engine.week1.listeningState(day: day, family: family)
    }

    func week1HasOpenListeningDraft(day: Int) -> Bool {
        engine.week1.breakpoint(day: day, catalog: engine.catalog)?.openAttempt != nil
    }

    func openWeek1Day(_ day: Int) {
        if day == 7 {
            guard week1Overview?.d7Unlocked == true else {
                alertMessage = "完成 D1–D6 后解锁第 7 天综合复测"
                return
            }
        } else if let info = week1Overview?.days.first(where: { $0.day == day }), !info.unlocked {
            alertMessage = "第 \(day) 天尚未解锁，请先完成前一天的全部听辨材料"
            return
        }
        stopAudio()
        week1DiscardRecording()
        week1SelectedDay = day
        week1DialogueRevealed = false
        week1DialoguePlayingLine = nil
        week1StudiedCards = []
        week1ListeningSession = nil
        week1AudioIssue = nil
        week1TransferSession = nil
        week1TransferAttempt = nil
        week1TransferResult = nil
        week1TransferAudioError = nil
        week1TransferInputError = nil
        clockSource = "vocabulary"
        clockRefId = "week1.d\(day)"
        startClockIfNeeded()
        refreshWeek1()
    }

    func closeWeek1Day() {
        stopAudio()
        week1DiscardRecording()
        week1SelectedDay = nil
        week1ListeningSession = nil
        week1AudioIssue = nil
        week1TransferSession = nil
        week1TransferAttempt = nil
        week1TransferResult = nil
        week1TransferAudioError = nil
        week1TransferInputError = nil
        week1DialoguePlayingLine = nil
        flushClock()
        clockTimer?.invalidate()
        clockTimer = nil
        refreshWeek1()
        refreshVocabulary()
    }

    func week1PlayDialogue(day: Int, line: Week1DialogueRecord? = nil, autoAdvance: Bool = true) {
        let lines = engine.week1.dialogue(forDay: day, catalog: engine.catalog)
        guard !lines.isEmpty else { return }
        let target: Week1DialogueRecord
        if let line {
            target = line
        } else if let current = week1DialoguePlayingLine, let next = lines.first(where: { $0.line == current + 1 }) {
            target = next
        } else {
            target = lines[0]
        }
        guard let audioId = target.audioId, engine.catalog.mediaFileURL(id: audioId) != nil else {
            week1AudioIssue = "对话音频缺失或损坏，请到资源中心修复首周课程包"
            alertMessage = week1AudioIssue
            return
        }
        week1DialoguePlayingLine = target.line
        let ok = playAudio(mediaId: audioId, token: "w1.dialogue.\(day).\(target.line)") { [weak self] in
            Task { @MainActor in
                guard let self else { return }
                guard self.week1DialoguePlayingLine == target.line else { return }
                self.week1DialoguePlayingLine = nil
                if autoAdvance, let idx = lines.firstIndex(where: { $0.line == target.line }), idx + 1 < lines.count {
                    self.week1PlayDialogue(day: day, line: lines[idx + 1], autoAdvance: true)
                }
            }
        }
        if ok {
            engine.week1.markDialogueHeard(day: day)
            refreshWeek1()
        } else {
            week1DialoguePlayingLine = nil
            week1AudioIssue = "对话音频播放失败，请重试或到资源中心修复"
        }
    }

    func week1StopDialogue() {
        stopAudio()
        week1DialoguePlayingLine = nil
    }

    func week1RevealDialogue() {
        week1DialogueRevealed = true
    }

    func week1PlayWordAudio(_ card: Week1CardRecord) {
        let media = engine.week1.cardMedia(card: card, catalog: engine.catalog)
        guard let audioId = media.wordAudioId else {
            week1AudioIssue = media.missingWordAudioHint
            alertMessage = media.missingWordAudioHint
            return
        }
        week1AudioIssue = nil
        _ = playAudio(mediaId: audioId, token: "w1.word.\(card.meaningId)")
    }

    func week1PlayExampleAudio(_ card: Week1CardRecord) {
        let media = engine.week1.cardMedia(card: card, catalog: engine.catalog)
        guard media.exampleAudioAvailable, let audioId = media.exampleAudioId else {
            week1AudioIssue = "例句音频缺失，请到资源中心修复首周课程包"
            return
        }
        week1AudioIssue = nil
        _ = playAudio(mediaId: audioId, token: "w1.example.\(card.meaningId)")
    }

    func week1MarkCardStudied(_ card: Week1CardRecord) {
        engine.week1.markCardStudied(day: card.day, meaningId: card.meaningId)
        week1StudiedCards.insert(card.meaningId)
        refreshWeek1()
    }

    func week1OpenCardDictionary(_ card: Week1CardRecord) {
        week1AudioIssue = nil
        navigate(to: .dictionary(query: card.lemma))
    }

    func week1StartNextListening(day: Int) {
        guard let bp = engine.week1.breakpoint(day: day, catalog: engine.catalog) else {
            week1ListeningSession = nil
            refreshWeek1()
            return
        }
        do {
            let start = try engine.week1.startListeningAttempt(family: bp.family, day: day, catalog: engine.catalog)
            guard let record = engine.week1.listeningRecord(family: bp.family, catalog: engine.catalog) else { return }
            let items = engine.week1.listeningItems(forDay: day, catalog: engine.catalog)
            let idx = (items.firstIndex(where: { $0.family == bp.family }) ?? 0) + 1
            var session = Week1ListeningSession(day: day, record: record, start: start, selectedIndex: start.selectedIndex, itemIndex: idx, itemTotal: items.count)
            session.textPracticeMode = start.textExposed
            week1ListeningSession = session
            week1AudioIssue = nil
            stopAudio()
            week1DiscardRecording()
            refreshWeek1()
        } catch {
            week1AudioIssue = error.localizedDescription
            alertMessage = "无法开始听辨：\(error.localizedDescription)"
        }
    }

    func week1PlayListeningAudio() {
        guard var session = week1ListeningSession else { return }
        guard engine.week1.mediaAvailable(id: session.record.audioId, catalog: engine.catalog) else {
            session.audioError = "音频缺失或损坏，请到资源中心修复首周课程包"
            week1ListeningSession = session
            week1AudioIssue = session.audioError
            return
        }
        let ok = playAudio(mediaId: session.record.audioId, token: "w1.listen.\(session.start.attemptId)")
        if ok {
            session.start.audioPlayed = true
            session.audioError = nil
            session.inputError = nil
            engine.week1.markListeningAudioPlayed(attemptId: session.start.attemptId)
            week1ListeningSession = session
        } else {
            session.audioError = "音频播放失败，请检查系统声音输出或重试"
            week1ListeningSession = session
        }
    }

    func week1SelectListeningOption(_ index: Int) {
        guard var session = week1ListeningSession, session.phase == .question, !session.textPracticeMode else { return }
        guard index >= 0, index < session.start.options.count else { return }
        guard session.start.audioPlayed else {
            session.inputError = "请先播放听力音频并确认播放成功后，再选择答案"
            week1ListeningSession = session
            return
        }
        session.selectedIndex = index
        session.inputError = nil
        week1ListeningSession = session
        engine.vocabulary.saveDraft(attemptId: session.start.attemptId, selectedIndex: index, draftText: "")
        noteInteraction()
    }

    func week1SkipListening() {
        guard let session = week1ListeningSession else { return }
        let day = session.day
        engine.week1.skipListening(day: day, family: session.record.family)
        engine.vocabulary.abandonAttempt(attemptId: session.start.attemptId)
        stopAudio()
        week1ListeningSession = nil
        refreshWeek1()
        week1StartNextListening(day: day)
    }

    func week1SubmitListening() {
        guard var session = week1ListeningSession, session.phase == .question, !session.textPracticeMode else { return }
        guard session.start.audioPlayed else {
            session.inputError = "请先播放听力音频并确认播放成功后，再提交答案"
            week1ListeningSession = session
            return
        }
        guard let index = session.selectedIndex, index >= 0, index < session.start.options.count else {
            session.inputError = "先选一个答案"
            week1ListeningSession = session
            return
        }
        do {
            let outcome = try engine.week1.submitListeningAttempt(attemptId: session.start.attemptId, family: session.record.family, day: session.day, answer: session.start.options[index], helpUsed: session.start.helpUsed, catalog: engine.catalog)
            session.phase = .result
            session.outcome = outcome
            session.feedback = engine.week1.listeningFeedback(outcome: outcome, catalog: engine.catalog)
            session.inputError = nil
            week1ListeningSession = session
            refreshWeek1()
            refreshVocabulary()
            refreshHome()
            refreshReport()
        } catch {
            if let vocabError = error as? VocabularyError, case .audioNotPlayed = vocabError {
                session.inputError = vocabError.errorDescription
                week1ListeningSession = session
            } else {
                alertMessage = "提交失败：\(error.localizedDescription)"
            }
        }
    }

    func week1StartTextPractice() {
        guard var session = week1ListeningSession, session.phase == .question, !session.textPracticeMode else { return }
        do {
            _ = try engine.week1.recordListeningTextExposure(attemptId: session.start.attemptId, family: session.record.family, catalog: engine.catalog)
            session.start.textExposed = true
            session.start.helpUsed = true
            session.start.hintShown = true
            session.textPracticeMode = true
            session.textPracticeSelected = nil
            session.textPracticeResult = nil
            session.inputError = nil
            week1ListeningSession = session
        } catch {
            session.inputError = "无法记录原文暴露，未展示原文：\(error.localizedDescription)"
            week1ListeningSession = session
        }
    }

    func week1SelectTextPracticeOption(_ index: Int) {
        guard var session = week1ListeningSession, session.textPracticeMode, index >= 0, index < session.start.options.count else { return }
        session.textPracticeSelected = index
        session.inputError = nil
        week1ListeningSession = session
    }

    func week1SubmitTextPractice() {
        guard var session = week1ListeningSession, session.textPracticeMode, session.phase == .question, let index = session.textPracticeSelected, index >= 0, index < session.start.options.count else {
            week1ListeningSession?.inputError = "先选一个答案"
            return
        }
        do {
            let correct = try engine.week1.submitListeningTextPractice(day: session.day, family: session.record.family, answer: session.start.options[index], catalog: engine.catalog)
            session.textPracticeResult = correct
            session.feedback = "文字替代练习已记录为未评估，不计入听力证据。原句：\(session.record.script)；正确理解：\(session.record.correctZh)；易混项：\(session.record.distractorZh)。"
            session.phase = .result
            session.inputError = nil
            week1ListeningSession = session
            refreshWeek1()
            refreshVocabulary()
            refreshHome()
        } catch {
            session.inputError = error.localizedDescription
            week1ListeningSession = session
        }
    }

    func week1NextListening() {
        guard let session = week1ListeningSession else { return }
        let day = session.day
        stopAudio()
        week1ListeningSession = nil
        week1StartNextListening(day: day)
    }

    func week1LeaveListening() {
        stopAudio()
        week1ListeningSession = nil
        refreshWeek1()
    }

    // MARK: Week 1 Day 7 transfer

    func week1StartTransferSession() {
        stopAudio()
        week1DiscardRecording()
        do {
            let info = try engine.week1.startTransferSession(catalog: engine.catalog)
            week1TransferSession = info
            week1TransferAttempt = nil
            week1TransferResult = nil
            week1TransferInputError = nil
            week1TransferAudioError = nil
            if let next = info.families.first(where: { !info.completedFamilies.contains($0) }) {
                week1StartTransferTask(next)
            } else {
                refreshWeek1()
            }
        } catch {
            alertMessage = "无法开始复测：\(error.localizedDescription)"
        }
    }

    func week1StartTransferTask(_ family: String) {
        guard let session = week1TransferSession else { return }
        do {
            stopAudio()
            week1DiscardRecording()
            let start = try engine.week1.startTransfer(family: family, sessionId: session.sessionId, catalog: engine.catalog)
            week1TransferAttempt = start
            week1TransferOralText = start.oralText
            week1TransferMessageText = start.messageText
            week1TransferResult = nil
            week1TransferAudioError = nil
            week1TransferInputError = nil
            refreshWeek1()
        } catch {
            alertMessage = "无法开始这一组复测：\(error.localizedDescription)"
        }
    }

    func week1PlayTransferAudio() {
        guard var attempt = week1TransferAttempt else { return }
        guard engine.week1.mediaAvailable(id: attempt.audioId, catalog: engine.catalog) else {
            week1TransferAudioError = "复测音频缺失或损坏，请到资源中心修复首周课程包；也可返回做普通练习。"
            return
        }
        let ok = playAudio(mediaId: attempt.audioId, token: "w1.transfer.\(attempt.attemptId)")
        if ok {
            attempt.audioPlayed = true
            week1TransferAttempt = attempt
            week1TransferAudioError = nil
            engine.week1.markTransferAudioPlayed(attemptId: attempt.attemptId)
            noteInteraction()
        } else {
            week1TransferAudioError = "音频播放失败，请检查系统声音输出或重试"
        }
    }

    func week1UpdateTransferOral(_ text: String) {
        week1TransferOralText = text
        if let attempt = week1TransferAttempt {
            engine.week1.saveTransferDraft(attemptId: attempt.attemptId, oralText: text, messageText: week1TransferMessageText, hintShown: attempt.hintShown)
        }
        noteInteraction()
    }

    func week1UpdateTransferMessage(_ text: String) {
        week1TransferMessageText = text
        if let attempt = week1TransferAttempt {
            engine.week1.saveTransferDraft(attemptId: attempt.attemptId, oralText: week1TransferOralText, messageText: text, hintShown: attempt.hintShown)
        }
        noteInteraction()
    }

    func week1SubmitTransfer(oralSkipped: Bool = false) {
        guard let attempt = week1TransferAttempt else { return }
        guard attempt.audioPlayed else {
            week1TransferInputError = "请先播放复测音频并确认播放成功后，再提交"
            return
        }
        let recordingAvailable = week1RecordingURL != nil
        do {
            let result = try engine.week1.submitTransfer(attemptId: attempt.attemptId, oralText: week1TransferOralText, messageText: week1TransferMessageText, oralSkipped: oralSkipped, recordingAvailable: recordingAvailable, catalog: engine.catalog)
            week1TransferResult = result
            week1TransferInputError = nil
            week1TransferAudioError = nil
            if var session = week1TransferSession {
                var done = Set(session.completedFamilies)
                done.insert(result.family)
                session.completedFamilies = done.sorted()
                week1TransferSession = session
            }
            refreshWeek1()
            refreshVocabulary()
            refreshHome()
            refreshReport()
        } catch {
            week1TransferInputError = "提交失败：\(error.localizedDescription)"
        }
    }

    func week1NextTransferTask() {
        guard let session = week1TransferSession else { return }
        stopAudio()
        week1DiscardRecording()
        if let next = session.families.first(where: { !session.completedFamilies.contains($0) }) {
            week1StartTransferTask(next)
        } else {
            week1TransferAttempt = nil
            week1TransferResult = nil
            refreshWeek1()
        }
    }

    func week1AbandonTransferTask() {
        guard let attempt = week1TransferAttempt else { return }
        engine.week1.abandonTransfer(attemptId: attempt.attemptId)
        stopAudio()
        week1DiscardRecording()
        week1TransferAttempt = nil
        week1TransferResult = nil
        week1TransferAudioError = nil
        week1TransferInputError = nil
        refreshWeek1()
    }

    func week1LeaveTransfer() {
        stopAudio()
        week1DiscardRecording()
        week1TransferSession = nil
        week1TransferAttempt = nil
        week1TransferResult = nil
        week1TransferAudioError = nil
        week1TransferInputError = nil
        refreshWeek1()
    }

    // MARK: Week 1 recording (reuses RecordingService and temporary staging)

    func week1ToggleRecording() {
        if recorder.isRecording {
            week1StopRecording()
            return
        }
        switch RecordingService.microphoneAuthorization {
        case .authorized:
            week1StartRecording()
        case .notDetermined:
            Task { @MainActor in
                let granted = await RecordingService.requestMicrophoneAccess()
                if granted { self.week1StartRecording() } else { self.week1RecordingDeniedCase() }
            }
        default:
            week1RecordingDeniedCase()
        }
    }

    private func week1RecordingDeniedCase() {
        week1RecordingDenied = true
        showToast("未获得麦克风权限：可以改用文字回答，口语记为未评估。")
    }

    private func week1StartRecording() {
        stopAudio()
        recorder.stopPlayback()
        noteInteraction()
        let dir = engine.packs.stagingDirectory.appendingPathComponent("recording-tmp", isDirectory: true)
        do {
            _ = try recorder.start(in: dir)
            week1RecordingURL = recorder.currentURL
            week1RecordingElapsed = 0
            week1RecordingDenied = false
            week1RecordingInterrupted = false
            week1RecordingSilent = false
        } catch {
            alertMessage = "无法开始录音：\(error.localizedDescription)"
        }
    }

    private func week1StopRecording() {
        let url = recorder.stop()
        week1RecordingElapsed = recorder.elapsed
        week1RecordingSilent = !recorder.detectedSignal
        week1RecordingURL = url
        noteInteraction()
    }

    func week1PlayRecording() {
        guard let url = week1RecordingURL ?? recorder.currentURL else { return }
        noteInteraction()
        if recorder.isPlayingBack {
            recorder.stopPlayback()
        } else {
            stopAudio()
            do { try recorder.play(url: url) } catch { alertMessage = "无法回放录音：\(error.localizedDescription)" }
        }
    }

    func week1DiscardRecording() {
        if recorder.isRecording {
            _ = recorder.stop()
        }
        recorder.stopPlayback()
        recorder.discard()
        week1RecordingURL = nil
        week1RecordingElapsed = 0
        week1RecordingDenied = false
        week1RecordingInterrupted = false
        week1RecordingSilent = false
    }

    // MARK: Vocabulary diagnosis

    func startVocabularyDiagnosis() {
        stopAudio()
        let session = engine.vocabulary.diagnosisSession(catalog: engine.catalog)
        vocabularyDiagnosis = VocabularyDiagnosisState(session: session)
    }

    func closeVocabularyDiagnosis() {
        stopAudio()
        vocabularyDiagnosis = nil
    }

    func vocabularyDiagnosisPlayAudio() {
        guard var state = vocabularyDiagnosis, state.phase == .listening, state.index < state.session.items.count else { return }
        let item = state.session.items[state.index]
        guard let audioId = item.audioId, engine.catalog.mediaFileURL(id: audioId) != nil else {
            state.audioPlayed = false
            state.audioFailed = true
            vocabularyDiagnosis = state
            return
        }
        let ok = playAudio(mediaId: audioId, token: "diag.\(item.candidateId).\(state.index)")
        state.audioPlayed = ok
        state.audioFailed = !ok
        vocabularyDiagnosis = state
    }

    func vocabularyDiagnosisSelectOption(_ index: Int) {
        guard var state = vocabularyDiagnosis, state.phase == .listening || state.phase == .reading else { return }
        guard state.index < state.session.items.count else { return }
        let item = state.session.items[state.index]
        if state.phase == .listening {
            guard state.audioPlayed else {
                state.audioFailed = true
                vocabularyDiagnosis = state
                return
            }
            let options = item.listeningOptions
            guard index >= 0, index < options.count, let correct = item.listeningCorrectIndex else { return }
            state.listeningResults[item.candidateId] = (correct == index)
            state.phase = .reading
            state.selectedIndex = nil
            state.audioPlayed = false
            state.audioFailed = false
        } else {
            let options = item.readingOptions
            guard index >= 0, index < options.count, let correct = item.readingCorrectIndex else { return }
            state.readingResults[item.candidateId] = (correct == index)
            state.selectedIndex = nil
            state.audioPlayed = false
            state.audioFailed = false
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

    func vocabularyDiagnosisSkipListening() {
        guard var state = vocabularyDiagnosis, state.phase == .listening, state.index < state.session.items.count else { return }
        state.audioPlayed = false
        state.audioFailed = false
        state.selectedIndex = nil
        state.phase = .reading
        vocabularyDiagnosis = state
    }

    func vocabularyDiagnosisSkipCurrent() {
        guard var state = vocabularyDiagnosis, state.phase == .listening || state.phase == .reading else { return }
        state.selectedIndex = nil
        state.audioPlayed = false
        state.audioFailed = false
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
        if let error = saveNote(kind: .wordMeaning, refID: mid, body: vocabularyDetailNote, toast: false) {
            alertMessage = error
            return
        }
        refreshVocabulary()
        let cleared = vocabularyDetailNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        showToast(cleared ? "笔记已清除" : "笔记已保存到本机")
    }

    func vocabularyUnfavorite(_ fav: VocabularyFavoriteRow) {
        guard let detail = engine.vocabulary.meaningDetail(meaningId: fav.meaningId, catalog: engine.catalog) else { return }
        _ = engine.vocabulary.toggleFavoriteMeaning(wordId: detail.wordId, meaningId: fav.meaningId, title: fav.title, subtitle: fav.subtitle, sourceKind: "ui", sourceId: "unfavorite")
        refreshVocabulary()
        showToast("已取消收藏 \(fav.title)")
    }

    func vocabularyTutorFallback(meaningId: String, ability: Ability) -> String {
        guard let detail = engine.vocabulary.meaningDetail(meaningId: meaningId, catalog: engine.catalog) else { return "暂无词条讲解。" }
        let posText = detail.pos.isEmpty ? "暂无词性" : detail.pos
        let colloc = detail.collocations.first.map { "\($0.text)（\($0.cn)）" } ?? "暂无已审搭配材料"
        let sentence = detail.example.isEmpty ? "暂无已审示范例句" : "\(detail.example) \(detail.translation)"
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
        do {
            try excludeEvidence(attemptID: item.attemptId, reason: "用户提出异议")
            showToast("已暂停这条证据的效力，并重新计算该项进度")
        } catch {
            showToast("未能记录异议：\(error.localizedDescription)")
        }
    }

    func excludeEvidence(attemptID: String, reason: String) throws {
        try engine.learning.dispute(attemptId: attemptID, reason: reason, catalog: engine.catalog)
        refreshReport()
        refreshReviewQueue()
        refreshHome()
        refreshV2Today()
    }

    func deleteEvidence(_ item: ReportEvidence) {
        do {
            try engine.learning.deleteRecord(attemptId: item.attemptId, catalog: engine.catalog)
            refreshReport()
            refreshReviewQueue()
            refreshHome()
            refreshV2Today()
            showToast("已删除该条记录，并重新计算相关进度")
        } catch {
            showToast("未能删除记录：\(error.localizedDescription)")
        }
    }

    // MARK: - Resources

    var canChangePacks: Bool { !isInstallingPack && v2Phase != .loading }

    func refreshResources() {
        offline = engine.offlineReadiness()
        week1AudioCoverage = engine.week1.audioCoverage(catalog: engine.catalog)
        let rows = engine.packs.activationRows()
        installedPacks = rows
        let activeIDs = Set(rows.filter { $0.status == "active" }.map { $0.packId })
        let activeByPack = Dictionary(grouping: rows.filter { $0.status == "active" }, by: { $0.packId })
        let bundledMap: [String: URL] = [
            PackManager.builtinPackId: builtinPackURL,
            PackManager.builtinDictionaryPackId: builtinDictionaryURL,
            PackManager.builtinPlusPackId: builtinPlusURL,
            PackManager.week1PackId: builtinWeek1URL,
            PackManager.v2PreviewPackId: V2Loader.bundledPackURL
        ].compactMapValues { $0 }
        packResourceInfos = rows.map { row in
            let dir = engine.packs.root.appendingPathComponent(row.installPath, isDirectory: true)
            let manifest = engine.packs.inspectManifest(at: dir)?.manifest
            let resourceType = engine.catalog.packs.first(where: { $0.activation.id == row.id })?.database.info.resourceType
            let isWeek1 = row.packId == PackManager.week1PackId || (engine.catalog.packs.first(where: { $0.activation.id == row.id })?.database.hasWeek1 ?? false)
            let typeLabel: String
            if isWeek1 {
                typeLabel = "首周课程"
            } else if resourceType == PackFormat.resourceTypeDictionary {
                typeLabel = "词典资源"
            } else if row.packId == PackManager.builtinPackId {
                typeLabel = "内置起步课程"
            } else {
                typeLabel = "课程资源"
            }
            let required = manifest?.requiredPacks ?? []
            let missing = required.filter { $0 != row.packId && !activeIDs.contains($0) }
            let deps: String
            if isWeek1 {
                deps = required.isEmpty ? "无强制依赖；词条发音按已装课程/词典包提供（缺失时卡片提示待补）" : "需要：" + required.joined(separator: "、")
            } else if resourceType == PackFormat.resourceTypeDictionary {
                if row.packId == PackManager.builtinPlusPackId {
                    deps = "独立增量词典包：提供 V0501–V5000 释义与词头发音；与课程包、VOCAB-CORE 合并后共 5,000 词，不增加课程与试题"
                } else {
                    deps = "基础词典包：提供前 500 词中的新增词条释义、音标与发音；搭配 V0501–V5000 增量包扩展至 5,000 词"
                }
            } else {
                deps = required.isEmpty ? "无外部依赖" : "需要：" + required.joined(separator: "、")
            }
            let bundledURL = bundledMap[row.packId]
            let bundledVersion = bundledURL.flatMap { engine.packs.inspectManifest(at: $0)?.manifest.packVersion }
            let update = row.status == "active" && bundledVersion != nil && PackManager.compareVersions(bundledVersion ?? "", row.packVersion) > 0
            let impact: String
            if isWeek1 {
                impact = "卸载影响：移除首周 D1–D7 教材与配音后暂不可用；已完成进度、草稿与复习日程保留，重新导入后恢复。"
            } else if resourceType == PackFormat.resourceTypeDictionary {
                impact = row.packId == PackManager.builtinPlusPackId
                    ? "卸载影响：V0501–V5000 词条与发音不可查（最多少 4,500 词，已装课程包与 VOCAB-CORE 词条保留）；个人笔记、收藏、复习计划与到期日保留，相关复习显示待补材料。"
                    : "卸载影响：VOCAB-CORE 提供的 292 个新词词条与发音不可查；个人笔记、收藏、复习计划与到期日保留，相关复习显示待补材料。"
            } else {
                impact = "卸载影响：该主题课时、题目与词条发音不可用；个人记录、笔记与复习日期保留，重新导入后按稳定 ID 重连。"
            }
            return PackResourceInfo(
                id: row.id, packId: row.packId, packVersion: row.packVersion, generation: row.generation,
                status: row.status, resourceBytes: row.resourceBytes, typeLabel: typeLabel,
                dependenciesText: deps, missingDependencies: missing, bundledVersion: bundledVersion,
                updateAvailable: update, rollbackAvailable: row.status == "previous" && activeByPack[row.packId] != nil,
                uninstallImpact: impact, isBuiltin: bundledURL != nil
            )
        }
        refreshCourses()
        refreshV2Content()
    }

    func importPacks(from urls: [URL]) {
        guard !urls.isEmpty, canChangePacks else { return }
        isInstallingPack = true
        resourceMessage = nil
        let ordered = urls.sorted(by: { $0.lastPathComponent < $1.lastPathComponent })
        let packs = engine.packs
        let started = Date()
        Task.detached(priority: .userInitiated) {
            var installed: [String] = []
            var failures: [String] = []
            // 各包单独提交。按文件名安装，保证 B02、B03 等课包的顺序可预测。
            for url in ordered {
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                do {
                    let result = try packs.installPack(from: url)
                    installed.append("\(result.packId) 第 \(result.generation) 代")
                } catch {
                    failures.append("\(url.lastPathComponent) — \(error.localizedDescription)")
                }
            }
            let elapsed = Date().timeIntervalSince(started)
            await MainActor.run { [weak self, installed, failures] in
                guard let self else { return }
                self.isInstallingPack = false
                if !installed.isEmpty {
                    self.resourceMessage = "已安装并激活 " + installed.joined(separator: "、") + String(format: "（耗时 %.1f 秒）", elapsed)
                    self.showToast("已安装 \(installed.count) 个资源包")
                    self.refreshResources()
                    self.refreshHome()
                    self.refreshVocabulary()
                    self.loadModelsState()
                }
                if !failures.isEmpty {
                    self.alertMessage = "以下资源包未能安装，成功的课包已保留。\n" + failures.joined(separator: "\n")
                }
                if self.navMode == .v2, self.v2?.contentStatus.packInstalled != true {
                    self.loadV2(force: true)
                }
            }
        }
    }

    func rollbackPack(packId: String) {
        guard canChangePacks else { return }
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
        repairBundledPack(packId: PackManager.builtinPackId)
    }

    func repairBundledPack(packId: String) {
        guard canChangePacks else { return }
        let url: URL?
        switch packId {
        case PackManager.builtinPackId: url = builtinPackURL
        case PackManager.builtinDictionaryPackId: url = builtinDictionaryURL
        case PackManager.builtinPlusPackId: url = builtinPlusURL
        case PackManager.week1PackId: url = builtinWeek1URL
        case PackManager.v2PreviewPackId: url = V2Loader.bundledPackURL
        default: url = nil
        }
        guard let url else {
            alertMessage = "应用包中找不到 \(packId) 的内置资源"
            return
        }
        do {
            let result = try engine.packs.reinstallBuiltin(from: url)
            resourceMessage = result.note
            showToast("已从内置包更新/修复 \(result.packId) \(result.packVersion)")
            refreshResources()
            refreshHome()
            refreshVocabulary()
            refreshReport()
        } catch {
            alertMessage = "更新/修复失败：\(error.localizedDescription)"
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
        if item.isStageTask || item.task.targetKind == "stage_section" {
            openStageReviewSection(sectionID: item.task.targetId)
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
            saveV2Draft()
            stopClockTimer()
            let result = try engine.restoreBackup(url: copy, sourceName: backupPreviewSourceName)
            // 恢复成功后回到管理页，清除预览与暂存副本
            try? FileManager.default.removeItem(at: copy)
            backupPreviewCopyURL = nil
            backupPreview = nil
            backupPreviewSourceName = nil
            backupPreviewExpanded = false
            resetTransientStateAfterDataChange()
            loadV2Preferences()
            do { try v2?.session.repairSubmittedProjections() } catch {
                v2Warnings.append("恢复成功，但部分旧计划未能补齐作答索引。")
            }
            refreshV2Today()
            refreshV2Center()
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
            loadV2Preferences()
            refreshV2Today()
            refreshV2Center()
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
        v2DiscardRecording()
        stopAudio()
        stopClockTimer()
        v2Step = nil
        v2Plan = nil
        v2Focus = false
        v2PracticeKey = nil
        v2PlacementIndex = nil
        v2PlacementResults = []
        v2PlacementPreviouslySeen = false
        v2NoteEditor = nil
        v2NoteSearch = ""
        v2NoteFilter = .all
        v2Notes = []
        stagePlayer?.pause()
        stagePlayer = nil
        stageQuickBatch = nil
        stageSwitchPreview = nil
        showStageSwitchPreview = false
        showStageSwitchBackConfirm = false
        stagePendingPlanStepID = nil
        stageRecordingURL = nil
        stageProfile = stageProgress?.profile()
        stageSummary = stageProgress?.overviewSummary()
        stageTick &+= 1
        refreshV2Scenes()
        clearV2TeacherHistory()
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
