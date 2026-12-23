import SwiftUI
import AppKit
import EnglishOSCore

/// 单个阶段作答尝试的视图状态：只在 App 前台活跃时累计本地阅读/作答秒数，避免与全局 clockTimer 双计时。
@MainActor
final class StagePlayerController: ObservableObject, Identifiable {
    let id = UUID()
    weak var store: AppStore?

    @Published var item: StageItem
    @Published var attemptID: String
    var context: StageContext
    var contextRef: String
    var stepID: String?
    var slot: Int?

    @Published var answer: StageAnswer
    @Published var submitResult: StageSubmitResult?
    @Published var showHint = false
    @Published var showModelAnswer = false
    @Published var transcriptRevealed = false
    @Published var dictionaryUsed = false
    @Published var textAssistedAudio = false
    @Published var audioPlayedCount = 0
    @Published var sessionSeconds = 0
    @Published var isTimerRunning = false
    @Published var isSubmitting = false
    @Published var isVersionMismatch = false
    @Published var errorMessage: String?
    @Published var noticeMessage: String?
    @Published var recordingNotice: String?
    @Published var recordingURL: URL?
    @Published var isRecording = false

    private var timer: Timer?

    var isReadOnly: Bool {
        submitResult != nil || isVersionMismatch
    }

    init(store: AppStore, item: StageItem, attemptID: String, context: StageContext, contextRef: String, stepID: String? = nil, slot: Int? = nil) {
        self.store = store
        self.item = item
        self.attemptID = attemptID
        self.context = context
        self.contextRef = contextRef
        self.stepID = stepID
        self.slot = slot
        self.answer = StageAnswer()
        reload()
    }

    deinit {
        timer?.invalidate()
    }

    func reload() {
        guard let progress = store?.stageProgress else { return }
        submitResult = progress.submitResult(attemptID: attemptID)
        if let draft = progress.loadDraft(attemptID: attemptID) {
            answer = draft.answer
            showHint = draft.hintUsed
            showModelAnswer = draft.answerRevealed
            transcriptRevealed = draft.transcriptRevealed
            dictionaryUsed = draft.dictionaryUsed
            textAssistedAudio = draft.answer.textAssistedAudio
            isVersionMismatch = draft.isVersionMismatch
            if draft.effectiveSeconds > 0 { sessionSeconds = draft.effectiveSeconds }
            if draft.hintUsed || draft.answerRevealed || draft.transcriptRevealed {
                // Core 回执里会保留真实辅助标记
            }
        }
        if submitResult == nil && !isVersionMismatch {
            startTimer()
        } else {
            pause()
        }
    }

    func startTimer() {
        guard timer == nil, submitResult == nil, !isVersionMismatch else { return }
        isTimerRunning = true
        let t = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.submitResult == nil else { return }
                if NSApp.isActive { self.sessionSeconds += 1 }
            }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    func resume() {
        startTimer()
    }

    func pause() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
    }

    func prepareForLeave() {
        pause()
        _ = saveDraftNow()
        store?.stopAudio()
        stopActiveStageRecordingForInterruption(reason: "离开页面时已安全停止录音：临时片段保留在本机供回听，未提交前不计入口语证据。")
    }

    func handleAppResign() {
        pause()
        _ = saveDraftNow()
        stopActiveStageRecordingForInterruption(reason: "应用退到后台时已停止录音，并暂停阶段计时；回到页面后可继续作答。")
    }

    private func stopActiveStageRecordingForInterruption(reason: String) {
        guard let store else { return }
        let ownsRecording = isRecording || store.stageRecordingURL != nil
        if ownsRecording {
            if store.recorder.isRecording {
                _ = store.recorder.stop()
            }
            isRecording = false
            store.stageRecordingURL = nil
            if let url = recordingURL, FileManager.default.fileExists(atPath: url.path) {
                recordingNotice = reason
            }
        }
    }

    func handleRecordingInterrupted() {
        isRecording = false
        recordingNotice = "录音中断，未保存片段不计入口语证据；可使用文字替代或重新手动录音。"
    }

    func updateAnswer(_ newValue: StageAnswer, persistDraft: Bool = true) {
        guard !isReadOnly else { return }
        answer = newValue
        textAssistedAudio = newValue.textAssistedAudio
        if persistDraft { _ = saveDraftNow(silent: true) }
    }

    @discardableResult
    func saveDraftNow(silent: Bool = false) -> Bool {
        guard submitResult == nil, !isVersionMismatch, let progress = store?.stageProgress else { return true }
        var payload = answer
        payload.textAssistedAudio = textAssistedAudio
        do {
            try progress.saveDraft(attemptID: attemptID, answer: payload)
            return true
        } catch {
            if !silent { errorMessage = "草稿保存失败：\(error.localizedDescription)" }
            else { noticeMessage = "草稿暂未写入成功，请勿关闭页面前重试。" }
            return false
        }
    }

    @discardableResult
    func requestHelp(kind: HelpKind) -> Bool {
        guard !isReadOnly, let progress = store?.stageProgress else {
            noticeMessage = "本题已提交或为只读状态，不再新增帮助记录。"
            return false
        }
        _ = saveDraftNow(silent: true)
        do {
            let ok = try progress.requestHelp(attemptID: attemptID, kind: kind, detail: "", item: item)
            guard ok else {
                noticeMessage = "帮助未写入（题目状态已变化），未展开内容。"
                return false
            }
            switch kind {
            case .hint, .board: showHint = true
            case .modelAnswer, .priorAnswer: showModelAnswer = true
            case .originalText, .subtitle: transcriptRevealed = true
            case .dictionary, .translation: dictionaryUsed = true
            case .replay, .slow: break
            }
            noticeMessage = "已记录辅助：答对记「辅助完成」，答错记「待复练」。"
            return true
        } catch {
            errorMessage = "帮助记录写库失败，未展示帮助内容：\(error.localizedDescription)"
            return false
        }
    }

    func enableTextAssistedAudio() {
        guard !isReadOnly else { return }
        textAssistedAudio = true
        var payload = answer
        payload.textAssistedAudio = true
        answer = payload
        _ = saveDraftNow(silent: true)
        noticeMessage = "已开启文字辅助练习：提交后只记「辅助完成」，不算听力独立证据。"
    }

    func playDeliveredAudio(rate: Float = 1.0) {
        guard let store, let audioId = item.audioId?.trimmingCharacters(in: .whitespacesAndNewlines), !audioId.isEmpty else {
            noticeMessage = "该题音频尚未交付（缺音频），不会用合成朗读冒充听力材料。"
            return
        }
        let ok = store.playAudio(mediaId: audioId, rate: rate, token: "stage.\(attemptID)", allowsSynthesis: false)
        if ok {
            let isReplay = audioPlayedCount > 0
            audioPlayedCount += 1
            try? store.stageProgress?.markAudioPlayed(attemptID: attemptID, countAsReplayHelp: isReplay)
        } else {
            errorMessage = "音频播放失败，可换题或选择文字辅助练习（记辅助）。"
        }
    }

    func submitAnswer(audioAvailable: Bool = true, mediaFailed: Bool = false) {
        guard !isSubmitting, submitResult == nil, let store, let progress = store.stageProgress else { return }
        var payload = answer
        payload.textAssistedAudio = textAssistedAudio
        isSubmitting = true
        pause()
        do {
            let result = try progress.submit(
                attemptID: attemptID, item: item, answer: payload,
                elapsedSeconds: max(1, sessionSeconds), audioAvailable: audioAvailable, mediaFailed: mediaFailed
            )
            answer = payload
            submitResult = result
            errorMessage = nil
            store.refreshStageState()
            store.refreshV2Today()
            store.refreshHome()
        } catch {
            errorMessage = "提交失败（草稿已保留，可重试）：\(error.localizedDescription)"
            startTimer()
        }
        isSubmitting = false
    }

    func submitDeviceFailure() {
        var payload = answer
        payload.deviceFailure = true
        answer = payload
        submitAnswer(audioAvailable: false, mediaFailed: true)
    }

    // MARK: - G31 手动录音（仅用户点击后请求权限；录音不计独立开口）

    func startSpeakingRecording() async {
        guard let store else { return }
        errorMessage = nil
        let granted = await RecordingService.requestMicrophoneAccess()
        guard granted else {
            recordingNotice = "麦克风权限未开启。可使用下方文字替代或对照自评，两者均标「不算独立开口」。"
            return
        }
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("EnglishOS-Stage-G31", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let url = try store.recorder.start(in: dir, maximumDuration: 120)
            store.stageRecordingURL = url
            recordingURL = url
            isRecording = true
            recordingNotice = nil
        } catch {
            isRecording = false
            store.stageRecordingURL = nil
            recordingNotice = "无法开始录音：\(error.localizedDescription)。可改用文字替代（不算独立开口）。"
        }
    }

    func stopSpeakingRecording() {
        guard let store else { return }
        _ = store.recorder.stop()
        isRecording = false
        store.stageRecordingURL = nil
        if recordingURL != nil {
            recordingNotice = "录音已保存在本机临时目录，仅供你回听对照；不做自动发音分数，也不算独立开口验证。"
        }
    }

    func playSpeakingRecording() {
        guard let store, let url = recordingURL else { return }
        do { try store.recorder.play(url: url) } catch { recordingNotice = "回听失败：\(error.localizedDescription)" }
    }

    func discardSpeakingRecording() {
        guard let store else { return }
        store.recorder.stopPlayback()
        if let url = recordingURL {
            if store.recorder.currentURL == url { store.recorder.discard() }
            try? FileManager.default.removeItem(at: url)
        }
        recordingURL = nil
        isRecording = false
        store.stageRecordingURL = nil
        recordingNotice = "已删除本次临时录音。"
    }
}
