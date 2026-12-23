import SwiftUI
import EnglishOSCore

/// 今日计划中的阶段步骤行：不依赖教材课包 stepKey，直接打开阶段计划尝试。
struct StagePlanStepRow: View {
    @EnvironmentObject var store: AppStore
    let step: V2PlanStep
    var isNext: Bool = false

    private func stepSymbol(_ step: V2PlanStep) -> String {
        if step.status == "done" { return "checkmark" }
        switch step.sourceKind {
        case "stage_review": return "arrow.counterclockwise"
        case "stage_vocab": return "character.book.closed"
        case "stage_teaching": return "book.pages"
        case "stage_practice": return "pencil.line"
        case "stage_wrapup": return "checkmark.seal"
        default: return "book"
        }
    }

    var body: some View {
        let title = store.stagePlanAdapter?.stepTitle(step) ?? step.sourceID
        let sec = store.stagePlanAdapter?.sectionForStep(step)
        Button {
            if step.status == "done", let sec {
                store.openStageSection(sectionID: sec.id)
            } else {
                store.openStagePlanStep(step)
            }
        } label: {
            HStack(spacing: 14) {
                IconTile(
                    symbol: stepSymbol(step),
                    size: 42, tint: Theme.accent, fill: Theme.accent.opacity(0.1)
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: store.v2LargeText ? 18 : 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(sec?.title ?? step.sourceID) · 约 \(max(1, step.expectedSeconds / 60)) 分钟")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 8)
                Text(step.status == "done" ? "已完成 · 回看" : step.status == "started" ? "继续" : (isNext ? "下一项" : ""))
                    .font(Theme.smallFont).foregroundStyle(Theme.accent)
                Image(systemName: isNext ? "play.fill" : "chevron.right").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
            }
            .padding(.horizontal, isNext ? 12 : 6).padding(.vertical, 12)
            .background(isNext ? Theme.mintSoft.opacity(0.55) : Theme.cardMuted.opacity(0.6))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("stage.today.step.\(step.stepID)")
    }
}

/// 阶段主线「今日学习」：不依赖教材课包 v2Phase，离线/缺教材包也可完成今日计划。
struct V2StageTodayContent: View {
    @EnvironmentObject var store: AppStore
    @State private var deferredExpanded = false

    var body: some View {
        let profile = store.stageProfile ?? store.stageProgress?.profile()
        let plan = store.v2Plan ?? store.stagePlanAdapter?.activeStagePlan()
        let queue = plan?.queue ?? []
        let doneCount = queue.filter { $0.status == "done" }.count
        let nextID = plan?.nextStep()?.stepID
        let deferred = store.stageDeferredReviewCounts()

        StageScaffold {
            StageHeaderView(
                eyebrow: "今日学习 · 先讲解再练习",
                title: "",
                subtitle: "按今天的节奏一步步来：每项任务先看讲解再练习，进度自动保存。",
                badge: "阶段主线",
                showsTitle: false
            )

            VStack(alignment: .leading, spacing: 14) {
                V2Wrap(spacing: 8) {
                    if let gate = profile.flatMap({ store.stageCatalog?.gate(id: $0.currentGateID) }) {
                        StatusBadge(text: "当前学到：\(gate.title)")
                    }
                    StatusBadge(text: "今日时长 \(plan?.minutes ?? store.v2Budget) 分钟", foreground: Theme.textPrimary, background: Theme.cardMuted)
                    StatusBadge(text: store.v2Quiet ? "静默已开" : "静默已关", foreground: Theme.textPrimary, background: Theme.cardMuted)
                }

                V2Wrap(spacing: 10) {
                    Button("继续学习", systemImage: "play.fill") { store.continueStageMainline() }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.today.continue")
                    Button("5 分钟快练") { store.v2ShowQuick = true }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.today.quick")
                    Button("调整时长") { store.v2ShowBudget = true }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.today.budget")
                    Button(store.v2Quiet ? "关闭静默" : "开启静默") { store.toggleV2Quiet() }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.today.quiet")
                    Button("今日小结") { store.navigate(to: .v2Summary) }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.today.summary")
                    Button("切回教材主线…") { store.showStageSwitchBackConfirm = true }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.today.switchBack")
                }

                if let message = store.v2PlanMessage, !message.isEmpty {
                    Text(message).font(Theme.smallFont).foregroundStyle(Theme.amberText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .cardStyle()

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("今日阶段清单").font(Theme.sectionFont)
                    Spacer()
                    Text("已完成 \(doneCount) / \(queue.count) 项").font(Theme.smallFont).foregroundStyle(Theme.accent)
                }
                ProgressView(value: queue.isEmpty ? 0 : Double(doneCount) / Double(queue.count))
                    .tint(Theme.accent)
                if let plan, plan.nextStep() == nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("今日阶段计划批次已完成，不再循环自动发题。", systemImage: "checkmark.circle.fill")
                            .font(Theme.bodyFont).foregroundStyle(Theme.accent)
                        Text("你可以查看今日小结、回顾旧课，或主动再开一组快练。快练和回顾都不会改写已完成步骤的回执。")
                            .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.mintSoft.opacity(0.45)).clipShape(RoundedRectangle(cornerRadius: 10))
                }
                ForEach(queue) { step in
                    StagePlanStepRow(step: step, isNext: step.stepID == nextID)
                }
                if queue.isEmpty {
                    Text("当前预算下暂无待排步骤，可调整预算或到阶段学习总览选择关卡。")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                }
            }
            .cardStyle()

            DisclosureGroup(isExpanded: $deferredExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("今日到期的旧听力复习 \(deferred.listening) 项、旧口语/发音复习 \(deferred.speaking) 项在阶段主线期间暂不自动插入今日计划；它们的原到期日不变，切回教材主线后即恢复正常安排。")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 16) {
                        Button("去阶段学习总览") { store.goToRoot(.stageLearning) }.buttonStyle(LinkButtonStyle())
                        Button("查看今日小结") { store.navigate(to: .v2Summary) }.buttonStyle(LinkButtonStyle())
                    }
                }
                .padding(.top, 6)
            } label: {
                Label("暂缓的旧听/说复习说明", systemImage: "clock.badge.pause")
                    .font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.textSecondary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle(padding: 16, fill: Theme.cardMuted.opacity(0.6))
        }
        .onAppear {
            store.refreshV2Today()
            store.refreshStageState()
        }
    }
}

/// SL06 阶段主线小结：今天新学了什么、可独立完成什么、明天先练什么；批次完成不循环发题。
struct StageV2SummaryView: View {
    @EnvironmentObject var store: AppStore

    private func results(for plan: V2Plan?) -> [(step: V2PlanStep, result: StageSubmitResult, disputed: Bool)] {
        guard let plan else { return [] }
        var rows: [(V2PlanStep, StageSubmitResult, Bool)] = []
        for step in plan.queue where step.status == "done" {
            guard let aid = step.attemptID, let res = store.stageProgress?.submitResult(attemptID: aid) else { continue }
            let disputed = store.engine.learning.attempt(attemptId: aid)?.disputed ?? false
            rows.append((step, res, disputed))
        }
        return rows
    }

    var body: some View {
        let plan = store.stagePlanAdapter?.activeStagePlan() ?? store.v2Plan
        let queue = plan?.queue ?? []
        let doneSteps = queue.filter { $0.status == "done" }
        let rows = results(for: plan)
        let validRows = rows.filter { !$0.disputed && !$0.result.skipped && !$0.result.deviceFailure }
        let independent = validRows.filter { $0.result.classification == .independent && !$0.result.selfAssess }
        let assisted = validRows.filter { $0.result.classification == .assisted }
        let selfAssess = validRows.filter { $0.result.selfAssess }
        let retry = validRows.filter { $0.result.classification == .retry }
        let profile = store.stageProfile ?? store.stageProgress?.profile()
        let gate = profile.flatMap { store.stageCatalog?.gate(id: $0.currentGateID) }
        let nextPlanStep = plan?.nextStep()

        StageScaffold {
            StageHeaderView(
                eyebrow: "今日学习小结",
                title: "",
                subtitle: "看看今天学会了什么、哪些已经能独立做出来，以及接下来先练什么。",
                badge: "今日小结",
                showsTitle: false
            )

            VStack(alignment: .leading, spacing: 14) {
                Text("已完成 \(doneSteps.count) / \(queue.count) 项今日任务 · 计划时长 \(plan?.minutes ?? store.v2Budget) 分钟")
                    .font(Theme.titleFont)
                    .fixedSize(horizontal: false, vertical: true)
                if !rows.isEmpty {
                    V2Wrap(spacing: 8) {
                        StatusBadge(text: "独立答对 \(independent.count)")
                        StatusBadge(text: "借助辅助 \(assisted.count)", foreground: Theme.textPrimary, background: Theme.cardMuted)
                        StatusBadge(text: "自评对照 \(selfAssess.count)", foreground: Theme.textPrimary, background: Theme.cardMuted)
                        StatusBadge(text: "建议复练 \(retry.count)", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
                if let nextPlanStep {
                    Text("下一步：\(store.stagePlanAdapter?.stepTitle(nextPlanStep) ?? nextPlanStep.sourceID)")
                        .font(Theme.smallFont).foregroundStyle(Theme.accent)
                } else {
                    Label("今日任务已全部完成，不会再自动追加题目。可以回顾旧课或明天继续。", systemImage: "checkmark.circle.fill")
                        .font(Theme.smallFont).foregroundStyle(Theme.accent)
                        .fixedSize(horizontal: false, vertical: true)
                }
                V2Wrap(spacing: 12) {
                    Button("回今日学习") { store.selectV2Section(.today) }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.summary.backToday")
                    Button("继续下一项") { store.continueStageMainline() }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.summary.continueNext")
                    if let firstSec = gate?.requiredSections.first {
                        Button("回顾讲解") { store.openStageTeaching(sectionID: firstSec.id) }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("stage.summary.reviewOld")
                    }
                }
            }
            .cardStyle()

            VStack(alignment: .leading, spacing: 12) {
                Label("1. 今天新学了什么", systemImage: "sparkles").font(Theme.sectionFont).foregroundStyle(Theme.accent)
                let learnedToday = gate.flatMap { g in g.sections.filter { store.stageProgress?.sectionProgress(sectionID: $0.id)?.isLearned == true } } ?? []
                if learnedToday.isEmpty {
                    Text("今天还没有标记为已学的小节：完成本小节讲解与必修练习后会计入「已学」；正式独立验证另算。")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                } else {
                    ForEach(learnedToday.prefix(6)) { sec in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(sec.title).font(Theme.bodyFont).fontWeight(.semibold)
                            Text(sec.summary.isEmpty ? sec.objective : sec.summary).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .cardStyle()

            VStack(alignment: .leading, spacing: 12) {
                Label("2. 今天可以独立完成什么", systemImage: "checkmark.seal").font(Theme.sectionFont).foregroundStyle(Theme.accent)
                if independent.isEmpty {
                    Text("今日暂无「首次独立完成」的阶段回执。辅助完成、看提示后完成、自评与看答案后作答都不计入这一项。")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                } else {
                    ForEach(independent, id: \.result.attemptID) { row in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(store.stageCatalog?.item(id: row.result.itemID)?.prompt ?? row.result.itemID)
                                .font(Theme.smallFont).lineLimit(2)
                            Text(row.result.evidenceLabel).font(Theme.captionFont).foregroundStyle(Theme.accent)
                        }
                    }
                }
                Text("独立验证与长期掌握分开统计：当前可独立验证 \(store.stageSummary?.verifiedGateCount ?? 0) / \(store.stageSummary?.totalGates ?? 32) 关。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
            }
            .cardStyle()

            VStack(alignment: .leading, spacing: 12) {
                Label("3. 明天先练什么", systemImage: "sunrise").font(Theme.sectionFont).foregroundStyle(Theme.accent)
                if let nextSec = profile.flatMap({ store.stageCatalog?.section(id: $0.currentSectionID ?? "") }) ?? gate?.requiredSections.first {
                    Text("建议先练：\(nextSec.title)")
                        .font(Theme.bodyFont).fontWeight(.semibold)
                    Text(nextSec.reviewTip.isEmpty ? nextSec.objective : nextSec.reviewTip)
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("去练这一小节") { store.openStageSection(sectionID: nextSec.id) }.buttonStyle(LinkButtonStyle())
                } else {
                    Text("明天从当前关的第一个未完成必修小节继续。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                }
            }
            .cardStyle()

            if !doneSteps.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("今日已完成任务").font(Theme.sectionFont)
                    ForEach(doneSteps) { step in
                        VStack(alignment: .leading, spacing: 4) {
                            StagePlanStepRow(step: step, isNext: false)
                            if let row = rows.first(where: { $0.step.stepID == step.stepID }) {
                                Text(row.disputed ? "有异议 · 暂不计成绩" : row.result.evidenceLabel)
                                    .font(Theme.captionFont).foregroundStyle(row.disputed ? Theme.danger : Theme.textSecondary)
                                    .padding(.leading, 6)
                            }
                        }
                    }
                }
                .cardStyle()
            }

            V2Wrap(spacing: 14) {
                Button("去阶段学习总览") { store.goToRoot(.stageLearning) }.buttonStyle(LinkButtonStyle())
                Button("查看当前关复习任务") { store.openStageGate(profile?.currentGateID ?? "G01") }.buttonStyle(LinkButtonStyle())
            }
        }
        .onAppear { store.refreshStageState() }
    }
}
