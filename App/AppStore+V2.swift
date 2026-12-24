import SwiftUI
import EnglishOSCore

struct V2TeacherMessage: Identifiable {
    let id = UUID()
    let question: String
    let reply: V2TeacherReply
}

struct V2ExposureRow: Identifiable, Equatable {
    var family: String
    var variantGroup: String
    var firstAt: Double
    var origin: String
    var id: String { "\(family)|\(variantGroup)" }
}

struct V2HistoryRow: Identifiable, Equatable {
    var attemptID: String
    var questionID: String
    var stem: String
    var ability: Ability
    var classification: Classification
    var formal: Bool
    var disputed: Bool
    var localDay: String
    var submittedAt: Double
    var id: String { attemptID }
    var statusText: String {
        if disputed { return "异议 · 不计入" }
        if !formal {
            return classification == .notEvaluated ? "练习 · 未评估" : (classification == .retry ? "练习 · 待复练" : "练习 · 已完成")
        }
        return classification.displayName
    }
}

/// 2.0 步骤作答现场。评分与帮助落库都由 V2Session 完成。
struct V2StepSession: Equatable {
    var step: V2PlanStep
    var content: V2Step?
    var start: V2SessionStart
    var selected: Set<Int> = []
    var assembly: [Int] = []
    var text: String = ""
    var playCount: Int = 0
    var audioHeard: Bool = false
    var hintLevel: Int = 0
    var helpKinds: [HelpKind] = []
    var helps: [HelpKind: V2HelpPayload] = [:]
    var checklist: [String] = []
    var checklistMarks: Set<Int> = []
    var submission: V2Submission?
    var message: String?
    var isSubmitting: Bool = false

    var interaction: String {
        if let content { return content.interaction }
        switch start.question.kind {
        case .listeningChoice, .readingChoice: return "choice"
        case .writingPrompt: return "writing"
        case .speakingResponse: return "speaking"
        }
    }

    var requiresSelfAssessment: Bool { content?.requiresSelfAssessment ?? false }

    var audioID: String? { content?.audioID ?? start.question.payload.audioId }
    var requiresAudio: Bool { content?.requiresAudio ?? (start.question.kind == .listeningChoice) }
    var hasListeningEvidence: Bool { !requiresAudio || audioHeard || !V2Session.answerBearing.isDisjoint(with: helpKinds) }
    var hasWritingDraft: Bool {
        let draft = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return !draft.isEmpty && (content?.gate?.requiresLatin != true || draft.contains { $0.isASCII && $0.isLetter })
    }

    var canSubmit: Bool {
        guard submission == nil, !isSubmitting else { return false }
        switch interaction {
        case "choice": return !selected.isEmpty
        case "assembly": return !assembly.isEmpty
        case "writing", "speaking": return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        default: return false
        }
    }

    var assembledText: String {
        guard let chunks = content?.chunks else { return "" }
        return assembly.compactMap { chunks.indices.contains($0) ? chunks[$0] : nil }.joined(separator: " ")
    }
}

extension AppStore {
    // MARK: - 载入与导航

    /// 首次启动后台初始化 2.0 运行期。只在 2.0 导航下安装预览课包，避免改动经典视图的课包注册表。
    func loadV2(force: Bool = false) {
        guard canChangePacks, force || v2 == nil else { return }
        v2Phase = .loading
        let engine = self.engine
        let installPack = navMode == .v2
        Task.detached(priority: .userInitiated) {
            do {
                let services = try V2Loader.load(engine: engine, installPack: installPack)
                await MainActor.run {
                    self.v2 = services
                    self.v2Warnings = services.warnings
                    self.v2Phase = .ready
                    if services.curriculum.lesson(id: self.v2LessonID) == nil {
                        self.v2LessonID = services.curriculum.lesson.lessonID
                        engine.userDB.setPreference("v2_lesson", self.v2LessonID)
                    }
                    if !installPack, self.navMode == .v2, !services.contentStatus.packInstalled {
                        self.loadV2(force: true)
                        return
                    }
                    if let existing = services.planner.activePlan(day: DayClock.dayKey()) {
                        if engine.userDB.preference("v2_budget") == nil { self.v2Budget = existing.minutes }
                        if engine.userDB.preference("v2_quiet") == nil { self.v2Quiet = existing.quiet }
                    }
                    self.refreshV2Today()
                    self.refreshV2Teacher()
                    self.refreshV2Notes()
                    if self.currentPage == .resources { self.refreshResources() }
                }
            } catch {
                await MainActor.run { self.v2Phase = .failed(error.localizedDescription) }
            }
        }
    }

    func refreshV2Content() {
        guard canChangePacks, let refreshed = v2?.refreshedContent(engine: engine) else { return }
        v2 = refreshed
    }

    func setNavMode(_ mode: NavMode) {
        guard navMode != mode else { return }
        if mode == .classic, stagePlanAdapter?.isFoundationMainline == true {
            do {
                try stagePlanAdapter?.switchBackToTextbook()
            } catch {
                alertMessage = "切换到经典模式前需先恢复教材主线，恢复失败已保持现状：\(error.localizedDescription)"
                return
            }
            loadV2Preferences()
            refreshStageState()
            refreshHome()
        }
        navMode = mode
        engine.userDB.setPreference("nav_mode", mode.rawValue)
        if mode == .v2 {
            if v2?.contentStatus.packInstalled != true { loadV2(force: true) }
            goToRoot(.guided(.home))
        } else {
            goToRoot(.today)
        }
    }

    func selectV2Section(_ section: V2Section) {
        let target = section.page
        if pages == [target] {
            handleAppear(target)
            return
        }
        goToRoot(target)
    }

    // MARK: - 今日计划

    func loadV2Preferences() {
        let db = engine.userDB
        let minutes = db.preference("v2_budget").flatMap(Int.init) ?? 60
        let rate = db.preference("v2_rate").flatMap(Float.init) ?? 1
        v2Budget = V2Planner.budgets.contains(minutes) ? minutes : 60
        v2LessonID = db.preference("v2_lesson") ?? "eos2.work.u02.l01"
        v2SuggestedLevel = db.preference("v2_suggested_level")
        v2BrowseLevel = v2SuggestedLevel ?? "A1"
        v2Quiet = db.boolPreference("v2_quiet", default: false)
        v2LargeText = db.boolPreference("v2_large_text", default: false)
        v2Rate = [Float(0.6), 0.8, 1, 1.2].contains(rate) ? rate : 1
        appearance = engine.appearance
        sessionMinutes = engine.selectedSessionMinutes
        cannotSpeak = engine.cannotSpeak
        cannotListen = engine.cannotListen
        refreshV2Teacher()
    }

    func refreshV2Today() {
        if let adapter = stagePlanAdapter, stageProgress?.profile().isFoundationMainline == true {
            if let existing = adapter.activeStagePlan() {
                v2Plan = existing
                v2Budget = existing.minutes
                v2PlanMessage = nil
            } else {
                let minutes = V2Planner.budgets.contains(v2Budget) ? v2Budget : 30
                do {
                    let created = try adapter.activateFoundationMainline(minutes: minutes)
                    v2Plan = created
                    v2Budget = created.minutes
                    v2PlanMessage = nil
                } catch {
                    v2Plan = nil
                    v2PlanMessage = "阶段计划生成失败（未触碰教材计划）：\(error.localizedDescription)"
                }
            }
            refreshStageState()
            return
        }
        guard let v2 else { return }
        if !V2Planner.budgets.contains(v2Budget) { v2Budget = 30 }
        let fallback = v2.curriculum.lesson
        let lesson = v2.curriculum.lesson(id: v2LessonID) ?? fallback
        if lesson.lessonID != v2LessonID {
            v2LessonID = lesson.lessonID
            engine.userDB.setPreference("v2_lesson", lesson.lessonID)
        }
        let day = DayClock.dayKey()
        do {
            v2Plan = try v2.planner.plan(
                day: day, minutes: v2Budget, quiet: v2Quiet,
                cannotSpeak: cannotSpeak, cannotListen: cannotListen, catalog: engine.catalog,
                lessonID: lesson.lessonID
            )
            v2PlanMessage = nil
        } catch {
            v2Plan = v2.planner.activePlan(day: day)
            v2PlanMessage = error.localizedDescription
        }
    }

    var v2CurrentLesson: V2Lesson? {
        guard let v2 else { return nil }
        return v2.curriculum.lesson(id: v2LessonID) ?? v2.curriculum.lesson
    }

    func selectV2Lesson(_ lessonID: String) {
        guard let v2, let lesson = v2.curriculum.lesson(id: lessonID) else { return }
        v2LessonID = lesson.lessonID
        engine.userDB.setPreference("v2_lesson", lesson.lessonID)
        refreshV2Today()
    }

    func setV2Budget(_ minutes: Int) {
        v2Budget = minutes
        engine.userDB.setPreference("v2_budget", String(minutes))
        if stagePlanAdapter?.isFoundationMainline == true {
            do {
                v2Plan = try stagePlanAdapter?.activateFoundationMainline(minutes: minutes)
                v2PlanMessage = nil
            } catch {
                v2PlanMessage = error.localizedDescription
            }
            refreshStageState()
            refreshHome()
            return
        }
        refreshV2Today()
    }

    func toggleV2Quiet() {
        v2Quiet.toggle()
        engine.userDB.setPreference("v2_quiet", v2Quiet ? "1" : "0")
        if stagePlanAdapter?.isFoundationMainline == true {
            _ = try? stagePlanAdapter?.activateFoundationMainline(minutes: v2Budget)
            v2Plan = stagePlanAdapter?.activeStagePlan()
            refreshStageState()
            return
        }
        refreshV2Today()
    }

    func v2Resume() -> V2Resume? {
        guard let v2, let plan = v2Plan else { return nil }
        return v2.session.resume(planID: plan.planID, catalog: engine.catalog)
    }

    func startV2Step(_ step: V2PlanStep) {
        saveV2Draft()
        navigate(to: .v2Step(step.stepID))
    }

    func startV2Practice(_ key: String) {
        navigate(to: .v2Practice(key))
    }

    func openV2Practice(_ key: String) {
        guard let v2 else { return }
        do {
            let step = try v2.planner.practiceStep(key: key)
            v2PracticeKey = key
            try prepareV2Session(step)
        } catch { alertMessage = error.localizedDescription }
    }

    func openV2PlacementStep() {
        guard let index = v2PlacementIndex, let steps = v2?.curriculum.placementSteps, steps.indices.contains(index) else { return }
        openV2Practice(steps[index].stepKey)
    }

    var v2PlacementRecommendation: String? {
        v2?.curriculum.previewStartingLevel(results: v2PlacementResults, hasSeenAnswers: v2PlacementPreviouslySeen)
    }

    func continueV2Placement() {
        guard let index = v2PlacementIndex, let result = v2Step?.submission?.receipt.classification else { return }
        v2PlacementResults.append(result)
        v2PlacementIndex = index + 1
        v2Step = nil
        if let level = v2PlacementRecommendation {
            v2SuggestedLevel = level
            v2BrowseLevel = level
            engine.userDB.setPreference("v2_suggested_level", level)
        } else { openV2PlacementStep() }
    }

    private func prepareV2Session(_ step: V2PlanStep) throws {
        guard let v2 else { return }
        let start = try v2.session.start(step: step, catalog: engine.catalog)
        var session = V2StepSession(step: step, content: step.stepKey.flatMap { v2.curriculum.step($0) }, start: start)
        session.helpKinds = start.helpKinds
        session.checklist = v2.session.checklist(step: step)
        if let draft = start.draft {
            session.selected = Set(draft.selected)
            session.assembly = draft.assembly
            session.text = draft.text
            session.playCount = draft.playCount
            session.audioHeard = draft.audioHeard
            session.hintLevel = draft.hintLevel
        }
        v2Step = session
        clockSource = "lesson"
        clockRefId = step.stepID
        startClockIfNeeded()
    }

    // MARK: - 步骤作答

    func openV2Step(stepID: String) {
        if let stageStep = stagePlanAdapter?.step(stepID: stepID), stageStep.sourceKind.hasPrefix("stage_") {
            openStagePlanStep(stageStep)
            return
        }
        guard let v2 else { return }
        if v2Step?.step.stepID == stepID { return }
        guard let step = v2.planner.step(stepID: stepID) else {
            v2Step = nil
            return
        }
        do {
            try prepareV2Session(step)
        } catch {
            v2Step = nil
            alertMessage = error.localizedDescription
        }
    }

    func updateV2Step(_ mutate: (inout V2StepSession) -> Void) {
        guard var session = v2Step else { return }
        mutate(&session)
        v2Step = session
    }

    func saveV2Draft() {
        guard let v2, let session = v2Step, session.submission == nil else { return }
        let draft = V2Draft(
            selected: Array(session.selected).sorted(), text: session.text,
            playCount: session.playCount, hintLevel: session.hintLevel, subtitleMode: "off", assembly: session.assembly, audioHeard: session.audioHeard
        )
        v2.session.saveDraft(question: session.start.question, sessionKind: session.start.sessionKind, attemptID: session.start.attemptID, draft: draft)
    }

    func v2PlayAudio() {
        guard var session = v2Step, let v2, let audioID = session.audioID, !recorder.isRecording, !cannotListen else { return }
        let token = "v2.\(session.step.stepID)"
        if audio.isPlaying, audio.activeToken == token { return }
        recorder.stopPlayback()
        noteInteraction()
        if session.submission == nil {
            do {
                let kinds: [HelpKind] = (session.playCount > 0 ? [.replay] : []) + (v2Rate != 1 ? [.slow] : [])
                for kind in kinds {
                    _ = try v2.session.help(step: session.step, attemptID: session.start.attemptID, kind: kind, catalog: engine.catalog)
                }
                session.helpKinds = v2.session.learning.helpEvents(attemptId: session.start.attemptID)
            } catch {
                session.message = error.localizedDescription
                v2Step = session
                return
            }
        }
        let attemptID = session.start.attemptID
        if playAudio(mediaId: audioID, rate: v2Rate, token: token, allowsSynthesis: false, onFinish: { [weak self] in
            guard let self, self.v2Step?.start.attemptID == attemptID, self.v2Step?.submission == nil else { return }
            self.updateV2Step { $0.audioHeard = true }
            self.saveV2Draft()
        }) {
            session.playCount += 1
            session.message = nil
            v2Step = session
            saveV2Draft()
        } else {
            session.message = "音频缺失或无法播放，可改用提示练习，或记为设备异常。"
            v2Step = session
        }
    }

    func v2ToggleOption(_ index: Int) {
        guard var session = v2Step, session.submission == nil else { return }
        let options = session.start.question.payload.options ?? []
        guard options.indices.contains(index) else { return }
        let multi = (session.start.question.payload.correctIndices?.count ?? 1) > 1
        noteInteraction()
        if multi {
            if session.selected.contains(index) { session.selected.remove(index) } else { session.selected.insert(index) }
        } else {
            session.selected = [index]
        }
        session.message = nil
        v2Step = session
        saveV2Draft()
    }

    func v2AppendChunk(_ index: Int) {
        guard var session = v2Step, session.submission == nil,
              let chunks = session.content?.chunks, chunks.indices.contains(index),
              !session.assembly.contains(index) else { return }
        noteInteraction()
        session.assembly.append(index)
        session.message = nil
        v2Step = session
        saveV2Draft()
    }

    func v2RemoveChunk(at position: Int) {
        guard var session = v2Step, session.assembly.indices.contains(position) else { return }
        session.assembly.remove(at: position)
        v2Step = session
        saveV2Draft()
    }

    func v2ResetAssembly() {
        guard var session = v2Step else { return }
        session.assembly = []
        v2Step = session
        saveV2Draft()
    }

    func v2SetText(_ text: String) {
        guard var session = v2Step, session.submission == nil else { return }
        noteInteraction()
        session.text = text
        session.message = nil
        v2Step = session
        saveV2Draft()
    }

    func v2ToggleChecklist(_ index: Int) {
        guard var session = v2Step, session.checklist.indices.contains(index) else { return }
        if session.checklistMarks.contains(index) { session.checklistMarks.remove(index) } else { session.checklistMarks.insert(index) }
        v2Step = session
    }

    /// 帮助先落库再展示。写入失败时不返回任何答案内容。
    func v2RequestHelp(_ kind: HelpKind) {
        guard let v2, var session = v2Step, session.submission == nil else { return }
        noteInteraction()
        do {
            let payload = try v2.session.help(step: session.step, attemptID: session.start.attemptID, kind: kind, catalog: engine.catalog)
            session.helps[kind] = payload
            if kind == .hint {
                let hints = payload.hints
                session.hintLevel = min(hints.count, session.hintLevel + 1)
            }
            session.helpKinds = v2.session.learning.helpEvents(attemptId: session.start.attemptID)
            session.message = nil
            v2Step = session
            saveV2Draft()
        } catch {
            session.message = error.localizedDescription
            v2Step = session
        }
    }

    func v2Submit(answer: AttemptAnswer? = nil) {
        guard let v2, var session = v2Step, session.submission == nil, !session.isSubmitting else { return }
        noteInteraction()
        let resolved: AttemptAnswer
        if let answer {
            resolved = answer
        } else {
            switch session.interaction {
            case "choice":
                guard !session.selected.isEmpty else {
                    session.message = "先选一个答案"
                    v2Step = session
                    return
                }
                resolved = .choice(Array(session.selected).sorted())
            case "assembly":
                let text = session.assembledText
                guard !text.isEmpty else {
                    session.message = "先把词块排成一句"
                    v2Step = session
                    return
                }
                resolved = .text(text)
            default:
                let text = session.text.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else {
                    session.message = "先写下你的回答"
                    v2Step = session
                    return
                }
                if let gate = session.content?.gate, gate.requiresLatin, !text.contains(where: { $0.isASCII && $0.isLetter }) {
                    session.message = "这一步要求用英文作答"
                    v2Step = session
                    return
                }
                resolved = .text(text)
            }
        }
        session.isSubmitting = true
        v2Step = session
        do {
            let submission = try v2.session.submit(
                step: session.step, attemptID: session.start.attemptID, answer: resolved,
                audioHeard: session.audioHeard, catalog: engine.catalog
            )
            session.isSubmitting = false
            session.submission = submission
            session.message = submission.conflict ? "这道题已提交过不同答案，下面显示已有结果。" : nil
            v2Step = session
            if v2RecordingURL != nil || v2MicrophoneRequest != nil { v2DiscardRecording() }
            stopAudio()
            flushClock()
            refreshV2Today()
            refreshHome()
        } catch {
            session.isSubmitting = false
            session.message = error.localizedDescription
            v2Step = session
        }
    }

    func v2SelfAssess(_ good: Bool) {
        guard let session = v2Step, session.requiresSelfAssessment, !recorder.isRecording else { return }
        if session.interaction == "writing", !session.hasWritingDraft {
            updateV2Step { $0.message = "先写下你的英文回答，再进行自评。" }
            return
        }
        if session.interaction == "speaking", cannotSpeak || v2Quiet {
            updateV2Step { $0.message = "现在不便开口，可以改做书面练习。" }
            return
        }
        v2Submit(answer: .selfAssess(good))
    }

    func v2Skip() {
        v2Submit(answer: .skipped)
    }

    func v2DeviceFailure() {
        v2Submit(answer: .deviceFailure)
    }

    func v2DeferStep() {
        guard let v2, let session = v2Step else { return }
        v2.session.deferStep(stepID: session.step.stepID)
        leaveV2Step()
    }

    func v2MarkMissing() {
        guard let v2, let session = v2Step else { return }
        v2.session.markMissing(stepID: session.step.stepID)
        leaveV2Step()
    }

    func v2SetRate(_ rate: Float) {
        if rate != 1, let v2, let session = v2Step, session.submission == nil, audio.isPlaying, audio.activeToken == "v2.\(session.step.stepID)" {
            do {
                _ = try v2.session.help(step: session.step, attemptID: session.start.attemptID, kind: .slow, catalog: engine.catalog)
                updateV2Step { $0.helpKinds = v2.session.learning.helpEvents(attemptId: session.start.attemptID) }
            } catch {
                updateV2Step { $0.message = error.localizedDescription }
                return
            }
        }
        v2Rate = rate
        engine.userDB.setPreference("v2_rate", String(rate))
        audioPlayer.setRate(rate)
    }

    func v2SetAppearance(_ value: String) {
        appearance = value
        engine.userDB.setPreference("appearance", value)
    }

    func v2ToggleLargeText() {
        v2LargeText.toggle()
        engine.userDB.setPreference("v2_large_text", v2LargeText ? "1" : "0")
    }

    func v2ToggleRecording() {
        if recorder.isRecording { _ = recorder.stop(); return }
        guard v2MicrophoneRequest == nil, !cannotSpeak, !v2Quiet, let session = v2Step, session.submission == nil else { return }
        let request = UUID()
        v2MicrophoneRequest = request
        Task { @MainActor in
            var granted = RecordingService.microphoneAuthorization == .authorized
            if RecordingService.microphoneAuthorization == .notDetermined { granted = await RecordingService.requestMicrophoneAccess() }
            guard self.v2MicrophoneRequest == request else { return }
            self.v2MicrophoneRequest = nil
            guard self.v2Step?.start.attemptID == session.start.attemptID, self.v2Step?.submission == nil else { return }
            guard granted else { self.updateV2Step { $0.message = "未获得麦克风权限。可以自行跟读、自评或改写。" }; return }
            self.noteInteraction()
            self.stopAudio()
            self.v2DiscardRecording()
            do {
                self.v2RecordingURL = try self.recorder.start(in: self.engine.packs.stagingDirectory.appendingPathComponent("recording-tmp"), maximumDuration: 30)
                self.updateV2Step { $0.message = nil }
            } catch { self.updateV2Step { $0.message = "\(error.localizedDescription)。可以自评或改写。" } }
        }
    }

    func v2PlayRecording() {
        guard let url = v2RecordingURL else { return }
        stopAudio()
        if recorder.isPlayingBack { recorder.stopPlayback() }
        else { do { try recorder.play(url: url) } catch { alertMessage = error.localizedDescription } }
    }

    func v2DiscardRecording() {
        v2MicrophoneRequest = nil
        recorder.discard()
        v2RecordingURL = nil
    }

    func leaveV2Step() {
        v2DiscardRecording()
        v2Focus = false
        saveV2Draft()
        stopAudio()
        flushClock()
        v2Step = nil
        refreshV2Today()
    }

    // MARK: - 场景实战

    func refreshV2Scenes() {
        v2SceneID = nil
        v2SceneProgress = nil
        v2SceneOutcome = nil
        v2SceneMessage = nil
    }

    func openV2Scene(_ id: String) {
        guard let v2, v2.curriculum.scene(id) != nil else {
            v2SceneID = nil
            v2SceneProgress = nil
            return
        }
        v2SceneID = id
        v2SceneOutcome = nil
        v2SceneMessage = nil
        do {
            v2SceneProgress = try v2.scenes.start(sceneID: id)
        } catch {
            v2SceneProgress = nil
            v2SceneMessage = error.localizedDescription
        }
    }

    func v2SceneProgress(for id: String) -> V2SceneProgress? {
        v2?.scenes.progress(sceneID: id)
    }

    func v2AnswerScene(_ option: Int) {
        guard let v2, let id = v2SceneID, let progress = v2SceneProgress else { return }
        do {
            v2SceneOutcome = try v2.scenes.answer(sceneID: id, round: progress.roundIndex, choice: option)
            v2SceneProgress = v2.scenes.progress(sceneID: id)
        } catch {
            v2SceneMessage = error.localizedDescription
        }
    }

    func v2NextSceneRound() {
        v2SceneOutcome = nil
    }

    func v2RestartScene() {
        guard let v2, let id = v2SceneID else { return }
        v2.scenes.clear(sceneID: id)
        openV2Scene(id)
    }

    // MARK: - AI 教师

    func refreshV2Teacher() {
        guard let v2 else { return }
        v2TeacherAIEnabled = v2.teacher.aiEnabled
        v2TeacherSendsText = v2.teacher.sendsLearnerText
    }

    func setV2TeacherAI(_ enabled: Bool) {
        v2?.teacher.setAIEnabled(enabled)
        refreshV2Teacher()
    }

    func setV2TeacherSendsText(_ enabled: Bool) {
        v2?.teacher.setSendsLearnerText(enabled)
        refreshV2Teacher()
    }

    func clearV2TeacherHistory() {
        v2TeacherGeneration += 1
        v2TeacherMessages = []
        v2TeacherQuestion = ""
    }

    // MARK: - 学习中心

    func refreshV2Center() {
        refreshV2Notes()
        guard let v2 else { return }
        v2ObjectiveProgress = v2.progress.objectiveProgress()
        v2LinkedAttempts = v2.progress.linkedAttemptCount()
        v2Exposures = v2.progress.answerExposures().map {
            V2ExposureRow(family: $0.family, variantGroup: $0.variantGroup, firstAt: $0.firstAt, origin: $0.origin)
        }
        refreshFavoritesAndLookups()
        vocabularyNotes = engine.vocabulary.noteRows()
        refreshReport()
        refreshReviewQueue()
    }

    func v2History(limit: Int = 60) -> [V2HistoryRow] {
        engine.learning.allRecords(limit: limit).compactMap(v2HistoryRow)
    }

    func v2HistoryRow(_ record: AttemptRecord) -> V2HistoryRow? {
        guard let submittedAt = record.submittedAt else { return nil }
        return V2HistoryRow(
            attemptID: record.attemptId, questionID: record.questionId,
            stem: engine.catalog.question(id: record.questionId)?.stem ?? record.questionId,
            ability: record.ability, classification: record.effectiveClassification,
            formal: record.formal, disputed: record.disputed, localDay: record.localDay, submittedAt: submittedAt
        )
    }

    func v2Mistakes(limit: Int = 60) -> [V2HistoryRow] {
        engine.learning.allRecords(limit: limit, mistakesOnly: true).compactMap(v2HistoryRow)
    }

    func v2ReviewQueue() -> [ReviewQueueItem] { reviewItems }
}
