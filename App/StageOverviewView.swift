import SwiftUI
import EnglishOSCore

/// 阶段学习总览：现在学到哪 + 一个醒目的继续学习主按钮；路线按阶段折叠浏览，统计口径收进底部折叠区。
struct StageOverviewView: View {
    @EnvironmentObject var store: AppStore
    @State private var expandedStages: Set<String> = []
    @State private var didInitExpansion = false
    @State private var showStartPicker = false
    @State private var checkRequest: StageCheckSetupRequest?
    @State private var statsExpanded = false

    private var profile: StageProfileState? { store.stageProfile ?? store.stageProgress?.profile() }

    var body: some View {
        StageScaffold {
            if let error = store.stageLoadError {
                errorCard(error)
            } else if let catalog = store.stageCatalog, let profile {
                heroCard(profile, catalog: catalog)
                if !profile.started {
                    newUserCard(profile)
                } else if profile.suggestsFoundation {
                    legacySuggestionCard
                }
                mainlineBar(profile)
                routeSection(catalog, profile: profile)
                statsDisclosure
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("课程内容暂未就绪").font(Theme.sectionFont)
                    Text("请确认阶段课程资源已随应用打包。你仍可正常使用今日学习与经典模式。")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    Button("回到今日学习") { store.goToRoot(.v2Today) }.buttonStyle(PrimaryButtonStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
        }
        .sheet(isPresented: $showStartPicker) {
            StageStartPickerSheet().environmentObject(store)
        }
        .sheet(item: $checkRequest) { req in
            StageCheckSetupSheet(request: req).environmentObject(store)
        }
        .onAppear {
            store.refreshStageState()
            if !didInitExpansion {
                expandedStages = [profile?.currentStageID ?? store.stageCatalog?.stages.first?.id ?? "S01"]
                didInitExpansion = true
            }
        }
    }

    private func errorCard(_ error: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("内容加载提示", systemImage: "exclamationmark.triangle.fill").font(Theme.sectionFont).foregroundStyle(Theme.amberText)
            Text(error).font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Button("返回今日学习") { store.goToRoot(.v2Today) }.buttonStyle(SecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func heroCard(_ profile: StageProfileState, catalog: StageCatalog) -> some View {
        let stage = catalog.stage(id: profile.currentStageID)
        let gate = catalog.gate(id: profile.currentGateID)
        let gp = store.stageProgress?.gateProgress(gateID: profile.currentGateID)
        let learned = gp?.learnedRequiredSectionCount ?? 0
        let required = max(1, gp?.requiredSectionCount ?? gate?.requiredSections.count ?? 1)
        let progressValue = min(1, max(0, Double(learned) / Double(required)))

        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                StatusBadge(text: stage.map { st in "第 \((catalog.stages.firstIndex(where: { s in s.id == st.id }) ?? 0) + 1) 阶段 · \(st.name)" } ?? "阶段学习")
                if gp?.isVerified == true {
                    StatusBadge(text: "本关已验证", foreground: Theme.accent, background: Theme.mintSoft)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(gate.map { "\($0.title)" } ?? profile.currentGateID)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(gate.map { $0.rule.isEmpty ? $0.application : $0.rule } ?? "")
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("本关必修进度 \(learned)/\(gp?.requiredSectionCount ?? gate?.requiredSections.count ?? 0)")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Text("下一步：\((store.stageSummary ?? store.stageProgress?.overviewSummary())?.nextActionText ?? "继续学习")")
                        .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        .lineLimit(2).multilineTextAlignment(.trailing)
                }
                ProgressView(value: progressValue)
                    .tint(Theme.accent)
            }

            V2Wrap(spacing: 12) {
                Button("继续学习", systemImage: "play.fill") { store.continueStageMainline() }
                    .buttonStyle(PrimaryButtonStyle())
                    .controlSize(.large)
                    .accessibilityIdentifier("stage.overview.continue")
                Button("5 分钟快练", systemImage: "bolt") { store.startStageQuickPractice(gateID: profile.currentGateID) }
                    .buttonStyle(SecondaryButtonStyle())
                    .controlSize(.large)
                    .accessibilityIdentifier("stage.overview.quickPractice")
            }

            if let browse = profile.browseGateID, browse != profile.currentGateID {
                HStack(spacing: 8) {
                    Text("正在浏览「\(catalog.gate(id: browse)?.title ?? "其他关卡")」，你的学习进度未改变。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    Button("退出浏览") { store.clearStageBrowse() }.buttonStyle(LinkButtonStyle())
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Theme.mintSoft.opacity(0.85), Theme.card],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.accent.opacity(0.2), lineWidth: 1))
    }

    private func mainlineBar(_ profile: StageProfileState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Label(profile.isFoundationMainline ? "今日计划已使用阶段主线" : "当前使用教材主线", systemImage: profile.isFoundationMainline ? "checkmark.circle.fill" : "book.closed")
                    .font(Theme.smallFont).fontWeight(.medium)
                    .foregroundStyle(profile.isFoundationMainline ? Theme.accent : Theme.textSecondary)
                Spacer(minLength: 8)
                if profile.isFoundationMainline {
                    Button("切回教材主线…") { store.showStageSwitchBackConfirm = true }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.mainline.switchBack")
                } else {
                    Button("设为今日主线（先看预览）…") { store.previewStageSwitch() }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.mainline.previewSwitch")
                }
            }
            if profile.isFoundationMainline {
                Text("切回教材主线会恢复之前的课次、时长预算与历史计划，已学进度都会保留。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private var legacySuggestionCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("想按阶段重新打基础？", systemImage: "sparkles").font(Theme.sectionFont).foregroundStyle(Theme.accent)
            Text("可以先浏览路线，或先用自测检查会多少；只有你确认切换后才会改变今日计划。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            V2Wrap(spacing: 12) {
                Button("查看切换预览") { store.previewStageSwitch() }.buttonStyle(PrimaryButtonStyle())
                Button("先看看第 1 关") { store.browseStageGate("G01") }.buttonStyle(SecondaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(fill: Theme.mintSoft.opacity(0.35))
    }

    private func newUserCard(_ profile: StageProfileState) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("第一次学习？从这里开始").font(Theme.sectionFont)
            Text("推荐从第 1 关按顺序学起，每小节都是先讲解再练习。如果你已经有基础，也可以自选起点或先做自测。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            V2Wrap(spacing: 12) {
                Button("从第 1 关开始") {
                    store.startStageHere("G01")
                    store.openStageGate("G01")
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("stage.newuser.startG01")

                Button("自选起点") { showStartPicker = true }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("stage.newuser.pickStart")

                Button("先测测我会多少") {
                    checkRequest = StageCheckSetupRequest(gateID: profile.currentGateID, initialScope: .gate)
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.newuser.checkMe")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func routeSection(_ catalog: StageCatalog, profile: StageProfileState) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("学习路线").font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textPrimary)
                Text("共 \(catalog.stages.count) 个阶段 · \(catalog.gates.count) 关")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                Spacer()
                Button(expandedStages.count >= catalog.stages.count ? "全部收起" : "展开全部") {
                    if expandedStages.count >= catalog.stages.count {
                        expandedStages.removeAll()
                    } else {
                        expandedStages = Set(catalog.stages.map(\.id))
                    }
                }
                .buttonStyle(LinkButtonStyle())
            }
            ForEach(Array(catalog.stages.enumerated()), id: \.element.id) { index, stage in
                stageDisclosure(stage, index: index, catalog: catalog)
            }
        }
    }

    private func stageDisclosure(_ stage: StageStage, index: Int, catalog: StageCatalog) -> some View {
        let isOpen = expandedStages.contains(stage.id)
        let isCurrentStage = profile?.currentStageID == stage.id
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                if expandedStages.contains(stage.id) { expandedStages.remove(stage.id) }
                else { expandedStages.insert(stage.id) }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isOpen ? "chevron.down" : "chevron.right")
                        .font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.textSecondary)
                        .frame(width: 14)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text("第 \(index + 1) 阶段 · \(stage.name)").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
                            if isCurrentStage {
                                StatusBadge(text: "当前阶段")
                            }
                        }
                        if !stage.objective.isEmpty {
                            Text(stage.objective).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                                .lineLimit(2).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 12)
                    Text("\(stage.gateIds.count) 关")
                        .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                        .fixedSize()
                }
                .padding(16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("stage.stageDisclosure.\(stage.id)")
            .accessibilityValue("共 \(stage.gateIds.count) 关")

            if isOpen {
                Divider().padding(.horizontal, 16)
                VStack(spacing: 8) {
                    ForEach(catalog.gates(inStage: stage.id)) { gate in
                        StageGateRowCard(gate: gate, gp: store.stageProgress?.gateProgress(gateID: gate.id))
                    }
                }
                .padding(12)
            }
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(isCurrentStage ? Theme.accent.opacity(0.35) : Theme.border, lineWidth: 1))
    }

    private var statsDisclosure: some View {
        let s = store.stageSummary ?? store.stageProgress?.overviewSummary()
        return DisclosureGroup(isExpanded: $statsExpanded) {
            VStack(alignment: .leading, spacing: 10) {
                V2Wrap(spacing: 12) {
                    statChip(title: "已学必修小节", value: "\(s?.learnedRequiredSections ?? 0)/\(s?.totalRequiredSections ?? 0)")
                    statChip(title: "已学完关卡", value: "\(s?.learnedGateCount ?? 0)/\(s?.totalGates ?? 32)")
                    statChip(title: "正式验证达标", value: "\(s?.verifiedGateCount ?? 0)/\(s?.totalGates ?? 32)")
                    statChip(title: "预览自测参考", value: "\(s?.previewCheckPassedGateCount ?? 0) 关")
                }
                Text("正式验证只由审校合格、带齐证据的正式检查授予；预览自测仅作参考。略过的关卡不计为已学会，撤销略过后可正常补学。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if s?.totalCheckItems ?? 0 > 0 {
                    Text("正式检查题审校进度：题库共 \(s?.totalCheckItems ?? 0) 道，其中已审校且符合正式条件 \(s?.approvedCheckItemCount ?? 0) 道。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, 10)
        } label: {
            Label("学习统计与验证说明", systemImage: "chart.bar")
                .font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 16)
    }

    private func statChip(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            Text(value).font(.system(size: 17, weight: .semibold)).foregroundStyle(Theme.textPrimary)
        }
        .padding(10)
        .frame(width: 160, alignment: .leading)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct StageGateRowCard: View {
    @EnvironmentObject var store: AppStore
    let gate: StageGate
    let gp: StageGateProgress?

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(gate.title).font(Theme.bodyFont).fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                    if gp?.isCurrent == true { StatusBadge(text: "当前关") }
                    else if gp?.isBrowse == true { StatusBadge(text: "浏览中", foreground: Theme.textSecondary, background: Theme.cardMuted) }
                }
                let subtitle = gate.rule.isEmpty ? gate.application : gate.rule
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                }
                let done = gp?.learnedRequiredSectionCount ?? 0
                let total = gp?.requiredSectionCount ?? gate.requiredSections.count
                Text(done > 0 ? "必修小节已学 \(done)/\(total)" : "共 \(gate.sections.count) 个小节")
                    .font(Theme.captionFont).foregroundStyle(done > 0 ? Theme.accent : Theme.textTertiary)
            }
            Spacer(minLength: 8)
            HStack(spacing: 8) {
                Button("浏览") { store.browseStageGate(gate.id) }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("stage.gate.browse.\(gate.id)")
                Button("详情") { store.openStageGate(gate.id) }
                    .buttonStyle(LinkButtonStyle())
                    .accessibilityIdentifier("stage.gate.detail.\(gate.id)")
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(gp?.isCurrent == true ? Theme.mintSoft.opacity(0.5) : Theme.cardMuted.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}
