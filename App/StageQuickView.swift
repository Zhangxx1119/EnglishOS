import SwiftUI
import EnglishOSCore

/// 5 分钟快练：每题新尝试号（context = quick），完成即停不循环发题，不标记今日计划步骤完成、不改复习到期日。
struct StageQuickView: View {
    @EnvironmentObject var store: AppStore
    @State private var batchID: String?
    @State private var currentIndex = 0
    @State private var attemptIDs: [String] = []
    @State private var quickPlayer: StagePlayerController?
    @State private var showSummary = false
    @State private var infoMessage: String?

    var body: some View {
        StageScaffold {
            if let batch = store.stageQuickBatch, !batch.items.isEmpty {
                StageHeaderView(
                    eyebrow: "5 分钟快练",
                    title: showSummary ? "本次快练小结" : "第 \(min(currentIndex + 1, batch.items.count)) / \(batch.items.count) 题",
                    subtitle: "一组做完就休息，不影响今日计划进度，也不改动复习日期。",
                    badge: nil
                )

                if !showSummary, let player = quickPlayer {
                    HStack(spacing: 14) {
                        ProgressView(value: Double(currentIndex) / Double(max(1, batch.items.count)))
                            .tint(Theme.accent)
                        Button("提前结束") { finishBatch() }
                            .buttonStyle(SecondaryButtonStyle())
                            .fixedSize()
                            .accessibilityIdentifier("stage.quick.finishEarly")
                    }
                    .cardStyle(padding: 14)

                    StagePracticeSurface(
                        player: player,
                        section: store.stageCatalog?.section(id: player.item.sectionId) ?? StageSection(
                            id: player.item.sectionId, gateId: batch.gateID, stageId: "", order: 1, slug: "", topic: "", title: batch.gateID
                        ),
                        extraHeaderInfo: "第 \(currentIndex + 1)/\(batch.items.count) 题 · 快练",
                        nextTitle: currentIndex + 1 < batch.items.count ? "下一题" : "完成快练，看小结",
                        onNext: { advance(batch: batch) },
                        onRetryNew: nil,
                        onReplacePlayer: { fresh in
                            quickPlayer = fresh
                            store.stagePlayer = fresh
                            fresh.resume()
                        },
                        showLessonReview: false
                    )
                    .id("\(batch.quickSessionID)-\(player.attemptID)")
                } else {
                    summaryCard(batch: batch)
                }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    StageHeaderView(
                        eyebrow: "5 分钟快练",
                        title: "暂时没有可抽取的快练题",
                        subtitle: "当前关卡在静默或无音频条件下暂无可派发的练习题，你可以回到小节学习或重新抽取。",
                        badge: nil
                    )
                    V2Wrap(spacing: 12) {
                        Button("重新抽取一组") { store.startStageQuickPractice(gateID: store.stageProfile?.currentGateID ?? "G01") }
                            .buttonStyle(PrimaryButtonStyle())
                            .accessibilityIdentifier("stage.quick.redraw")
                        Button("回阶段学习总览") { store.goToRoot(.stageLearning) }.buttonStyle(SecondaryButtonStyle())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
        }
        .onAppear {
            store.refreshStageState()
            if batchID != store.stageQuickBatch?.quickSessionID {
                startBatch()
            }
        }
        .onChange(of: store.stageQuickBatch?.quickSessionID) { _, _ in
            startBatch()
        }
        .onDisappear {
            quickPlayer?.pause()
        }
    }

    private func startBatch() {
        quickPlayer?.prepareForLeave()
        quickPlayer = nil
        attemptIDs = []
        currentIndex = 0
        showSummary = false
        infoMessage = nil
        batchID = store.stageQuickBatch?.quickSessionID
        guard let batch = store.stageQuickBatch, !batch.items.isEmpty else {
            store.stagePlayer = nil
            return
        }
        openItem(at: 0, batch: batch)
    }

    private func openItem(at index: Int, batch: StageQuickPracticeBatch) {
        guard let adapter = store.stagePlanAdapter, batch.items.indices.contains(index) else { return }
        quickPlayer?.pause()
        do {
            let started = try adapter.startQuickAttempt(item: batch.items[index], batch: batch)
            let p = StagePlayerController(
                store: store, item: batch.items[index], attemptID: started.attemptID,
                context: .quick, contextRef: batch.quickSessionID
            )
            quickPlayer = p
            store.stagePlayer = p
            currentIndex = index
            attemptIDs.append(started.attemptID)
            p.resume()
            store.refreshStageState()
        } catch {
            store.alertMessage = error.localizedDescription
        }
    }

    private func advance(batch: StageQuickPracticeBatch) {
        if currentIndex + 1 < batch.items.count {
            openItem(at: currentIndex + 1, batch: batch)
        } else {
            finishBatch()
        }
    }

    private func finishBatch() {
        quickPlayer?.prepareForLeave()
        showSummary = true
        store.refreshStageState()
        store.refreshV2Today()
    }

    private func summaryCard(batch: StageQuickPracticeBatch) -> some View {
        let results = attemptIDs.compactMap { store.stageProgress?.submitResult(attemptID: $0) }
        let valid = results.filter { !$0.skipped && !$0.deviceFailure }
        let independent = valid.filter { $0.classification == .independent && !$0.selfAssess }.count
        let assisted = valid.filter { $0.classification == .assisted }.count
        let selfAssess = valid.filter { $0.selfAssess }.count
        let retry = valid.filter { $0.classification == .retry }.count
        let uneval = results.filter { $0.skipped || $0.deviceFailure || $0.classification == .notEvaluated }.count
        let unsubmitted = max(0, attemptIDs.count - results.count)

        return VStack(alignment: .leading, spacing: 14) {
            Label("本批次已完成，不再循环自动发题", systemImage: "checkmark.circle.fill")
                .font(Theme.sectionFont).foregroundStyle(Theme.accent)
            Text("本组共发起 \(attemptIDs.count) 题，已提交 \(results.count) 题，未提交草稿 \(unsubmitted) 题（草稿已保留）。快练结果不改写今日计划步骤完成状态，也不改变复习任务的 due_day。")
                .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            V2Wrap(spacing: 8) {
                StatusBadge(text: "独立答对 \(independent)")
                StatusBadge(text: "辅助 \(assisted)", foreground: Theme.amberText, background: Theme.amberBg)
                StatusBadge(text: "自评 \(selfAssess)", foreground: Theme.amberText, background: Theme.amberBg)
                StatusBadge(text: "待复练 \(retry)", foreground: Theme.danger, background: Theme.dangerBg)
                StatusBadge(text: "跳过/异常/未评估 \(uneval)", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
            }

            if !results.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("答题情况").font(Theme.sectionFont)
                    ForEach(results, id: \.attemptID) { r in
                        HStack(spacing: 8) {
                            Text(store.stageCatalog?.item(id: r.itemID)?.prompt ?? r.itemID)
                                .font(Theme.smallFont).lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 8)
                            StatusBadge(text: r.evidenceLabel, foreground: r.classification == .independent ? Theme.accent : Theme.textSecondary, background: Theme.cardMuted)
                        }
                    }
                }
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted.opacity(0.6)).clipShape(RoundedRectangle(cornerRadius: 10))
            }

            V2Wrap(spacing: 10) {
                Button("再来一组快练") { store.startStageQuickPractice(gateID: batch.gateID) }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.quick.another")
                Button("继续今日计划") { store.continueStageMainline() }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("stage.quick.continuePlan")
                Button("回今日学习") { store.goToRoot(.v2Today) }.buttonStyle(LinkButtonStyle())
                Button("回当前关") { store.openStageGate(batch.gateID) }.buttonStyle(LinkButtonStyle())
            }
            if let infoMessage {
                Text(infoMessage).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            }
        }
        .cardStyle()
    }
}
