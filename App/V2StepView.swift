import SwiftUI
import EnglishOSCore

/// 2.0 步骤作答现场。帮助先落库再展示；提交幂等；自评不计入正式成绩。
struct V2StepView: View {
    @EnvironmentObject var store: AppStore
    let stepID: String

    private static let helpOrder: [HelpKind] = [.hint, .originalText, .translation, .subtitle, .modelAnswer, .board]

    var body: some View {
        V2Page(title: "练习步骤", subtitle: nil) {
            if let session = store.v2Step {
                header(session)
                if let message = session.message {
                    messageCard(message)
                }
                if session.audioID != nil { audioCard(session) }
                if let submission = session.submission {
                    resultCard(session, submission)
                } else {
                    interactionCard(session)
                    if session.requiresSelfAssessment { checklistCard(session) }
                    helpCard(session)
                    actionRow(session)
                }
                footerRow(session)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("这一步无法打开")
                        .font(Theme.sectionFont)
                        .foregroundStyle(Theme.textPrimary)
                    Text("步骤 \(stepID) 不在当前计划里，或题目没有安装。")
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("回到今日学习") { store.selectV2Section(.today) }
                        .buttonStyle(SecondaryButtonStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            }
        }
    }

    // MARK: - 头部

    private func header(_ session: V2StepSession) -> some View {
        let question = session.start.question
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                StatusBadge(
                    text: session.start.formal ? "正式作答" : "练习",
                    foreground: session.start.formal ? Theme.greenText : Theme.amberText,
                    background: session.start.formal ? Theme.greenSoft : Theme.amberBg
                )
                StatusBadge(text: question.ability.masteryLabel, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                StatusBadge(text: V2Labels.interaction(session.interaction), foreground: Theme.accent, background: Theme.mintSoft)
                if session.start.resumed {
                    StatusBadge(text: "续接未完成作答", foreground: Theme.accent, background: Theme.mintSoft)
                }
                Spacer(minLength: 0)
            }
            Text(session.content?.prompt ?? question.payload.promptZh ?? question.payload.taskZh ?? question.stem)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            if let passage = question.payload.passageEn, !passage.isEmpty {
                Text(passage)
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(12)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            if let reason = session.start.practiceReason {
                Text(reason)
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("作答号 \(session.start.attemptID) · 内容版本 \(session.start.contentVersion)")
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
            if !session.helpKinds.isEmpty {
                HStack(spacing: 6) {
                    Text("已记录帮助：")
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.textTertiary)
                    ForEach(session.helpKinds, id: \.self) { kind in
                        StatusBadge(text: kind.displayName, foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func messageCard(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.amberText)
            Text(message)
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Theme.amberBg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.amberBorder, lineWidth: 1))
    }

    // MARK: - 音频

    private func audioCard(_ session: V2StepSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Button {
                    store.v2PlayAudio()
                } label: {
                    Label(session.playCount == 0 ? "播放音频" : "再听一次（记为帮助）", systemImage: "play.circle")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(session.submission != nil)
                Text(session.playCount == 0 ? "还没有听过" : "已播放 \(session.playCount) 次")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
                Spacer(minLength: 0)
            }
            Text("重复听同一段会记为帮助，不算独立完成。")
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }

    // MARK: - 作答

    @ViewBuilder
    private func interactionCard(_ session: V2StepSession) -> some View {
        switch session.interaction {
        case "choice": choiceCard(session)
        case "assembly": assemblyCard(session)
        default: textCard(session)
        }
    }

    private func choiceCard(_ session: V2StepSession) -> some View {
        let options = session.start.question.payload.options ?? []
        let multi = (session.start.question.payload.correctIndices?.count ?? 1) > 1
        return VStack(alignment: .leading, spacing: 10) {
            Text(multi ? "选择所有正确选项" : "选择一个答案")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                let selected = session.selected.contains(index)
                Button {
                    store.v2ToggleOption(index)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(selected ? Theme.accent : Theme.textFaint)
                        Text(option.text)
                            .font(Theme.bodyFont)
                            .foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .background(selected ? Theme.mintSoft : Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(selected ? Theme.accent.opacity(0.5) : Theme.border, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func assemblyCard(_ session: V2StepSession) -> some View {
        let chunks = session.content?.chunks ?? []
        return VStack(alignment: .leading, spacing: 12) {
            Text("把词块排成一句")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if session.assembly.isEmpty {
                Text("还没有选词块。")
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textTertiary)
            } else {
                HStack(spacing: 8) {
                    ForEach(Array(session.assembly.enumerated()), id: \.offset) { position, index in
                        Button {
                            store.v2RemoveChunk(at: position)
                        } label: {
                            Text(chunks.indices.contains(index) ? chunks[index] : "")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.accentStrong)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Theme.mintSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer(minLength: 0)
                }
            }
            Divider()
            HStack(spacing: 8) {
                ForEach(Array(chunks.enumerated()), id: \.offset) { index, chunk in
                    if !session.assembly.contains(index) {
                        Button {
                            store.v2AppendChunk(index)
                        } label: {
                            Text(chunk)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Theme.cardMuted)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                Spacer(minLength: 0)
            }
            if !session.assembly.isEmpty {
                Button("重排") { store.v2ResetAssembly() }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func textCard(_ session: V2StepSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(session.interaction == "speaking" ? "先说出来，再把要说的话写在这里" : "写下你的回答")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            TextEditor(text: Binding(
                get: { store.v2Step?.text ?? "" },
                set: { store.v2SetText($0) }
            ))
            .font(.system(size: 17, weight: .medium))
            .scrollContentBackground(.hidden)
            .frame(minHeight: 96)
            .padding(10)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            if let gate = session.content?.gate, gate.requiresLatin {
                Text("这一步要求用英文作答。")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            if session.requiresSelfAssessment {
                Text("自评练习：这里的文字只作为草稿保存，提交的是下面的自评结果，不计入正式成绩。")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.amberText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - 自评

    private func checklistCard(_ session: V2StepSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("自评核对清单")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            ForEach(Array(session.checklist.enumerated()), id: \.offset) { index, item in
                Button {
                    store.v2ToggleChecklist(index)
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: session.checklistMarks.contains(index) ? "checkmark.square.fill" : "square")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(session.checklistMarks.contains(index) ? Theme.accent : Theme.textFaint)
                        Text(item)
                            .font(Theme.smallFont)
                            .foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Text("自评只记录你的判断，不计入正式成绩，也不会被当作独立掌握。")
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
            HStack(spacing: 12) {
                Button("都做到了") { store.v2SelfAssess(true) }
                    .buttonStyle(PrimaryButtonStyle())
                Button("还需要练") { store.v2SelfAssess(false) }
                    .buttonStyle(SecondaryButtonStyle())
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - 帮助

    private func helpCard(_ session: V2StepSession) -> some View {
        let kinds = availableHelp(session)
        return VStack(alignment: .leading, spacing: 12) {
            Text("帮助")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("查看提示、原文、译文、范句或板书都会先落库再显示，并记为辅助完成。")
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                ForEach(kinds, id: \.self) { kind in
                    Button(kind.displayName) { store.v2RequestHelp(kind) }
                        .buttonStyle(SecondaryButtonStyle())
                        .disabled(session.submission != nil)
                }
                Spacer(minLength: 0)
            }
            ForEach(Self.helpOrder.filter { session.helps[$0] != nil }, id: \.self) { kind in
                if let payload = session.helps[kind] {
                    helpContent(kind: kind, payload: payload, session: session)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }

    private func availableHelp(_ session: V2StepSession) -> [HelpKind] {
        var kinds: [HelpKind] = [.hint]
        if session.audioID != nil {
            kinds.append(contentsOf: [.originalText, .translation, .subtitle])
        }
        if session.interaction != "choice" {
            kinds.append(contentsOf: [.modelAnswer, .board])
        }
        return kinds
    }

    private func helpContent(kind: HelpKind, payload: V2HelpPayload, session: V2StepSession) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            StatusBadge(text: kind.displayName, foreground: Theme.amberText, background: Theme.amberBg)
            if kind == .hint {
                let revealed = Array(payload.hints.prefix(max(1, session.hintLevel)))
                ForEach(Array(revealed.enumerated()), id: \.offset) { index, hint in
                    Text("\(index + 1). \(hint)")
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !payload.teacherNote.isEmpty {
                    Text("讲解要点：\(payload.teacherNote)")
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let text = payload.audioText, !text.isEmpty {
                Text(text)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let zh = payload.audioZh, !zh.isEmpty {
                Text(zh)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let answer = payload.modelAnswer, !answer.isEmpty {
                Text(answer)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(payload.board.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let explanation = payload.explanation, !explanation.isEmpty, kind == .board || kind == .modelAnswer {
                Text(explanation)
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    // MARK: - 提交

    @ViewBuilder
    private func actionRow(_ session: V2StepSession) -> some View {
        if !session.requiresSelfAssessment {
            HStack(spacing: 12) {
                Button {
                    store.v2Submit()
                } label: {
                    if session.isSubmitting {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text("提交中…")
                        }
                    } else {
                        Text("提交")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!session.canSubmit)
                Button("跳过") { store.v2Skip() }
                    .buttonStyle(SecondaryButtonStyle())
                Button("设备异常") { store.v2DeviceFailure() }
                    .buttonStyle(SecondaryButtonStyle())
                Spacer(minLength: 0)
            }
        }
        HStack(spacing: 12) {
            Button("改到以后") { store.v2DeferStep() }
                .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            Button("资源缺失") { store.v2MarkMissing() }
                .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            Spacer(minLength: 0)
        }
    }

    // MARK: - 结果

    private func resultCard(_ session: V2StepSession, _ submission: V2Submission) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            FeedbackBanner(receipt: submission.receipt, revealsOriginal: true)
            if submission.idempotent {
                Text("这是同一作答号的重复提交：显示原有结果，没有重复计分。")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textSecondary)
            }
            if submission.conflict {
                Text("同一作答号提交了不同内容：保留已有结果，不覆盖。")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.amberText)
            }
            if submission.selfAssessmentOnly {
                Text("自评练习不计入正式成绩。")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            if !submission.receipt.points.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("评分点")
                        .font(Theme.sectionFont)
                        .foregroundStyle(Theme.textPrimary)
                    ForEach(submission.receipt.points, id: \.id) { point in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: point.status == "met" ? "checkmark.circle.fill" : "exclamationmark.circle")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(point.status == "met" ? Theme.greenText : Theme.amberText)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(point.label)
                                    .font(Theme.smallFont)
                                    .foregroundStyle(Theme.textPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                                if let evidence = point.evidence, !evidence.isEmpty {
                                    Text(evidence)
                                        .font(Theme.captionFont)
                                        .foregroundStyle(Theme.textSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                if let hint = point.hint, !hint.isEmpty {
                                    Text(hint)
                                        .font(Theme.captionFont)
                                        .foregroundStyle(Theme.textTertiary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .softCard()
            }
        }
    }

    private func footerRow(_ session: V2StepSession) -> some View {
        HStack(spacing: 12) {
            if session.submission != nil {
                if let next = store.v2Plan?.nextStep(), next.stepID != session.step.stepID {
                    Button("下一步") { store.startV2Step(next) }
                        .buttonStyle(PrimaryButtonStyle())
                }
                Button("回到今日学习") {
                    store.leaveV2Step()
                    store.selectV2Section(.today)
                }
                .buttonStyle(SecondaryButtonStyle())
            } else {
                Button("稍后继续") {
                    store.leaveV2Step()
                    store.selectV2Section(.today)
                }
                .buttonStyle(SecondaryButtonStyle())
                Button("问老师") {
                    store.askV2Teacher(stepKey: session.step.stepKey, questionID: session.step.questionID)
                    store.selectV2Section(.teacher)
                }
                .buttonStyle(LinkButtonStyle())
            }
            Spacer(minLength: 0)
        }
    }
}
