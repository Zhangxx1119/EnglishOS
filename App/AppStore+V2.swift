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
    var classification: Classification?
    var formal: Bool
    var submittedAt: Double
    var id: String { attemptID }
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
        if case .loading = v2Phase { return }
        if !force, v2 != nil { return }
        v2Phase = .loading
        let engine = self.engine
        let installPack = navMode == .v2
        Task.detached(priority: .userInitiated) {
            do {
                let services = try V2Loader.load(engine: engine, installPack: installPack)
                await MainActor.run {
                    self.v2 = services
                    self.v2Issues = services.issues
                    self.v2Warnings = services.warnings
                    self.v2Phase = .ready
                    if let existing = services.planner.activePlan(day: DayClock.dayKey()) {
                        if engine.userDB.preference("v2_budget") == nil { self.v2Budget = existing.minutes }
                        if engine.userDB.preference("v2_quiet") == nil { self.v2Quiet = existing.quiet }
                    }
                    self.refreshV2Today()
                    self.refreshV2Teacher()
                }
            } catch {
                await MainActor.run { self.v2Phase = .failed(error.localizedDescription) }
            }
        }
    }

    func setNavMode(_ mode: NavMode) {
        guard navMode != mode else { return }
        navMode = mode
        engine.userDB.setPreference("nav_mode", mode.rawValue)
        if mode == .v2 {
            if v2 == nil || v2?.packInstalled == false { loadV2(force: true) }
            goToRoot(.v2Today)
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

    func refreshV2Today() {
        guard let v2 else { return }
        if !V2Planner.budgets.contains(v2Budget) { v2Budget = 30 }
        let day = DayClock.dayKey()
        do {
            v2Plan = try v2.planner.plan(
                day: day, minutes: v2Budget, quiet: v2Quiet,
                cannotSpeak: cannotSpeak, cannotListen: cannotListen, catalog: engine.catalog
            )
            v2PlanMessage = nil
        } catch {
            v2Plan = v2.planner.activePlan(day: day)
            v2PlanMessage = error.localizedDescription
        }
    }

    func setV2Budget(_ minutes: Int) {
        v2Budget = minutes
        engine.userDB.setPreference("v2_budget", String(minutes))
        refreshV2Today()
    }

    func toggleV2Quiet() {
        v2Quiet.toggle()
        engine.userDB.setPreference("v2_quiet", v2Quiet ? "1" : "0")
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

    func continueV2Placement() {
        if let result = v2Step?.submission?.receipt.classification { v2PlacementResults.append(result) }
        v2PlacementIndex = (v2PlacementIndex ?? 0) + 1
        v2Step = nil
        if v2PlacementResults.count == v2?.curriculum.placementSteps.count, !v2PlacementPreviouslySeen {
            let levels = ["L0", "A1", "A2", "B1"]
            let level = levels[v2PlacementResults.firstIndex { $0 != .independent } ?? 3]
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
        guard var session = v2Step, let audioID = session.audioID, !recorder.isRecording else { return }
        recorder.stopPlayback()
        noteInteraction()
        if session.playCount >= 1, let v2 {
            // 重播记为帮助：重复听同一段不算独立完成。
            _ = try? v2.session.help(step: session.step, attemptID: session.start.attemptID, kind: .replay, catalog: engine.catalog)
            session.helpKinds = v2.session.learning.helpEvents(attemptId: session.start.attemptID)
        }
        if v2Rate != 1, let v2 {
            _ = try? v2.session.help(step: session.step, attemptID: session.start.attemptID, kind: .slow, catalog: engine.catalog)
            session.helpKinds = v2.session.learning.helpEvents(attemptId: session.start.attemptID)
        }
        let attemptID = session.start.attemptID
        if playAudio(mediaId: audioID, rate: v2Rate, token: "v2.\(session.step.stepID)", onFinish: { [weak self] in
            guard let self, self.v2Step?.start.attemptID == attemptID else { return }
            self.updateV2Step { $0.audioHeard = true }
            self.saveV2Draft()
        }) {
            session.playCount += 1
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
        v2Rate = rate
        engine.userDB.setPreference("v2_rate", String(rate))
        audioPlayer.setRate(rate)
        if rate != 1, let v2, let session = v2Step, session.submission == nil {
            _ = try? v2.session.help(step: session.step, attemptID: session.start.attemptID, kind: .slow, catalog: engine.catalog)
            updateV2Step { $0.helpKinds = v2.session.learning.helpEvents(attemptId: session.start.attemptID) }
        }
    }

    func v2ToggleLargeText() {
        v2LargeText.toggle()
        engine.userDB.setPreference("v2_large_text", v2LargeText ? "1" : "0")
    }

    func v2ToggleRecording() {
        if recorder.isRecording { _ = recorder.stop(); return }
        guard let attemptID = v2Step?.start.attemptID else { return }
        Task { @MainActor in
            var granted = RecordingService.microphoneAuthorization == .authorized
            if RecordingService.microphoneAuthorization == .notDetermined { granted = await RecordingService.requestMicrophoneAccess() }
            guard self.v2Step?.start.attemptID == attemptID else { return }
            guard granted else { self.updateV2Step { $0.message = "未获得麦克风权限。可以自行跟读，也可以改写一句话。" }; return }
            self.stopAudio()
            self.recorder.discard()
            do {
                self.v2RecordingURL = try self.recorder.start(in: self.engine.packs.stagingDirectory.appendingPathComponent("recording-tmp"))
            } catch { self.updateV2Step { $0.message = error.localizedDescription } }
        }
    }

    func v2PlayRecording() {
        guard let url = v2RecordingURL else { return }
        stopAudio()
        if recorder.isPlayingBack { recorder.stopPlayback() }
        else { do { try recorder.play(url: url) } catch { alertMessage = error.localizedDescription } }
    }

    func v2DiscardRecording() {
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

    func askV2Teacher(stepKey: String? = nil, questionID: String? = nil) {
        guard let v2 else { return }
        let question = v2TeacherQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty else { return }
        v2TeacherBusy = true
        let learnerText = v2TeacherSendsText ? question : nil
        let request = V2TeacherRequest(question: question, stepKey: stepKey, questionID: questionID, learnerText: learnerText)
        Task { @MainActor in
            let reply = await v2.teacher.explain(request)
            self.v2TeacherReply = reply
            self.v2TeacherMessages.append(V2TeacherMessage(question: question, reply: reply))
            if self.v2TeacherMessages.count > 5 { self.v2TeacherMessages.removeFirst() }
            self.v2TeacherQuestion = ""
            self.v2TeacherBusy = false
        }
    }

    // MARK: - 学习中心

    func refreshV2Center() {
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
        engine.learning.allRecords(limit: limit).compactMap { record in
            guard let submittedAt = record.submittedAt else { return nil }
            let stem = engine.catalog.question(id: record.questionId)?.stem ?? record.questionId
            return V2HistoryRow(
                attemptID: record.attemptId, questionID: record.questionId, stem: stem,
                ability: record.ability, classification: record.classification,
                formal: record.formal, submittedAt: submittedAt
            )
        }
    }

    func v2Mistakes(limit: Int = 60) -> [V2HistoryRow] {
        v2History(limit: 200).filter { $0.classification == .retry }.prefix(limit).map { $0 }
    }

    func v2ReviewQueue() -> [ReviewQueueItem] {
        engine.learning.reviewQueue(catalog: engine.catalog)
    }
}
