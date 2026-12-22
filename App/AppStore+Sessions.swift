import SwiftUI
import AppKit
import EnglishOSCore

enum SubtitleMode: String, Equatable {
    case hidden
    case english
    case chinese
}

struct ListeningSession {
    var attemptId: String
    var question: QuestionInfo
    var lesson: LessonInfo?
    var formal: Bool
    var practiceReason: String?
    var sessionKind: SessionKind
    var reviewTaskId: Int64?
    var playCount: Int = 0
    var rate: Float = 1.0
    var subtitleMode: SubtitleMode = .hidden
    var selected: Set<Int> = []
    var showOriginal: Bool = false
    var hintLevel: Int = 0
    var helps: [HelpKind] = []
    var receipt: AttemptReceipt? = nil
    var isSubmitting: Bool = false
    var startedAt: Date = Date()
}

struct ClassroomSession {
    var attemptId: String
    var question: QuestionInfo
    var lesson: LessonInfo?
    var formal: Bool
    var practiceReason: String?
    var sessionKind: SessionKind
    var reviewTaskId: Int64?
    var answerText: String = ""
    var receipt: AttemptReceipt? = nil
    var enhancement: TutorEnhancement? = nil
    var isEnhancing: Bool = false
    var isSubmitting: Bool = false
    var boardExpanded: Bool = false
    var hintLevel: Int = 0
    var wrongStreak: Int = 0
    var showModelAnswer: Bool = false
    var editTranscriptMode: Bool = false
    var feedbackNote: String? = nil
    var helps: [HelpKind] = []
    var startedAt: Date = Date()
    var lastSubmittedText: String = ""
    var recordingURL: URL? = nil
    var recordingDuration: Double = 0
    var recordingInterrupted: Bool = false
    var recordingWasSilent: Bool = false
    var recordingPermissionDenied: Bool = false
}

struct WritingSession {
    var attemptId: String
    var question: QuestionInfo
    var lesson: LessonInfo?
    var formal: Bool
    var practiceReason: String?
    var sessionKind: SessionKind
    var reviewTaskId: Int64?
    var draft: String = ""
    var receipt: AttemptReceipt? = nil
    var isSubmitting: Bool = false
    var showModelAnswer: Bool = false
    var showingOriginal: Bool = false
    var hintLevel: Int = 0
    var startedAt: Date = Date()
    var originalDraft: String? = nil
    var editorFocusTick: Int = 0
    var helps: [HelpKind] = []
}

struct ReadingSession {
    var attemptId: String
    var question: QuestionInfo
    var lesson: LessonInfo?
    var formal: Bool
    var practiceReason: String?
    var sessionKind: SessionKind
    var reviewTaskId: Int64?
    var selected: Set<Int> = []
    var showTranslation: Bool = false
    var hintLevel: Int = 0
    var receipt: AttemptReceipt? = nil
    var isSubmitting: Bool = false
    var startedAt: Date = Date()
    var helps: [HelpKind] = []
}

extension AppStore {
    // MARK: - Updaters

    func updateListening(_ mutate: (inout ListeningSession) -> Void) {
        guard var s = listening else { return }
        mutate(&s)
        listening = s
    }

    func updateClassroom(_ mutate: (inout ClassroomSession) -> Void) {
        guard var s = classroom else { return }
        mutate(&s)
        classroom = s
    }

    func updateWriting(_ mutate: (inout WritingSession) -> Void) {
        guard var s = writing else { return }
        mutate(&s)
        writing = s
    }

    func updateReading(_ mutate: (inout ReadingSession) -> Void) {
        guard var s = reading else { return }
        mutate(&s)
        reading = s
    }

    // MARK: - Breakpoint

    private func currentBreakpoint() -> Breakpoint? {
        if let s = listening, s.receipt == nil {
            return Breakpoint(attemptId: s.attemptId, questionId: s.question.id, lessonId: s.question.lessonId, kind: s.question.kind.rawValue, startedAt: s.startedAt.timeIntervalSince1970, localDay: DayClock.dayKey(), helpKinds: s.helps.map { $0.rawValue }, selected: Array(s.selected).sorted(), draftText: "", playCount: s.playCount, sessionKind: s.sessionKind.rawValue, route: "listening", reviewTaskId: s.reviewTaskId, hintLevel: s.hintLevel, subtitleMode: s.subtitleMode.rawValue)
        }
        if let s = classroom, s.receipt == nil {
            return Breakpoint(attemptId: s.attemptId, questionId: s.question.id, lessonId: s.question.lessonId, kind: s.question.kind.rawValue, startedAt: s.startedAt.timeIntervalSince1970, localDay: DayClock.dayKey(), helpKinds: s.helps.map { $0.rawValue }, selected: [], draftText: s.answerText, playCount: 0, sessionKind: s.sessionKind.rawValue, route: "classroom", reviewTaskId: s.reviewTaskId, hintLevel: s.hintLevel, subtitleMode: "off")
        }
        if let s = writing, s.receipt == nil {
            return Breakpoint(attemptId: s.attemptId, questionId: s.question.id, lessonId: s.question.lessonId, kind: s.question.kind.rawValue, startedAt: s.startedAt.timeIntervalSince1970, localDay: DayClock.dayKey(), helpKinds: s.helps.map { $0.rawValue }, selected: [], draftText: s.draft, playCount: 0, sessionKind: s.sessionKind.rawValue, route: "writing", reviewTaskId: s.reviewTaskId, hintLevel: 0, subtitleMode: "off")
        }
        if let s = reading, s.receipt == nil {
            return Breakpoint(attemptId: s.attemptId, questionId: s.question.id, lessonId: s.question.lessonId, kind: s.question.kind.rawValue, startedAt: s.startedAt.timeIntervalSince1970, localDay: DayClock.dayKey(), helpKinds: s.helps.map { $0.rawValue }, selected: Array(s.selected).sorted(), draftText: "", playCount: 0, sessionKind: s.sessionKind.rawValue, route: "reading", reviewTaskId: s.reviewTaskId, hintLevel: s.hintLevel, subtitleMode: s.showTranslation ? "translation" : "off")
        }
        return nil
    }

    func saveActiveBreakpointIfNeeded() {
        if v2Step != nil {
            saveV2Draft()
            return
        }
        if let bp = currentBreakpoint() {
            engine.learning.saveBreakpoint(bp)
        } else if sessionHasSubmittedReceipt() {
            engine.learning.clearBreakpoint()
        }
    }

    private func sessionHasSubmittedReceipt() -> Bool {
        if let s = listening, s.receipt != nil { return true }
        if let s = classroom, s.receipt != nil { return true }
        if let s = writing, s.receipt != nil { return true }
        if let s = reading, s.receipt != nil { return true }
        return false
    }

    // MARK: - Resume

    func resumeBreakpoint() {
        guard let bp = engine.learning.loadBreakpoint(), let record = engine.learning.attempt(attemptId: bp.attemptId), record.submittedAt == nil else {
            engine.learning.clearBreakpoint()
            showToast("上次的草稿已失效，请从今天的推荐开始。")
            refreshHome()
            return
        }
        nextSessionKind = SessionKind(rawValue: bp.sessionKind) ?? .check
        nextReviewTaskId = bp.reviewTaskId
        switch bp.route {
        case "listening":
            navigate(to: .listening(lessonId: bp.lessonId, questionId: bp.questionId))
        case "classroom":
            navigate(to: .classroom(lessonId: bp.lessonId, questionId: bp.questionId))
        case "writing":
            navigate(to: .writing(lessonId: bp.lessonId, questionId: bp.questionId))
        case "reading":
            navigate(to: .reading(lessonId: bp.lessonId, questionId: bp.questionId))
        default:
            navigate(to: .today)
        }
    }

    // MARK: - Next suggestion

    func continueToNextSuggested() {
        if let hero = plan.hero {
            nextSessionKind = hero.sessionKind
            if hero.isPracticeRefresher { nextSessionKind = .practice }
            nextReviewTaskId = hero.reviewTaskId
            openTask(hero)
        } else {
            navigate(to: .today)
        }
    }

    var nextActionTitle: String {
        if let hero = plan.hero {
            return "下一项：\(hero.title)"
        }
        return "回到今天"
    }

    // MARK: - Target question resolution

    private func pickQuestion(preferred: String?, kind: QuestionKind, ability: Ability) -> QuestionInfo? {
        if let preferred, let q = engine.catalog.question(id: preferred), q.kind == kind {
            return q
        }
        if let qid = engine.learning.suggestedTask(for: ability, catalog: engine.catalog)?.questionId, let q = engine.catalog.question(id: qid) {
            return q
        }
        if let current = engine.learning.currentLesson(catalog: engine.catalog) {
            if let q = engine.learning.remainingQuestions(lessonId: current.lesson.id, catalog: engine.catalog).first(where: { $0.kind == kind }) {
                return q
            }
        }
        return engine.catalog.allQuestions(kind: kind).first
    }

    // MARK: - Listening

    func openListening(lessonId: String?, questionId: String?) {
        if let existing = listening {
            let matches = questionId == nil || existing.question.id == questionId
            let active = existing.receipt == nil || existing.receipt?.classification == .retry
            let explicitReturn = questionId != nil && existing.question.id == questionId
            if matches && (active || explicitReturn) {
                clockSource = "lesson"
                clockRefId = existing.question.lessonId
                startClockIfNeeded()
                return
            }
        }
        guard let question = pickQuestion(preferred: questionId, kind: .listeningChoice, ability: .listening) else {
            listening = nil
            return
        }
        if let bp = engine.learning.loadBreakpoint(), bp.questionId == question.id, bp.route == "listening", let rec = engine.learning.attempt(attemptId: bp.attemptId), rec.submittedAt == nil {
            let helps = engine.learning.helpEvents(attemptId: bp.attemptId)
            listening = ListeningSession(
                attemptId: bp.attemptId, question: question, lesson: engine.catalog.lesson(id: question.lessonId),
                formal: rec.formal, practiceReason: rec.formal ? nil : (rec.sessionKind == SessionKind.practice.rawValue ? "本次是练习，不计入正式检查" : "这道题已有正式检查记录，本次记为复练"),
                sessionKind: SessionKind(rawValue: rec.sessionKind) ?? .check, reviewTaskId: bp.reviewTaskId,
                playCount: bp.playCount, rate: 1.0, subtitleMode: SubtitleMode(rawValue: bp.subtitleMode) ?? .hidden,
                selected: Set(bp.selected), showOriginal: false, hintLevel: bp.hintLevel, helps: helps, receipt: nil,
                startedAt: Date(timeIntervalSince1970: bp.startedAt)
            )
            clockSource = "lesson"; clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
            return
        }
        let kind = nextSessionKind
        nextSessionKind = .check
        let reviewId = nextReviewTaskId
        nextReviewTaskId = nil
        stopAudio()
        do {
            let (info, _) = try engine.startAttempt(questionId: question.id, sessionKind: kind)
            listening = ListeningSession(
                attemptId: info.started.attemptId, question: question, lesson: info.lesson, formal: info.started.formal,
                practiceReason: info.started.practiceReason, sessionKind: kind, reviewTaskId: reviewId
            )
            clockSource = kind == .review ? "review" : "lesson"
            clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
        } catch {
            listening = nil
            alertMessage = error.localizedDescription
        }
    }

    var listeningCanAnswer: Bool {
        guard let s = listening else { return false }
        if s.isSubmitting { return false }
        if let r = s.receipt { return r.classification == .retry }
        return true
    }

    func listeningPlayPause() {
        guard let s = listening else { return }
        noteInteraction()
        let token = "listening"
        if audio.isPlaying && audio.activeToken == token {
            audioPlayer.pause()
            return
        }
        if !audio.isPlaying && audio.activeToken == token && audio.currentTime > 0.05 && audio.currentTime < audio.duration - 0.05 {
            audioPlayer.resume()
            return
        }
        guard let audioId = s.question.payload.audioId else { return }
        var helps = s.helps
        if s.playCount >= 1 {
            if engine.recordHelp(attemptId: s.attemptId, kind: .replay, ability: .listening) { helps.append(.replay) }
        }
        if s.rate != 1.0 {
            if engine.recordHelp(attemptId: s.attemptId, kind: .slow, ability: .listening) { helps.append(.slow) }
        }
        if playAudio(mediaId: audioId, rate: s.rate, token: token) {
            updateListening { l in
                l.playCount += 1
                l.helps = helps
            }
        }
    }

    func listeningStop() {
        stopAudio()
    }

    func listeningSetRate(_ rate: Float) {
        guard let s = listening else { return }
        noteInteraction()
        var helps = s.helps
        if rate != 1.0 {
            if engine.recordHelp(attemptId: s.attemptId, kind: .slow, ability: .listening) { helps.append(.slow) }
        }
        audioPlayer.setRate(rate)
        updateListening { l in
            l.rate = rate
            l.helps = helps
        }
    }

    func listeningSetSubtitle(_ mode: SubtitleMode) {
        guard let s = listening else { return }
        guard s.receipt == nil else { return }
        noteInteraction()
        var helps = s.helps
        if mode == .english {
            if engine.recordHelp(attemptId: s.attemptId, kind: .subtitle, ability: .listening) { helps.append(.subtitle) }
        } else if mode == .chinese {
            if engine.recordHelp(attemptId: s.attemptId, kind: .translation, ability: .listening) { helps.append(.translation) }
        }
        updateListening { l in
            l.subtitleMode = mode
            l.helps = helps
        }
    }

    func listeningToggleOriginal() {
        guard let s = listening else { return }
        noteInteraction()
        var helps = s.helps
        if !s.showOriginal && s.receipt == nil {
            if engine.recordHelp(attemptId: s.attemptId, kind: .originalText, ability: .listening) { helps.append(.originalText) }
        }
        updateListening { l in
            l.showOriginal.toggle()
            l.helps = helps
        }
    }

    func listeningToggleOption(_ index: Int) {
        guard listeningCanAnswer else { return }
        noteInteraction()
        updateListening { l in
            if l.selected.contains(index) { l.selected.remove(index) } else { l.selected.insert(index) }
        }
    }

    func listeningSubmit() {
        guard let s = listening, !s.isSubmitting else { return }
        guard !s.selected.isEmpty else {
            showToast("先选一个最接近的意思")
            return
        }
        noteInteraction()
        updateListening { $0.isSubmitting = true }
        defer { updateListening { $0.isSubmitting = false } }
        do {
            let isRevision = engine.learning.attempt(attemptId: s.attemptId)?.submittedAt != nil
            let receipt = try engine.submit(attemptId: s.attemptId, answer: .choice(Array(s.selected).sorted()), asRevision: isRevision)
            guard listening?.attemptId == s.attemptId else { return }
            updateListening { l in
                l.receipt = receipt
                if receipt.classification == .retry {
                    l.selected = []
                }
            }
            if receipt.classification != .retry {
                engine.learning.clearBreakpoint()
                stopAudio()
            }
            refreshHome()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    // MARK: - Classroom

    func openClassroom(lessonId: String?, questionId: String?) {
        if let existing = classroom {
            let matches = questionId == nil || existing.question.id == questionId
            let active = existing.receipt == nil || existing.receipt?.classification == .retry
            let explicitReturn = questionId != nil && existing.question.id == questionId
            if matches && (active || explicitReturn) {
                clockSource = "lesson"
                clockRefId = existing.question.lessonId
                startClockIfNeeded()
                return
            }
        }
        guard let question = pickQuestion(preferred: questionId, kind: .speakingResponse, ability: .speaking) else {
            classroom = nil
            return
        }
        recorder.clearSavedCurrentAfterLeave()
        if let bp = engine.learning.loadBreakpoint(), bp.questionId == question.id, bp.route == "classroom", let rec = engine.learning.attempt(attemptId: bp.attemptId), rec.submittedAt == nil {
            let helps = engine.learning.helpEvents(attemptId: bp.attemptId)
            classroom = ClassroomSession(
                attemptId: bp.attemptId, question: question, lesson: engine.catalog.lesson(id: question.lessonId),
                formal: rec.formal, practiceReason: rec.formal ? nil : (rec.sessionKind == SessionKind.practice.rawValue ? "本次是练习，不计入正式检查" : "这道题已有正式检查记录，本次记为复练"),
                sessionKind: SessionKind(rawValue: rec.sessionKind) ?? .check, reviewTaskId: bp.reviewTaskId,
                answerText: bp.draftText, receipt: nil, boardExpanded: false, hintLevel: bp.hintLevel,
                helps: helps, startedAt: Date(timeIntervalSince1970: bp.startedAt)
            )
            clockSource = "lesson"; clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
            return
        }
        let kind = nextSessionKind
        nextSessionKind = .check
        let reviewId = nextReviewTaskId
        nextReviewTaskId = nil
        stopAudio()
        do {
            let (info, _) = try engine.startAttempt(questionId: question.id, sessionKind: kind)
            classroom = ClassroomSession(
                attemptId: info.started.attemptId, question: question, lesson: info.lesson, formal: info.started.formal,
                practiceReason: info.started.practiceReason, sessionKind: kind, reviewTaskId: reviewId
            )
            clockSource = kind == .review ? "review" : "lesson"
            clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
        } catch {
            classroom = nil
            alertMessage = error.localizedDescription
        }
    }

    func updateClassroomAnswer(_ text: String) {
        noteInteraction()
        updateClassroom { $0.answerText = text }
    }

    var classroomCanRetryRevision: Bool {
        guard let r = classroom?.receipt else { return true }
        return r.classification == .retry
    }

    func classroomSubmit() {
        guard let s = classroom, !s.isSubmitting else { return }
        let text = s.answerText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            showToast("先写下你的回答；只有录音时可以用自评")
            return
        }
        noteInteraction()
        updateClassroom { $0.isSubmitting = true }
        defer { updateClassroom { $0.isSubmitting = false } }
        do {
            let isRevision = engine.learning.attempt(attemptId: s.attemptId)?.submittedAt != nil
            let receipt = try engine.submit(attemptId: s.attemptId, answer: .text(text), asRevision: isRevision)
            guard classroom?.attemptId == s.attemptId else { return }
            updateClassroom { c in
                c.receipt = receipt
                c.lastSubmittedText = text
                c.editTranscriptMode = false
                c.enhancement = nil
                c.feedbackNote = nil
                if receipt.classification == .retry {
                    c.wrongStreak += 1
                    if c.wrongStreak >= 2 {
                        c.showModelAnswer = true
                        c.hintLevel = max(c.hintLevel, (c.question.payload.hints?.count ?? 1))
                    }
                } else {
                    c.wrongStreak = 0
                }
            }
            if receipt.classification != .retry {
                engine.learning.clearBreakpoint()
                stopAudio()
            }
            refreshHome()
            enhanceWithModelIfAvailable(session: s, receipt: receipt, text: text)
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private func enhanceWithModelIfAvailable(session s: ClassroomSession, receipt: AttemptReceipt, text: String) {
        let caps = engine.ai.capabilities()
        guard caps.chatReady, caps.chatSource != "builtin" else { return }
        updateClassroom { $0.isEnhancing = true }
        let lessonTitle = s.lesson?.title ?? s.question.lessonId
        Task { @MainActor [weak self] in
            guard let self else { return }
            let outcome = EvaluationOutcome(classification: receipt.classification, tag: nil, headline: receipt.feedbackTitle, body: receipt.feedbackBody, points: receipt.points, pointSummary: receipt.pointSummary)
            let enhancement = await TutorEngine.enhance(outcome: outcome, question: s.question, answerText: text, lessonTitle: lessonTitle, coordinator: self.engine.ai)
            guard let current = self.classroom, current.attemptId == s.attemptId else { return }
            var updated = current
            updated.isEnhancing = false
            if enhancement.applied {
                updated.enhancement = enhancement
                updated.feedbackNote = enhancement.note
            } else if let note = enhancement.note {
                updated.feedbackNote = note
            }
            self.classroom = updated
        }
    }

    func classroomSelfAssess(good: Bool) {
        guard let s = classroom, !s.isSubmitting else { return }
        noteInteraction()
        updateClassroom { $0.isSubmitting = true }
        defer { updateClassroom { $0.isSubmitting = false } }
        do {
            let receipt = try engine.submit(attemptId: s.attemptId, answer: .selfAssess(good))
            guard classroom?.attemptId == s.attemptId else { return }
            updateClassroom { c in
                c.receipt = receipt
                c.enhancement = nil
                c.feedbackNote = nil
                c.editTranscriptMode = false
            }
            engine.learning.clearBreakpoint()
            refreshHome()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    func classroomRetry() {
        guard let s = classroom, let r = s.receipt, r.classification == .retry else { return }
        recorder.discard()
        updateClassroom { c in
            c.receipt = nil
            c.enhancement = nil
            c.feedbackNote = nil
            c.answerText = ""
            c.editTranscriptMode = false
            c.recordingURL = nil
            c.recordingDuration = 0
            c.recordingInterrupted = false
            c.recordingWasSilent = false
            c.recordingPermissionDenied = false
            c.lastSubmittedText = ""
        }
    }

    func classroomEditTranscript() {
        guard classroom?.receipt != nil else { return }
        updateClassroom { c in
            c.editTranscriptMode = true
            c.answerText = c.lastSubmittedText
        }
    }

    func classroomCancelEditTranscript() {
        updateClassroom { $0.editTranscriptMode = false }
    }

    func classroomToggleBoard() {
        guard let s = classroom else { return }
        noteInteraction()
        var helps = s.helps
        if !s.boardExpanded && s.receipt == nil {
            if engine.recordHelp(attemptId: s.attemptId, kind: .board, ability: .speaking) { helps.append(.board) }
        }
        updateClassroom { c in
            c.boardExpanded.toggle()
            c.helps = helps
        }
    }

    func classroomRevealModel() {
        guard let s = classroom, !s.showModelAnswer else { return }
        noteInteraction()
        var helps = s.helps
        if s.receipt == nil {
            if engine.recordHelp(attemptId: s.attemptId, kind: .modelAnswer, ability: .speaking) { helps.append(.modelAnswer) }
        }
        updateClassroom { c in
            c.showModelAnswer = true
            c.helps = helps
        }
    }

    func classroomRequestHint() {
        guard let s = classroom, s.receipt == nil || s.receipt?.classification == .retry else { return }
        noteInteraction()
        let maxHints = s.question.payload.hints?.count ?? 1
        guard s.hintLevel < maxHints else { return }
        var helps = s.helps
        if engine.recordHelp(attemptId: s.attemptId, kind: .hint, ability: .speaking) { helps.append(.hint) }
        updateClassroom { c in
            c.hintLevel = min(maxHints, c.hintLevel + 1)
            c.helps = helps
        }
    }

    func classroomPlayBoard(_ expression: BoardExpression, index: Int) {
        noteInteraction()
        stopAudio()
        if let audioId = expression.audioId {
            _ = playAudio(mediaId: audioId, token: "classroom.board.\(index)")
        } else {
            playSentenceText(expression.en)
        }
    }

    func classroomPlayPrompt() {
        guard let s = classroom else { return }
        noteInteraction()
        if audio.isPlaying && audio.activeToken == "classroom.prompt" {
            audioPlayer.pause()
            return
        }
        if !audio.isPlaying && audio.activeToken == "classroom.prompt" && audio.currentTime > 0.05 && audio.currentTime < audio.duration - 0.05 {
            audioPlayer.resume()
            return
        }
        if let audioId = s.question.payload.audioId {
            _ = playAudio(mediaId: audioId, token: "classroom.prompt")
        } else if let text = s.question.payload.promptZh, !text.isEmpty {
            playSentenceText(s.question.payload.modelAnswer ?? text)
        }
    }

    func classroomOpenDictionary() {
        guard let s = classroom else { return }
        let wordId = s.question.payload.boardLinkWord ?? s.question.payload.board?.compactMap({ $0.wordId }).first
        guard let wordId, !wordId.isEmpty else { return }
        noteInteraction()
        if s.receipt == nil {
            _ = engine.recordHelp(attemptId: s.attemptId, kind: .dictionary, ability: .speaking)
        }
        navigate(to: .dictionary(query: wordId))
    }

    // MARK: Classroom recording

    func classroomToggleRecording() {
        guard let s = classroom, s.receipt == nil || s.receipt?.classification == .retry else { return }
        if recorder.isRecording {
            stopClassroomRecording()
            return
        }
        switch RecordingService.microphoneAuthorization {
        case .authorized:
            startClassroomRecording()
        case .notDetermined:
            Task { @MainActor in
                let granted = await RecordingService.requestMicrophoneAccess()
                if granted { self.startClassroomRecording() } else { self.classroomRecordingDenied() }
            }
        default:
            classroomRecordingDenied()
        }
    }

    private func startClassroomRecording() {
        stopAudio()
        recorder.stopPlayback()
        noteInteraction()
        let dir = engine.packs.stagingDirectory.appendingPathComponent("recording-tmp", isDirectory: true)
        do {
            _ = try recorder.start(in: dir)
            updateClassroom { c in
                c.recordingInterrupted = false
                c.recordingWasSilent = false
                c.recordingPermissionDenied = false
                c.recordingURL = recorder.currentURL
            }
        } catch {
            alertMessage = "无法开始录音：\(error.localizedDescription)"
        }
    }

    private func stopClassroomRecording() {
        let url = recorder.stop()
        let elapsed = recorder.elapsed
        let signal = recorder.detectedSignal
        updateClassroom { c in
            c.recordingURL = url
            c.recordingDuration = elapsed
            c.recordingWasSilent = !signal
        }
        noteInteraction()
    }

    func stopRecordingInterrupted() {
        let week1WasRecording = week1RecordingURL != nil || recorder.isRecording && week1SelectedDay != nil
        if recorder.isRecording {
            let url = recorder.stop()
            let elapsed = recorder.elapsed
            updateClassroom { c in
                c.recordingURL = url
                c.recordingDuration = elapsed
                c.recordingInterrupted = true
            }
            if week1WasRecording, week1SelectedDay != nil {
                week1RecordingURL = url ?? week1RecordingURL
                week1RecordingElapsed = elapsed
                week1RecordingInterrupted = true
            }
        }
        recorder.stopPlayback()
    }

    private func classroomRecordingDenied() {
        updateClassroom { c in
            c.recordingInterrupted = false
            c.recordingPermissionDenied = true
        }
        showToast("未获得麦克风权限：可以改用文字回答，或在系统设置中允许麦克风。")
    }

    func classroomDiscardRecording() {
        recorder.discard()
        updateClassroom { c in
            c.recordingURL = nil
            c.recordingDuration = 0
            c.recordingInterrupted = false
            c.recordingWasSilent = false
            c.recordingPermissionDenied = false
        }
    }

    func classroomPlayRecording() {
        guard let url = recorder.currentURL else { return }
        noteInteraction()
        if recorder.isPlayingBack {
            recorder.stopPlayback()
        } else {
            stopAudio()
            do { try recorder.play(url: url) } catch { alertMessage = "无法回放录音：\(error.localizedDescription)" }
        }
    }

    // MARK: - Writing

    func openWriting(lessonId: String?, questionId: String?) {
        if let existing = writing {
            let matches = questionId == nil || existing.question.id == questionId
            let active = existing.receipt == nil || existing.receipt?.classification == .retry
            let explicitReturn = questionId != nil && existing.question.id == questionId
            if matches && (active || explicitReturn) {
                clockSource = "lesson"
                clockRefId = existing.question.lessonId
                startClockIfNeeded()
                return
            }
        }
        guard let question = pickQuestion(preferred: questionId, kind: .writingPrompt, ability: .writing) else {
            writing = nil
            return
        }
        if let bp = engine.learning.loadBreakpoint(), bp.questionId == question.id, bp.route == "writing", let rec = engine.learning.attempt(attemptId: bp.attemptId), rec.submittedAt == nil {
            let helps = engine.learning.helpEvents(attemptId: bp.attemptId)
            writing = WritingSession(
                attemptId: bp.attemptId, question: question, lesson: engine.catalog.lesson(id: question.lessonId),
                formal: rec.formal, practiceReason: rec.formal ? nil : (rec.sessionKind == SessionKind.practice.rawValue ? "本次是练习，不计入正式检查" : "这道题已有正式检查记录，本次记为复练"),
                sessionKind: SessionKind(rawValue: rec.sessionKind) ?? .check, reviewTaskId: bp.reviewTaskId,
                draft: bp.draftText, receipt: nil, startedAt: Date(timeIntervalSince1970: bp.startedAt), helps: helps
            )
            clockSource = "lesson"; clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
            return
        }
        let kind = nextSessionKind
        nextSessionKind = .check
        let reviewId = nextReviewTaskId
        nextReviewTaskId = nil
        stopAudio()
        do {
            let (info, _) = try engine.startAttempt(questionId: question.id, sessionKind: kind)
            writing = WritingSession(
                attemptId: info.started.attemptId, question: question, lesson: info.lesson, formal: info.started.formal,
                practiceReason: info.started.practiceReason, sessionKind: kind, reviewTaskId: reviewId
            )
            clockSource = kind == .review ? "review" : "lesson"
            clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
        } catch {
            writing = nil
            alertMessage = error.localizedDescription
        }
    }

    func updateWritingDraft(_ text: String) {
        noteInteraction()
        updateWriting { $0.draft = text }
    }

    var writingCanEdit: Bool {
        guard let s = writing else { return false }
        guard let r = s.receipt else { return !s.isSubmitting }
        return r.classification == .retry && r.alreadyExisted == false ? true : r.classification == .retry
    }

    func writingSubmit() {
        guard let s = writing, !s.isSubmitting else { return }
        let text = s.draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            showToast("先写下你的英文草稿")
            return
        }
        noteInteraction()
        updateWriting { $0.isSubmitting = true }
        defer { updateWriting { $0.isSubmitting = false } }
        do {
            let isRevision = engine.learning.attempt(attemptId: s.attemptId)?.submittedAt != nil
            let receipt = try engine.submit(attemptId: s.attemptId, answer: .text(text), asRevision: isRevision)
            guard writing?.attemptId == s.attemptId else { return }
            updateWriting { w in
                w.receipt = receipt
                if w.originalDraft == nil { w.originalDraft = text }
                if receipt.classification != .retry {
                    w.showingOriginal = false
                }
            }
            if receipt.classification != .retry {
                engine.learning.clearBreakpoint()
            }
            refreshHome()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    func writingRetry() {
        guard let s = writing, let r = s.receipt, r.classification == .retry else { return }
        updateWriting { w in
            w.receipt = nil
            w.showModelAnswer = false
            w.editorFocusTick += 1
        }
    }

    func writingRevealModel() {
        guard let s = writing, !s.showModelAnswer else { return }
        noteInteraction()
        if s.receipt == nil {
            _ = engine.recordHelp(attemptId: s.attemptId, kind: .modelAnswer, ability: .writing)
        }
        updateWriting { $0.showModelAnswer = true }
    }

    func writingToggleOriginal() {
        updateWriting { $0.showingOriginal.toggle() }
    }

    func writingRestoreOriginal() {
        guard let s = writing, let original = s.originalDraft else { return }
        guard s.receipt == nil || s.receipt?.classification == .retry else { return }
        updateWriting { w in
            w.draft = original
            w.showingOriginal = false
            w.editorFocusTick += 1
        }
        showToast("已把原稿恢复为草稿，可以继续修改")
    }

    // MARK: - Reading

    func openReading(lessonId: String?, questionId: String?) {
        if let existing = reading {
            let matches = questionId == nil || existing.question.id == questionId
            let active = existing.receipt == nil || existing.receipt?.classification == .retry
            let explicitReturn = questionId != nil && existing.question.id == questionId
            if matches && (active || explicitReturn) {
                clockSource = "lesson"
                clockRefId = existing.question.lessonId
                startClockIfNeeded()
                return
            }
        }
        guard let question = pickQuestion(preferred: questionId, kind: .readingChoice, ability: .reading) else {
            reading = nil
            return
        }
        if let bp = engine.learning.loadBreakpoint(), bp.questionId == question.id, bp.route == "reading", let rec = engine.learning.attempt(attemptId: bp.attemptId), rec.submittedAt == nil {
            let helps = engine.learning.helpEvents(attemptId: bp.attemptId)
            reading = ReadingSession(
                attemptId: bp.attemptId, question: question, lesson: engine.catalog.lesson(id: question.lessonId),
                formal: rec.formal, practiceReason: rec.formal ? nil : (rec.sessionKind == SessionKind.practice.rawValue ? "本次是练习，不计入正式检查" : "这道题已有正式检查记录，本次记为复练"),
                sessionKind: SessionKind(rawValue: rec.sessionKind) ?? .check, reviewTaskId: bp.reviewTaskId,
                selected: Set(bp.selected), showTranslation: bp.subtitleMode == "translation", hintLevel: bp.hintLevel,
                receipt: nil, startedAt: Date(timeIntervalSince1970: bp.startedAt), helps: helps
            )
            clockSource = "lesson"; clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
            return
        }
        let kind = nextSessionKind
        nextSessionKind = .check
        let reviewId = nextReviewTaskId
        nextReviewTaskId = nil
        stopAudio()
        do {
            let (info, _) = try engine.startAttempt(questionId: question.id, sessionKind: kind)
            reading = ReadingSession(
                attemptId: info.started.attemptId, question: question, lesson: info.lesson, formal: info.started.formal,
                practiceReason: info.started.practiceReason, sessionKind: kind, reviewTaskId: reviewId
            )
            clockSource = kind == .review ? "review" : "lesson"
            clockRefId = question.lessonId
            startClockIfNeeded()
            refreshHome()
        } catch {
            reading = nil
            alertMessage = error.localizedDescription
        }
    }

    var readingCanAnswer: Bool {
        guard let s = reading else { return false }
        if s.isSubmitting { return false }
        if let r = s.receipt { return r.classification == .retry }
        return true
    }

    var readingIsMultiSelect: Bool {
        ((reading?.question.payload.correctIndices?.count ?? 1) > 1)
    }

    func readingToggleOption(_ index: Int) {
        guard readingCanAnswer else { return }
        noteInteraction()
        updateReading { r in
            if self.readingIsMultiSelect {
                if r.selected.contains(index) { r.selected.remove(index) } else { r.selected.insert(index) }
            } else {
                r.selected = [index]
            }
        }
    }

    func readingToggleTranslation() {
        guard let s = reading else { return }
        noteInteraction()
        var helps = s.helps
        if !s.showTranslation && s.receipt == nil {
            if engine.recordHelp(attemptId: s.attemptId, kind: .translation, ability: .reading) { helps.append(.translation) }
        }
        updateReading { r in
            r.showTranslation.toggle()
            r.helps = helps
        }
    }

    func readingSubmit() {
        guard let s = reading, !s.isSubmitting else { return }
        guard !s.selected.isEmpty else {
            showToast("先选出你的答案")
            return
        }
        noteInteraction()
        updateReading { $0.isSubmitting = true }
        defer { updateReading { $0.isSubmitting = false } }
        do {
            let isRevision = engine.learning.attempt(attemptId: s.attemptId)?.submittedAt != nil
            let receipt = try engine.submit(attemptId: s.attemptId, answer: .choice(Array(s.selected).sorted()), asRevision: isRevision)
            guard reading?.attemptId == s.attemptId else { return }
            updateReading { r in
                r.receipt = receipt
                if receipt.classification == .retry { r.selected = [] }
            }
            if receipt.classification != .retry {
                engine.learning.clearBreakpoint()
            }
            refreshHome()
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    // MARK: - Dictionary return context

    var dictionaryReturnContext: (label: String, back: () -> Void)? {
        guard pages.count >= 2 else { return nil }
        let previous = pages[pages.count - 2]
        let label: String
        switch previous {
        case .classroom: label = "返回 AI 课堂"
        case .listening: label = "返回听力训练"
        case .writing: label = "返回写作练习"
        case .reading: label = "返回阅读训练"
        default: return nil
        }
        return (label, { [weak self] in self?.goBack() })
    }
}
