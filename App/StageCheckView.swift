import SwiftUI
import EnglishOSCore

/// SL05 关卡/阶段检查页：显示范围与新题说明、固定分母、槽位作答与换题、缺题「暂不能验证，可继续学习」与回看原因。
struct StageCheckView: View {
    @EnvironmentObject var store: AppStore
    let sessionID: String

    @State private var info: StageCheckSessionInfo?
    @State private var result: StageCheckResult?
    @State private var currentSlot = 0
    @State private var slotPlayer: StagePlayerController?
    @State private var replaceReason = ""
    @State private var actionMessage: String?
    @State private var actionError: String?
    @State private var showAbandonConfirm = false
    @State private var showEarlyFinalizeConfirm = false
    @State private var didInitialLoad = false
    @State private var notesExpanded = false
    @State private var replaceExpanded = false

    var body: some View {
        StageScaffold {
            if let info {
                headerCard(info)

                if showAbandonConfirm, info.status == .inProgress {
                    inlineConfirmCard(
                        title: "中止本次检查？",
                        message: "已提交的作答记录保留在作答历史中，但本次会话不再生成验证结论。",
                        confirmTitle: "中止检查（不生成成绩）",
                        confirmID: "stage.check.abandon.confirm",
                        onConfirm: { showAbandonConfirm = false; abandonCheck() },
                        onCancel: { showAbandonConfirm = false },
                        cancelID: "stage.check.abandon.cancel"
                    )
                }
                if showEarlyFinalizeConfirm, info.status == .inProgress {
                    inlineConfirmCard(
                        title: "仍有未作答或未评估槽位，现在结算吗？",
                        message: "固定分母保持 \(info.requiredTotal) 不变；未作答/缺题槽位按未评估或未作答计入。跳过/设备异常槽位会先自动尝试换合格新题。",
                        confirmTitle: "按固定分母结算",
                        confirmID: "stage.check.finalize.confirm",
                        onConfirm: { showEarlyFinalizeConfirm = false; doFinalize() },
                        onCancel: { showEarlyFinalizeConfirm = false },
                        cancelID: "stage.check.finalize.cancel"
                    )
                }

                if let msg = actionMessage, !msg.isEmpty {
                    Text(msg).font(Theme.smallFont).foregroundStyle(Theme.accent).fixedSize(horizontal: false, vertical: true)
                }
                if let err = actionError, !err.isEmpty {
                    Text(err).font(Theme.smallFont).foregroundStyle(Theme.danger).fixedSize(horizontal: false, vertical: true)
                }

                if info.status == .inProgress {
                    inProgressContent(info)
                } else if info.status == .abandoned {
                    abandonedCard(info)
                } else if let res = result ?? info.result ?? store.stageChecks?.loadResult(sessionID: sessionID) {
                    StageCheckResultPanel(
                        info: info, result: res,
                        onRetrySession: startRetrySession,
                        onGoGate: { leaveCheckAndRun { store.openStageGate(resolvedGateID(info)) } }
                    )
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("结果记录读取中或不可用（会话状态：\(info.status.title)）").font(Theme.sectionFont)
                        Button("重新读取结果") { reloadSession() }.buttonStyle(SecondaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
                }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text("未找到检查会话 \(sessionID)").font(Theme.sectionFont)
                    Button("回阶段学习总览") { store.goToRoot(.stageLearning) }.buttonStyle(PrimaryButtonStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
        }
        .onAppear {
            if !didInitialLoad {
                didInitialLoad = true
                reloadSession()
                if info?.status == .inProgress { loadSlotPlayer(slot: currentSlot) }
            } else if info?.status == .inProgress, slotPlayer == nil {
                reloadSession()
                loadSlotPlayer(slot: currentSlot)
            }
        }
        .onChange(of: sessionID) { _, _ in
            slotPlayer?.prepareForLeave()
            slotPlayer = nil
            store.stagePlayer = nil
            currentSlot = 0
            replaceReason = ""
            actionMessage = nil
            actionError = nil
            didInitialLoad = true
            reloadSession()
            if info?.status == .inProgress { loadSlotPlayer(slot: 0) }
        }
        .onDisappear {
            slotPlayer?.pause()
        }
    }

    private func inlineConfirmCard(
        title: String, message: String, confirmTitle: String, confirmID: String,
        onConfirm: @escaping () -> Void, onCancel: @escaping () -> Void, cancelID: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(Theme.sectionFont)
            Text(message).font(Theme.smallFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
            V2Wrap(spacing: 12) {
                Button(confirmTitle) { onConfirm() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier(confirmID)
                Button("继续作答") { onCancel() }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier(cancelID)
            }
        }
        .padding(14)
        .background(Theme.amberBg.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - 头部与说明

    private func headerCard(_ info: StageCheckSessionInfo) -> some View {
        let scopeText = info.scope == .gate ? "关卡检查" : "阶段检查"
        let scopeName: String = {
            if info.scope == .gate {
                return store.stageCatalog?.gate(id: info.scopeID).map { $0.title } ?? "所选关卡"
            }
            return store.stageCatalog?.stages.first(where: { $0.id == info.scopeID }).map { $0.name } ?? info.scopeID
        }()
        return VStack(alignment: .leading, spacing: 12) {
            StageHeaderView(
                eyebrow: "\(scopeText) · \(info.mode.title)\(info.isSkipLevel ? " · 验证跳级" : "")",
                title: "",
                subtitle: "共 \(info.requiredTotal) 题，独立答对 \(info.requiredCorrect) 题且关键应用题全对即通过。",
                badge: info.status.title,
                showsTitle: false
            )
            Text(scopeName).font(.system(size: 20, weight: .bold)).foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            V2Wrap(spacing: 12) {
                Button("离开检查去继续学习") { leaveCheckAndRun { store.openStageGate(resolvedGateID(info)) } }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("stage.check.leave")
                if info.status == .inProgress {
                    Button("中止检查") { showAbandonConfirm = true }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.check.abandon")
                }
            }
            DisclosureGroup(isExpanded: $notesExpanded) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("达标需同时满足固定题数、关键应用题与范围覆盖；跳过、自评、看提示或看答案后作答不计入独立答对。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                    if !info.targetGateIDs.isEmpty {
                        Text("覆盖范围：\(info.targetGateIDs.map { store.stageCatalog?.gate(id: $0)?.title ?? "所选关卡" }.joined(separator: "、"))")
                            .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(Array(info.notes.enumerated()), id: \.offset) { _, note in
                        Text("· \(note)").font(Theme.captionFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 6)
            } label: {
                Text("检查规则与范围说明").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - 进行中

    @ViewBuilder
    private func inProgressContent(_ info: StageCheckSessionInfo) -> some View {
        if info.shortage > 0 {
            shortageCard(info)
        }

        slotStripCard(info)

        if currentSlot < info.itemIDs.count {
            if let player = slotPlayer, player.slot == currentSlot || player.item.id == info.itemID(at: currentSlot) {
                StageCheckSlotCard(
                    player: player, slot: currentSlot, requiredTotal: info.requiredTotal, mode: info.mode,
                    onSubmitted: {
                        reloadSession(preserveSlotPlayer: true)
                    }
                )
                .id("\(currentSlot)-\(player.attemptID)")

                replaceCard(info)
                actionBar(info)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("第 \(currentSlot + 1) 题加载中").font(Theme.sectionFont)
                    Button("重新载入本题") { loadSlotPlayer(slot: currentSlot) }.buttonStyle(PrimaryButtonStyle())
                }
                .cardStyle()
            }
        } else {
            shortageSlotCard(info, slot: currentSlot)
            actionBar(info)
        }
    }

    private func slotStripCard(_ info: StageCheckSessionInfo) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("题目进度（\(info.itemIDs.count) / \(info.requiredTotal) 题）").font(Theme.sectionFont)
                Spacer()
                Text("已提交 \(submittedSlotCount(info)) 题").font(Theme.smallFont).foregroundStyle(Theme.accent)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 118), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(0..<info.requiredTotal, id: \.self) { slot in
                    let missing = slot >= info.itemIDs.count
                    let submitted = !missing && isSlotSubmitted(slot, info: info)
                    let keyItem = !missing && info.keyItemIDs.contains(info.itemIDs[slot])
                    let selected = currentSlot == slot
                    Button {
                        selectSlot(slot)
                    } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("第 \(slot + 1) 题").font(Theme.smallFont).fontWeight(selected ? .bold : .semibold)
                            Text(missing ? "待补题" : (submitted ? "已提交" : "未作答") + (keyItem ? " · 关键" : ""))
                                .font(Theme.captionFont).foregroundStyle(missing ? Theme.amberText : (submitted ? Theme.accent : Theme.textSecondary))
                        }
                        .padding(.horizontal, 10).padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(selected ? Theme.mintSoft : Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("stage.check.slot.\(slot)")
                }
            }
            Button("下一道未作答") { goNextUnsubmittedSlot(info) }
                .buttonStyle(LinkButtonStyle())
                .accessibilityIdentifier("stage.check.nextUnanswered")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func replaceCard(_ info: StageCheckSessionInfo) -> some View {
        DisclosureGroup(isExpanded: $replaceExpanded) {
            VStack(alignment: .leading, spacing: 10) {
                Text("如果题目已看过解析、不合适或音频异常，可以换一道未做过的新题；已看解析的原题不能重答冲成绩。")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 10) {
                    TextField("换题原因（如：已看解析 / 题面不合适）", text: $replaceReason)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("stage.check.replaceReason")
                    Button("换题") { replaceCurrentSlot(reason: replaceReason) }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.check.replace")
                }
            }
            .padding(.top, 8)
        } label: {
            Text("换一道新题（当前第 \(currentSlot + 1) 题）").font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 16, radius: 14)
    }

    private func shortageCard(_ info: StageCheckSessionInfo) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("暂不能验证，可继续学习", systemImage: "exclamationmark.circle.fill")
                .font(Theme.sectionFont).foregroundStyle(Theme.amberText)
            Text("当前符合条件的已审题目不足：已准备 \(info.itemIDs.count) / \(info.requiredTotal) 题（还缺 \(info.shortage) 题）。不会拿未审题或缺音频题凑数，题数要求也不会降低。")
                .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            V2Wrap(spacing: 12) {
                Button("继续学习（不锁学习入口）") { leaveCheckAndRun { store.openStageGate(resolvedGateID(info)) } }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.check.keepLearning")
                Button("尝试补入新题") {
                    if let slot = firstMissingSlot(info) {
                        selectSlot(slot)
                        replaceCurrentSlot(reason: "补齐缺题槽位")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.check.fillShortage")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(fill: Theme.amberBg.opacity(0.5))
    }

    private func shortageSlotCard(_ info: StageCheckSessionInfo, slot: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("第 \(slot + 1) 题：待补合格新题").font(Theme.sectionFont)
            Text("这里暂时没有符合条件的未做过题目，可以补入新题，或先去继续学习。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            TextField("补题原因（如：补齐题量）", text: $replaceReason)
                .textFieldStyle(.roundedBorder)
            V2Wrap(spacing: 12) {
                Button("为本题补入合格新题") { replaceCurrentSlot(reason: replaceReason.isEmpty ? "补齐缺题槽位" : replaceReason) }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.check.fillSlot.\(slot)")
                Button("继续学习") { leaveCheckAndRun { store.openStageGate(resolvedGateID(info)) } }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func actionBar(_ info: StageCheckSessionInfo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            V2Wrap(spacing: 12) {
                Button("查看检查结果") { requestFinalize(info) }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.check.finalize")
                Button("回阶段学习总览") { leaveCheckAndRun { store.goToRoot(.stageLearning) } }
                    .buttonStyle(LinkButtonStyle())
            }
            Text("跳题或设备异常的题目结算前会先尝试换入新题；未作答或借助提示完成的题目不计入独立答对。")
                .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func abandonedCard(_ info: StageCheckSessionInfo) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("本次检查已中止（未生成成绩）", systemImage: "stop.circle").font(Theme.sectionFont)
            Text("你可以按原范围重新开始一组新题，或先回关卡继续学习。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            V2Wrap(spacing: 12) {
                Button("重新开始一组新题") { startRetrySession() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.check.abandonedRetry")
                Button("继续学习当前关") { leaveCheckAndRun { store.openStageGate(resolvedGateID(info)) } }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - 状态与动作

    private func reloadSession(preserveSlotPlayer: Bool = false) {
        info = store.stageChecks?.loadSession(sessionID: sessionID)
        result = info?.result ?? store.stageChecks?.loadResult(sessionID: sessionID)
        store.refreshStageState()
        if !preserveSlotPlayer && info?.status != .inProgress {
            if let sp = store.stagePlayer, sp.contextRef == sessionID {
                store.stagePlayer = nil
            }
        }
    }

    private func loadSlotPlayer(slot: Int) {
        guard let info, let checks = store.stageChecks, info.status == .inProgress else { return }
        guard slot >= 0, slot < info.itemIDs.count else {
            slotPlayer = nil
            return
        }
        guard let item = store.resolveStageItem(itemID: info.itemIDs[slot]) ?? store.stageCatalog?.item(id: info.itemIDs[slot]) else {
            actionError = "暂时找不到这道题目的内容，请尝试换题"
            slotPlayer = nil
            return
        }
        slotPlayer?.pause()
        do {
            let aid = try checks.attemptForSlot(sessionID: sessionID, slot: slot, createNew: false)
            let p = StagePlayerController(store: store, item: item, attemptID: aid, context: .check, contextRef: sessionID, slot: slot)
            p.slot = slot
            slotPlayer = p
            store.stagePlayer = p
            if p.submitResult == nil { p.resume() }
            actionError = nil
        } catch {
            actionError = error.localizedDescription
            slotPlayer = nil
        }
    }

    private func selectSlot(_ slot: Int) {
        _ = slotPlayer?.saveDraftNow(silent: true)
        slotPlayer?.pause()
        currentSlot = slot
        replaceReason = ""
        actionError = nil
        loadSlotPlayer(slot: slot)
    }

    private func replaceCurrentSlot(reason: String) {
        guard let checks = store.stageChecks, let info, info.status == .inProgress else { return }
        let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            actionMessage = nil
            actionError = "请填写换题原因"
            return
        }
        actionError = nil
        actionMessage = nil
        slotPlayer?.pause()
        do {
            let ok = try checks.replaceSlotItem(sessionID: sessionID, slot: currentSlot, reason: trimmed)
            reloadSession()
            if ok {
                replaceReason = ""
                actionError = nil
                actionMessage = "已把第 \(currentSlot + 1) 槽位换成新的合格题（原槽位与固定分母 \(info.requiredTotal) 不变）。"
                loadSlotPlayer(slot: currentSlot)
            } else {
                actionMessage = "没有可换的合格未曝光新题，原槽位与固定分母保持不变；可先继续学习，不会强行塞入未审题。"
                if currentSlot >= info.itemIDs.count { slotPlayer = nil }
            }
        } catch {
            actionError = error.localizedDescription
        }
    }

    private func requestFinalize(_ info: StageCheckSessionInfo) {
        let allAnswered = info.shortage == 0 && (0..<info.itemIDs.count).allSatisfy { isSlotSubmitted($0, info: info) }
        if allAnswered {
            doFinalize()
        } else {
            showEarlyFinalizeConfirm = true
        }
    }

    private func doFinalize() {
        guard let checks = store.stageChecks else { return }
        slotPlayer?.pause()
        do {
            let res = try checks.finalize(sessionID: sessionID)
            result = res
            reloadSession()
            if store.stagePlayer?.contextRef == sessionID {
                store.stagePlayer = nil
            }
            actionMessage = nil
            actionError = nil
        } catch {
            actionError = "结算失败：\(error.localizedDescription)"
            reloadSession()
        }
    }

    private func abandonCheck() {
        guard let checks = store.stageChecks else { return }
        slotPlayer?.prepareForLeave()
        do {
            try checks.abandon(sessionID: sessionID)
            if store.stagePlayer?.contextRef == sessionID { store.stagePlayer = nil }
            reloadSession()
        } catch {
            actionError = error.localizedDescription
        }
    }

    private func startRetrySession() {
        guard let checks = store.stageChecks else { return }
        slotPlayer?.prepareForLeave()
        do {
            let fresh = try checks.startRetrySession(from: sessionID)
            if store.stagePlayer?.contextRef == sessionID { store.stagePlayer = nil }
            store.openStageCheck(sessionID: fresh.sessionID)
        } catch {
            actionError = error.localizedDescription
        }
    }

    private func leaveCheckAndRun(_ work: () -> Void) {
        slotPlayer?.prepareForLeave()
        slotPlayer = nil
        if store.stagePlayer?.contextRef == sessionID { store.stagePlayer = nil }
        work()
    }

    private func goNextUnsubmittedSlot(_ info: StageCheckSessionInfo) {
        if let next = (0..<info.itemIDs.count).first(where: { $0 > currentSlot && !isSlotSubmitted($0, info: info) }) {
            selectSlot(next)
        } else if let any = (0..<info.itemIDs.count).first(where: { !isSlotSubmitted($0, info: info) }) {
            selectSlot(any)
        } else if let missing = firstMissingSlot(info) {
            selectSlot(missing)
        } else {
            actionMessage = "所有已排槽位均已提交，可以结算检查结果。"
        }
    }

    private func firstMissingSlot(_ info: StageCheckSessionInfo) -> Int? {
        guard info.shortage > 0 else { return nil }
        return info.itemIDs.count
    }

    private func isSlotSubmitted(_ slot: Int, info: StageCheckSessionInfo) -> Bool {
        guard slot >= 0, slot < info.itemIDs.count, let aid = info.attemptID(at: slot) else { return false }
        return store.stageProgress?.submitResult(attemptID: aid) != nil
    }

    private func submittedSlotCount(_ info: StageCheckSessionInfo) -> Int {
        (0..<info.itemIDs.count).filter { isSlotSubmitted($0, info: info) }.count
    }

    private func resolvedGateID(_ info: StageCheckSessionInfo) -> String {
        if info.scope == .gate { return info.scopeID }
        if let first = store.stageCatalog?.gates(inStage: info.scopeID).first { return first.id }
        return store.stageProfile?.currentGateID ?? "G01"
    }
}

// MARK: - 单个槽位作答卡（检查上下文不显示原题重练按钮）

struct StageCheckSlotCard: View {
    @ObservedObject var player: StagePlayerController
    let slot: Int
    let requiredTotal: Int
    let mode: StageCheckMode
    let onSubmitted: () -> Void

    @State private var submitNotice: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 14) {
                StageQuestionHeader(
                    item: player.item,
                    extraInfo: "第 \(slot + 1)/\(requiredTotal) 题 · \(mode.title)"
                )

                if player.item.requiresListeningEvidence && !player.item.isAudioDelivered {
                    Label("本题音频未交付，不能充当听力材料，建议换题。", systemImage: "speaker.slash.fill")
                        .font(Theme.smallFont).foregroundStyle(Theme.danger)
                } else {
                    StageAudioBlock(player: player)
                }

                if player.item.gradingMode == "selfCheck" || player.item.type == "freeSentence" {
                    Text("该题为自评对照形式，不能形成客观独立验证证据，建议换题。")
                        .font(Theme.smallFont).foregroundStyle(Theme.amberText)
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
                        Button("提交本题") {
                            player.submitAnswer(audioAvailable: !player.item.requiresListeningEvidence || player.item.isAudioDelivered)
                            onSubmitted()
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.check.submit")

                        Button("跳过（未评估）") {
                            var next = player.answer
                            next.skipped = true
                            player.updateAnswer(next)
                            player.submitAnswer(audioAvailable: !player.item.requiresListeningEvidence || player.item.isAudioDelivered)
                            onSubmitted()
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.check.skip")

                        Button("设备异常提交") {
                            player.submitAnswer(audioAvailable: false, mediaFailed: true)
                            onSubmitted()
                        }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("stage.check.deviceFailure")
                    }
                }

                if let err = player.errorMessage {
                    Text(err).font(Theme.smallFont).foregroundStyle(Theme.danger)
                }
                if let msg = submitNotice {
                    Text(msg).font(Theme.captionFont).foregroundStyle(Theme.accent)
                }

                if !player.isReadOnly {
                    Text("提示：看提示、看答案或查词会把本题记为借助辅助完成，不计入独立答对。")
                        .font(Theme.captionFont).foregroundStyle(Theme.amberText)
                        .fixedSize(horizontal: false, vertical: true)
                    StageHelpBar(player: player)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()

            if let res = player.submitResult {
                VStack(alignment: .leading, spacing: 10) {
                    Text("本题已提交 · \(res.evidenceLabel)").font(Theme.sectionFont)
                    Text("结果：\(res.skipped ? "已跳过（未评估）" : res.deviceFailure ? "设备异常（未评估）" : res.selfAssess ? "对照自评（不算独立）" : (res.isCorrect == true ? "答对" : (res.isCorrect == false ? "答错" : "未计对错"))) · \(res.classification.displayName)")
                        .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                    Text("参考表达：\(res.feedback.sampleAnswer.isEmpty ? player.item.sampleAnswer : res.feedback.sampleAnswer)")
                        .font(Theme.smallFont).foregroundStyle(Theme.accent).textSelection(.enabled)
                        .fixedSize(horizontal: false, vertical: true)
                    if !res.feedback.reason.isEmpty {
                        Text("解析：\(res.feedback.reason)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text("已看解析的原题不能直接重答算通过，想再练可用上方「换一道新题」。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.mintSoft.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityIdentifier("stage.check.receiptCard")

                DisclosureGroup("对结果有异议？") {
                    StageDisputeBar(attemptID: res.attemptID)
                        .padding(.top, 4)
                }
                .font(Theme.captionFont)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}

// MARK: - 检查结果面板（SL05 结果 + 回看原因 + 微课推荐）

struct StageCheckResultPanel: View {
    @EnvironmentObject var store: AppStore
    let info: StageCheckSessionInfo
    let result: StageCheckResult
    let onRetrySession: () -> Void
    let onGoGate: () -> Void

    @State private var reviewingAttemptID: String?
    @State private var reviewingPlayer: StagePlayerController?

    private var isPreview: Bool { result.mode == StageCheckMode.preview.rawValue || info.mode == .preview }

    private var headlineText: String {
        if isPreview {
            return result.previewScoreMet ? "预览自测达标（非正式证据，未授予独立验证）" : "预览自测（非正式证据）"
        }
        if result.passed {
            return result.isSkipLevel || info.isSkipLevel ? "正式验证通过 · 验证跳级（不补写前面已学）" : "正式验证通过 · 授予独立验证"
        }
        return result.statusValue == .notEvaluated ? "暂不能验证，可继续学习" : "正式验证未通过 · 可继续学习并补弱"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: result.passed ? "checkmark.seal.fill" : (result.statusValue == .notEvaluated ? "exclamationmark.circle.fill" : "book.closed.fill"))
                        .font(.system(size: 24))
                        .foregroundStyle(result.passed ? Theme.accent : Theme.amberText)
                    Text(headlineText).font(Theme.titleFont)
                }
                Text("独立答对 \(result.correctCount) / \(result.requiredTotal)（需 ≥\(result.requiredCorrect)）")
                    .font(Theme.sectionFont)
                V2Wrap(spacing: 8) {
                    if result.statusValue != .notEvaluated {
                        StatusBadge(text: result.keyItemsAllCorrect ? "关键应用题全对" : "关键应用题未全对", foreground: result.keyItemsAllCorrect ? Theme.accent : Theme.danger, background: result.keyItemsAllCorrect ? Theme.mintSoft : Theme.dangerBg)
                        StatusBadge(text: result.coverageOK ? "范围覆盖达标" : "范围覆盖不足", foreground: result.coverageOK ? Theme.accent : Theme.danger, background: result.coverageOK ? Theme.mintSoft : Theme.dangerBg)
                    }
                    if result.notEvaluatedCount > 0 {
                        StatusBadge(text: "未评估 \(result.notEvaluatedCount)", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                    if result.unansweredCount > 0 {
                        StatusBadge(text: "未作答 \(result.unansweredCount)", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
                Text("评估说明：\(result.evidenceLabel)").font(Theme.smallFont).foregroundStyle(Theme.accent)
                    .fixedSize(horizontal: false, vertical: true)
                if !result.reasonSummary.isEmpty {
                    Text(result.reasonSummary).font(Theme.smallFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                }
                if result.passed {
                    Text("通过检查代表「现在能独立做出来」，长期熟练还需要后续复习巩固。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                }
                V2Wrap(spacing: 12) {
                    Button("继续学习") { onGoGate() }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.check.resultKeepLearning")
                    Button("再测一次（换一组新题）") { onRetrySession() }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("stage.check.retrySession")
                    Button("回阶段学习总览") { store.goToRoot(.stageLearning) }.buttonStyle(LinkButtonStyle())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle(fill: result.statusValue == .notEvaluated ? Theme.amberBg.opacity(0.35) : Theme.card)

            if result.statusValue == .notEvaluated && !isPreview {
                VStack(alignment: .leading, spacing: 8) {
                    Label("为什么暂不能验证？", systemImage: "questionmark.circle").font(Theme.sectionFont)
                    Text("还有题目未作答、跳过、设备异常、借助辅助或待补题（共需 \(result.requiredTotal) 题），所以本次不下通过结论，也不会降低达标要求。你可以逐题回看原因，先去学习后再测一次。")
                        .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("逐题结果与解析").font(Theme.sectionFont)
                ForEach(result.slots.sorted(by: { $0.slot < $1.slot })) { slot in
                    StageCheckSlotOutcomeRow(
                        outcome: slot,
                        isReviewing: reviewingAttemptID != nil && reviewingAttemptID == slot.attemptID,
                        onReview: { toggleReview(slot: slot) }
                    )
                    if reviewingAttemptID != nil, let rp = reviewingPlayer, slot.attemptID == reviewingAttemptID {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("本次作答回执（只读）").font(Theme.smallFont).foregroundStyle(Theme.accent)
                            if let res = rp.submitResult {
                                StageFeedbackCard(result: res, item: rp.item, answer: rp.answer, onNext: nil, onRetryNew: nil)
                            } else {
                                Text("该次作答尚未提交，暂无回执。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                            }
                        }
                        .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.cardMuted.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()

            weakSectionCard
        }
    }

    private var weakSectionCard: some View {
        let weakIDs = weakSections
        return VStack(alignment: .leading, spacing: 10) {
            Text("建议重点复习的小节").font(Theme.sectionFont)
            Text("先回看讲解把方法理清，再做新题巩固。")
                .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            if weakIDs.isEmpty {
                Text("本次没有需要重点补弱的小节。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(weakIDs, id: \.self) { secID in
                    let sec = store.stageCatalog?.section(id: secID)
                    VStack(alignment: .leading, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(sec?.title ?? "重点小节").font(Theme.smallFont).fontWeight(.semibold)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        V2Wrap(spacing: 12) {
                            Button("先看讲解") { store.openStageTeaching(sectionID: secID) }
                                .buttonStyle(SecondaryButtonStyle())
                                .accessibilityIdentifier("stage.check.weakLesson.\(secID)")
                            Button("去练习") { store.openStageSection(sectionID: secID) }
                                .buttonStyle(LinkButtonStyle())
                        }
                    }
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var weakSections: [String] {
        var ids: [String] = result.weakSectionIDs
        for slot in result.slots where !slot.countsAsCorrect && !slot.sectionID.isEmpty {
            if !ids.contains(slot.sectionID) { ids.append(slot.sectionID) }
        }
        return ids
    }

    private func toggleReview(slot: StageCheckSlotOutcome) {
        guard let aid = slot.attemptID, let storeChecks = store.stageChecks else { return }
        if reviewingAttemptID == aid {
            reviewingAttemptID = nil
            reviewingPlayer = nil
            return
        }
        guard let item = store.resolveStageItem(itemID: slot.itemID) ?? store.stageCatalog?.item(id: slot.itemID),
              let progress = store.stageProgress else { return }
        // 通过已有提交记录构建只读回看（不新建尝试、不写草稿）
        if let draft = progress.sectionAttempts(sectionID: item.sectionId, limit: 200).first(where: { $0.attemptID == aid }) {
            let p = StagePlayerController(store: store, item: item, attemptID: aid, context: StageContext(rawValue: draft.context) ?? .check, contextRef: draft.contextRef)
            p.reload()
            reviewingPlayer = p
            reviewingAttemptID = aid
            _ = storeChecks
        } else {
            reviewingPlayer = nil
            reviewingAttemptID = aid
        }
    }
}

private struct StageCheckSlotOutcomeRow: View {
    @EnvironmentObject var store: AppStore
    let outcome: StageCheckSlotOutcome
    let isReviewing: Bool
    let onReview: () -> Void

    var body: some View {
        let title = outcome.itemID.isEmpty
            ? "待补新题（本题暂无题目）"
            : (store.resolveStageItem(itemID: outcome.itemID)?.prompt ?? store.stageCatalog?.item(id: outcome.itemID)?.prompt ?? "检查题（第 \(outcome.slot + 1) 题）")
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("第 \(outcome.slot + 1) 题").font(Theme.smallFont).fontWeight(.semibold)
                if outcome.isKeyApplication {
                    StatusBadge(text: "关键应用题", foreground: Theme.accentStrong, background: Theme.mintSoftStrong)
                }
                StatusBadge(
                    text: outcome.countsAsCorrect ? "独立答对" : slotBadgeText,
                    foreground: outcome.countsAsCorrect ? Theme.accent : Theme.textSecondary,
                    background: outcome.countsAsCorrect ? Theme.mintSoft : Theme.cardMuted
                )
                Spacer(minLength: 4)
            }
            Text(title).font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            Text(outcome.reason).font(Theme.captionFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
            if outcome.attemptID != nil {
                Button(isReviewing ? "收起作答详情" : "查看作答详情") { onReview() }
                    .buttonStyle(LinkButtonStyle())
                    .font(Theme.captionFont)
                    .accessibilityIdentifier("stage.check.reviewSlot.\(outcome.slot)")
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var slotBadgeText: String {
        switch outcome.outcome {
        case "notEvaluated": return "未评估（不计对）"
        case "unanswered": return "未作答"
        case "assisted": return "辅助/复练（不计独立）"
        case "incorrect": return "未答对"
        default: return outcome.outcome
        }
    }
}
