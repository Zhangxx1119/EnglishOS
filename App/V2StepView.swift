import SwiftUI
import EnglishOSCore

struct V2StepView: View {
    @EnvironmentObject var store: AppStore
    let stepID: String
    @State private var showDetails = false
    @State private var showAllHelp = false
    @State private var showTeacher = false

    var body: some View {
        V2Page(title: "学习课堂") {
            if let index = store.v2PlacementIndex, index >= (store.v2?.curriculum.placementSteps.count ?? 0) {
                placementResult
            } else if let session = store.v2Step {
                VStack(alignment: .leading, spacing: 22) {
                    toolbar(session)
                    ProgressView(value: progress(session)).tint(Theme.accent)
                    VStack(alignment: .leading, spacing: 22) {
                        heading(session)
                        if let content = session.content, store.hasSavedNote(kind: .step, refID: content.stepKey) {
                            V2NoteInlineSummary(target: store.noteTarget(kind: .step, refID: content.stepKey), buttonTitle: "记步骤笔记")
                        }
                        Text(session.content?.prompt ?? session.start.question.stem)
                            .font(.system(size: store.v2LargeText ? 30 : 24, weight: .medium)).foregroundStyle(Theme.textPrimary).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                        if let passage = session.start.question.payload.passageEn, !passage.isEmpty {
                            Text(passage).font(.system(size: 18, design: .serif)).textSelection(.enabled).padding(16).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        if session.audioID != nil {
                            audio(session)
                        } else if session.requiresAudio && session.submission == nil {
                            Text("没有可播放的音频，请查看原文作辅助练习，或记为设备异常。")
                                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        }
                        if let message = session.message { Text(message).font(Theme.smallFont).foregroundStyle(Theme.amberText) }
                        if let submission = session.submission {
                            result(session, submission)
                        } else {
                            interaction(session)
                            help(session)
                            controls(session)
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading).cardStyle(padding: 32)
                    HStack {
                        Text("草稿自动保存在本机，录音除外。").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        Spacer()
                        Button("卡住了，问老师", systemImage: "sparkles") {
                            if session.submission == nil { store.v2RequestHelp(.hint) }
                            if store.v2Step?.helps[.hint] != nil || session.submission != nil { showTeacher = true }
                        }.buttonStyle(LinkButtonStyle())
                    }
                    DisclosureGroup("教材与作答信息", isExpanded: $showDetails) {
                        V2ContentStatusBar()
                        Text("作答号 \(session.start.attemptID) · 内容版本 \(session.start.contentVersion)").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        if let reason = session.start.practiceReason { Text(reason).font(Theme.captionFont) }
                        if session.submission == nil {
                            HStack {
                                Button("跳过") { store.v2Skip() }
                                Button("设备异常") { store.v2DeviceFailure() }
                                if store.v2PracticeKey == nil { Button("改到以后") { store.v2DeferStep(); leave() } }
                            }.buttonStyle(LinkButtonStyle())
                        }
                    }.font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }.frame(maxWidth: 830).frame(maxWidth: .infinity)
                .background(KeyCaptureView(onSpace: { if session.audioID != nil { store.v2PlayAudio() } }, onEscape: { if store.v2Focus { store.v2Focus = false } else { leave() } }))
                .sheet(isPresented: $showTeacher) {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack { Text("随课讲解").font(Theme.sectionFont); Spacer(); Button("关闭", systemImage: "xmark") { showTeacher = false }.labelStyle(.iconOnly).buttonStyle(.plain) }
                        if let payload = store.v2Step?.helps[.hint] {
                            StatusBadge(text: "已用辅助")
                            let hints = payload.hints.prefix(max(1, store.v2Step?.hintLevel ?? 1))
                            Text(hints.joined(separator: "\n") + (payload.teacherNote.isEmpty ? "" : "\n" + payload.teacherNote)).textSelection(.enabled)
                        } else if let text = session.submission?.receipt.explanation {
                            Text(text).textSelection(.enabled)
                        } else { Text("这一步没有额外的讲解。") }
                    }.padding(26).frame(width: 490).background(Theme.card)
                }
            } else {
                Text("这一步无法打开，请返回选择其他练习。").cardStyle()
                Button("回到今日学习") { store.selectV2Section(.today) }.buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    private func toolbar(_ session: V2StepSession) -> some View {
        HStack {
            Button("返回", systemImage: "arrow.left") { leave() }.buttonStyle(LinkButtonStyle())
            Spacer()
            StatusBadge(text: store.v2PlacementIndex.map { "起点自测 · \($0 + 1) / 3" } ?? (store.v2PracticeKey != nil ? "专项练习" : "任务 \(session.step.position + 1) / \(store.v2Plan?.queue.count ?? 0)"))
            Spacer()
            if let content = session.content {
                let saved = store.hasSavedNote(kind: .step, refID: content.stepKey)
                Button(saved ? "编辑笔记" : "记笔记", systemImage: "square.and.pencil") {
                    store.v2NoteEditor = store.noteTarget(kind: .step, refID: content.stepKey)
                }.buttonStyle(LinkButtonStyle()).accessibilityIdentifier("v2.step.note")
            }
            Button(store.v2Focus ? "退出专注" : "专注", systemImage: "viewfinder") { store.v2Focus.toggle() }.buttonStyle(LinkButtonStyle())
        }
    }

    private func progress(_ session: V2StepSession) -> Double {
        if let index = store.v2PlacementIndex { return Double(index) / 3 }
        if store.v2PracticeKey != nil { return session.submission == nil ? 0 : 1 }
        return Double(session.step.position + (session.submission == nil ? 0 : 1)) / Double(max(1, store.v2Plan?.queue.count ?? 1))
    }

    private func heading(_ session: V2StepSession) -> some View {
        HStack(spacing: 12) {
            IconTile(symbol: session.content?.displaySymbol ?? "book", tint: session.content?.displayTint ?? Theme.accent, fill: (session.content?.displayTint ?? Theme.accent).opacity(0.1))
            Text(session.content?.displayTitle ?? "到期复习").font(Theme.sectionFont)
            Spacer()
            StatusBadge(text: !session.helpKinds.isEmpty ? "已用辅助" : session.requiresSelfAssessment ? "自主练习" : "练习题", foreground: Theme.textSecondary, background: Theme.cardMuted)
        }
    }

    private func audio(_ session: V2StepSession) -> some View {
        let token = "v2.\(session.step.stepID)"
        let playing = store.audio.isPlaying && store.audio.activeToken == token
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 16) {
                Button {
                    if playing { store.stopAudio() } else { store.v2PlayAudio() }
                } label: { Image(systemName: playing ? "stop.fill" : "play.fill").font(.system(size: 19)).frame(width: 48, height: 48).background(Theme.mintSoft).clipShape(Circle()) }
                .buttonStyle(.plain).foregroundStyle(Theme.accent).disabled(store.recordingIsActive || store.cannotListen).accessibilityLabel(playing ? "停止音频" : "播放音频")
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.cannotListen ? "现在不能听音频，可以看原文作辅助练习。" : playing ? "播放中…" : session.audioHeard ? "已播放 · 可以重听" : "请点击播放，听完后作答").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    ProgressView(value: store.audio.activeToken == token && store.audio.duration > 0 ? store.audio.currentTime / store.audio.duration : 0).tint(Theme.accent)
                }
                Menu("\(String(format: "%.1f", store.v2Rate))×") {
                    ForEach([Float(0.6), 0.8, 1, 1.2], id: \.self) { rate in Button("\(String(format: "%.1f", rate))×") { store.v2SetRate(rate) } }
                }.menuStyle(.borderlessButton).frame(width: 65)
            }
        }
    }

    @ViewBuilder private func interaction(_ session: V2StepSession) -> some View {
        switch session.interaction {
        case "choice":
            VStack(spacing: 10) {
                ForEach(Array((session.start.question.payload.options ?? []).enumerated()), id: \.offset) { index, option in
                    Button { store.v2ToggleOption(index) } label: {
                        HStack(spacing: 14) {
                            Text(String(UnicodeScalar(65 + index)!)).font(.system(size: 15, weight: .medium)).foregroundStyle(Theme.textSecondary).padding(.horizontal, 9).padding(.vertical, 3).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 6))
                            Text(option.text).font(.system(size: store.v2LargeText ? 18 : 16)).foregroundStyle(Theme.textPrimary).fixedSize(horizontal: false, vertical: true)
                            Spacer()
                            if session.selected.contains(index) { Image(systemName: "checkmark").foregroundStyle(Theme.accent) }
                        }.padding(.horizontal, 16).padding(.vertical, 14).background(session.selected.contains(index) ? Theme.mintSoft : Theme.card).clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(session.selected.contains(index) ? Theme.accent.opacity(0.6) : Theme.border))
                    }.buttonStyle(.plain).keyboardShortcut(KeyEquivalent(Character(String(index + 1))), modifiers: [])
                }
            }
        case "assembly":
            assembly(session)
        case "speaking":
            recording(session)
        default:
            TextEditor(text: Binding(get: { store.v2Step?.text ?? "" }, set: { store.v2SetText($0) }))
                .font(.system(size: store.v2LargeText ? 22 : 18)).scrollContentBackground(.hidden).frame(height: 130).padding(12).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10))
            if session.requiresSelfAssessment { selfAssessment(session) }
        }
    }

    private func assembly(_ session: V2StepSession) -> some View {
        let chunks = session.content?.chunks ?? []
        return VStack(alignment: .leading, spacing: 16) {
            V2Wrap {
                if session.assembly.isEmpty { Text("点击下方词块组句，再次点击可撤回。").foregroundStyle(Theme.textSecondary).padding(8) }
                ForEach(Array(session.assembly.enumerated()), id: \.offset) { position, index in
                    Button(chunks.indices.contains(index) ? chunks[index] : "") { store.v2RemoveChunk(at: position) }.buttonStyle(SecondaryButtonStyle())
                }
            }.padding(14).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
            V2Wrap {
                ForEach(Array(chunks.enumerated()), id: \.offset) { index, chunk in
                    if !session.assembly.contains(index) { Button(chunk) { store.v2AppendChunk(index) }.buttonStyle(SecondaryButtonStyle()) }
                }
            }
        }
    }

    private func recording(_ session: V2StepSession) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("先关掉示范音再录音。仅供本页回听，离开即丢弃，不做自动发音评分。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            HStack {
                Button(store.recordingIsActive ? "停止录音" : store.v2MicrophoneRequest != nil ? "等待麦克风权限" : store.v2RecordingURL != nil ? "重新录音" : "开始录音", systemImage: "mic") { store.v2ToggleRecording() }
                    .buttonStyle(SecondaryButtonStyle()).disabled(store.v2MicrophoneRequest != nil || store.cannotSpeak || store.v2Quiet)
                if store.v2RecordingURL != nil && !store.recordingIsActive { Button(store.recordingIsPlayingBack ? "停止回听" : "回听", systemImage: "play") { store.v2PlayRecording() }.buttonStyle(SecondaryButtonStyle()) }
                if let key = session.step.stepKey, let substitute = store.v2?.curriculum.silentSubstitute(for: key) {
                    Button("改练书面 · 保留本题") { store.startV2Practice(substitute.stepKey) }.buttonStyle(LinkButtonStyle())
                }
            }
            if store.recordingIsActive { Text("录音中 \(Int(store.recordingElapsed)) / 30 秒").font(Theme.smallFont).foregroundStyle(Theme.accent) }
            selfAssessment(session)
        }.padding(18).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func selfAssessment(_ session: V2StepSession) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(session.checklist.enumerated()), id: \.offset) { index, item in
                Toggle(item, isOn: Binding(get: { session.checklistMarks.contains(index) }, set: { _ in store.v2ToggleChecklist(index) })).font(Theme.smallFont)
            }
            Text("仅记录自评，不当作独立掌握。").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            if session.interaction == "writing", !session.hasWritingDraft {
                Text("先写下英文回答，再自评。").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
            HStack {
                Button("都做到了") { store.v2SelfAssess(true) }.buttonStyle(PrimaryButtonStyle())
                Button("还需要练") { store.v2SelfAssess(false) }.buttonStyle(SecondaryButtonStyle())
            }
            .disabled(store.recordingIsActive || !session.hasListeningEvidence ||
                      (session.interaction == "speaking" && (store.cannotSpeak || store.v2Quiet)) ||
                      (session.interaction == "writing" && !session.hasWritingDraft))
        }
    }

    private func help(_ session: V2StepSession) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach([HelpKind.hint, .originalText, .translation, .subtitle, .modelAnswer, .board].filter { session.helps[$0] != nil }, id: \.self) { kind in
                if let payload = session.helps[kind] {
                    VStack(alignment: .leading, spacing: 8) {
                        if kind == .hint { ForEach(Array(payload.hints.prefix(max(1, session.hintLevel)).enumerated()), id: \.offset) { Text($0.element) } }
                        if let text = payload.audioText { Text(text).font(.system(size: 20, design: .serif)) }
                        if let text = payload.audioZh { Text(text) }
                        if let text = payload.modelAnswer { Text(text).font(.system(size: 20, design: .serif)) }
                        ForEach(payload.board, id: \.self) { Text($0) }
                    }.font(Theme.smallFont).textSelection(.enabled).padding(16).frame(maxWidth: .infinity, alignment: .leading).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            if showAllHelp {
                V2Wrap {
                    ForEach([HelpKind.hint, .originalText, .translation, .modelAnswer, .board], id: \.self) { kind in Button(kind.displayName) { store.v2RequestHelp(kind) }.buttonStyle(SecondaryButtonStyle()) }
                }
            }
        }
    }

    @ViewBuilder private func controls(_ session: V2StepSession) -> some View {
        if !session.requiresSelfAssessment {
            HStack {
                Button(session.requiresAudio ? "查看原文" : "查看提示", systemImage: "sparkles") { store.v2RequestHelp(session.requiresAudio ? .originalText : .hint) }.buttonStyle(LinkButtonStyle())
                Button("更多帮助") { showAllHelp.toggle() }.buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                Spacer()
                if store.v2PlacementIndex != nil { Button("暂不确定") { store.v2Skip() }.buttonStyle(LinkButtonStyle()) }
                Button(session.isSubmitting ? "提交中…" : session.interaction == "writing" ? "对照示例" : "提交答案") { store.v2Submit() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!session.canSubmit || !session.hasListeningEvidence)
                    .keyboardShortcut(.return, modifiers: .command)
            }
        }
    }

    private func result(_ session: V2StepSession, _ submission: V2Submission) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 10) {
                Text(submission.receipt.classification.displayName).font(Theme.sectionFont)
                let options = session.start.question.payload.options ?? []
                let choice = session.selected.sorted().compactMap { options.indices.contains($0) ? options[$0].text : nil }.joined(separator: "、")
                let mine = session.interaction == "choice" ? choice : session.interaction == "assembly" ? session.assembledText : session.text
                if !mine.isEmpty { Text("你的回答　" + mine).textSelection(.enabled) }
                let expected = (session.start.question.payload.correctIndices ?? []).compactMap { options.indices.contains($0) ? options[$0].text : nil }.joined(separator: "、")
                if let answer = submission.receipt.modelAnswer ?? (expected.isEmpty ? nil : expected) {
                    Text("参考　" + answer).font(.system(size: 18, design: .serif)).textSelection(.enabled)
                }
                if let original = submission.receipt.audioText { Text(original).font(.system(size: 18, design: .serif)).textSelection(.enabled) }
                Text(submission.receipt.feedbackBody).font(Theme.smallFont)
                if let details = submission.receipt.explanation, details != submission.receipt.feedbackBody { Text(details).font(Theme.smallFont) }
                if submission.selfAssessmentOnly { Text("只记录自评，不计正式成绩。").font(Theme.captionFont) }
                if submission.conflict { Text("该作答已提交，保留原回执。").font(Theme.captionFont) }
            }.padding(20).frame(maxWidth: .infinity, alignment: .leading).background(Theme.mintSoft).foregroundStyle(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 12))
            HStack {
                if store.v2PlacementIndex == nil, let key = session.step.stepKey {
                    Button("再练一次") {
                        if store.currentPage == .v2Practice(key) { store.v2DiscardRecording(); store.openV2Practice(key) }
                        else { store.startV2Practice(key) }
                    }.buttonStyle(SecondaryButtonStyle())
                }
                Spacer()
                Button(nextTitle) {
                    if store.v2PlacementIndex != nil { store.continueV2Placement() }
                    else if store.v2PracticeKey != nil { leave() }
                    else {
                        store.selectV2Section(.today)
                        if let next = store.v2Plan?.nextStep() { store.startV2Step(next) }
                        else { store.navigate(to: .v2Summary) }
                    }
                }.buttonStyle(PrimaryButtonStyle())
            }
        }
    }

    private var nextTitle: String {
        if let index = store.v2PlacementIndex { return index == 2 ? "查看结果" : "下一题" }
        if store.v2PracticeKey != nil { return "结束练习" }
        return store.v2Plan?.nextStep() == nil ? "查看小结" : "下一项"
    }

    private func leave() {
        store.leaveV2Step()
        if store.pages.count > 1 { store.goBack() } else { store.selectV2Section(.today) }
    }

    private var placementResult: some View {
        let steps = store.v2?.curriculum.placementSteps ?? []
        return VStack(alignment: .leading, spacing: 18) {
            StatusBadge(text: "起点自测 · 练习建议")
            if let level = store.v2PlacementRecommendation {
                Text("建议从 \(level) 开始").font(Theme.titleFont)
            } else if store.v2PlacementPreviouslySeen {
                Text("练习结束，保留已有起点").font(Theme.titleFont)
            } else {
                Text("本次未测齐，不调整学习起点").font(Theme.titleFont)
            }
            ForEach(Array(zip(steps, store.v2PlacementResults).enumerated()), id: \.offset) { index, item in
                let (step, result) = item
                let skill = step.evidenceAbilityValue?.masteryLabel ?? step.displayTitle
                Text("第 \(index + 1) 题 · \(skill)：\(result == .notEvaluated ? "未测" : result.displayName)")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            }
            Text("口语、写作未测。结果只用于选择练习，不评定 CEFR 等级。").foregroundStyle(Theme.textSecondary)
            HStack { Button("开始学习") { store.selectV2Section(.today) }.buttonStyle(PrimaryButtonStyle()); Button("学习路线") { store.selectV2Section(.courses) }.buttonStyle(SecondaryButtonStyle()) }
        }.cardStyle(padding: 32).frame(maxWidth: 830).frame(maxWidth: .infinity)
    }
}
