import SwiftUI
import EnglishOSCore

struct ListeningView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        if let session = store.listening {
            content(session)
        } else {
            EmptyPracticeView(title: "听力训练", message: "当前没有可练的听力题。可以导入新主题，或先完成今天的安排。", symbol: "headphones")
        }
    }

    private func content(_ s: ListeningSession) -> some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 18) {
                header(s)
                playerCard(s)
                if s.subtitleMode != .hidden, s.receipt == nil {
                    subtitlePanel(s)
                }
                if s.showOriginal {
                    originalPanel(s)
                }
                if let receipt = s.receipt {
                    FeedbackBanner(receipt: receipt, revealsOriginal: true)
                        .accessibilityIdentifier("listening.feedback")
                }
                optionsList(s)
                Text("没听清？可以重播、慢放或查看原文。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                bottomBar(s)
            }
            .background(
                KeyCaptureView(
                    onSpace: {
                        store.listeningPlayPause()
                    },
                    onEscape: {
                        store.listeningStop()
                    },
                    onReturn: {
                        if store.listeningCanAnswer, let current = store.listening, !current.selected.isEmpty {
                            store.listeningSubmit()
                        }
                    }
                )
            )
        }
    }

    private func header(_ s: ListeningSession) -> some View {
        let all = store.engine.catalog.questions(lessonId: s.question.lessonId, kind: .listeningChoice)
        let idx = (all.firstIndex { $0.id == s.question.id } ?? 0) + 1
        return HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(s.question.stem.isEmpty ? "听一句话，选出最接近的意思" : s.question.stem)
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
            VStack(alignment: .trailing, spacing: 6) {
                StatusBadge(text: "第 \(idx) / \(max(all.count, 1)) 题", foreground: Theme.textSecondary, background: Theme.cardMuted)
                if s.lesson != nil {
                    Text("\(s.question.lessonId) · \(s.lesson?.title ?? "")")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
    }

    private func mediaDuration(_ s: ListeningSession) -> Double {
        guard let audioId = s.question.payload.audioId, let media = store.engine.catalog.media(id: audioId), media.durationMs > 0 else { return 3 }
        return Double(media.durationMs) / 1000.0
    }

    private func playerCard(_ s: ListeningSession) -> some View {
        let tokenMatch = store.audio.activeToken == "listening"
        let playing = store.audio.isPlaying && tokenMatch
        let progress = tokenMatch && store.audio.duration > 0 ? min(1, store.audio.currentTime / store.audio.duration) : 0
        let total = mediaDuration(s)
        let showCurrent = tokenMatch && store.audio.currentTime > 0.05
        let timeText = MinutesFormat.mmss(showCurrent ? store.audio.currentTime : total)
        return VStack(spacing: 14) {
            HStack(spacing: 18) {
                Button {
                    store.listeningPlayPause()
                } label: {
                    ZStack {
                        Circle().fill(Theme.accent)
                        Image(systemName: playing ? "pause.fill" : "play.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Color.white)
                            .offset(x: playing ? 0 : 2)
                    }
                    .frame(width: 58, height: 58)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(playing ? "暂停播放" : "播放")
                .accessibilityIdentifier("listening.play")

                WaveformView(seed: s.question.id, progress: progress, barColor: Theme.accent.opacity(0.72), playedColor: Theme.accentStrong, barCount: 70, spacing: 3, minHeight: 9, maxHeight: 52)
                    .frame(maxWidth: .infinity)

                Text(timeText)
                    .font(.system(size: 16, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.textPrimary)
                    .frame(width: 48, alignment: .trailing)
            }
            HStack(spacing: 16) {
                Text("空格键重播")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                Spacer(minLength: 8)
                Menu {
                    ForEach([("0.6", Float(0.6)), ("0.8", Float(0.8)), ("1.0", Float(1.0)), ("1.2", Float(1.2))], id: \.0) { item in
                        Button {
                            store.listeningSetRate(item.1)
                        } label: {
                            if abs(s.rate - item.1) < 0.01 {
                                Label("\(item.0) 倍速", systemImage: "checkmark")
                            } else {
                                Text("\(item.0) 倍速")
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Text(rateLabel(s.rate))
                        Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold))
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .disabled(s.receipt != nil && s.receipt?.classification != .retry)

                Menu {
                    Button {
                        store.listeningSetSubtitle(.hidden)
                    } label: {
                        if s.subtitleMode == .hidden { Label("不显示字幕", systemImage: "checkmark") } else { Text("不显示字幕") }
                    }
                    Button {
                        store.listeningSetSubtitle(.english)
                    } label: {
                        if s.subtitleMode == .english { Label("显示英文", systemImage: "checkmark") } else { Text("显示英文") }
                    }
                    Button {
                        store.listeningSetSubtitle(.chinese)
                    } label: {
                        if s.subtitleMode == .chinese { Label("显示中文", systemImage: "checkmark") } else { Text("显示中文") }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Text(subtitleLabel(s.subtitleMode))
                        Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold))
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .disabled(s.receipt != nil && s.receipt?.classification != .retry)

                Spacer(minLength: 8)
                Text("已听 \(s.playCount) 遍")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func rateLabel(_ rate: Float) -> String {
        switch rate {
        case 0.6: return "0.6 倍速"
        case 0.8: return "0.8 倍速"
        case 1.2: return "1.2 倍速"
        default: return "1.0 倍速"
        }
    }

    private func subtitleLabel(_ mode: SubtitleMode) -> String {
        switch mode {
        case .hidden: return "不显示字幕"
        case .english: return "英文字幕"
        case .chinese: return "中文字幕"
        }
    }

    private func subtitlePanel(_ s: ListeningSession) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(s.subtitleMode == .english ? "英文字幕 · 已记为提示" : "中文字幕 · 已记为提示")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.amberText)
            Text(s.subtitleMode == .english ? (s.question.payload.audioText ?? "") : (s.question.payload.audioZh ?? ""))
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 16, radius: 14, fill: Theme.amberBg)
    }

    private func originalPanel(_ s: ListeningSession) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("原文 · 已记为提示")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.amberText)
                Spacer()
                Button("收起原文") { store.listeningToggleOriginal() }
                    .buttonStyle(LinkButtonStyle(color: Theme.amberText))
            }
            Text(s.question.payload.audioText ?? "")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            Text(s.question.payload.audioZh ?? "")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 16, radius: 14, fill: Theme.amberBg)
    }

    private func optionsList(_ s: ListeningSession) -> some View {
        let options = s.question.payload.options ?? []
        let order = ChoiceOrder.indices(count: options.count, attemptID: s.attemptId)
        let canAnswer = store.listeningCanAnswer
        let correct = Set(s.question.payload.correctIndices ?? [])
        return VStack(spacing: 12) {
            ForEach(Array(order.enumerated()), id: \.element) { position, index in
                let option = options[index]
                let isSelected = s.selected.contains(index)
                let showCorrect = s.receipt != nil && s.receipt?.classification != .retry && correct.contains(index)
                Button {
                    store.listeningToggleOption(index)
                } label: {
                    HStack(spacing: 14) {
                        Text(letter(position))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(isSelected || showCorrect ? Theme.accent : Theme.textSecondary)
                            .frame(width: 28, height: 28)
                            .background((isSelected || showCorrect) ? Theme.mintSoftStrong : Theme.cardMuted)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        Text(option.text)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 8)
                        ZStack {
                            Circle()
                                .stroke(isSelected ? Theme.accent : Theme.border, lineWidth: 1.5)
                                .frame(width: 18, height: 18)
                            if isSelected || showCorrect {
                                Circle().fill(Theme.accent).frame(width: 9, height: 9)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(isSelected || showCorrect ? Theme.mintSoft : Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(isSelected || showCorrect ? Theme.accent.opacity(0.7) : Theme.border, lineWidth: isSelected || showCorrect ? 1.5 : 1))
                    .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(!canAnswer)
                .accessibilityIdentifier("listening.option.\(position)")
            }
        }
    }

    private func letter(_ index: Int) -> String {
        guard let scalar = UnicodeScalar(65 + index) else { return "?" }
        return String(Character(scalar))
    }

    @ViewBuilder
    private func bottomBar(_ s: ListeningSession) -> some View {
        HStack(spacing: 12) {
            Button {
                store.listeningToggleOriginal()
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "book").font(.system(size: 13, weight: .semibold))
                    Text(s.showOriginal ? "收起原文" : "查看原文")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityIdentifier("listening.original")

            Spacer()

            if s.receipt == nil {
                Button {
                    store.listeningSubmit()
                } label: {
                    Text(s.isSubmitting ? "正在保存…" : "提交并练习回答")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(s.selected.isEmpty || s.isSubmitting)
                .opacity(s.selected.isEmpty ? 0.55 : 1)
                .accessibilityIdentifier("listening.submit")
            } else if let receipt = s.receipt, receipt.classification == .retry {
                Button {
                    store.listeningSubmit()
                } label: {
                    Text("再次提交")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(s.selected.isEmpty || s.isSubmitting)
                .opacity(s.selected.isEmpty ? 0.55 : 1)
                .accessibilityIdentifier("listening.submit")
            } else {
                Button("回到今天") { store.goToRoot(.today) }
                    .buttonStyle(SecondaryButtonStyle())
                Button(store.nextActionTitle) { store.continueToNextSuggested() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("listening.next")
            }
        }
        .padding(.top, 4)
    }
}
