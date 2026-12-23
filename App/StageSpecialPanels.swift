import SwiftUI
import EnglishOSCore

/// G04 起步 300 词面板：300 词覆盖、批次与小批大小、筛选与搜索、词显释义与状态、示范音、标为已学、回忆四选一与小批推进。
struct StageStarter300Panel: View {
    @EnvironmentObject var store: AppStore
    @State private var snap: StageStarterSnapshot?
    @State private var filter: StarterFilter = .all
    @State private var searchText = ""
    @State private var browseLimit = 30
    @State private var recallMode = false
    @State private var recallWordIDs: [String] = []
    @State private var recallIndex = 0
    @State private var recallPlayer: StagePlayerController?
    @State private var localNotice: String?
    @State private var browseExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("起步 300 词 · 先看词卡，再做回忆", systemImage: "square.stack.3d.up.fill")
                    .font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 0)
            }

            if let snap {
                coverageCard(snap)
                if recallMode, let player = recallPlayer {
                    recallCard(player)
                } else {
                    controlsCard(snap)
                    currentSubBatchCard(snap)
                    DisclosureGroup(isExpanded: $browseExpanded) {
                        browseAllContent(snap).padding(.top, 10)
                    } label: {
                        Label("浏览全部 300 词", systemImage: "magnifyingglass")
                            .font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.accent)
                    }
                    .padding(14)
                    .background(Theme.cardMuted.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            } else {
                Text("正在加载起步词进度…").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            }

            if let localNotice {
                Text(localNotice).font(Theme.smallFont).foregroundStyle(Theme.amberText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 20)
        .onAppear { refresh() }
    }

    private func refresh() {
        guard let progress = store.stageProgress else { return }
        snap = progress.starterSnapshot()
        if let p = recallPlayer {
            p.reload()
            store.refreshStageState()
        }
    }

    private func coverageCard(_ snap: StageStarterSnapshot) -> some View {
        let masteredCount = snap.allWords.filter(\.satisfied).count
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("已掌握 \(masteredCount) / \(snap.coverage.totalDistinctWords) 词")
                    .font(Theme.smallFont).fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("已完成 \(snap.completedSubBatches) 小组").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
            ProgressView(value: snap.coverage.totalDistinctWords > 0 ? Double(masteredCount) / Double(snap.coverage.totalDistinctWords) : 0)
                .tint(Theme.accent)
            Text("300 个核心与拓展词全部内置音标、释义、双语例句和搭配，离线即可学；不会自动加入你的五档词书。")
                .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.mintSoft.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func controlsCard(_ snap: StageStarterSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            V2Wrap(spacing: 10) {
                Picker("选择主题", selection: Binding(
                    get: { snap.selectedBatchID },
                    set: { newVal in
                        try? store.stageProgress?.selectStarterTheme(batchID: newVal)
                        refresh()
                    }
                )) {
                    ForEach(snap.batches) { b in
                        Text("\(b.theme)（\(b.items.count) 词）").tag(b.batchId)
                    }
                }
                .labelsHidden()
                .frame(width: 250)
                .accessibilityIdentifier("stage.g04.batchPicker")

                Button("按所选主题开启一组") {
                    try? store.stageProgress?.startSubBatchFromSelectedTheme()
                    localNotice = "已按所选主题换出一组新词（已学进度保留）。"
                    refresh()
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.g04.startSelectedTheme")
            }

            V2Wrap(spacing: 10) {
                Text("每组 \(snap.subBatchSize) 词").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                Button("减少") {
                    try? store.stageProgress?.setStarterSubBatchSize(snap.subBatchSize - 1)
                    refresh()
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(snap.subBatchSize <= 1)
                Button("增加") {
                    try? store.stageProgress?.setStarterSubBatchSize(snap.subBatchSize + 1)
                    refresh()
                }
                .buttonStyle(SecondaryButtonStyle())
                .disabled(snap.subBatchSize >= 20)
                .accessibilityIdentifier("stage.g04.subBatchPlus")
            }
        }
    }

    private func currentSubBatchCard(_ snap: StageStarterSnapshot) -> some View {
        let required = snap.words.filter(\.canLearnOffline)
        let doneCount = required.filter(\.satisfied).count
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("本组词卡（\(doneCount)/\(required.count) 已达标）").font(Theme.sectionFont)
                Spacer(minLength: 0)
                if snap.isCurrentSubBatchComplete {
                    StatusBadge(text: "本组已完成")
                }
            }
            ProgressView(value: required.isEmpty ? 0 : Double(doneCount) / Double(required.count))
                .tint(Theme.accent)

            ForEach(snap.words) { ws in
                starterWordRow(ws)
            }

            if let nextActionHint = subBatchActionText(snap) {
                Text(nextActionHint).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            V2Wrap(spacing: 12) {
                if !snap.isCurrentSubBatchComplete {
                    Button("学完词卡，开始回忆练习", systemImage: "brain") { startRecall(snap) }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.g04.startRecall")
                }
                Button("换下一组") {
                    try? store.stageProgress?.advanceStarterSubBatch()
                    localNotice = "已换到下一组；本组还没掌握的词会优先保留在下一组里继续巩固。"
                    refresh()
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.g04.nextSubBatch")

                Button("继续学习「常见词性」") {
                    store.setStageCurrentGate("G05")
                    store.openStageGate("G05")
                }
                .buttonStyle(snap.canContinueToG05 ? AnyButtonStyle(PrimaryButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))
                .accessibilityIdentifier("stage.g04.continueG05")
            }
            if !snap.canContinueToG05 {
                Text("学完至少一组词汇后即可顺利衔接「常见词性」；也可以随时点上方按钮提前前往，前面关卡不会被标为已学会。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
    }

    private func subBatchActionText(_ snap: StageStarterSnapshot) -> String? {
        if snap.allStarterSatisfied { return "全部 300 词都已掌握！可以换下一组温习，或前往 G05 继续语法学习。" }
        if snap.isCurrentSubBatchComplete { return "本组已全部达标，不会自动重复发题：点「换下一组」继续，或前往 G05。" }
        return nil
    }

    private func starterWordRow(_ ws: StageStarterWordStatus) -> some View {
        let lex = ws.item.lexicon
        let gloss = store.stageProgress?.starterGloss(for: ws.item) ?? (lex?.gloss ?? "")
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                V2Wrap(spacing: 6) {
                    Text(ws.item.headword).font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textPrimary)
                    if let ipa = lex?.ipaUs, !ipa.isEmpty {
                        Text(ipa).font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                    }
                    if let pos = lex?.pos, !pos.isEmpty {
                        Text(pos).font(.system(size: 12)).italic().foregroundStyle(Theme.textSecondary)
                    }
                    StatusBadge(
                        text: ws.statusLabel,
                        foreground: ws.satisfied ? Theme.accent : Theme.textSecondary,
                        background: ws.satisfied ? Theme.mintSoft : Theme.card
                    )
                }
                Spacer(minLength: 8)
                Button(ws.studied ? "已学过" : "标为已学") {
                    try? store.stageProgress?.markStarterWordStudied(wordID: ws.item.wordId)
                    refresh()
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ws.studied ? Theme.textSecondary : Theme.accent)
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(ws.studied ? Theme.cardMuted : Theme.mintSoft)
                .clipShape(Capsule())
                .buttonStyle(.plain)
                .disabled(ws.studied)
                .accessibilityIdentifier("stage.g04.studied.\(ws.item.wordId)")
                Button { store.playSentenceText(ws.item.headword) } label: {
                    Image(systemName: "speaker.wave.2.fill").font(.system(size: 14)).foregroundStyle(Theme.accent)
                        .frame(width: 32, height: 32).background(Theme.mintSoft).clipShape(Circle())
                }
                .buttonStyle(.plain)
                .help("听单词示范读音")
                .accessibilityLabel("示范朗读 \(ws.item.headword)（不计听力证据）")
            }

            if !gloss.isEmpty {
                Text(gloss).font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let en = lex?.exampleEn, !en.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(alignment: .top, spacing: 6) {
                        Text(en).font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button { store.playSentenceText(en) } label: {
                            Image(systemName: "speaker.wave.2").font(.system(size: 12)).foregroundStyle(Theme.accent)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("示范朗读例句（不计听力证据）")
                    }
                    if let zh = lex?.exampleZh, !zh.isEmpty {
                        Text(zh).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            if let colEn = lex?.collocationEn, !colEn.isEmpty {
                Text("常用搭配：\(colEn)\(lex?.collocationZh.isEmpty == false ? " · \(lex?.collocationZh ?? "")" : "")")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - 回忆自测（四选一，context = .starter）

    private func startRecall(_ snap: StageStarterSnapshot) {
        let targets = snap.words.filter { $0.canLearnOffline && !$0.satisfied }
        guard !targets.isEmpty else {
            localNotice = "本组词卡都已达标，可以换下一组继续学习。"
            return
        }
        recallWordIDs = targets.map(\.item.wordId)
        recallIndex = 0
        recallMode = true
        loadRecallAt(0)
    }

    private func loadRecallAt(_ index: Int) {
        guard let progress = store.stageProgress, recallWordIDs.indices.contains(index) else { return }
        let wid = recallWordIDs[index]
        guard let starterItem = store.stageCatalog?.allStarterItems.first(where: { $0.wordId == wid }) else { return }
        let item = progress.starterRecallItem(for: starterItem)
        do {
            store.stagePlayer?.prepareForLeave()
            let started = try progress.startOrResumeAttempt(item: item, context: .starter, contextRef: wid, resumeExisting: true)
            let p = StagePlayerController(store: store, item: item, attemptID: started.attemptID, context: .starter, contextRef: started.contextRef)
            store.stagePlayer = p
            recallPlayer = p
            localNotice = nil
        } catch {
            localNotice = "无法开启回忆题：\(error.localizedDescription)"
        }
    }

    private func recallCard(_ player: StagePlayerController) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("起步回忆自测 · 第 \(recallIndex + 1) / \(recallWordIDs.count) 词").font(Theme.sectionFont)
                Spacer(minLength: 0)
                Button("退出回忆（保留进度）") {
                    player.prepareForLeave()
                    recallMode = false
                    refresh()
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.g04.exitRecall")
            }
            Text("先凭记忆选释义，再对照解析；回忆不播放音频，也不需要麦克风。答题页不展示词表释义，避免剧透。")
                .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)

            StageQuestionHeader(item: player.item, extraInfo: "起步 300 · 四选一回忆")

            if player.item.audioScript.isEmpty {
                EmptyView()
            }

            StageAnswerInputView(
                item: player.item,
                answer: Binding(get: { player.answer }, set: { player.updateAnswer($0, persistDraft: false) }),
                isDisabled: player.isReadOnly,
                onEdit: { _ = player.saveDraftNow(silent: true) }
            )

            if player.submitResult == nil {
                V2Wrap(spacing: 12) {
                    Button("提交答案") { player.submitAnswer() }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(player.isSubmitting)
                        .accessibilityIdentifier("stage.g04.recall.submit")
                    Button("暂时跳过") {
                        var a = player.answer
                        a.skipped = true
                        player.updateAnswer(a)
                        player.submitAnswer()
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }

            if let err = player.errorMessage {
                Text(err).font(Theme.smallFont).foregroundStyle(Theme.danger)
            }

            if let result = player.submitResult {
                StageFeedbackCard(
                    result: result, item: player.item, answer: player.answer,
                    onNext: recallIndex + 1 < recallWordIDs.count ? { advanceRecallOrFinish() } : nil,
                    onRetryNew: { retryCurrentRecallWord() },
                    retryTitle: "换个新尝试号再试",
                    nextTitle: recallIndex + 1 < recallWordIDs.count ? "下一词" : "完成本轮回忆"
                )
                if recallIndex + 1 >= recallWordIDs.count {
                    Button("完成本轮回忆并刷新小批进度") {
                        recallMode = false
                        store.refreshV2Today()
                        refresh()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.g04.recall.finish")
                }
            }
        }
        .padding(14)
        .background(Theme.mintSoft.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.accent.opacity(0.35), lineWidth: 1))
    }

    private func advanceRecallOrFinish() {
        if recallIndex + 1 < recallWordIDs.count {
            recallIndex += 1
            loadRecallAt(recallIndex)
        } else {
            recallMode = false
            recallPlayer = nil
            store.refreshV2Today()
            refresh()
        }
    }

    private func retryCurrentRecallWord() {
        guard let progress = store.stageProgress, recallWordIDs.indices.contains(recallIndex) else { return }
        let wid = recallWordIDs[recallIndex]
        guard let starterItem = store.stageCatalog?.allStarterItems.first(where: { $0.wordId == wid }) else { return }
        let item = progress.starterRecallItem(for: starterItem)
        do {
            let started = try progress.startOrResumeAttempt(item: item, context: .starter, contextRef: wid, resumeExisting: false)
            let p = StagePlayerController(store: store, item: item, attemptID: started.attemptID, context: .starter, contextRef: started.contextRef)
            store.stagePlayer = p
            recallPlayer = p
        } catch {
            localNotice = "换发新尝试失败：\(error.localizedDescription)"
        }
    }

    // MARK: - 全量浏览、筛选与搜索

    private func browseAllContent(_ snap: StageStarterSnapshot) -> some View {
        let learned = store.stageProgress?.starterLearnedWordIDs() ?? []
        var list = snap.filteredItems(filter: filter, searchText: searchText, learnedWordIDs: learned)
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty, let progress = store.stageProgress {
            let baseIDs = Set(list.map(\.id))
            let extra = snap.allWords.filter { ws -> Bool in
                guard !baseIDs.contains(ws.id) else { return false }
                guard catalogMatchFilter(ws, filter: filter, installed: snap.installedPackIDs, learned: learned) else { return false }
                return progress.starterGloss(for: ws.item).localizedCaseInsensitiveContains(trimmed)
            }
            list += extra
        }

        let visibleList = Array(list.prefix(browseLimit))
        return VStack(alignment: .leading, spacing: 12) {
            V2Wrap(spacing: 10) {
                Picker("筛选", selection: Binding(
                    get: { filter },
                    set: { filter = $0; browseLimit = 30 }
                )) {
                    ForEach(StarterFilter.allCases, id: \.self) { f in
                        Text(filterLabel(f)).tag(f)
                    }
                }
                .frame(width: 220)
                .accessibilityIdentifier("stage.g04.filterPicker")
                TextField("搜索单词或中文释义", text: Binding(
                    get: { searchText },
                    set: { searchText = $0; browseLimit = 30 }
                ))
                    .textFieldStyle(.roundedBorder)
                    .frame(minWidth: 180, maxWidth: 320)
                    .accessibilityIdentifier("stage.g04.search")
                Text("\(list.count) 词").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
            ForEach(visibleList) { ws in
                starterWordRow(ws)
            }
            if list.isEmpty {
                Text("没有符合当前筛选条件的词。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            } else if visibleList.count < list.count {
                Button("显示更多（已显示 \(visibleList.count)/\(list.count)）") {
                    browseLimit += 30
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.g04.showMore")
            }
        }
    }

    private func filterLabel(_ f: StarterFilter) -> String {
        switch f {
        case .all: return "全部 300 词"
        case .builtIn: return "核心词表词"
        case .missingPack: return "词包未激活词（可离线学）"
        case .unlearned: return "未掌握优先"
        case .readyOnly: return "可立即学习"
        }
    }

    private func catalogMatchFilter(_ ws: StageStarterWordStatus, filter: StarterFilter, installed: Set<String>, learned: Set<String>) -> Bool {
        let learnedSet = learned.union(ws.masteredInVocab ? [ws.item.wordId] : [])
        switch filter {
        case .all: return true
        case .builtIn: return ws.item.builtInGroup || StageCatalog.defaultBuiltInPackIDs.contains(ws.item.packId)
        case .missingPack: return !installed.contains(ws.item.packId)
        case .unlearned: return !learnedSet.contains(ws.item.wordId)
        case .readyOnly: return ws.canLearnOffline
        }
    }
}

/// G28 八小目标面板：按 currentGoalIndex 顺序推进，跨日恢复，回看不改主线。
struct StageG28GoalsPanel: View {
    @EnvironmentObject var store: AppStore

    private let shortNames = ["词", "短语", "简单句", "时态转换", "句式改写", "复合句", "段落", "自由消息"]

    var body: some View {
        let required = (store.stageCatalog?.sections(gateID: "G28", requiredOnly: true) ?? []).sorted { $0.order < $1.order }
        let currentIdx = store.stageProgress?.currentGoalIndex(forGate: "G28") ?? 0
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("八步表达进阶", systemImage: "stairs").font(.system(size: 17, weight: .bold))
                Spacer(minLength: 0)
                if currentIdx >= required.count {
                    StatusBadge(text: "八步已全部学完")
                } else {
                    StatusBadge(text: "学到第 \(min(8, currentIdx + 1)) 步")
                }
            }
            Text("从词、短语一步步练到自由表达。每一步都先看讲解再做练习，已完成的步骤随时可以回听复习。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(required.enumerated()), id: \.element.id) { idx, sec in
                let sp = store.stageProgress?.sectionProgress(sectionID: sec.id)
                let learned = sp?.isLearned == true
                let isCurrent = idx == currentIdx
                let shortName = idx < shortNames.count ? shortNames[idx] : sec.topic
                HStack(alignment: .center, spacing: 12) {
                    Image(systemName: learned ? "checkmark.circle.fill" : (isCurrent ? "play.circle.fill" : "circle"))
                        .foregroundStyle(learned || isCurrent ? Theme.accent : Theme.textTertiary)
                        .font(.system(size: 18))
                    VStack(alignment: .leading, spacing: 3) {
                        Text("第 \(idx + 1) 步 · \(shortName) · \(sec.title)")
                            .font(Theme.bodyFont).fontWeight(isCurrent ? .semibold : .regular)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(learned ? "已学完" : (isCurrent ? "当前步 · 先讲解再练习" : "未开始"))
                            .font(Theme.captionFont).foregroundStyle(isCurrent ? Theme.accent : Theme.textSecondary)
                    }
                    Spacer(minLength: 8)
                    Button(learned ? "回看" : (isCurrent ? "进入这一步" : "先学这一步")) {
                        store.openStageTeaching(sectionID: sec.id)
                    }
                    .buttonStyle(learned ? AnyButtonStyle(LinkButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))
                    .accessibilityIdentifier("stage.g28.goal.\(idx + 1)")
                }
                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                .background(isCurrent ? Theme.mintSoft.opacity(0.5) : Theme.cardMuted.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 18)
    }
}

/// G31 手动录音面板：仅用户点击「录音」后请求麦克风权限；录音只供回听，不算独立开口验证。
struct StageSpeakingPracticePanel: View {
    @EnvironmentObject var store: AppStore
    @ObservedObject var player: StagePlayerController

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Label("口语练习（手动录音 · 可文字替代）", systemImage: "mic.circle").font(Theme.sectionFont)
                Spacer(minLength: 0)
                if recordingActive {
                    StatusBadge(text: "录音中 \(Int(store.recordingElapsed)) 秒", foreground: Theme.danger, background: Theme.dangerBg)
                } else {
                    StatusBadge(text: "不自动录音", foreground: Theme.textSecondary, background: Theme.cardMuted)
                }
            }

            Text("先大声说出或跟读你的英文表达。只有你主动点击「开始录音」才会请求麦克风权限；录音仅保存在本机临时目录供你回听对照，不做自动发音分数，也不算独立开口验证。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)

            V2Wrap(spacing: 12) {
                if !recordingActive {
                    Button("开始录音", systemImage: "mic.fill") {
                        Task { await player.startSpeakingRecording() }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("stage.g31.record.start")
                } else {
                    Button("停止录音", systemImage: "stop.circle.fill") { player.stopSpeakingRecording() }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.g31.record.stop")
                }

                if let url = player.recordingURL, FileManager.default.fileExists(atPath: url.path) {
                    Button("回听录音", systemImage: "play.fill") { player.playSpeakingRecording() }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.g31.record.play")
                    Button("删除录音", systemImage: "trash") { player.discardSpeakingRecording() }
                        .buttonStyle(LinkButtonStyle())
                }
            }

            if let notice = player.recordingNotice {
                Text(notice).font(Theme.smallFont).foregroundStyle(Theme.amberText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text("拒麦、设备异常或不方便开口：直接在下方输入英文表达并完成自评，或查看示范音对照（点「示范音」不算听力/口语证据）。这些替代结果均标「不算独立开口 / 待独立验证」。")
                .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 14, fill: Theme.mintSoft.opacity(0.25))
        .onChange(of: store.recordingIsActive) { _, active in
            if !active, player.isRecording {
                player.isRecording = false
            }
        }
    }

    private var recordingActive: Bool {
        (store.recordingIsActive && store.stageRecordingURL != nil) || (player.isRecording && store.recorder.isRecording)
    }
}
