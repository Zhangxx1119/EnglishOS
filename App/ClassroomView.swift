import SwiftUI
import EnglishOSCore

struct ClassroomView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        if let session = store.classroom {
            content(session)
        } else {
            EmptyPracticeView(title: "AI 课堂", message: "当前没有口语任务。可以导入新主题，或先完成今天的听力练习。", symbol: "waveform")
        }
    }

    private func content(_ s: ClassroomSession) -> some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                header(s)
                HStack(alignment: .top, spacing: 20) {
                    mainColumn(s)
                    boardPanel(s)
                }
                footer(s)
            }
        }
    }

    private var capabilityBadge: (String, Color, Color) {
        guard let caps = store.capabilities else { return ("内置课堂", Theme.textSecondary, Theme.cardMuted) }
        switch caps.mode {
        case .basic:
            return ("内置课堂", Theme.accent, Theme.mintSoft)
        case .localAI:
            return caps.chatReady ? ("本机 AI 可用", Theme.greenText, Theme.greenSoft) : ("本机 AI 未就绪 · 内置课堂", Theme.amberText, Theme.amberBg)
        case .onlineAI:
            return caps.chatReady ? ("在线 AI 已授权", Theme.greenText, Theme.greenSoft) : ("在线 AI 不可用 · 内置课堂", Theme.amberText, Theme.amberBg)
        }
    }

    private func header(_ s: ClassroomSession) -> some View {
        let badge = capabilityBadge
        return HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(s.question.stem.isEmpty ? "口头回应" : s.question.stem)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                if let prompt = s.question.payload.promptZh, !prompt.isEmpty {
                    Text(prompt)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                }
                if let reason = s.practiceReason {
                    StatusBadge(text: reason, foreground: Theme.amberText, background: Theme.amberBg)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 8) {
                StatusBadge(text: badge.0, foreground: badge.1, background: badge.2)
                    .accessibilityIdentifier("classroom.capability")
                if let lesson = s.lesson {
                    Text("\(lesson.id) · \(lesson.title)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
    }

    private func mainColumn(_ s: ClassroomSession) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                teacherBubble(s)
                Rectangle().fill(Theme.border).frame(height: 1)
                answerSection(s)
                if let receipt = s.receipt, !s.editTranscriptMode {
                    feedbackSection(s, receipt)
                }
                if s.showModelAnswer, s.receipt != nil {
                    modelAnswerPanel(s)
                }
                if s.hintLevel > 0, s.receipt == nil || s.receipt?.classification == .retry {
                    hintList(s)
                }
            }
            .cardStyle(padding: 24, radius: 18)

            actionRow(s)
        }
    }

    private func teacherBubble(_ s: ClassroomSession) -> some View {
        let teacherText = s.question.payload.audioText ?? s.question.stem
        let sub = s.question.payload.audioText != nil ? (s.question.payload.promptZh ?? "") : "任务卡"
        return HStack(alignment: .center, spacing: 14) {
            IconTile(symbol: "waveform", size: 42)
            VStack(alignment: .leading, spacing: 5) {
                Text("同事 · \(sub.isEmpty ? "口头回应" : sub)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .lineLimit(1)
                Text(teacherText)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if s.question.payload.audioId != nil {
                Button {
                    store.classroomPlayPrompt()
                } label: {
                    Image(systemName: store.audio.isPlaying && store.audio.activeToken == "classroom.prompt" ? "speaker.wave.2.fill" : "speaker.wave.2")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: 36, height: 36)
                        .background(Theme.mintSoft)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("播放同事的话")
                .accessibilityIdentifier("classroom.playPrompt")
            }
        }
    }

    private var answerBinding: Binding<String> {
        Binding(get: { store.classroom?.answerText ?? "" }, set: { store.updateClassroomAnswer($0) })
    }

    private func answerSection(_ s: ClassroomSession) -> some View {
        let editable = (s.receipt == nil || s.receipt?.classification == .retry) && !s.isSubmitting
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("我的回答")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                if s.editTranscriptMode {
                    StatusBadge(text: "人工修订中", foreground: Theme.amberText, background: Theme.amberBg)
                } else if s.receipt != nil {
                    StatusBadge(text: "已确认转写", foreground: Theme.textSecondary, background: Theme.cardMuted)
                }
            }
            ZStack(alignment: .topLeading) {
                if s.answerText.isEmpty && editable {
                    Text("说出你的回答，或先把要说的话写在这里")
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(Theme.textFaint)
                        .padding(.top, 8)
                        .padding(.leading, 2)
                }
                TextEditor(text: answerBinding)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .frame(minHeight: 46, maxHeight: 96)
                    .disabled(!editable)
                    .accessibilityIdentifier("classroom.answer")
            }
            if s.editTranscriptMode {
                HStack(spacing: 10) {
                    Text("修改转写文字后重新提交，只作为文字证据，本次记为辅助确认。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.amberText)
                    Spacer()
                    Button("取消") { store.classroomCancelEditTranscript() }
                        .buttonStyle(SecondaryButtonStyle())
                    Button("重新提交") { store.classroomSubmit() }
                        .buttonStyle(PrimaryButtonStyle())
                }
            }
            if s.receipt == nil || s.receipt?.classification == .retry {
                recordingRow(s)
            }
        }
    }

    private func recordingRow(_ s: ClassroomSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Button {
                    store.classroomToggleRecording()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: store.recordingIsActive ? "stop.fill" : "mic")
                            .font(.system(size: 13, weight: .bold))
                        Text(store.recordingIsActive ? "停止录音 \(MinutesFormat.mmss(store.recordingElapsed))" : (s.recordingURL == nil ? "录音回答" : "重录"))
                    }
                }
                .buttonStyle(store.recordingIsActive ? AnyButtonStyle(DangerPillButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))
                .disabled(s.isSubmitting)
                .accessibilityIdentifier("classroom.record")

                if s.recordingURL != nil, !store.recordingIsActive {
                    Button {
                        store.classroomPlayRecording()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: store.recordingIsPlayingBack ? "stop.fill" : "play.fill").font(.system(size: 11, weight: .bold))
                            Text(store.recordingIsPlayingBack ? "停止回放" : "回放录制 \(MinutesFormat.mmss(s.recordingDuration))")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    Button("删除录音") { store.classroomDiscardRecording() }
                        .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                    Spacer(minLength: 0)
                }
            }
            if s.recordingURL != nil, s.answerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !store.recordingIsActive {
                HStack(spacing: 10) {
                    Text("没有转写？可以直接自评（记为未评估）：")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                    Button("说对了") { store.classroomSelfAssess(good: true) }
                        .buttonStyle(SecondaryButtonStyle())
                    Button("还说不好") { store.classroomSelfAssess(good: false) }
                        .buttonStyle(SecondaryButtonStyle())
                }
            }
            if s.recordingPermissionDenied && !store.recordingIsActive {
                Text("麦克风未授权：可以改用文字回答，或在系统设置中允许麦克风。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.amberText)
            } else if s.recordingInterrupted && !store.recordingIsActive {
                Text("录音已停止，可以重录或改用文字。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.amberText)
            } else if s.recordingWasSilent && !store.recordingIsActive && s.recordingURL != nil {
                Text("这次没有检测到足够的声音，可以重录或改用文字。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.amberText)
            }
        }
        .padding(.top, 2)
    }

    private func feedbackSection(_ s: ClassroomSession, _ receipt: AttemptReceipt) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            FeedbackBanner(receipt: receipt)
                .accessibilityIdentifier("classroom.feedback")
            if s.isEnhancing {
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text("老师正在整理反馈…").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                }
            }
            if let enhancement = s.enhancement, enhancement.applied {
                VStack(alignment: .leading, spacing: 4) {
                    Text(enhancement.source == "online" ? "在线老师补充" : "本机老师补充")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                    Text(enhancement.feedback)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .softCard(padding: 12, radius: 12, fill: Theme.mintSoft)
            }
            if let note = s.feedbackNote, !note.isEmpty {
                Text(note).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
            }
            if receipt.classification == .retry {
                if let start = s.question.payload.sentenceStart, !start.isEmpty, !s.showModelAnswer {
                    HStack(spacing: 6) {
                        Text("先试试这个开头：").font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                        Text(start).font(.system(size: 15, weight: .bold)).foregroundStyle(Theme.textPrimary)
                    }
                }
                if s.hintLevel < (s.question.payload.hints?.count ?? 0) {
                    Button {
                        store.classroomRequestHint()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "lightbulb").font(.system(size: 12, weight: .semibold))
                            Text("给我一点提示（\(s.hintLevel)/\(s.question.payload.hints?.count ?? 0)）")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("classroom.hint")
                }
            }
        }
    }

    private func modelAnswerPanel(_ s: ClassroomSession) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("参考表达（可用于对照，不要求背相同句子）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
            if let model = s.question.payload.modelAnswer, !model.isEmpty {
                Text(model)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.accentStrong)
                    .fixedSize(horizontal: false, vertical: true)
            }
            let normalizedModel = WordNormalizer.normalize(s.question.payload.modelAnswer ?? "")
            let variants = (s.question.payload.acceptedAnswers ?? []).filter { WordNormalizer.normalize($0) != normalizedModel }
            if !variants.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(variants.prefix(3), id: \.self) { variant in
                        Text("· \(variant)").font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
    }

    private func hintList(_ s: ClassroomSession) -> some View {
        let hints = s.question.payload.hints ?? []
        return VStack(alignment: .leading, spacing: 8) {
            ForEach(0..<min(s.hintLevel, hints.count), id: \.self) { index in
                HStack(alignment: .top, spacing: 8) {
                    Text("\(index + 1)").font(.system(size: 11, weight: .bold)).foregroundStyle(Theme.amberText)
                        .frame(width: 18, height: 18).background(Theme.amberBg).clipShape(Circle())
                    Text(hints[index]).font(.system(size: 13)).foregroundStyle(Theme.textPrimary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 12, radius: 12, fill: Theme.amberBg)
    }

    @ViewBuilder
    private func actionRow(_ s: ClassroomSession) -> some View {
        let hasReceipt = s.receipt != nil
        let isRetry = s.receipt?.classification == .retry
        HStack(spacing: 12) {
            if hasReceipt && isRetry && !s.editTranscriptMode {
                Button {
                    store.classroomRetry()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "mic").font(.system(size: 13, weight: .semibold))
                        Text("再说一次")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("classroom.retry")
                Button("转写有误") { store.classroomEditTranscript() }
                    .buttonStyle(LinkButtonStyle(color: Theme.accent))
                    .padding(.leading, 4)
                Spacer()
                if !s.showModelAnswer {
                    Button("看示范") { store.classroomRevealModel() }
                        .buttonStyle(SecondaryButtonStyle())
                }
            } else if let receipt = s.receipt, receipt.classification == .independent || receipt.classification == .assisted {
                if !s.showModelAnswer {
                    Button("看参考表达") { store.classroomRevealModel() }
                        .buttonStyle(SecondaryButtonStyle())
                }
                Spacer()
                Button(store.nextActionTitle) { store.continueToNextSuggested() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("classroom.next")
            } else if hasReceipt && s.receipt?.classification == .notEvaluated {
                Text("这道题记为未评估，不计入有效分母。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Button("回到今天") { store.goToRoot(.today) }
                    .buttonStyle(SecondaryButtonStyle())
                Button(store.nextActionTitle) { store.continueToNextSuggested() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("classroom.next")
            } else if s.editTranscriptMode {
                Spacer()
            } else {
                if !s.showModelAnswer {
                    Button("看示范") { store.classroomRevealModel() }
                        .buttonStyle(SecondaryButtonStyle())
                }
                Spacer()
                Button {
                    store.classroomSubmit()
                } label: {
                    Text(s.isSubmitting ? "正在保存…" : "提交回答")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(s.answerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || s.isSubmitting)
                .opacity(s.answerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
                .accessibilityIdentifier("classroom.submit")
            }
        }
    }

    private func boardPanel(_ s: ClassroomSession) -> some View {
        let collapsed = !s.boardExpanded && s.receipt == nil
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("课堂板书")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Image(systemName: "book")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.accent)
            }
            if collapsed {
                Text("需要时再展开板书。展开会记为提示，本次最高为辅助完成。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("展开板书") { store.classroomToggleBoard() }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("classroom.board.expand")
            } else {
                let board = s.question.payload.board ?? []
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Array(board.enumerated()), id: \.offset) { index, item in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.en)
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(Theme.accentStrong)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(item.zh)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textSecondary)
                            HStack(spacing: 12) {
                                Button {
                                    store.classroomPlayBoard(item, index: index)
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: "speaker.wave.2").font(.system(size: 11, weight: .semibold))
                                        Text("听示范").font(.system(size: 12, weight: .medium))
                                    }
                                    .foregroundStyle(Theme.accent)
                                }
                                .buttonStyle(.plain)
                                if let wordId = item.wordId {
                                    Button {
                                        store.classroomOpenDictionary()
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: "magnifyingglass").font(.system(size: 11, weight: .semibold))
                                            Text("查看 \(wordId)").font(.system(size: 12, weight: .medium))
                                        }
                                        .foregroundStyle(Theme.accent)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        if index < board.count - 1 {
                            Rectangle().fill(Theme.border).frame(height: 1)
                        }
                    }
                }
                if let wordId = s.question.payload.boardLinkWord, !board.contains(where: { $0.wordId == wordId }) {
                    Button {
                        store.classroomOpenDictionary()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "magnifyingglass").font(.system(size: 12, weight: .semibold))
                            Text("查看 \(wordId)")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("classroom.board.dictionary")
                }
                if s.receipt == nil {
                    Button("收起板书") { store.classroomToggleBoard() }
                        .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                }
                Rectangle().fill(Theme.border).frame(height: 1)
                Text(s.helps.isEmpty ? "先独立回答，需要时再看板书。" : "本次已看提示。\n下次换一句独立回答。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .lineSpacing(4)
            }
        }
        .frame(width: 286, alignment: .leading)
        .softCard(padding: 20, radius: 18, fill: Theme.cardMuted)
    }

    private func footer(_ s: ClassroomSession) -> some View {
        HStack(spacing: 8) {
            Text(store.recordingIsActive ? "正在录音 · 离开本题后删除" : (s.recordingURL != nil ? "录音已停止 · 离开本题后删除" : "未收藏的临时录音在离开本题后删除"))
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
            Spacer()
            Text(s.formal ? "正式检查 · 首次作答" : (s.sessionKind == .practice ? "练习模式" : "复练 · 不计入检查"))
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
    }
}

struct DangerPillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Theme.danger.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
