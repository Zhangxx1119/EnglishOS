import SwiftUI
import EnglishOSCore

/// 关卡详情：学习目标与主行动在前，小节列表先讲后练，位置/起点/跳过设置收进折叠区。
struct StageGateDetailView: View {
    @EnvironmentObject var store: AppStore
    let gateID: String

    @State private var checkRequest: StageCheckSetupRequest?
    @State private var showSkipSheet = false
    @State private var confirmStartHere = false
    @State private var confirmSetCurrent = false
    @State private var positionExpanded = false
    @State private var checkRuleExpanded = false

    private var gate: StageGate? { store.stageCatalog?.gate(id: gateID) }
    private var profile: StageProfileState? { store.stageProfile ?? store.stageProgress?.profile() }

    var body: some View {
        StageScaffold {
            if let gate, let catalog = store.stageCatalog {
                let gp = store.stageProgress?.gateProgress(gateID: gateID)
                heroCard(gate, gp: gp)

                if gate.id == "G04" {
                    StageStarter300Panel()
                } else if gate.id == "G28" {
                    StageG28GoalsPanel()
                } else if let notice = boundaryNotice(gateID: gate.id) {
                    boundaryCard(notice, gateID: gate.id)
                }

                sectionsCard(gate)
                positionDisclosure(gate, gp: gp)
                checkCard(gate)
                reviewCard(gate)
                neighborBar(gate, catalog: catalog)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text("未找到该关卡").font(Theme.sectionFont)
                    Button("回到阶段学习") { store.goToRoot(.stageLearning) }.buttonStyle(PrimaryButtonStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
        }
        .sheet(item: $checkRequest) { req in
            StageCheckSetupSheet(request: req).environmentObject(store)
        }
        .sheet(isPresented: $showSkipSheet) {
            StageSkipReasonSheet(gateID: gateID, onSubmit: { reason in
                store.skipStageGate(gateID, reason: reason)
            })
            .environmentObject(store)
        }
        .onAppear {
            store.refreshStageState()
            store.refreshV2Notes()
        }
    }

    private func heroCard(_ gate: StageGate, gp: StageGateProgress?) -> some View {
        let learned = gp?.learnedRequiredSectionCount ?? 0
        let required = gp?.requiredSectionCount ?? gate.requiredSections.count
        let progressValue = required > 0 ? min(1, max(0, Double(learned) / Double(required))) : 0
        let isCurrent = profile?.currentGateID == gate.id
        let isBrowsing = profile?.browseGateID == gate.id

        return VStack(alignment: .leading, spacing: 14) {
            V2Wrap(spacing: 8) {
                Text("第 \(gate.order) 关 · \(store.stageCatalog?.stage(id: gate.stageId)?.name ?? "阶段学习")")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                if gate.isFoundationFocus { StatusBadge(text: "基础关") }
                if isCurrent { StatusBadge(text: "当前关", foreground: Theme.accent, background: Theme.mintSoft) }
                if gp?.isVerified == true { StatusBadge(text: "已验证") }
                if gp?.previewCheckPassed == true {
                    StatusBadge(text: "预览自测达标（非正式验证）", foreground: Theme.amberText, background: Theme.amberBg)
                }
                if gp?.isSkipped == true && !isCurrent {
                    StatusBadge(text: "已略过（不计为已学会）", foreground: Theme.textSecondary, background: Theme.cardMuted)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(gate.title)
                    .font(.system(size: 24, weight: .bold)).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("学习目标：\(gate.application.isEmpty ? gate.rule : gate.application)")
                    .font(Theme.bodyFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("必修小节 \(learned)/\(required)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                ProgressView(value: progressValue).tint(Theme.accent)
            }

            V2Wrap(spacing: 12) {
                Button(isCurrent || learned > 0 ? "继续学习" : "开始学习", systemImage: "play.fill") {
                    if isCurrent {
                        store.continueStageMainline()
                    } else {
                        store.openStageSection(sectionID: targetSectionID(gate))
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .controlSize(.large)
                .accessibilityIdentifier("stage.detail.learn")

                Button("5 分钟快练", systemImage: "bolt") { store.startStageQuickPractice(gateID: gate.id) }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("stage.detail.quickPractice")
            }

            if isBrowsing && !isCurrent {
                HStack(spacing: 8) {
                    Text("正在浏览此关，不会改动你的当前学习位置。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    Button("退出浏览") { store.clearStageBrowse() }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.detail.clearBrowse")
                }
            }

            if !gate.example.en.isEmpty {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("本关例句").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        Text(gate.example.en).font(Theme.bodyFont).fontWeight(.medium).foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(gate.example.zh).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    Button { store.playSentenceText(gate.example.en) } label: {
                        Image(systemName: "speaker.wave.2.fill").font(.system(size: 15)).foregroundStyle(Theme.accent)
                            .frame(width: 36, height: 36).background(Theme.mintSoft).clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help("听示范朗读")
                    .accessibilityLabel("示范朗读本关例句（不计听力证据）")
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .cardStyle(padding: 22)
    }

    private func targetSectionID(_ gate: StageGate) -> String {
        for sec in gate.sections {
            if store.stageProgress?.sectionProgress(sectionID: sec.id)?.isLearned != true {
                return sec.id
            }
        }
        return gate.sections.first?.id ?? ""
    }

    private func positionDisclosure(_ gate: StageGate, gp: StageGateProgress?) -> some View {
        DisclosureGroup(isExpanded: $positionExpanded) {
            VStack(alignment: .leading, spacing: 12) {
                Text("以下操作只调整你的学习位置或略过标记，不会清空已学记录。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                V2Wrap(spacing: 10) {
                    Button("仅浏览此关") { store.browseStageGate(gate.id) }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.detail.browse")
                    if profile?.browseGateID != nil {
                        Button("退出浏览标记") { store.clearStageBrowse() }
                            .buttonStyle(LinkButtonStyle())
                            .accessibilityIdentifier("stage.detail.clearBrowse")
                    }
                    Button("设为当前关") { confirmSetCurrent = true }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.detail.setCurrent")
                    Button("从这里开始…") { confirmStartHere = true }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.detail.startHere")
                    if gp?.isSkipped == true {
                        Button("撤销略过") { store.unskipStageGate(gate.id) }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("stage.detail.unskip")
                    } else {
                        Button("略过此关…") { showSkipSheet = true }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("stage.detail.skip")
                    }
                }

                if confirmSetCurrent {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("设为当前关？").font(Theme.sectionFont)
                        Text("只把当前学习位置移到「\(gate.title)」，不批量标记前面关为已学，也不自动略过它们。")
                            .font(Theme.smallFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 12) {
                            Button("设为当前关") { confirmSetCurrent = false; store.setStageCurrentGate(gate.id) }
                                .buttonStyle(PrimaryButtonStyle())
                                .accessibilityIdentifier("stage.detail.setCurrent.confirm")
                            Button("取消") { confirmSetCurrent = false }
                                .buttonStyle(SecondaryButtonStyle())
                                .accessibilityIdentifier("stage.detail.setCurrent.cancel")
                        }
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.mintSoft.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if confirmStartHere {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("从「\(gate.title)」开始？").font(Theme.sectionFont)
                        Text(gate.order <= 1 ? "从第 1 关开始不会略过任何关卡，直接定位到第 1 关并保留已有进度。" : "前面未学且未验证的关会标为「略过」（不计为已学会，之后仍可逐关撤销）；已学或已验证的关不受影响。")
                            .font(Theme.smallFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                        V2Wrap(spacing: 12) {
                            Button("确认从这里开始") { confirmStartHere = false; store.startStageHere(gate.id) }
                                .buttonStyle(PrimaryButtonStyle())
                                .accessibilityIdentifier("stage.detail.startHere.confirm")
                            Button("取消") { confirmStartHere = false }
                                .buttonStyle(SecondaryButtonStyle())
                                .accessibilityIdentifier("stage.detail.startHere.cancel")
                        }
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.mintSoft.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 10))
                }

                if let gp, gp.isSkipped, !gp.skipReason.isEmpty {
                    Text("略过备注：\(gp.skipReason)")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, 10)
        } label: {
            Label("调整起点、略过或仅浏览", systemImage: "slider.horizontal.3")
                .font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.textSecondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 14)
    }

    private func boundaryNotice(gateID: String) -> String? {
        switch gateID {
        case "G29": return "本关训练阅读认读：文章只作为阅读材料展示，不播放音频、不计听力成绩。"
        case "G30": return "本关部分听力题尚未交付音频：可先开启文字辅助练习（记为辅助完成）或换题；点喇叭听示范朗读只作示范，不充当听力材料。"
        case "G31": return "本关练习口语起步：只有你点击「开始录音」才会请求麦克风权限；录音只存在本机供你回听，不出发音分数。不方便开口或没有麦克风时，可用文字作答对照自评（不计独立开口）。"
        case "G32": return "本关训练工作场景表达：对话按阅读材料展示（不计听力）；自由表达采用参考要点对照自评，结果标为自评，不计正式独立验证。"
        default: return nil
        }
    }

    private func boundaryCard(_ text: String, gateID: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("本关学习说明", systemImage: "info.circle.fill").font(Theme.sectionFont).foregroundStyle(Theme.accent)
            Text(text).font(Theme.smallFont).foregroundStyle(Theme.textPrimary).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(fill: Theme.mintSoft.opacity(0.3))
    }

    private func sectionsCard(_ gate: StageGate) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("小节学习（先讲解再练习）").font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("共 \(gate.sections.count) 节").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
            ForEach(Array(gate.sections.enumerated()), id: \.element.id) { index, sec in
                StageGateSectionRow(section: sec, index: index)
            }
        }
        .cardStyle(padding: 18)
    }

    private func checkCard(_ gate: StageGate) -> some View {
        let gateApproved = gate.checkItems.filter(\.isApprovedForFormalCheck).count
        let gateHistory = store.stageChecks?.history(scope: .gate, scopeID: gate.id, limit: 5) ?? []
        let runningGate = store.stageChecks?.inProgressSession(scope: .gate, scopeID: gate.id, mode: nil)
        return VStack(alignment: .leading, spacing: 12) {
            Text("学习检查").font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.textPrimary)
            Text("学完小节后来检验一下。关卡检查 5 题需答对 4 题且关键应用题全对；预览自测用于摸底，正式验证要求题目已审校且证据完整。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            V2Wrap(spacing: 10) {
                Button("关卡检查…") {
                    checkRequest = StageCheckSetupRequest(gateID: gate.id, initialScope: .gate)
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("stage.detail.gateCheck")

                Button("阶段检查…") {
                    checkRequest = StageCheckSetupRequest(gateID: gate.id, initialScope: .stage)
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.detail.stageCheck")

                Button("跳级检查…") {
                    checkRequest = StageCheckSetupRequest(gateID: gate.id, initialScope: .gate, initialSkipLevel: true)
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.detail.skipCheck")
            }
            if let running = runningGate {
                Button("继续未完成的检查（已准备 \(running.itemIDs.count)/\(running.requiredTotal) 题）") {
                    store.openStageCheck(sessionID: running.sessionID)
                }
                .buttonStyle(LinkButtonStyle())
            }

            DisclosureGroup(isExpanded: $checkRuleExpanded) {
                Text("本关题库共 \(gate.checkItems.count) 道，其中已审校且符合正式条件 \(gateApproved) 道。若正式题目或音频不足，会明确显示「暂不能验证，可继续学习」，不会降低达标线，也不会拿未审题或未交付音频的题凑数。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            } label: {
                Text("正式检查规则与题量说明").font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
            }

            if !gateHistory.isEmpty {
                Divider()
                Text("最近检查记录").font(Theme.smallFont).fontWeight(.semibold)
                ForEach(gateHistory, id: \.sessionID) { s in
                    StageCheckHistoryRow(info: s)
                }
            }
        }
        .cardStyle(padding: 18)
    }

    private func reviewCard(_ gate: StageGate) -> some View {
        let tasks = (store.stageProgress?.stageReviewTasks() ?? []).filter { task in gate.sections.contains(where: { $0.id == task.targetId }) }
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("复习巩固").font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.textPrimary)
                Spacer()
                Button("回阶段总览") { store.goToRoot(.stageLearning) }.buttonStyle(LinkButtonStyle())
            }
            if tasks.isEmpty {
                Text("暂无待复习任务。完成练习后系统会按掌握情况安排复习，也可以在小节里手动加入今日复习。")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(tasks, id: \.id) { t in
                    VStack(alignment: .leading, spacing: 6) {
                        Text((t.questionHint ?? "").isEmpty ? (store.stageCatalog?.section(id: t.targetId)?.title ?? t.targetId) : (t.questionHint ?? t.targetId))
                            .font(Theme.smallFont).fontWeight(.semibold)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Text("到期 \(t.dueDay)").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                            Spacer()
                            Button("去复习") { store.openStageReviewSection(sectionID: t.targetId) }
                                .buttonStyle(LinkButtonStyle())
                            Button("标为已复习") {
                                try? store.stageProgress?.completeReviewTask(id: t.id)
                                store.refreshStageState()
                                store.refreshReviewQueue()
                            }
                            .buttonStyle(LinkButtonStyle())
                        }
                    }
                    .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .cardStyle(padding: 18)
    }

    private func neighborBar(_ gate: StageGate, catalog: StageCatalog) -> some View {
        V2Wrap(spacing: 12) {
            if let prev = catalog.previousGate(beforeGateID: gate.id) {
                Button("上一关：\(prev.title)") { store.openStageGate(prev.id) }.buttonStyle(SecondaryButtonStyle())
            }
            Button("返回学习路线") { store.goToRoot(.stageLearning) }.buttonStyle(LinkButtonStyle())
            if let next = catalog.nextGate(afterGateID: gate.id) {
                Button("下一关：\(next.title)") { store.openStageGate(next.id) }.buttonStyle(SecondaryButtonStyle())
            }
        }
    }
}

struct StageCheckHistoryRow: View {
    @EnvironmentObject var store: AppStore
    let info: StageCheckSessionInfo

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text("\(info.scope.titleText) · \(info.mode.title)\(info.isSkipLevel ? " · 跳级" : "") · \(info.status.title)")
                    .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                Text(subtitle).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Button(info.status == .inProgress ? "继续" : "查看") { store.openStageCheck(sessionID: info.sessionID) }
                .buttonStyle(LinkButtonStyle())
        }
        .padding(10).frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var subtitle: String {
        if let r = info.result ?? store.stageChecks?.loadResult(sessionID: info.sessionID) {
            return "答对 \(r.correctCount)/\(r.requiredTotal)（需 ≥\(r.requiredCorrect)）· \(r.evidenceLabel)"
        }
        return "已准备 \(info.itemIDs.count)/\(info.requiredTotal) 题"
    }
}

private extension StageCheckScope {
    var titleText: String { self == .gate ? "关卡检查" : "阶段检查" }
}

struct StageGateSectionRow: View {
    @EnvironmentObject var store: AppStore
    let section: StageSection
    var index: Int = 0

    var body: some View {
        let sp = store.stageProgress?.sectionProgress(sectionID: section.id)
        let hasNote = !store.savedNoteBody(kind: .stageSection, refID: section.id).isEmpty
        let isLearned = sp?.isLearned == true
        let teachingDone = sp?.teachingCompleted == true

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle().fill(isLearned ? Theme.accent : (teachingDone ? Theme.mintSoft : Theme.cardMuted))
                        .frame(width: 28, height: 28)
                    if isLearned {
                        Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Color.white)
                    } else {
                        Text("\(index + 1)").font(.system(size: 13, weight: .semibold)).foregroundStyle(teachingDone ? Theme.accent : Theme.textSecondary)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(section.title).font(Theme.bodyFont).fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                        Text(section.isRequired ? "必修" : "选修").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        Spacer(minLength: 4)
                        Text(isLearned ? "已学完" : (teachingDone ? "讲解已看 · 待练习" : "未开始"))
                            .font(Theme.captionFont).foregroundStyle(isLearned ? Theme.accent : Theme.textSecondary)
                            .fixedSize()
                    }
                    Text(section.objective.isEmpty ? section.topic : section.objective)
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                }
            }

            HStack(spacing: 14) {
                if isLearned {
                    Button("再学一遍") { store.openStageSection(sectionID: section.id) }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.section.practice.\(section.id)")
                } else {
                    Button(teachingDone ? "继续学习" : "开始学习") { store.openStageSection(sectionID: section.id) }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.section.practice.\(section.id)")
                }

                Button("讲义") {
                    store.openStageTeaching(sectionID: section.id)
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.section.teaching.\(section.id)")

                Button(hasNote ? "笔记" : "记笔记") {
                    store.v2NoteEditor = store.noteTarget(kind: .stageSection, refID: section.id)
                }
                .buttonStyle(LinkButtonStyle())
                .accessibilityIdentifier("stage.section.note.\(section.id)")

                Button("加入复习") {
                    _ = try? store.stageProgress?.addSectionReviewTask(sectionID: section.id)
                    store.refreshStageState()
                    store.refreshReviewQueue()
                    store.showToast("已加入今日复习（不改词书复习计划）")
                }
                .buttonStyle(LinkButtonStyle())
            }
            .font(Theme.smallFont)
            .padding(.leading, 40)

            if let sp, sp.practiceAnsweredCount > 0 {
                Text("练习进度 \(sp.practiceAnsweredCount)/\(sp.practiceTotalCount)")
                    .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                    .padding(.leading, 40)
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted.opacity(0.65)).clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .contain)
    }
}
