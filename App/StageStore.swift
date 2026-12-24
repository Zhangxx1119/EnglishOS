import Foundation
import SwiftUI
import EnglishOSCore

@MainActor
extension AppStore {
    func refreshStageState() {
        stageProfile = stageProgress?.profile()
        stageSummary = stageProgress?.overviewSummary()
        stageTick &+= 1
    }

    func resolveStageItem(itemID: String) -> StageItem? {
        if let item = stageCatalog?.item(id: itemID) { return item }
        if itemID.hasPrefix("starter.recall.") {
            let wordID = String(itemID.dropFirst("starter.recall.".count))
            if let st = stageCatalog?.allStarterItems.first(where: { $0.wordId == wordID }) {
                return stageProgress?.starterRecallItem(for: st)
            }
        }
        if itemID.hasPrefix("teach.") {
            let secID = String(itemID.dropFirst("teach.".count))
            if let sec = stageCatalog?.section(id: secID) {
                return StageProgressService.teachingItem(for: sec)
            }
        }
        return nil
    }

    // MARK: - 浏览与关卡位置（浏览不改当前关与今日计划）

    func browseStageGate(_ gateID: String) {
        do {
            try stageProgress?.browse(gateID: gateID)
            refreshStageState()
            navigate(to: .stageGate(gateID))
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    func openStageGate(_ gateID: String) {
        navigate(to: .stageGate(gateID))
    }

    func clearStageBrowse() {
        try? stageProgress?.clearBrowse()
        refreshStageState()
    }

    func setStageCurrentGate(_ gateID: String) {
        do {
            try stageProgress?.setCurrentGate(gateID: gateID)
            if stagePlanAdapter?.isFoundationMainline == true {
                _ = try? stagePlanAdapter?.activateFoundationMainline(minutes: nil)
            }
            refreshStageState()
            refreshV2Today()
            showToast("已切换到「\(stageCatalog?.gate(id: gateID)?.title ?? "目标关")」，之前的学习进度都会保留")
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    func startStageHere(_ gateID: String) {
        do {
            let beforeSkipped = stageProgress?.skippedGateIDs() ?? []
            try stageProgress?.startHere(gateID: gateID, reason: "用户在关卡详情选择「从这里开始」")
            if stagePlanAdapter?.isFoundationMainline == true {
                _ = try? stagePlanAdapter?.activateFoundationMainline(minutes: nil)
            }
            let afterSkipped = stageProgress?.skippedGateIDs() ?? beforeSkipped
            let newlySkipped = afterSkipped.subtracting(beforeSkipped).count
            refreshStageState()
            refreshV2Today()
            let title = stageCatalog?.gate(id: gateID)?.title ?? "该关"
            if newlySkipped > 0 {
                showToast("已从「\(title)」开始学习；前面 \(newlySkipped) 个未学关卡标为略过（不计为已学会，可撤销）")
            } else {
                showToast("已从「\(title)」开始学习")
            }
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    @discardableResult
    func skipStageGate(_ gateID: String, reason: String) -> Bool {
        let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            showToast("请填写略过原因")
            return false
        }
        do {
            try stageProgress?.skipGate(gateID: gateID, reason: trimmed)
            refreshStageState()
            refreshV2Today()
            showToast("「\(stageCatalog?.gate(id: gateID)?.title ?? "该关")」已略过，不计为已学会；之后随时可以恢复")
            return true
        } catch {
            alertMessage = error.localizedDescription
            return false
        }
    }

    func unskipStageGate(_ gateID: String) {
        do {
            try stageProgress?.unskipGate(gateID: gateID)
            refreshStageState()
            refreshV2Today()
            showToast("已撤销「\(stageCatalog?.gate(id: gateID)?.title ?? "该关")」的略过标记")
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    // MARK: - 打开小节与题目

    private func installPlayer(_ player: StagePlayerController, destination: AppPage) {
        if stagePlayer !== player {
            stagePlayer?.prepareForLeave()
        }
        player.store = self
        stagePlayer = player
        refreshStageState()
        if currentPage != destination {
            navigate(to: destination)
        }
        player.resume()
    }

    func openStageSection(sectionID: String, planStepID: String? = nil) {
        guard let catalog = stageCatalog, catalog.section(id: sectionID) != nil, stageProgress != nil else {
            showToast("未找到阶段小节 \(sectionID)")
            return
        }
        if let planStepID, let step = stagePlanAdapter?.step(stepID: planStepID) {
            openStagePlanStep(step)
            return
        }
        // 小节默认先讲后练：一律先进入讲义页；已学完的讲义页提供「直接开始练习」速览入口。
        openStageTeaching(sectionID: sectionID, planStepID: nil)
    }

    /// 小节内自由练习：若该题正是今日阶段计划未完成的 practice 步骤，则复用计划尝试（共享 attemptID）；否则走普通 practice 上下文。
    @discardableResult
    func openFreePracticeItem(_ item: StageItem, fallbackSectionID: String? = nil, navigate shouldNavigate: Bool = true) -> StagePlayerController? {
        guard let adapter = stagePlanAdapter, let progress = stageProgress else { return nil }
        if let plan = adapter.activeStagePlan(),
           let planStep = plan.queue.first(where: { $0.sourceKind == "stage_practice" && $0.sourceID == item.id && $0.status != "done" }) {
            if shouldNavigate {
                openStagePlanStep(planStep)
            } else {
                do {
                    let started = try adapter.startOrResumePlanStep(planStep)
                    let player = StagePlayerController(store: self, item: item, attemptID: started.attemptID, context: .plan, contextRef: item.sectionId, stepID: planStep.stepID)
                    stagePlayer = player
                    return player
                } catch {
                    alertMessage = error.localizedDescription
                    return nil
                }
            }
            return stagePlayer
        }
        do {
            let started = try progress.startOrResumeAttempt(item: item, context: .practice, contextRef: item.sectionId.isEmpty ? (fallbackSectionID ?? "") : item.sectionId, resumeExisting: true)
            let player = StagePlayerController(store: self, item: item, attemptID: started.attemptID, context: .practice, contextRef: started.contextRef)
            if shouldNavigate {
                installPlayer(player, destination: .stageSection(fallbackSectionID ?? item.sectionId))
            } else {
                stagePlayer?.pause()
                stagePlayer = player
            }
            return player
        } catch {
            alertMessage = error.localizedDescription
            return nil
        }
    }

    func openStageItemPractice(_ item: StageItem) {
        _ = openFreePracticeItem(item, fallbackSectionID: item.sectionId, navigate: true)
    }

    /// 学习中心「阶段小节复习」任务入口：以复习上下文打开该小节练习（正式复习回执才计入掌握度与复习重算）。
    func openStageReviewSection(sectionID: String) {
        guard let sec = stageCatalog?.section(id: sectionID), let progress = stageProgress else {
            showToast("未找到阶段小节 \(sectionID)")
            return
        }
        stagePlayer?.prepareForLeave()
        let pool = sec.practice + sec.transfer
        let item = pool.first(where: { $0.isApprovedForFormalCheck }) ?? sec.practice.first ?? sec.transfer.first
        guard let item else {
            openStageGate(sec.gateId)
            showToast("该小节暂无可练题目")
            return
        }
        do {
            let started = try progress.startOrResumeAttempt(item: item, context: .review, contextRef: sec.id, resumeExisting: true)
            let player = StagePlayerController(store: self, item: item, attemptID: started.attemptID, context: .review, contextRef: sec.id)
            installPlayer(player, destination: .stageSection(sec.id))
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    func openStageTeaching(sectionID: String, planStepID: String? = nil) {
        guard let sec = stageCatalog?.section(id: sectionID), let progress = stageProgress else {
            showToast("未找到阶段小节 \(sectionID)")
            return
        }
        stagePlayer?.prepareForLeave()
        stagePendingPlanStepID = planStepID
        // 仅讲解计划步骤（stage_teaching）可把 stepID 挂到讲解尝试；stage_practice 步骤由 stagePendingPlanStepID 在讲完后接续。
        let teachingStepID: String? = planStepID.flatMap { sid in
            guard let s = stagePlanAdapter?.step(stepID: sid), s.sourceKind == "stage_teaching" else { return nil }
            return s.stepID
        }
        do {
            let started = try progress.startOrResumeAttempt(
                item: StageProgressService.teachingItem(for: sec),
                context: .teaching, contextRef: sec.id, stepID: teachingStepID, resumeExisting: true
            )
            let player = StagePlayerController(
                store: self, item: startedItem(started: started, sec: sec),
                attemptID: started.attemptID, context: .teaching, contextRef: sec.id, stepID: teachingStepID
            )
            installPlayer(player, destination: .stageSection(sectionID))
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    private func startedItem(started: StartedStageAttempt, sec: StageSection) -> StageItem {
        resolveStageItem(itemID: started.itemID) ?? StageProgressService.teachingItem(for: sec)
    }

    func openStagePlanStep(_ step: V2PlanStep) {
        guard let adapter = stagePlanAdapter, let sec = adapter.sectionForStep(step) else {
            showToast("无法打开该阶段步骤对应的课程内容")
            return
        }
        // 先讲后练：计划中的练习步骤若对应小节尚未完成讲解，先打开讲解（不消耗练习步骤），讲完无缝接续原计划步骤。
        if step.sourceKind == "stage_practice",
           stageProgress?.sectionProgress(sectionID: sec.id)?.teachingCompleted != true {
            openStageTeaching(sectionID: sec.id, planStepID: step.stepID)
            return
        }
        stagePlayer?.prepareForLeave()
        stagePendingPlanStepID = step.stepID
        do {
            let started = try adapter.startOrResumePlanStep(step)
            guard let item = resolveStageItem(itemID: started.itemID) else {
                alertMessage = "未找到步骤对应的题目 \(started.itemID)"
                return
            }
            let ctx = StageContext(rawValue: started.context) ?? .plan
            let player = StagePlayerController(
                store: self, item: item, attemptID: started.attemptID,
                context: ctx, contextRef: started.contextRef, stepID: step.stepID
            )
            installPlayer(player, destination: .stageSection(sec.id))
        } catch {
            alertMessage = error.localizedDescription
        }
    }

    /// SL01 / 今日主线卡的唯一「继续」主按钮：优先接续今日阶段计划下一未完成步骤，否则打开当前小节。
    func continueStageMainline() {
        if let adapter = stagePlanAdapter, adapter.isFoundationMainline {
            if let plan = adapter.activeStagePlan(), let next = plan.nextStep() {
                openStagePlanStep(next)
                return
            }
        }
        let profile = stageProgress?.profile()
        let summary = stageProgress?.overviewSummary()
        let secID = profile?.currentSectionID.flatMap { $0.isEmpty ? nil : $0 }
            ?? (summary?.currentSectionID.isEmpty == false ? summary?.currentSectionID : nil)
            ?? profile.flatMap { stageCatalog?.firstSection(gateID: $0.currentGateID)?.id }
        if let secID, !secID.isEmpty {
            openStageSection(sectionID: secID)
        } else if let gateID = profile?.currentGateID {
            navigate(to: .stageGate(gateID))
        }
    }

    // MARK: - 5 分钟快练（新尝试号、完成即停、不标计划完成）

    func startStageQuickPractice(gateID: String) {
        guard let adapter = stagePlanAdapter else { return }
        let resolvedGate = stageCatalog?.gate(id: gateID)?.id ?? stageProgress?.profile().currentGateID ?? "G01"
        stagePlayer?.prepareForLeave()
        let batch = adapter.quickPracticeBatch(gateID: resolvedGate, minutes: 5, count: 4)
        stageQuickBatch = batch
        if currentPage != .stageQuick {
            navigate(to: .stageQuick)
        }
    }

    // MARK: - 主线切换（预览 -> 确认 -> 单写事务；切回恢复原教材计划）

    func previewStageSwitch() {
        guard let adapter = stagePlanAdapter else { return }
        stagePlayer?.prepareForLeave()
        if recorder.isRecording, stageRecordingURL != nil {
            _ = recorder.stop()
            stageRecordingURL = nil
        }
        stageSwitchPreview = adapter.previewSwitchToFoundation()
        showStageSwitchPreview = true
    }

    func confirmStageSwitch() {
        guard let adapter = stagePlanAdapter else { return }
        do {
            let plan = try adapter.activateFoundationMainline(minutes: nil)
            showStageSwitchPreview = false
            stageSwitchPreview = nil
            if navMode != .v2 { navMode = .v2 }
            loadV2Preferences()
            refreshV2Today()
            refreshHome()
            refreshStageState()
            let deferred = stageDeferredReviewCounts()
            showToast("已切换为阶段主线（今日 \(plan.queue.count) 个步骤）；旧听 \(deferred.listening) 项、旧说 \(deferred.speaking) 项复习暂缓插入，到期日不变，切回教材即恢复")
        } catch {
            showStageSwitchPreview = false
            alertMessage = "切换失败，已整体回滚，原教材计划保持不变：\(error.localizedDescription)"
        }
    }

    func confirmStageSwitchBack() {
        guard let adapter = stagePlanAdapter else { return }
        stagePlayer?.pause()
        if recorder.isRecording, stageRecordingURL != nil {
            _ = recorder.stop()
            stageRecordingURL = nil
        }
        do {
            try adapter.switchBackToTextbook()
            showStageSwitchBackConfirm = false
            loadV2Preferences()
            refreshV2Today()
            refreshHome()
            refreshStageState()
            showToast("已切回教材主线，原课次、时长预算、静默设置与历史草稿已恢复")
        } catch {
            showStageSwitchBackConfirm = false
            alertMessage = "切回失败，当前计划保持原状：\(error.localizedDescription)"
        }
    }

    func stageDeferredReviewCounts() -> (listening: Int, speaking: Int) {
        guard let preview = stagePlanAdapter?.previewSwitchToFoundation() else { return (0, 0) }
        return (preview.deferredListeningReviewCount, preview.deferredSpeakingReviewCount)
    }

    // MARK: - 检查发起

    func startStageCheck(scope: StageCheckScope, mode: StageCheckMode, scopeID: String, isSkipLevel: Bool = false) -> StageCheckSessionInfo? {
        guard let checks = stageChecks else {
            alertMessage = "检查服务未就绪"
            return nil
        }
        stagePlayer?.prepareForLeave()
        do {
            let session = try checks.start(scope: scope, mode: mode, scopeID: scopeID, isSkipLevel: isSkipLevel)
            refreshStageState()
            navigate(to: .stageCheck(session.sessionID))
            return session
        } catch {
            alertMessage = error.localizedDescription
            return nil
        }
    }

    func openStageCheck(sessionID: String) {
        stagePlayer?.prepareForLeave()
        navigate(to: .stageCheck(sessionID))
    }
}
