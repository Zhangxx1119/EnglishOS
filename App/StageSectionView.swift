import SwiftUI
import EnglishOSCore

/// SL03 微课 + SL04 练习 + 小节 SL06 小结卡。讲解与练习两个尝试槽分开保留，切页签/查词/写笔记都不丢输入。
struct StageSectionView: View {
    @EnvironmentObject var store: AppStore
    let sectionID: String

    private enum Tab { case teaching, practice }

    @State private var tab: Tab = .teaching
    @State private var teachingPlayer: StagePlayerController?
    @State private var practicePlayer: StagePlayerController?
    @State private var lastSyncedAttemptID: String?
    @State private var didBootstrap = false
    @State private var showSectionSummary = false
    @State private var statusNote: String?

    private var section: StageSection? { store.stageCatalog?.section(id: sectionID) }
    private var activePlayer: StagePlayerController? { tab == .teaching ? teachingPlayer : practicePlayer }

    var body: some View {
        StageScaffold {
            if let section {
                StageHeaderView(
                    eyebrow: "\(store.stageCatalog?.gate(id: section.gateId)?.title ?? "阶段学习") · \(section.isRequired ? "必修" : "选修")",
                    title: "",
                    subtitle: section.objective.isEmpty ? nil : "学习目标：\(section.objective)",
                    badge: section.topic.isEmpty ? nil : section.topic,
                    showsTitle: false
                )

                HStack(spacing: 10) {
                    Button("返回关卡", systemImage: "chevron.left") { leaveAndRun { store.openStageGate(section.gateId) } }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.section.backToGate")
                    Spacer(minLength: 8)
                    siblingNavigation(section)
                }

                Picker("学习步骤", selection: Binding(get: { tab }, set: { switchTab($0) })) {
                    Text("1 讲解").tag(Tab.teaching)
                    Text("2 练习").tag(Tab.practice)
                }
                .pickerStyle(.segmented)
                .tint(Theme.accent)
                .accessibilityIdentifier("stage.section.tabPicker")

                if let note = statusNote {
                    Text(note).font(Theme.smallFont).foregroundStyle(Theme.accent)
                        .fixedSize(horizontal: false, vertical: true)
                }

                switch tab {
                case .teaching:
                    if let tp = teachingPlayer {
                        StageTeachingSurface(
                            player: tp, section: section,
                            teachingAlreadyCompleted: store.stageProgress?.sectionProgress(sectionID: section.id)?.teachingCompleted == true,
                            onComplete: {
                                tp.submitAnswer(audioAvailable: true)
                                store.refreshStageState()
                                if tp.submitResult != nil {
                                    openPracticeNext(preferNextAfterTeaching: true)
                                }
                            },
                            onGoPractice: { openPracticeNext(preferNextAfterTeaching: true) },
                            onNextPlanStep: nextPlanStepAction(for: tp)
                        )
                        .id(tp.attemptID)
                    } else {
                        loadingOrStartCard(title: "讲解尚未载入") { startTeaching() }
                    }

                case .practice:
                    if let pp = practicePlayer {
                        StagePracticeSurface(
                            player: pp, section: section,
                            nextTitle: practiceNextTitle(pp),
                            onNext: practiceNextAction(pp),
                            onRetryNew: retryAction(for: pp),
                            onReplacePlayer: { fresh in
                                practicePlayer = fresh
                                tab = .practice
                                syncStorePlayer()
                            }
                        )
                        .id(pp.attemptID)
                    } else {
                        loadingOrStartCard(title: "练习尚未载入") { openPracticeNext() }
                    }

                    practiceIndexBar(section)

                    if showSectionSummary || sectionAllRequiredDone(section) {
                        StageSectionCompletionCard(section: section, onGoNextSection: goNextSection, onGoCheck: { store.openStageGate(section.gateId) })
                    }
                }

                noteCard(section)
                StageSectionHistoryPanel(sectionID: section.id, onOpenAttempt: openHistoryAttempt)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text("未找到该小节内容").font(Theme.sectionFont)
                    Button("回到阶段学习") { store.goToRoot(.stageLearning) }.buttonStyle(PrimaryButtonStyle())
                }
                .cardStyle()
            }
        }
        .onAppear {
            store.refreshStageState()
            store.refreshV2Notes()
            if !didBootstrap {
                didBootstrap = true
                bootstrap()
            } else if let ap = activePlayer, store.stagePlayer !== ap, store.stagePlayer == nil {
                store.stagePlayer = ap
                ap.resume()
            }
        }
        .onChange(of: sectionID) { _, _ in
            resetPlayersForSectionChange()
            bootstrap()
        }
        .onChange(of: store.stagePlayer?.attemptID) { _, _ in
            guard let sp = store.stagePlayer, sp.attemptID != lastSyncedAttemptID else { return }
            guard sp.contextRef == sectionID || sp.item.sectionId == sectionID else { return }
            adoptExternalPlayer(sp)
        }
        .onDisappear {
            teachingPlayer?.pause()
            practicePlayer?.pause()
        }
    }

    // MARK: - 顶部导航与小工具

    private func siblingNavigation(_ section: StageSection) -> some View {
        let siblings = store.followingGuidedPath
            ? store.guidedRoutes.joined().compactMap { store.stageCatalog?.section(id: $0) }
            : (store.stageCatalog?.sections(gateID: section.gateId, requiredOnly: false) ?? [])
        let idx = siblings.firstIndex(where: { $0.id == section.id })
        return HStack(spacing: 10) {
            if let idx, idx > 0 {
                Button("上一小节") { leaveAndRun { store.openStageSection(sectionID: siblings[idx - 1].id) } }
                    .buttonStyle(LinkButtonStyle())
            }
            if let idx, idx + 1 < siblings.count {
                Button("下一小节") { leaveAndRun { store.openStageSection(sectionID: siblings[idx + 1].id) } }
                    .buttonStyle(LinkButtonStyle())
                    .accessibilityIdentifier("stage.section.nextSectionLink")
            }
        }
    }

    private func loadingOrStartCard(title: String, action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(Theme.sectionFont)
            Button("开始载入") { action() }.buttonStyle(PrimaryButtonStyle())
        }
        .cardStyle()
    }

    private func leaveAndRun(_ work: () -> Void) {
        teachingPlayer?.prepareForLeave()
        practicePlayer?.prepareForLeave()
        teachingPlayer = nil
        practicePlayer = nil
        store.stagePlayer = nil
        work()
    }

    private func resetPlayersForSectionChange() {
        teachingPlayer?.prepareForLeave()
        practicePlayer?.prepareForLeave()
        teachingPlayer = nil
        practicePlayer = nil
        store.stagePlayer = nil
        showSectionSummary = false
        statusNote = nil
        lastSyncedAttemptID = nil
    }

    private func bootstrap() {
        guard let section else { return }
        if let existing = store.stagePlayer, store.currentPage == .stageSection(sectionID) {
            adoptExternalPlayer(existing)
            return
        }
        let target = StageLearningFlow.initialTarget(
            context: .practice,
            teachingCompleted: store.stageProgress?.sectionProgress(sectionID: sectionID)?.teachingCompleted ?? false
        )
        switch target {
        case .teaching: startTeaching()
        case .practice: openPracticeNext()
        }
    }

    private func adoptExternalPlayer(_ player: StagePlayerController) {
        lastSyncedAttemptID = player.attemptID
        if player.context == .teaching {
            if teachingPlayer !== player {
                teachingPlayer?.prepareForLeave()
                teachingPlayer = player
            }
            tab = .teaching
        } else {
            if practicePlayer !== player {
                practicePlayer?.prepareForLeave()
                practicePlayer = player
            }
            tab = .practice
        }
        store.stagePlayer = player
        if tab == .teaching { practicePlayer?.pause() } else { teachingPlayer?.pause() }
        player.resume()
        store.refreshStageState()
    }

    private func syncStorePlayer() {
        let active = activePlayer
        lastSyncedAttemptID = active?.attemptID
        if store.stagePlayer !== active {
            store.stagePlayer = active
        }
        if tab == .teaching {
            practicePlayer?.pause()
            teachingPlayer?.resume()
        } else {
            teachingPlayer?.pause()
            practicePlayer?.resume()
        }
        store.refreshStageState()
    }

    private func switchTab(_ newTab: Tab) {
        guard newTab != tab else { return }
        activePlayer?.pause()
        _ = activePlayer?.saveDraftNow(silent: true)
        tab = newTab
        if newTab == .teaching && teachingPlayer == nil {
            startTeaching()
            return
        }
        if newTab == .practice && practicePlayer == nil {
            openPracticeNext()
            return
        }
        syncStorePlayer()
    }

    // MARK: - 打开讲解 / 练习

    private func startTeaching() {
        guard let section, let progress = store.stageProgress else { return }
        let item = StageProgressService.teachingItem(for: section)
        let pendingStep = store.stagePendingPlanStepID
        let stepID: String? = pendingStep.flatMap { sid in
            guard let s = store.stagePlanAdapter?.step(stepID: sid), s.sourceKind == "stage_teaching" else { return nil }
            return s.stepID
        }
        do {
            let started = try progress.startOrResumeAttempt(item: item, context: .teaching, contextRef: section.id, stepID: stepID, resumeExisting: true)
            let p = StagePlayerController(store: store, item: item, attemptID: started.attemptID, context: .teaching, contextRef: section.id, stepID: stepID)
            teachingPlayer?.prepareForLeave()
            teachingPlayer = p
            tab = .teaching
            syncStorePlayer()
        } catch {
            store.alertMessage = error.localizedDescription
        }
    }

    private func openPracticeNext(preferNextAfterTeaching: Bool = false) {
        guard let section else { return }
        let items = section.allItems
        guard !items.isEmpty else {
            statusNote = "本小节暂无练习题，可直接查看小结或下一小节。"
            return
        }
        // 1. 优先接续进入本节讲解时暂存的 stage_practice 计划步骤。
        if let pendingID = store.stagePendingPlanStepID, let adapter = store.stagePlanAdapter, let step = adapter.step(stepID: pendingID) {
            store.stagePendingPlanStepID = nil
            if step.sourceKind == "stage_practice", step.status != "done", adapter.sectionForStep(step)?.id == section.id {
                openPlanStep(step)
                return
            }
        }
        // 2. 讲解来自今日讲解计划步骤时，若其后紧接本节练习计划步骤则接续。
        if preferNextAfterTeaching, let tp = teachingPlayer, let next = nextPlanStep(for: tp),
           next.sourceKind == "stage_practice", next.status != "done",
           let adapter = store.stagePlanAdapter, adapter.sectionForStep(next)?.id == section.id {
            openPlanStep(next)
            return
        }
        tab = .practice
        let submittedIDs = submittedItemIDs(in: section)
        if let nextID = store.stageProgress?.sectionProgress(sectionID: sectionID)?.nextItemID,
           let item = items.first(where: { $0.id == nextID && !submittedIDs.contains($0.id) }) {
            openPracticeItem(item)
            return
        }
        if let firstUnsubmitted = items.first(where: { !submittedIDs.contains($0.id) }) {
            openPracticeItem(firstUnsubmitted)
        } else if let last = items.last {
            openPracticeReceipt(item: last)
        }
    }

    private func openPracticeItem(_ item: StageItem) {
        guard let section else { return }
        if let existing = practicePlayer, existing.item.id == item.id, existing.submitResult == nil {
            tab = .practice
            syncStorePlayer()
            return
        }
        _ = practicePlayer?.saveDraftNow(silent: true)
        practicePlayer?.pause()

        // 若对应今日未完成计划步骤则优先共享计划尝试（复用计划 attemptID 与 stepID）。
        if let plan = store.stagePlanAdapter?.activeStagePlan(),
           let planStep = plan.queue.first(where: { $0.sourceKind == "stage_practice" && $0.sourceID == item.id && $0.status != "done" }) {
            openPlanStep(planStep)
            return
        }
        if let draft = unsubmittedDraft(for: item) {
            let p = StagePlayerController(store: store, item: item, attemptID: draft.attemptID, context: StageContext(rawValue: draft.context) ?? .practice, contextRef: draft.contextRef, stepID: nil)
            practicePlayer = p
            tab = .practice
            syncStorePlayer()
            return
        }
        do {
            let started = try store.stageProgress?.startOrResumeAttempt(item: item, context: .practice, contextRef: section.id, resumeExisting: true)
            guard let started else { return }
            let p = StagePlayerController(store: store, item: item, attemptID: started.attemptID, context: .practice, contextRef: section.id)
            practicePlayer = p
            tab = .practice
            syncStorePlayer()
        } catch {
            store.alertMessage = error.localizedDescription
        }
    }

    private func openPracticeReceipt(item: StageItem) {
        guard let latest = store.stageProgress?.sectionAttempts(sectionID: sectionID, limit: 50).first(where: { $0.itemID == item.id && $0.isSubmitted }) else { return }
        _ = practicePlayer?.saveDraftNow(silent: true)
        let p = StagePlayerController(store: store, item: item, attemptID: latest.attemptID, context: StageContext(rawValue: latest.context) ?? .practice, contextRef: latest.contextRef)
        p.reload()
        practicePlayer = p
        tab = .practice
        syncStorePlayer()
    }

    private func openPlanStep(_ step: V2PlanStep) {
        guard let adapter = store.stagePlanAdapter, let sec = adapter.sectionForStep(step) else { return }
        if sec.id != sectionID {
            leaveAndRun { store.openStagePlanStep(step) }
            return
        }
        do {
            let started = try adapter.startOrResumePlanStep(step)
            guard let item = store.resolveStageItem(itemID: started.itemID) else {
                store.alertMessage = "未找到步骤对应的题目 \(started.itemID)"
                return
            }
            let ctx = StageContext(rawValue: started.context) ?? .plan
            let p = StagePlayerController(store: store, item: item, attemptID: started.attemptID, context: ctx, contextRef: started.contextRef, stepID: step.stepID)
            if ctx == .teaching {
                teachingPlayer = p
                tab = .teaching
            } else {
                practicePlayer = p
                tab = .practice
            }
            syncStorePlayer()
        } catch {
            store.alertMessage = error.localizedDescription
        }
    }

    private func retryAction(for player: StagePlayerController) -> (() -> Void)? {
        guard player.context != .check, player.context != .teaching, player.context != .review else { return nil }
        let stepID: String? = player.context == .plan ? player.stepID.flatMap { sid in
            store.stagePlanAdapter?.step(stepID: sid)?.sourceKind == "stage_practice" ? sid : nil
        } : nil
        return {
            guard let progress = store.stageProgress else { return }
            player.prepareForLeave()
            do {
                let item = store.resolveStageItem(itemID: player.item.id) ?? player.item
                let started = try progress.startOrResumeAttempt(item: item, context: player.context, contextRef: player.contextRef, stepID: stepID, resumeExisting: false)
                let fresh = StagePlayerController(store: store, item: item, attemptID: started.attemptID, context: player.context, contextRef: player.contextRef, stepID: stepID)
                practicePlayer = fresh
                tab = .practice
                syncStorePlayer()
            } catch {
                store.alertMessage = error.localizedDescription
            }
        }
    }

    // MARK: - 下一题 / 计划下一步

    private func nextPlanStep(for player: StagePlayerController?) -> V2PlanStep? {
        guard let player, let sid = player.stepID, let adapter = store.stagePlanAdapter else { return nil }
        guard let plan = adapter.activeStagePlan(), let current = plan.queue.first(where: { $0.stepID == sid }) else { return nil }
        let later = plan.queue.filter { $0.position > current.position && $0.status != "done" }
        return later.first
    }

    private func nextPlanStepAction(for player: StagePlayerController) -> (() -> Void)? {
        guard let next = nextPlanStep(for: player) else { return nil }
        return { openPlanStep(next) }
    }

    private func nextSectionItem(after player: StagePlayerController, section: StageSection) -> StageItem? {
        let items = section.allItems
        let doneIDs = submittedItemIDs(in: section)
        if let idx = items.firstIndex(where: { $0.id == player.item.id }) {
            if idx + 1 < items.count, !doneIDs.contains(items[idx + 1].id) { return items[idx + 1] }
            if let anyLater = items.dropFirst(idx + 1).first(where: { !doneIDs.contains($0.id) }) { return anyLater }
        }
        return items.first(where: { !doneIDs.contains($0.id) })
    }

    private func practiceNextTitle(_ player: StagePlayerController) -> String {
        if let next = nextPlanStep(for: player) {
            if next.sourceID == player.item.id && next.stepID == player.stepID { return "下一题" }
            return "下一项计划任务"
        }
        if let sec = section, nextSectionItem(after: player, section: sec) != nil { return "下一题" }
        return "查看小节小结"
    }

    private func practiceNextAction(_ player: StagePlayerController) -> () -> Void {
        return {
            guard let section else { return }
            if let next = nextPlanStep(for: player), next.stepID != player.stepID {
                openPlanStep(next)
                return
            }
            if let nextItem = nextSectionItem(after: player, section: section) {
                openPracticeItem(nextItem)
            } else {
                showSectionSummary = true
                statusNote = "本节练习已完成，可以查看小结或进入下一小节。"
            }
        }
    }

    private func goNextSection() {
        if store.followingGuidedPath {
            let ids = store.guidedRoutes.flatMap { $0 }
            if let index = ids.firstIndex(of: sectionID), index + 1 < ids.count {
                leaveAndRun { store.openStageSection(sectionID: ids[index + 1]) }
            } else { leaveAndRun { store.selectV2Section(.start) } }
            return
        }
        guard let next = store.stageCatalog?.nextSection(after: sectionID, includeOptional: false) else {
            if let section { leaveAndRun { store.openStageGate(section.gateId) } }
            return
        }
        leaveAndRun { store.openStageSection(sectionID: next.id) }
    }

    private func goNextSectionOrGate() {
        goNextSection()
    }

    private func submittedItemIDs(in section: StageSection) -> Set<String> {
        Set((store.stageProgress?.sectionAttempts(sectionID: sectionID, limit: 200) ?? []).filter { $0.isSubmitted }.map { $0.itemID })
    }

    private func unsubmittedDraft(for item: StageItem) -> StageDraftSnapshot? {
        (store.stageProgress?.sectionAttempts(sectionID: sectionID, limit: 100) ?? []).first { $0.itemID == item.id && !$0.isSubmitted && $0.context != "teaching" }
    }

    private func sectionAllRequiredDone(_ section: StageSection) -> Bool {
        guard !section.practice.isEmpty else { return false }
        let doneIDs = submittedItemIDs(in: section)
        return section.practice.allSatisfy { doneIDs.contains($0.id) }
    }

    // MARK: - 子区域视图

    private func practiceIndexBar(_ section: StageSection) -> some View {
        let items = section.allItems
        let doneIDs = submittedItemIDs(in: section)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("本小节题目顺序（练习 \(section.practice.count) · 迁移应用 \(section.transfer.count)）")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                Spacer()
                Button(showSectionSummary ? "收起小节小结" : "查看小节小结") { showSectionSummary.toggle() }
                    .buttonStyle(LinkButtonStyle())
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                    let isCurrent = practicePlayer?.item.id == item.id
                    let isDone = doneIDs.contains(item.id)
                    Button {
                        if isDone && !(practicePlayer?.item.id == item.id && practicePlayer?.submitResult != nil) {
                            openPracticeReceipt(item: item)
                        } else {
                            openPracticeItem(item)
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isDone ? "checkmark.circle.fill" : (item.isKeyApplication ? "star.circle" : "circle"))
                                .foregroundStyle(isDone ? Theme.accent : Theme.textTertiary)
                            Text("\(item.isKeyApplication ? "应用 " : "")第 \(idx + 1) 题")
                                .font(Theme.captionFont).fontWeight(isCurrent ? .bold : .regular)
                        }
                        .padding(.horizontal, 10).padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(isCurrent ? Theme.mintSoft : Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("stage.section.itemChip.\(item.id)")
                }
            }
        }
        .cardStyle()
    }

    private func noteCard(_ section: StageSection) -> some View {
        let saved = store.savedNoteBody(kind: .stageSection, refID: section.id)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("本节笔记", systemImage: "note.text").font(.system(size: 14, weight: .semibold))
                Spacer()
                Button(saved.isEmpty ? "记笔记" : "编辑笔记") {
                    _ = activePlayer?.saveDraftNow(silent: true)
                    store.v2NoteEditor = store.noteTarget(kind: .stageSection, refID: section.id)
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.section.noteButton")
            }
            if !saved.isEmpty {
                Text(saved).font(Theme.smallFont).foregroundStyle(Theme.textPrimary).textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("有疑问随时记下来，切页或查词前会自动保存当前输入。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
        }
        .cardStyle(padding: 16, radius: 14)
    }

    private func openHistoryAttempt(_ snap: StageDraftSnapshot) {
        guard let item = store.resolveStageItem(itemID: snap.itemID) else {
            store.showToast("该题已不在当前目录（\(snap.itemID)）")
            return
        }
        let p = StagePlayerController(store: store, item: item, attemptID: snap.attemptID, context: StageContext(rawValue: snap.context) ?? .practice, contextRef: snap.contextRef)
        p.reload()
        if p.context == .teaching {
            teachingPlayer = p
            tab = .teaching
        } else {
            practicePlayer = p
            tab = .practice
        }
        syncStorePlayer()
    }
}

// MARK: - SL03 讲解视图

struct StageTeachingSurface: View {
    @ObservedObject var player: StagePlayerController
    let section: StageSection
    var teachingAlreadyCompleted: Bool = false
    let onComplete: () -> Void
    let onGoPractice: () -> Void
    let onNextPlanStep: (() -> Void)?
    @State private var helpExpanded = false

    private var isLessonDone: Bool { player.submitResult != nil || teachingAlreadyCompleted }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            actionBanner(isBottom: false)

            if player.submitResult != nil {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.accent)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("讲解已学完，可以开始练习了").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
                        Text("练习阶段的作答和解析会单独记录；想拿重点题记牢，可以直接往下做。")
                            .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.mintSoft.opacity(0.45))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            StageMicroLessonView(section: section)

            actionBanner(isBottom: true)

            DisclosureGroup(isExpanded: $helpExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("查词或展开辅助会记录辅助事件，不影响讲解完成。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    StageHelpBar(player: player)
                }
                .padding(.top, 8)
            } label: {
                Label("查词与辅助工具", systemImage: "character.book.closed")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
        }
    }

    private func actionBanner(isBottom: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(
                isLessonDone ? "本节讲解已学过" : "先听讲解，再做练习",
                systemImage: isLessonDone ? "checkmark.seal.fill" : "book.fill"
            )
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Theme.accent)
            Text(isLessonDone ? "可以直接开始练习；往下翻阅讲义可随时温习规则和例句。" : "读懂下面的目标、规则、例句和对比后，点击下方按钮进入本节练习。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            V2Wrap(spacing: 10) {
                if player.submitResult == nil {
                    buttonWithOptionalAX(
                        Button("学完讲解，开始练习", systemImage: "arrow.right") { onComplete() }
                            .buttonStyle(PrimaryButtonStyle()),
                        isBottom ? nil : "stage.teaching.complete"
                    )
                    if teachingAlreadyCompleted {
                        buttonWithOptionalAX(
                            Button("已学过讲解 · 直接开始练习") { onGoPractice() }
                                .buttonStyle(SecondaryButtonStyle()),
                            isBottom ? nil : "stage.teaching.skipToPractice"
                        )
                    }
                } else {
                    buttonWithOptionalAX(
                        Button("进入本小节练习", systemImage: "arrow.right") { onGoPractice() }
                            .buttonStyle(PrimaryButtonStyle()),
                        isBottom ? nil : "stage.teaching.goPractice"
                    )
                }
                if let onNextPlanStep {
                    Button("下一项计划任务") { onNextPlanStep() }.buttonStyle(SecondaryButtonStyle())
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.mintSoft.opacity(0.35))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.accent.opacity(0.2), lineWidth: 1))
    }

    @ViewBuilder
    private func buttonWithOptionalAX<V: View>(_ view: V, _ id: String?) -> some View {
        if let id {
            view.accessibilityIdentifier(id)
        } else {
            view
        }
    }
}

// MARK: - SL04 练习视图

struct StagePracticeSurface: View {
    @EnvironmentObject var store: AppStore
    @ObservedObject var player: StagePlayerController
    let section: StageSection
    var extraHeaderInfo: String? = nil
    let nextTitle: String
    let onNext: () -> Void
    let onRetryNew: (() -> Void)?
    var onReplacePlayer: ((StagePlayerController) -> Void)? = nil
    var showLessonReview: Bool = true
    @State private var reviewLessonExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if showLessonReview, player.context == .practice || player.context == .plan {
                DisclosureGroup(isExpanded: $reviewLessonExpanded) {
                    StageMicroLessonView(section: section, compact: true)
                        .padding(.top, 10)
                } label: {
                    Label("回顾本节讲解", systemImage: "book.closed")
                        .font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.accent)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 14) {
                StageQuestionHeader(item: player.item, extraInfo: headerExtra)

                if player.isVersionMismatch {
                    versionMismatchBanner
                }

                StageAudioBlock(player: player)

                if player.item.requiresListeningEvidence && !player.item.isAudioDelivered && !player.textAssistedAudio && !player.transcriptRevealed && player.submitResult == nil {
                    Text("提示：未开文字辅助也未听音频直接提交将记「缺音频·未评估」（不计答错，也不算独立证据）。建议开启文字辅助练习或换题。")
                        .font(Theme.captionFont).foregroundStyle(Theme.amberText)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if section.gateId == "G31" {
                    StageSpeakingPracticePanel(player: player)
                }

                StageAnswerInputView(
                    item: player.item,
                    answer: Binding(get: { player.answer }, set: { player.answer = $0 }),
                    isDisabled: player.isReadOnly,
                    onEdit: { _ = player.saveDraftNow(silent: true) },
                    onRevealSample: { player.requestHelp(kind: .modelAnswer) },
                    sampleAlreadyRevealed: player.showModelAnswer
                )

                if !player.isReadOnly {
                    V2Wrap(spacing: 12) {
                        Button("提交", systemImage: "checkmark") {
                            let audioOK = !player.item.requiresListeningEvidence || player.item.isAudioDelivered
                            player.submitAnswer(audioAvailable: audioOK)
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.answer.submit")

                        Button("保存草稿") {
                            statusSave()
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.answer.saveDraft")

                        Button("跳过本题") {
                            var next = player.answer
                            next.skipped = true
                            player.updateAnswer(next)
                            player.submitAnswer(audioAvailable: !player.item.requiresListeningEvidence || player.item.isAudioDelivered)
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.answer.skip")

                        Button("设备异常") { player.submitDeviceFailure() }
                            .buttonStyle(LinkButtonStyle())
                            .accessibilityIdentifier("stage.answer.deviceFailure")
                    }
                    if let err = player.errorMessage {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(err).font(Theme.smallFont).foregroundStyle(Theme.danger).fixedSize(horizontal: false, vertical: true)
                            if err.contains("版本") || err.contains("换版") {
                                Button("在新版题目上重新作答（旧草稿保留只读）") { startFreshVersion() }
                                    .buttonStyle(SecondaryButtonStyle())
                                    .accessibilityIdentifier("stage.answer.restartNewVersion")
                            }
                        }
                    }
                }

                if let notice = player.noticeMessage {
                    Text(notice).font(Theme.smallFont).foregroundStyle(Theme.accent)
                }

                if player.context != .check {
                    StageHelpBar(player: player)
                } else {
                    Text("检查模式中提示/看答案/查词会实时记为辅助，使本题失去正式独立证据；正式验证建议先凭自己作答，提交后统一看解析。")
                        .font(Theme.captionFont).foregroundStyle(Theme.amberText)
                }
            }
            .cardStyle()

            if let res = player.submitResult {
                StageFeedbackCard(
                    result: res, item: player.item, answer: player.answer,
                    onNext: onNext,
                    onRetryNew: onRetryNew,
                    retryTitle: "再练一次（新尝试号）",
                    nextTitle: nextTitle
                )
                receiptMetaCard(res)
            }
        }
    }

    private var headerExtra: String {
        let base = StageLabels.contextTitle(player.context.rawValue)
        if let extraHeaderInfo, !extraHeaderInfo.isEmpty { return "\(base) · \(extraHeaderInfo)" }
        return base
    }

    private func statusSave() {
        if player.saveDraftNow() {
            player.noticeMessage = "草稿已保存到本机（关闭或切页后回来可继续）。"
        }
    }

    private func startFreshVersion() {
        guard let progress = store.stageProgress, let item = store.resolveStageItem(itemID: player.item.id) else { return }
        player.prepareForLeave()
        do {
            let started = try progress.startOrResumeAttempt(item: item, context: player.context, contextRef: player.contextRef, stepID: player.stepID, resumeExisting: false)
            let fresh = StagePlayerController(store: store, item: item, attemptID: started.attemptID, context: player.context, contextRef: player.contextRef, stepID: player.stepID)
            onReplacePlayer?(fresh)
        } catch {
            store.alertMessage = error.localizedDescription
        }
    }

    private var versionMismatchBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("题目换版 · 旧草稿只读").font(Theme.sectionFont).foregroundStyle(Theme.amberText)
            Text("这道题的版本已更新，旧答案不会被悄悄覆盖或判分。请点下方「在新版题目上重新作答」开始新尝试；旧草稿保留供回看。")
                .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
        }
        .padding(12).background(Theme.amberBg).clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func receiptMetaCard(_ res: StageSubmitResult) -> some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 8) {
                StageDisputeBar(attemptID: res.attemptID)
                Text("尝试号 \(res.attemptID) · 日期 \(res.localDay) · 用时 \(res.effectiveSeconds) 秒")
                    .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
            }
            .padding(.top, 6)
        } label: {
            Text("回执详情与异议")
                .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 音频与缺音频文字辅助块（Section / Quick / Check 复用）

struct StageAudioBlock: View {
    @EnvironmentObject var store: AppStore
    @ObservedObject var player: StagePlayerController

    var body: some View {
        let item = player.item
        VStack(alignment: .leading, spacing: 10) {
            if item.requiresListeningEvidence {
                if item.isAudioDelivered {
                    HStack(spacing: 12) {
                        Button("播放音频") { player.playDeliveredAudio(rate: 1.0) }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("stage.audio.play")
                        Button("慢速 0.8x") { player.playDeliveredAudio(rate: 0.8) }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("stage.audio.playSlow")
                        Text("已播放 \(player.audioPlayedCount) 次").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    }
                    Text("首次播放用于听辨作答；播放后重播会记为「重听辅助」，辅助后答对标辅助完成。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("该题音频尚未交付（缺音频），不会用合成朗读冒充听力材料", systemImage: "exclamationmark.triangle.fill")
                            .font(Theme.smallFont).foregroundStyle(Theme.danger)
                        HStack(spacing: 12) {
                            Button(player.textAssistedAudio ? "已开启文字辅助练习" : "开启文字辅助练习（标辅助）") {
                                player.enableTextAssistedAudio()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(player.textAssistedAudio || player.isReadOnly)
                            .accessibilityIdentifier("stage.audio.enableTextAssist")

                            Button("听本机示范朗读（仅示范，不算听力）") {
                                let text = item.audioScript.trimmingCharacters(in: .whitespacesAndNewlines)
                                store.playSentenceText(text.isEmpty ? item.prompt : text)
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("stage.audio.ttsDemo")
                        }
                        Text("示范朗读不会计入「音频已播放」，也不能换来听辨独立证据；想拿听辨证据请换已交付音频的题。")
                            .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.amberBg.opacity(0.55)).clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if !player.textAssistedAudio && !player.transcriptRevealed, let tip = item.audioScriptTipText, !tip.isEmpty {
                    Text(tip).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }
            } else if !item.audioScript.isEmpty {
                Button("听示范朗读（TTS 示范，不计听力证据）") {
                    store.playSentenceText(item.audioScript)
                }
                .buttonStyle(LinkButtonStyle())
                .font(Theme.smallFont)
            }
        }
    }
}

private extension StageItem {
    var audioScriptTipText: String? {
        guard requiresListeningEvidence, !isAudioDelivered, !audioScript.isEmpty else { return nil }
        return "音频脚本已内置，开启「文字辅助练习」后可见（提交标辅助完成，非听辨证据）。"
    }
}

// MARK: - 争议条（复用）

struct StageDisputeBar: View {
    @EnvironmentObject var store: AppStore
    let attemptID: String
    @State private var reason = ""
    @State private var expanded = false
    @State private var tick = 0
    @State private var localError: String?

    var body: some View {
        let _ = tick
        let disputed = store.engine.learning.attempt(attemptId: attemptID)?.disputed ?? false
        return VStack(alignment: .leading, spacing: 8) {
            if disputed {
                HStack(spacing: 10) {
                    StatusBadge(text: "已标异议 · 不计入成绩/掌握/复习", foreground: Theme.danger, background: Theme.dangerBg)
                    Spacer()
                    Button("撤销异议") {
                        do {
                            try store.stageProgress?.resolveDispute(attemptID: attemptID)
                            tick &+= 1
                            store.refreshStageState()
                            store.refreshV2Today()
                        } catch {
                            localError = error.localizedDescription
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("stage.dispute.resolve")
                }
            } else {
                DisclosureGroup(isExpanded: $expanded) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("若本次回执判分有误或受设备异常影响，可标记异议：标记后不再计入掌握、正式验证与复习重算（保留回执供回看）。")
                            .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        TextField("填写异议原因（必填）", text: $reason)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityIdentifier("stage.dispute.reason")
                        Button("提交异议") {
                            let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { localError = "请填写异议原因"; return }
                            do {
                                try store.stageProgress?.disputeAttempt(attemptID: attemptID, reason: trimmed)
                                localError = nil
                                tick &+= 1
                                store.refreshStageState()
                                store.refreshV2Today()
                            } catch {
                                localError = error.localizedDescription
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.dispute.submit")
                    }
                    .padding(.top, 6)
                } label: {
                    Text("对本次回执有异议？").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }
            }
            if let localError { Text(localError).font(Theme.captionFont).foregroundStyle(Theme.danger) }
        }
    }
}

// MARK: - 小节 SL06 小结卡

struct StageSectionCompletionCard: View {
    @EnvironmentObject var store: AppStore
    let section: StageSection
    let onGoNextSection: () -> Void
    let onGoCheck: () -> Void

    var body: some View {
        let sp = store.stageProgress?.sectionProgress(sectionID: section.id)
        return VStack(alignment: .leading, spacing: 12) {
            Label("本节小结", systemImage: "flag.checkered").font(Theme.sectionFont).foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: 8) {
                Text("核心收获：\(section.summary.isEmpty ? section.title : section.summary)")
                    .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("接下来重点：\(section.reviewTip.isEmpty ? "按复习节奏回顾易错点，再做一道应用题巩固。" : section.reviewTip)")
                    .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("独立答对 \(sp?.independentCount ?? 0) 题 · 辅助完成 \(sp?.assistedCount ?? 0) 题 · 自评 \(sp?.selfAssessCount ?? 0) 题（辅助与自评不计独立掌握）")
                .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            V2Wrap(spacing: 12) {
                Button("下一小节", systemImage: "arrow.right") { onGoNextSection() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.sectionSummary.next")
                Button("去关卡看看") { onGoCheck() }
                    .buttonStyle(SecondaryButtonStyle())
                Button("回今日学习") { store.selectV2Section(.start) }
                    .buttonStyle(LinkButtonStyle())
            }
        }
        .cardStyle(fill: Theme.mintSoft.opacity(0.35))
    }
}

// MARK: - 作答历史与草稿恢复

struct StageSectionHistoryPanel: View {
    @EnvironmentObject var store: AppStore
    let sectionID: String
    let onOpenAttempt: (StageDraftSnapshot) -> Void
    @State private var pendingDiscard: StageDraftSnapshot?
    @State private var expanded = false

    var body: some View {
        let rows = store.stageProgress?.sectionAttempts(sectionID: sectionID, limit: 25) ?? []
        return DisclosureGroup(isExpanded: $expanded) {
            VStack(alignment: .leading, spacing: 10) {
                historyContent(rows)
            }
            .padding(.top, 8)
        } label: {
            Text("历史作答与草稿（\(rows.count)）").font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.textSecondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 14, radius: 14)
    }

    @ViewBuilder
    private func historyContent(_ rows: [StageDraftSnapshot]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if rows.isEmpty {
                Text("暂无作答记录。未提交草稿会保存在本机，重开或切页后从这里或原入口恢复。")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(rows, id: \.attemptID) { r in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(store.resolveStageItem(itemID: r.itemID)?.prompt ?? (r.itemID.hasPrefix("teach.") ? "小节讲解" : r.itemID))
                                    .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                                    .lineLimit(2)
                                Text("\(StageLabels.contextTitle(r.context)) · \(r.isSubmitted ? "已提交" : "未提交草稿") · \(String(r.localDay.prefix(10)))")
                                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                            }
                            Spacer(minLength: 4)
                        }
                        HStack(spacing: 14) {
                            Button(r.isSubmitted ? "看回执" : "继续作答") { onOpenAttempt(r) }
                                .buttonStyle(LinkButtonStyle())
                            if !r.isSubmitted {
                                Button("丢弃草稿") { pendingDiscard = r }
                                    .buttonStyle(LinkButtonStyle())
                                    .foregroundStyle(Theme.danger)
                            }
                        }
                    }
                    .padding(10).frame(maxWidth: .infinity, alignment: .leading).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            if let target = pendingDiscard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("丢弃这份未提交草稿？").font(Theme.sectionFont)
                    Text("只删除这一条未提交草稿，不影响任何已提交回执。")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    V2Wrap(spacing: 12) {
                        Button("丢弃草稿") {
                            try? store.stageProgress?.discardUnsubmittedDraft(attemptID: target.attemptID)
                            store.refreshStageState()
                            pendingDiscard = nil
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.history.discard.confirm")
                        Button("取消") { pendingDiscard = nil }
                            .buttonStyle(LinkButtonStyle())
                            .accessibilityIdentifier("stage.history.discard.cancel")
                    }
                }
                .padding(12).background(Theme.amberBg.opacity(0.4)).clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}
