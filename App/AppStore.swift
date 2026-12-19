import SwiftUI
import AppKit
import UniformTypeIdentifiers
import EnglishOSCore

enum AppPage: Hashable {
    case today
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
    case today, listening, classroom, dictionary, writing, report, resources, models, backup
    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: return "今天"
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

@MainActor
final class AppStore: ObservableObject {
    let engine: EnglishOSEngine
    let audioPlayer = AudioPlayerService()
    let recorder = RecordingService()
    let speech = SpeechService()
    let builtinPackURL: URL?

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
    @Published var dictionaryReturnLabel: String? = nil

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
        self.builtinPackURL = bundleURL
        self.engine = try EnglishOSEngine(builtinPackURL: bundleURL)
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
        plan = engine.plan(availableMinutes: sessionMinutes)
        dayBudgetMinutes = engine.dayBudgetMinutes
        todaySeconds = engine.userDB.effectiveSeconds(day: DayClock.dayKey()) + pendingSeconds
        if let hero = plan.hero, case .dictionaryWord = hero.route ?? .reviewQueue {
            // 仅单词复习任务不进今天推荐
        }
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
        navigate(to: .dictionary(query: q))
    }

    // MARK: Clock

    func sessionIsActive() -> Bool {
        listening != nil || classroom != nil || writing != nil || reading != nil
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
            return
        }
        let result = engine.lookup(query)
        lookupResult = result
        favorites = engine.learning.favorites()
        pendingLookups = engine.learning.pendingLookups()
        if let word = result.entries.first {
            dictionaryWordMastery = engine.learning.masteryForWord(wordId: word.id)
            dictionaryNote = engine.learning.noteBody(refKind: "word", refId: word.id)
            dictionaryNoteSaved = false
        } else {
            dictionaryWordMastery = [:]
            dictionaryNote = ""
        }
        reviewedWordIDs = Set(engine.learning.activeReviewTasks().filter { $0.targetKind == "word" }.map { $0.targetId })
    }

    func refreshFavoritesAndLookups() {
        favorites = engine.learning.favorites()
        pendingLookups = engine.learning.pendingLookups()
        reviewedWordIDs = Set(engine.learning.activeReviewTasks().filter { $0.targetKind == "word" }.map { $0.targetId })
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
        let meaning = word.meanings.first { $0.isPrimary }?.cn ?? word.meanings.first?.cn ?? ""
        let added = engine.learning.toggleFavorite(kind: "word", refId: word.id, title: word.lemma, subtitle: "\(word.pos) · \(meaning)", sourceLesson: word.sourceLessonId)
        showToast(added ? "已收藏 \(word.lemma)" : "已取消收藏")
        refreshFavoritesAndLookups()
    }

    func dictionaryAddReview() {
        guard let word = lookupResult?.entries.first else { return }
        let meaning = word.meanings.first?.cn ?? ""
        let taskID = engine.learning.addManualWordReview(wordId: word.id, title: "\(word.lemma) \(meaning)")
        if taskID != nil {
            showToast("已加入复习：先听一个新句子，再回忆词义")
        }
        refreshFavoritesAndLookups()
        refreshHome()
    }

    func dictionaryRemoveReview() {
        guard let word = lookupResult?.entries.first else { return }
        let tasks = engine.learning.activeReviewTasks().filter { $0.targetKind == "word" && $0.targetId == word.id }
        for t in tasks { engine.learning.removeReviewTask(id: t.id) }
        refreshFavoritesAndLookups()
        refreshHome()
    }

    func saveDictionaryNote() {
        guard let word = lookupResult?.entries.first else { return }
        engine.learning.saveNote(refKind: "word", refId: word.id, body: dictionaryNote)
        dictionaryNoteSaved = true
        showToast("笔记已保存到本机")
    }

    // MARK: - Report

    func refreshReport() {
        let value = engine.report(days: reportDays, difficulty: reportDifficulty)
        report = value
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
        if item.isWordTask {
            navigate(to: .dictionary(query: item.task.targetId))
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
        resourceMessage = nil
        refreshFavoritesAndLookups()
        refreshCourses()
        refreshReviewQueue()
    }
}
