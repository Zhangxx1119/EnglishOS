import SwiftUI
import EnglishOSCore

struct StageCheckSetupRequest: Identifiable {
    let id = UUID()
    let gateID: String
    var initialScope: StageCheckScope = .gate
    var initialSkipLevel: Bool = false
}

struct StageSwitchPreviewSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var detailsExpanded = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("设为今日主线").font(Theme.titleFont)
                    Spacer()
                    Button("关闭", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly).buttonStyle(.plain)
                        .accessibilityLabel("关闭")
                }
                if let preview = store.stageSwitchPreview {
                    Text("确认后今天按「阶段学习」安排任务（从「\(preview.targetGateTitle)」接着学），现在还没有改动任何进度。")
                        .font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 10) {
                        previewRow("今天已完成的步骤", value: "\(preview.preservedCompleted.count) 项会直接保留", color: Theme.accent)
                        previewRow("未提交的学习草稿", value: "\(preview.continuableDraftCount) 条全部保留，不会丢失", color: Theme.textPrimary)
                        previewRow("暂缓的旧听力 / 口语复习", value: "\(preview.deferredListeningReviewCount + preview.deferredSpeakingReviewCount) 项（到期日不变，切回教材后恢复）", color: Theme.amberText)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))

                    DisclosureGroup(isExpanded: $detailsExpanded) {
                        VStack(alignment: .leading, spacing: 8) {
                            previewRow("暂缓的教材步骤", value: "\(preview.deferredUnfinished.count) 项（切回教材主线时恢复）", color: Theme.amberText)
                            previewRow("恢复教材时的原设置", value: "课次 \(preview.preservedV2Lesson.isEmpty ? "默认" : preview.preservedV2Lesson) · 预算 \(preview.preservedBudget) 分钟 · 日预算 \(preview.preservedDayBudget) 分钟 · 静默 \(preview.preservedQuiet ? "开" : "关")", color: Theme.textSecondary)
                            ForEach(preview.preservedCompleted) { s in
                                Text("保留：\(s.title)").font(Theme.captionFont).foregroundStyle(Theme.accent)
                            }
                            ForEach(preview.deferredUnfinished) { s in
                                Text("暂缓：\(s.title)").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                            }
                        }
                        .padding(.top, 8)
                    } label: {
                        Text("查看受影响步骤与原设置明细").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    }

                    if store.recorder.isRecording || store.stageRecordingURL != nil {
                        Text("当前有正在进行的录音：切换时会先安全停止，未提交的录音不计入口语成绩。")
                            .font(Theme.smallFont).foregroundStyle(Theme.danger)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    HStack {
                        Spacer()
                        Button("取消") { dismiss() }.buttonStyle(SecondaryButtonStyle())
                        Button("确认使用阶段主线") {
                            dismiss()
                            store.confirmStageSwitch()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.switch.confirm")
                    }
                } else {
                    Text("预览数据为空").foregroundStyle(Theme.textSecondary)
                }
            }
            .padding(26)
        }
        .frame(width: 640, height: 580)
        .background(Theme.card)
    }

    private func previewRow(_ title: String, value: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(title).font(Theme.smallFont).foregroundStyle(Theme.textPrimary).frame(width: 168, alignment: .leading)
            Text(value).font(Theme.smallFont).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 2)
    }
}

struct StageSwitchBackConfirmSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("切回教材主线？").font(Theme.titleFont)
            if let snap = store.stageProfile?.textbookSnapshot {
                Text("将恢复切到阶段学习前的教材进度与设置：课次 \(snap.v2Lesson.isEmpty ? "默认" : snap.v2Lesson)、时长 \(snap.v2Budget) 分钟（日预算 \(snap.dayBudgetMinutes) 分钟）、静默 \(snap.v2Quiet ? "开" : "关")。")
                    .font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("将切回教材主线，并按当前教材进度生成今日计划。")
                    .font(Theme.bodyFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("在阶段学习里已经学过的小节、笔记和作答记录都会保留，不会清除。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button("取消") { dismiss() }.buttonStyle(SecondaryButtonStyle())
                Button("切回教材主线") {
                    dismiss()
                    store.confirmStageSwitchBack()
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("stage.switchBack.confirm")
            }
        }
        .padding(26)
        .frame(width: 540)
        .background(Theme.card)
    }
}

struct StageStartPickerSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("选择从哪里开始学").font(Theme.titleFont)
                Spacer()
                Button("关闭", systemImage: "xmark") { dismiss() }
                    .labelStyle(.iconOnly).buttonStyle(.plain)
                    .accessibilityLabel("关闭")
            }
            Text("只想先看看内容点「先浏览」；确定从某一关正式学起点「从这里开始」：前面未学且未验证的关会标为略过（不算已学会，可撤销），已学或已验证的关不受影响；从第 1 关开始则不略过任何关。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(store.stageCatalog?.gates ?? []) { gate in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("第 \(gate.order) 关 · \(gate.title)").font(.system(size: 14, weight: .semibold))
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(gate.topics.prefix(2).joined(separator: " · ")).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 8)
                            Button("先浏览") { dismiss(); store.browseStageGate(gate.id) }.buttonStyle(LinkButtonStyle())
                            Button("从这里开始") {
                                dismiss()
                                store.startStageHere(gate.id)
                                store.navigate(to: .stageGate(gate.id))
                            }
                            .buttonStyle(SecondaryButtonStyle())
                        }
                        .padding(12)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 640, height: 560)
        .background(Theme.card)
    }
}

struct StageSkipReasonSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var store: AppStore
    let gateID: String
    let onSubmit: (String) -> Bool
    @State private var reason = ""
    @State private var error: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("略过「\(store.stageCatalog?.gate(id: gateID)?.title ?? "此关")」").font(Theme.titleFont)
            Text("略过只表示你这次先不学这一关，不会算作已学会或已掌握。之后随时可以取消略过。")
                .font(Theme.bodyFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("简单写一句原因（如：之前学过、工作中暂不涉及）").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            TextEditor(text: $reason)
                .font(Theme.bodyFont)
                .frame(height: 96)
                .padding(6)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityIdentifier("stage.skip.reason")
            if let error { Text(error).font(Theme.smallFont).foregroundStyle(Theme.danger) }
            HStack {
                Spacer()
                Button("取消") { dismiss() }.buttonStyle(SecondaryButtonStyle())
                Button("确认略过") {
                    if onSubmit(reason) { dismiss() }
                    else { error = "请简单填写略过原因。" }
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("stage.skip.confirm")
            }
        }
        .padding(26)
        .frame(width: 520)
        .background(Theme.card)
    }
}

struct StageCheckSetupSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let request: StageCheckSetupRequest

    @State private var scope: StageCheckScope
    @State private var mode: StageCheckMode
    @State private var isSkipLevel: Bool
    @State private var selectedGateID: String
    @State private var selectedStageID: String
    @State private var rulesExpanded = false

    init(request: StageCheckSetupRequest) {
        self.request = request
        _scope = State(initialValue: request.initialScope)
        _mode = State(initialValue: .preview)
        _isSkipLevel = State(initialValue: request.initialSkipLevel)
        _selectedGateID = State(initialValue: request.gateID)
        _selectedStageID = State(initialValue: Self.storeInitialStageID(request.gateID))
    }

    private static let stageEndGateNumbers = [3, 5, 7, 13, 20, 25, 27, 28, 30, 32]

    private static func storeInitialStageID(_ gateID: String) -> String {
        let num = Int(gateID.dropFirst()) ?? 1
        let idx = stageEndGateNumbers.firstIndex(where: { num <= $0 }) ?? (stageEndGateNumbers.count - 1)
        return String(format: "S%02d", idx + 1)
    }

    private var effectiveScopeID: String {
        scope == .gate ? selectedGateID : selectedStageID
    }

    private var inProgress: StageCheckSessionInfo? {
        store.stageChecks?.inProgressSession(scope: scope, scopeID: effectiveScopeID, mode: nil)
    }

    private var checkItemCountInScope: Int {
        guard let catalog = store.stageCatalog else { return 0 }
        if scope == .gate {
            return catalog.gate(id: selectedGateID)?.checkItems.count ?? 0
        }
        return catalog.gates(inStage: selectedStageID).reduce(0) { $0 + $1.checkItems.count }
    }

    private var approvedCountInScope: Int {
        guard let catalog = store.stageCatalog else { return 0 }
        let items: [StageItem]
        if scope == .gate { items = catalog.gate(id: selectedGateID)?.checkItems ?? [] }
        else { items = catalog.gates(inStage: selectedStageID).flatMap(\.checkItems) }
        return items.filter(\.isApprovedForFormalCheck).count
    }

    private var requiredTotal: Int { scope == .gate ? 5 : 10 }
    private var requiredCorrect: Int { scope == .gate ? 4 : 8 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(isSkipLevel ? "跳级检查" : (scope == .gate ? "关卡检查" : "阶段检查")).font(Theme.titleFont)
                    Spacer()
                    Button("关闭", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly).buttonStyle(.plain)
                        .accessibilityLabel("关闭")
                }
                Text(mode == .preview ? "先用一组新题摸摸底：预览自测只给本次参考结果，不影响你的正式学习进度。" : "正式检查通过会记录为「已能独立做出」，是阶段性检验。")
                    .font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 12) {
                    Picker("检查范围", selection: $scope) {
                        Text("单个关卡").tag(StageCheckScope.gate)
                        Text("整个阶段").tag(StageCheckScope.stage)
                    }
                    .pickerStyle(.segmented)

                    if scope == .gate {
                        Picker("选择关卡", selection: $selectedGateID) {
                            ForEach(store.stageCatalog?.gates ?? []) { g in
                                Text("第 \(g.order) 关 · \(g.title)").tag(g.id)
                            }
                        }
                    } else {
                        Picker("选择阶段", selection: $selectedStageID) {
                            ForEach(store.stageCatalog?.stages ?? []) { s in
                                Text(s.name).tag(s.id)
                            }
                        }
                    }

                    Picker("检查方式", selection: $mode) {
                        Text("预览自测（推荐先练手）").tag(StageCheckMode.preview)
                        Text("正式检查").tag(StageCheckMode.formal)
                    }
                    .pickerStyle(.radioGroup)

                    Toggle("这是跳级检查（只记验证跳级，不补写前面已学）", isOn: $isSkipLevel)
                        .font(Theme.smallFont)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("固定 \(requiredTotal) 题需答对 \(requiredCorrect) 题").font(Theme.smallFont).fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                    Text("本范围可用已审题 \(approvedCountInScope) / 共 \(checkItemCountInScope) 道。若合格题或音频不足，会显示「暂不能验证，可继续学习」，不会拿未审题凑数，也不会降低达标线；学习入口始终开放。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    DisclosureGroup(isExpanded: $rulesExpanded) {
                        Text("正式检查还需关键应用题全对与必修范围覆盖达标；已略过或跳过的关不计为已学会。预览自测、自评或看提示后的作答都不算正式独立验证。全库当前已审正式题 \(store.stageSummary?.approvedCheckItemCount ?? 0) 道。")
                            .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 6)
                    } label: {
                        Text("查看正式验证规则").font(Theme.captionFont).foregroundStyle(Theme.accent)
                    }
                }
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10))

                if let running = inProgress {
                    HStack(spacing: 10) {
                        Text("上次检查还没做完（已答 \(running.itemIDs.count)/\(running.requiredTotal) 题）")
                            .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Button("继续上次检查") {
                            dismiss()
                            store.openStageCheck(sessionID: running.sessionID)
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.check.resumeInProgress")
                    }
                    .padding(12).background(Theme.mintSoft).clipShape(RoundedRectangle(cornerRadius: 10))
                }

                HStack {
                    Spacer()
                    Button("取消") { dismiss() }.buttonStyle(SecondaryButtonStyle())
                    Button("开始\(mode.title)") {
                        let s = scope, m = mode, sid = effectiveScopeID, skip = isSkipLevel
                        dismiss()
                        _ = store.startStageCheck(scope: s, mode: m, scopeID: sid, isSkipLevel: skip)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.check.start")
                }
            }
            .padding(26)
        }
        .frame(width: 640, height: 680)
        .background(Theme.card)
    }
}
