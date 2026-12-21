import SwiftUI
import EnglishOSCore

private let optionKeys: [KeyEquivalent] = ["1", "2", "3", "4", "5", "6"]

private func optionKey(_ index: Int) -> KeyEquivalent {
    optionKeys[min(max(0, index), optionKeys.count - 1)]
}

private func badgeStyle(_ classification: Classification) -> (String, Color, Color) {
    switch classification {
    case .independent: return ("独立完成", Theme.greenText, Theme.greenSoft)
    case .assisted: return ("辅助完成", Theme.accent, Theme.mintSoft)
    case .retry: return ("待复练", Theme.amberText, Theme.amberBg)
    case .notEvaluated: return ("未评估", Theme.textSecondary, Theme.neutralBadgeBg)
    }
}

// MARK: - Study card

struct VocabularyStudyView: View {
    @EnvironmentObject var store: AppStore
    let session: VocabularyStudySession

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 16) {
                topBar
                if session.phase == .question {
                    questionCard
                } else if let outcome = session.outcome {
                    resultCard(outcome)
                }
            }
            .frame(maxWidth: 860, alignment: .leading)
        }
        .onAppear { store.noteInteraction() }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                store.finishVocabularySession()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                    Text("退出本次练习")
                }
            }
            .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            .keyboardShortcut(.cancelAction)
            .accessibilityIdentifier("vocab.study.exit")
            Spacer()
            if session.start.isNew { StatusBadge(text: "教学预览", foreground: Theme.accent, background: Theme.mintSoft) } else { StatusBadge(text: "独立检查", foreground: Theme.amberText, background: Theme.amberBg) }
            if session.start.isReview { StatusBadge(text: "复习", foreground: Theme.amberText, background: Theme.amberBg) }
            StatusBadge(text: session.start.taskType.displayName, foreground: Theme.accent, background: Theme.mintSoft)
            StatusBadge(text: session.start.ability.masteryLabel, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
            if session.start.reviewStatus != "published" && session.start.reviewStatus != "待复核" {
                StatusBadge(text: session.start.reviewStatus, foreground: Theme.amberText, background: Theme.amberBg)
            }
        }
    }

    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            headerLine
            Rectangle().fill(Theme.border).frame(height: 1)
            switch session.start.taskType {
            case .recognition:
                recognitionQuestion
            case .listening:
                listeningQuestion
            case .spelling:
                spellingQuestion
            case .speaking:
                speakingQuestion
            case .collocation:
                collocationQuestion
            }
            if session.start.taskType != .speaking {
                hintArea
                submitRow
            }
        }
        .cardStyle(padding: 24, radius: 18)
    }

    private var headerLine: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.start.prompt)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("场景：\(session.start.domain) / \(session.start.topic)\(session.start.isNew ? " · 第一次学习" : "")")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer()
        }
    }

    private func wordHeader(showMeaning: Bool) -> some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(session.start.lemma)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                HStack(spacing: 10) {
                    if !session.start.phonetic.isEmpty {
                        Text(session.start.phonetic).font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.textSecondary)
                    }
                    if !session.start.pos.isEmpty && session.start.pos != "待完善" {
                        Text(session.start.pos).font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.accent)
                            .padding(.horizontal, 8).padding(.vertical, 3).background(Theme.mintSoft).clipShape(Capsule())
                    }
                    if showMeaning {
                        Text(session.start.cn).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                    }
                }
            }
            Spacer()
            if session.start.audioId != nil {
                Button {
                    store.vocabularyPlayAudio()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2").font(.system(size: 13, weight: .semibold))
                        Text("听发音")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .keyboardShortcut(.space, modifiers: [])
                .accessibilityIdentifier("vocab.study.play")
            }
        }
    }

    private var recognitionQuestion: some View {
        VStack(alignment: .leading, spacing: 14) {
            wordHeader(showMeaning: false)
            optionsList(session.start.options)
        }
    }

    private var listeningQuestion: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                IconTile(symbol: "headphones", size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text("听发音，选出中文释义")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(session.start.audioPlayed ? "已播放音频；重听不会自动标为辅助，使用下方「看提示」会记为辅助。" : "请先播放音频；音频未成功播放前不能选择或提交。")
                        .font(.system(size: 12))
                        .foregroundStyle(session.start.audioPlayed ? Theme.textTertiary : Theme.amberText)
                }
                Spacer()
                if session.start.audioId != nil {
                    Button {
                        store.vocabularyPlayAudio()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "speaker.wave.2.fill").font(.system(size: 13, weight: .semibold))
                            Text("播放发音")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .keyboardShortcut(.space, modifiers: [])
                    .accessibilityIdentifier("vocab.study.play")
                }
            }
            optionsList(session.start.options, disabled: !session.start.audioPlayed)
        }
    }

    private func optionsList(_ options: [String], disabled: Bool = false) -> some View {
        VStack(spacing: 10) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                let selected = session.selectedIndex == index
                Button {
                    store.vocabularySelectOption(index)
                } label: {
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(selected ? Color.white : Theme.accent)
                            .frame(width: 26, height: 26)
                            .background(selected ? Theme.accent : Theme.mintSoft)
                            .clipShape(Circle())
                        Text(option)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(selected ? Theme.selection : Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(selected ? Theme.accent.opacity(0.6) : Color.clear, lineWidth: 1))
                    .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(disabled)
                .opacity(disabled ? 0.55 : 1)
                .keyboardShortcut(optionKey(index), modifiers: [])
                .accessibilityIdentifier("vocab.option.\(index)")
            }
        }
    }

    private var spellingQuestion: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(session.start.cn)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                HStack(spacing: 8) {
                    if !session.start.pos.isEmpty && session.start.pos != "待完善" {
                        Text(session.start.pos).font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.accent)
                    }
                    Text("作答前隐藏英文与音标，提交后再显示")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            TextField("输入英文单词后按 Return 或点提交", text: Binding(get: { store.vocabularySession?.answerText ?? "" }, set: { store.vocabularySetAnswerText($0) }))
                .textFieldStyle(.plain)
                .font(.system(size: 20, weight: .semibold))
                .padding(.horizontal, 14).padding(.vertical, 12)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(session.inputError == nil ? Theme.border : Theme.danger.opacity(0.6), lineWidth: 1))
                .onSubmit { store.vocabularySubmit() }
                .accessibilityIdentifier("vocab.spelling.input")
            Text("不区分大小写与多余空格；拼错记为待复练，下一学习日再试。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
    }

    private var speakingQuestion: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(session.start.cn)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("看中文，用英语说出这个词（可先在心里组织，再自评是否说出）。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            }
            TextField("文字替代（仅作练习记录，不计独立口语）", text: Binding(get: { store.vocabularySession?.answerText ?? "" }, set: { store.vocabularySetAnswerText($0) }))
                .textFieldStyle(.plain)
                .font(.system(size: 15))
                .padding(.horizontal, 12).padding(.vertical, 10)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityIdentifier("vocab.speaking.typed")
            HStack(spacing: 10) {
                Button("说出来了（自评）") { store.vocabularySubmitSpeaking(rating: "said") }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("vocab.speaking.said")
                Button("还没说出（自评）") { store.vocabularySubmitSpeaking(rating: "unsure") }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("vocab.speaking.unsure")
                Button("提交文字（仅练习记录）") {
                    if !(store.vocabularySession?.answerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true) {
                        store.vocabularySubmitSpeaking(rating: "typed")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
            }
            Text("离线版本没有可靠的自动口语评分：自评与文字替代只记未评估，不产生独立口语通过、不生成发音分数。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.amberText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var collocationQuestion: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                IconTile(symbol: "text.badge.checkmark", size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text("场景搭配")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("选择正确的英文搭配；作答前隐藏目标词与例句")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
            }
            optionsList(session.start.options)
        }
    }

    private var hintArea: some View {
        VStack(alignment: .leading, spacing: 8) {
            if session.hintShown {
                VStack(alignment: .leading, spacing: 5) {
                    Text("提示（本次会记为辅助完成）")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.amberText)
                    if !session.start.translation.isEmpty {
                        Text("例句翻译：\(session.start.translation)")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    if !session.start.example.isEmpty {
                        Text("例句：\(session.start.example)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                    }
                    if session.start.example.isEmpty && session.start.translation.isEmpty {
                        Text("「\(session.start.lemma)」：\(session.start.cn)")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.amberBg)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            } else {
                Button("看提示（记为辅助）") { store.vocabularyRevealHint() }
                    .buttonStyle(LinkButtonStyle(color: Theme.amberText))
                    .accessibilityIdentifier("vocab.study.hint")
            }
        }
    }

    private var submitRow: some View {
        HStack(spacing: 10) {
            if let error = session.inputError {
                Text(error).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.danger)
                    .accessibilityIdentifier("vocab.study.error")
            }
            Spacer()
            Button("提交") { store.vocabularySubmit() }
                .buttonStyle(PrimaryButtonStyle())
                .keyboardShortcut(.return, modifiers: [])
                .accessibilityIdentifier("vocab.submit")
        }
    }

    private func resultCard(_ outcome: VocabularyAttemptOutcome) -> some View {
        let badge = badgeStyle(outcome.classification)
        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                StatusBadge(text: badge.0 + (outcome.classification == .notEvaluated && !outcome.selfRating.isEmpty ? " · 自评/文字练习" : ""), foreground: badge.1, background: badge.2)
                StatusBadge(text: outcome.taskType.displayName, foreground: Theme.accent, background: Theme.mintSoft)
                StatusBadge(text: outcome.ability.masteryLabel, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                if outcome.reviewStatus != "published" && outcome.reviewStatus != "待复核" {
                    StatusBadge(text: outcome.reviewStatus, foreground: Theme.amberText, background: Theme.amberBg)
                }
                Spacer()
            }
            Text(outcome.headline)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("vocab.result.headline")
            Text(outcome.body)
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(outcome.lemma)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    if !outcome.phonetic.isEmpty {
                        Text(outcome.phonetic).font(.system(size: 14)).foregroundStyle(Theme.textSecondary)
                    }
                    if !outcome.pos.isEmpty && outcome.pos != "待完善" {
                        Text(outcome.pos).font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.accent)
                    }
                    Spacer()
                    if outcome.audioId != nil {
                        Button {
                            store.vocabularyPlayAudio()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "speaker.wave.2").font(.system(size: 12, weight: .semibold))
                                Text("听发音")
                            }
                        }
                        .buttonStyle(LinkButtonStyle())
                    }
                }
                Text(outcome.cn)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                if let text = outcome.collocationText, let zh = outcome.collocationZh {
                    Text("搭配：\(text)（\(zh)）").font(.system(size: 13)).foregroundStyle(Theme.accentStrong)
                }
                if !outcome.example.isEmpty {
                    Text(outcome.example).font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.textPrimary).fixedSize(horizontal: false, vertical: true)
                    if !outcome.translation.isEmpty {
                        Text(outcome.translation).font(.system(size: 13)).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                if let due = outcome.nextDueDay, outcome.classification != .notEvaluated {
                    Text("下次\(outcome.ability.masteryLabel)复习：\(due)（间隔 \(outcome.intervalDays) 天）")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
                Text("本次只更新「\(outcome.ability.masteryLabel)」这一项目标证据，不覆盖其他能力或同一词其他义项的历史。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .softCard(padding: 16, radius: 14, fill: Theme.cardMuted)

            HStack(spacing: 10) {
                Button {
                    store.askVocabularyTutor(meaningId: outcome.meaningId, ability: outcome.ability, lastOutcome: outcome.headline + " " + outcome.body)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles").font(.system(size: 12, weight: .semibold))
                        Text("问 AI 教师")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("vocab.result.tutor")
                Spacer()
                Button("完成，返回列表") { store.finishVocabularySession() }
                    .buttonStyle(PrimaryButtonStyle())
                    .keyboardShortcut(.return, modifiers: [])
                    .accessibilityIdentifier("vocab.result.finish")
            }
        }
        .cardStyle(padding: 24, radius: 18)
    }
}

// MARK: - Diagnosis

struct VocabularyDiagnosisView: View {
    @EnvironmentObject var store: AppStore
    let state: VocabularyDiagnosisState
    @State private var now = Date()

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 16) {
                header
                if state.phase == .result {
                    resultView
                } else if state.phase == .listening || state.phase == .reading {
                    quizView
                } else if state.phase == .speaking {
                    speakingView
                }
            }
            .frame(maxWidth: 860, alignment: .leading)
        }
        .onReceive(ticker) { date in
            now = date
            if let current = store.vocabularyDiagnosis, current.phase != .result,
               date.timeIntervalSince1970 - current.session.startedAt >= Double(current.session.deadlineSeconds) {
                store.vocabularyDiagnosisTimedOut()
            }
        }
    }

    private var elapsed: TimeInterval {
        max(0, now.timeIntervalSince1970 - state.session.startedAt)
    }

    private var remainingText: String {
        let left = max(0, Int(Double(state.session.deadlineSeconds) - elapsed))
        return String(format: "%d:%02d", left / 60, left % 60)
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("词汇量摸底")
                    .font(Theme.titleFont)
                    .foregroundStyle(Theme.textPrimary)
                Text(state.session.items.count == 12 ? "12 词：基础 6 · 职场 3 · 技术 2 · 电商 1。先听音理解，再看词选义，最后从已理解项抽 3 个口头回应。限时 5 分钟；未完成项记未测。" : "当前仅有 \(state.session.items.count) 个可播条目（按基础/职场/技术/电商 6/3/2/1 比例补位）；先听音理解，再看词选义。限时 5 分钟；未测项不外推。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            if state.phase != .result {
                Button("退出摸底") { store.closeVocabularyDiagnosis() }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                    .accessibilityIdentifier("vocab.diag.exit")
                VStack(alignment: .trailing, spacing: 4) {
                    Text("剩余 \(remainingText)").font(.system(size: 16, weight: .bold)).foregroundStyle(remainingText == "0:00" ? Theme.danger : Theme.accent)
                    if state.phase == .listening || state.phase == .reading {
                        Text("第 \(state.index + 1) / \(state.session.items.count) 词").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                    } else {
                        Text("口头回应 \(state.oralIndex + 1) / \(state.oralQueue.count)").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private var quizView: some View {
        let item = state.session.items[min(state.index, max(0, state.session.items.count - 1))]
        let isListening = state.phase == .listening
        let options = isListening ? item.listeningOptions : item.readingOptions
        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                StatusBadge(text: isListening ? "听音理解" : "看词选义", foreground: Theme.accent, background: Theme.mintSoft)
                StatusBadge(text: item.domain, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                Spacer()
                Button("跳过这一词（记未测）") { store.vocabularyDiagnosisSkipCurrent() }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            }
            if isListening {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 14) {
                        IconTile(symbol: "headphones", size: 48)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("听发音，选出中文释义")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(Theme.textPrimary)
                            Text(state.audioPlayed ? "音频已成功播放，可以选择答案。" : (state.audioFailed ? "音频播放失败：可重试，或跳过听辨继续看词（不计听辨结果）。" : "请先播放发音；音频未成功播放前不能作答。"))
                                .font(.system(size: 12))
                                .foregroundStyle(state.audioPlayed ? Theme.textTertiary : Theme.amberText)
                        }
                        Spacer()
                        if item.audioId != nil {
                            Button {
                                store.vocabularyDiagnosisPlayAudio()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "speaker.wave.2.fill").font(.system(size: 13, weight: .semibold))
                                    Text(state.audioPlayed ? "重播发音" : "播放发音")
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .accessibilityIdentifier("vocab.diag.play")
                        }
                    }
                    if !state.audioPlayed {
                        Button("跳过听辨，继续看词（不计听辨）") { store.vocabularyDiagnosisSkipListening() }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("vocab.diag.skipListening")
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text("看词选义")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                    Text(item.lemma)
                        .font(.system(size: 38, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            let optionsDisabled = isListening && !state.audioPlayed
            VStack(spacing: 10) {
                ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                    Button {
                        store.vocabularyDiagnosisSelectOption(index)
                    } label: {
                        HStack(spacing: 12) {
                            Text("\(index + 1)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 26, height: 26)
                                .background(Theme.mintSoft)
                                .clipShape(Circle())
                            Text(option)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14).padding(.vertical, 12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(optionsDisabled)
                    .opacity(optionsDisabled ? 0.5 : 1)
                    .keyboardShortcut(optionKey(index), modifiers: [])
                    .accessibilityIdentifier("vocab.diag.option.\(index)")
                }
            }
            Text("本次作答只用于生成摸底建议并保存到本机；未完成项显示未测，不会外推“你的词汇量有多少”。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
        .cardStyle(padding: 24, radius: 18)
    }

    private var speakingView: some View {
        let id = state.oralQueue.isEmpty ? "" : state.oralQueue[min(state.oralIndex, state.oralQueue.count - 1)]
        let item = state.session.items.first { $0.candidateId == id }
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                StatusBadge(text: "口头回应 · 自评", foreground: Theme.accent, background: Theme.mintSoft)
                Spacer()
            }
            if let item {
                Text("看中文，用英语说出「\(item.cn)」")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                TextField("文字替代（仅练习记录）", text: Binding(get: { store.vocabularyDiagnosis?.typedAnswer ?? "" }, set: { store.vocabularyDiagnosis?.typedAnswer = $0 }))
                    .textFieldStyle(.plain)
                    .font(.system(size: 15))
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityIdentifier("vocab.diag.typed")
                HStack(spacing: 10) {
                    Button("说出来了（自评）") { store.vocabularyDiagnosisRateSpeaking("said") }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("vocab.diag.said")
                    Button("还没说出（自评）") { store.vocabularyDiagnosisRateSpeaking("unsure") }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("vocab.diag.unsure")
                    Button("提交文字（仅记录）") { store.vocabularyDiagnosisSubmitTyped() }
                        .buttonStyle(SecondaryButtonStyle())
                }
                Text("没有可靠自动口语评分：自评与文字替代只记入未评估，不生成独立口语证据或发音分数。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            }
        }
        .cardStyle(padding: 24, radius: 18)
    }

    private var resultView: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let result = state.result {
                HStack(spacing: 10) {
                    IconTile(symbol: "checkmark.seal", size: 44)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(state.timedOut ? "5 分钟时间到 · 摸底结束" : "摸底完成")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Theme.textPrimary)
                        Text("有效听辨 \(result.effectiveListeningTested)/\(result.totalItems) 题 · 有效阅读 \(result.effectiveReadingTested)/\(result.totalItems) 题 · 未测 \(result.untestedItems) 词 · 口头自评 \(result.speakingTested) 个")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                HStack(spacing: 14) {
                    statTile("看懂", "\(result.readingUnderstood)", "听音+看词有效尝试")
                    statTile("听懂", "\(result.listeningUnderstood)", "听音理解有效尝试")
                    statTile("口头自评", "\(result.speakingTested)", "不计独立口语")
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(result.advice)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("vocab.diag.advice")
                    Text("这是 12 词小样本的计数，不代表整体词汇量，也不换算考试分数或 CEFR 等级。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(state.session.items) { item in
                        HStack(spacing: 8) {
                            Text(item.lemma).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textPrimary).frame(width: 110, alignment: .leading)
                            Text(item.cn).font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                            Spacer()
                            Text(result.details[item.candidateId] ?? "未测")
                                .font(.system(size: 12))
                                .foregroundStyle(result.details[item.candidateId] == "未测" ? Theme.textTertiary : Theme.accent)
                        }
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
                HStack(spacing: 10) {
                    Button("按建议去学习计划") {
                        store.closeVocabularyDiagnosis()
                        store.setVocabularyTab(.plan)
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("vocab.diag.goplan")
                    Button("重新摸底") { store.startVocabularyDiagnosis() }
                        .buttonStyle(SecondaryButtonStyle())
                    Spacer()
                    Button("返回今日单词") {
                        store.closeVocabularyDiagnosis()
                        store.setVocabularyTab(.today)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }
        }
        .cardStyle(padding: 24, radius: 18)
    }

    private func statTile(_ title: String, _ value: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.textTertiary)
            Text(value).font(.system(size: 26, weight: .bold)).foregroundStyle(Theme.textPrimary)
            Text(detail).font(.system(size: 11)).foregroundStyle(Theme.textTertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
