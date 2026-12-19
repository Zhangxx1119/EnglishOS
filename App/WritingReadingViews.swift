import SwiftUI
import EnglishOSCore

// MARK: - Writing

struct WritingView: View {
    @EnvironmentObject var store: AppStore
    @FocusState private var editorFocused: Bool

    var body: some View {
        if let session = store.writing {
            content(session)
        } else {
            EmptyPracticeView(title: "写作练习", message: "当前没有写作任务。可以导入新主题，或先完成今天的口语练习。", symbol: "pencil")
        }
    }

    private func content(_ s: WritingSession) -> some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                header(s)
                HStack(alignment: .top, spacing: 20) {
                    draftCard(s)
                    feedbackPanel(s)
                }
                bottomBar(s)
                Text(s.formal ? "正式检查：首次独立提交为一个检查样本；反馈后改写记为辅助完成。" : "本次为练习或复练，不计入正式检查。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .onChange(of: s.editorFocusTick) { _, _ in
            editorFocused = true
        }
    }

    private func header(_ s: WritingSession) -> some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(s.question.stem.isEmpty ? "写一条消息" : s.question.stem)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                if let task = s.question.payload.taskZh, !task.isEmpty {
                    Text(task)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let reason = s.practiceReason {
                    StatusBadge(text: reason, foreground: Theme.amberText, background: Theme.amberBg)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                if let lesson = s.lesson {
                    Text("\(lesson.id) · \(lesson.title)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
                Text(s.formal ? "正式检查" : "练习")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }

    private var draftBinding: Binding<String> {
        Binding(get: { store.writing?.draft ?? "" }, set: { store.updateWritingDraft($0) })
    }

    private func draftCard(_ s: WritingSession) -> some View {
        let editable = store.writingCanEdit && !s.isSubmitting
        let trapPoint = s.receipt?.points.first { $0.status == "violated" }
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("我的草稿")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if s.originalDraft != nil {
                    Text("原稿已保存")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                        .accessibilityIdentifier("writing.originalSaved")
                }
            }
            Rectangle().fill(Theme.border).frame(height: 1)
            ZStack(alignment: .topLeading) {
                if s.draft.isEmpty {
                    Text("写下你的英文草稿…")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.textFaint)
                        .padding(.top, 8)
                        .padding(.leading, 2)
                }
                TextEditor(text: draftBinding)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .scrollContentBackground(.hidden)
                    .background(Color.clear)
                    .frame(minHeight: 150, maxHeight: 220)
                    .focused($editorFocused)
                    .disabled(!editable)
                    .accessibilityIdentifier("writing.draft")
            }
            if let receipt = s.receipt, let trap = trapPoint {
                Text(trap.hint ?? "这句话改变了任务的意思。")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.amberText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("writing.trapNote")
            }
            if s.showingOriginal, let original = s.originalDraft {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("原稿（首次提交版本）")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)
                        Spacer()
                        if s.receipt == nil || s.receipt?.classification == .retry {
                            Button("恢复为草稿") { store.writingRestoreOriginal() }
                                .buttonStyle(LinkButtonStyle())
                        }
                    }
                    Text(original)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            }
            Rectangle().fill(Theme.border).frame(height: 1)
            HStack {
                Text("换行 Return")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
                Button {
                    store.writingSubmit()
                } label: {
                    Text(s.isSubmitting ? "正在批改…" : "本机批改")
                }
                .buttonStyle(LinkButtonStyle())
                .disabled(!editable || s.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("writing.submitInline")
            }
        }
        .cardStyle(padding: 22, radius: 18)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func feedbackPanel(_ s: WritingSession) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            if let receipt = s.receipt {
                if let tag = receipt.tag, !tag.isEmpty {
                    StatusBadge(text: tag, foreground: Theme.amberText, background: Theme.amberBg)
                        .accessibilityIdentifier("writing.feedbackTag")
                } else if receipt.effectiveClassification == .retry {
                    StatusBadge(text: "待复练", foreground: Theme.amberText, background: Theme.amberBg)
                        .accessibilityIdentifier("writing.feedbackTag")
                }
                Text(receipt.feedbackTitle)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(FeedbackStyle.titleColor(for: receipt))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("writing.feedbackTitle")
                if !receipt.feedbackBody.isEmpty {
                    Text(receipt.feedbackBody)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textPrimary.opacity(0.82))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("writing.feedbackBody")
                }
                if receipt.effectiveClassification == .retry,
                   let start = s.question.payload.sentenceStart, !start.isEmpty {
                    Rectangle().fill(Theme.border).frame(height: 1)
                    Text("先试试这个开头")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                    Text(start)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let start = s.question.payload.sentenceStart, !start.isEmpty, receipt.effectiveClassification == .retry, s.receipt != nil, !s.showModelAnswer {
                    Button("需要时可以展开完整示范。") { store.writingRevealModel() }
                        .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                        .padding(.top, 4)
                        .accessibilityIdentifier("writing.revealModel")
                }
                if s.showModelAnswer, let model = s.question.payload.modelAnswer, !model.isEmpty {
                    Rectangle().fill(Theme.border).frame(height: 1)
                    Text("完整示范")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                    Text(model)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.accentStrong)
                        .fixedSize(horizontal: false, vertical: true)
                    if let accepted = s.question.payload.acceptedAnswers, !accepted.isEmpty {
                        ForEach(accepted.prefix(3), id: \.self) { variant in
                            Text("· \(variant)").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
                if receipt.effectiveClassification == .independent || receipt.effectiveClassification == .assisted {
                    HStack(spacing: 8) {
                        StatusBadge(text: receipt.effectiveClassification == .independent ? "独立完成" : "辅助完成", foreground: receipt.effectiveClassification == .independent ? Theme.greenText : Theme.accent, background: receipt.effectiveClassification == .independent ? Theme.greenSoft : Theme.mintSoft)
                        if receipt.effectiveClassification == .assisted {
                            Text("改写是在反馈后完成的，保留首次记录。")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                    if !s.showModelAnswer, let model = s.question.payload.modelAnswer, !model.isEmpty {
                        Button("查看参考表达") { store.writingRevealModel() }
                            .buttonStyle(LinkButtonStyle(color: Theme.accent))
                    }
                    if s.showModelAnswer, let model = s.question.payload.modelAnswer, !model.isEmpty {
                        Text("参考表达：\(model)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.accentStrong)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            } else {
                Text("写作提示")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                tipRow("先核对事实、否定、语气和承诺，再看语法和自然度。")
                tipRow("只承诺你确定的事：更新进度不等于修好。")
                tipRow("原稿会单独保存，反馈后改写记为辅助完成。")
                tipRow("系统不会替你复制或发送消息。")
            }
        }
        .frame(width: 286, alignment: .leading)
        .softCard(padding: 20, radius: 18, fill: Theme.cardMuted)
    }

    private func tipRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle().fill(Theme.accent.opacity(0.7)).frame(width: 5, height: 5).padding(.top, 6)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func bottomBar(_ s: WritingSession) -> some View {
        HStack(spacing: 12) {
            if let receipt = s.receipt {
                if receipt.classification == .retry {
                    Button {
                        store.writingRetry()
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "pencil").font(.system(size: 13, weight: .semibold))
                            Text("重新改写")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("writing.retry")
                } else {
                    Button(store.nextActionTitle) { store.continueToNextSuggested() }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("writing.next")
                    Button("回到今天") { store.goToRoot(.today) }
                        .buttonStyle(SecondaryButtonStyle())
                }
            } else {
                Button {
                    store.writingSubmit()
                } label: {
                    Text(s.isSubmitting ? "正在批改…" : "提交本机批改")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(s.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || s.isSubmitting)
                .opacity(s.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
                .accessibilityIdentifier("writing.submit")
            }
            if s.originalDraft != nil {
                Button(s.showingOriginal ? "收起原稿" : "查看原稿") { store.writingToggleOriginal() }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("writing.original")
            }
            Spacer()
            Button {
                store.navigate(to: .report)
            } label: {
                HStack(spacing: 3) {
                    Text("去看学习报告")
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
            }
            .buttonStyle(LinkButtonStyle())
        }
    }
}

// MARK: - Reading

struct ReadingView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        if let session = store.reading {
            content(session)
        } else {
            EmptyPracticeView(title: "阅读训练", message: "当前没有阅读题。可以导入新主题，或先完成今天的听力练习。", symbol: "book")
        }
    }

    private func content(_ s: ReadingSession) -> some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 18) {
                header(s)
                passageCard(s)
                questionBlock(s)
                if let receipt = s.receipt {
                    FeedbackBanner(receipt: receipt)
                        .accessibilityIdentifier("reading.feedback")
                    if !receipt.points.isEmpty {
                        pointsPanel(receipt)
                    }
                }
                bottomBar(s)
            }
            .background(
                KeyCaptureView(
                    onSpace: {},
                    onEscape: {
                        store.stopAudio()
                    },
                    onReturn: {
                        if store.readingCanAnswer, let current = store.reading, !current.selected.isEmpty {
                            store.readingSubmit()
                        }
                    }
                )
            )
        }
    }

    private func header(_ s: ReadingSession) -> some View {
        let all = store.engine.catalog.questions(lessonId: s.question.lessonId, kind: .readingChoice)
        let idx = (all.firstIndex { $0.id == s.question.id } ?? 0) + 1
        return HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(s.question.stem.isEmpty ? "读懂这条消息" : s.question.stem)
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
                if let lesson = s.lesson {
                    Text("\(lesson.id) · \(lesson.title)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
    }

    private func passageCard(_ s: ReadingSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("阅读材料")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
                Button(s.showTranslation ? "收起译文" : "查看译文") { store.readingToggleTranslation() }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                    .accessibilityIdentifier("reading.translation")
            }
            Text(s.question.payload.passageEn ?? "")
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            if s.showTranslation {
                Rectangle().fill(Theme.border).frame(height: 1)
                Text("译文 · 已记为提示")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.amberText)
                Text(s.question.payload.passageZh ?? "")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.textPrimary.opacity(0.86))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 20, radius: 16, fill: Theme.cardMuted)
    }

    private func questionBlock(_ s: ReadingSession) -> some View {
        let options = s.question.payload.options ?? []
        let order = ChoiceOrder.indices(count: options.count, attemptID: s.attemptId)
        let canAnswer = store.readingCanAnswer
        let multi = store.readingIsMultiSelect
        return VStack(alignment: .leading, spacing: 10) {
            Text(s.question.stem)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            if multi {
                Text("多选题：选出所有正确的说法。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
            }
            VStack(spacing: 10) {
                ForEach(Array(order.enumerated()), id: \.element) { position, index in
                    let option = options[index]
                    let isSelected = s.selected.contains(index)
                    Button {
                        store.readingToggleOption(index)
                    } label: {
                        HStack(spacing: 14) {
                            Text(letter(position))
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(isSelected ? Theme.accent : Theme.textSecondary)
                                .frame(width: 28, height: 28)
                                .background(isSelected ? Theme.mintSoftStrong : Theme.cardMuted)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            Text(option.text)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 8)
                            Image(systemName: isSelected ? (multi ? "checkmark.square.fill" : "largecircle.fill.circle") : (multi ? "square" : "circle"))
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(isSelected ? Theme.accent : Theme.borderStrong)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                        .background(isSelected ? Theme.mintSoft : Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(isSelected ? Theme.accent.opacity(0.7) : Theme.border, lineWidth: isSelected ? 1.5 : 1))
                        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(!canAnswer)
                    .accessibilityIdentifier("reading.option.\(position)")
                }
            }
        }
    }

    private func letter(_ index: Int) -> String {
        guard let scalar = UnicodeScalar(65 + index) else { return "?" }
        return String(Character(scalar))
    }

    private func pointsPanel(_ receipt: AttemptReceipt) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(receipt.points.filter { $0.id.hasPrefix("opt_") }, id: \.id) { point in
                HStack(alignment: .top, spacing: 9) {
                    Image(systemName: pointIcon(point.status))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(pointColor(point.status))
                        .padding(.top, 1)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(point.label)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        if let hint = point.hint, !hint.isEmpty, point.status != "met" {
                            Text(hint)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 14, radius: 14, fill: Theme.cardMuted)
    }

    private func pointIcon(_ status: String) -> String {
        switch status {
        case "met": return "checkmark.circle.fill"
        case "violated": return "xmark.circle.fill"
        default: return "circle.dotted"
        }
    }

    private func pointColor(_ status: String) -> Color {
        switch status {
        case "met": return Theme.greenText
        case "violated": return Theme.amberText
        default: return Theme.textTertiary
        }
    }

    @ViewBuilder
    private func bottomBar(_ s: ReadingSession) -> some View {
        HStack(spacing: 12) {
            Spacer()
            if s.receipt == nil {
                Button {
                    store.readingSubmit()
                } label: {
                    Text(s.isSubmitting ? "正在保存…" : "提交答案")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(s.selected.isEmpty || s.isSubmitting)
                .opacity(s.selected.isEmpty ? 0.55 : 1)
                .accessibilityIdentifier("reading.submit")
            } else if let receipt = s.receipt, receipt.classification == .retry {
                Button("回到今天") { store.goToRoot(.today) }
                    .buttonStyle(SecondaryButtonStyle())
                Button("再次提交") { store.readingSubmit() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(s.selected.isEmpty || s.isSubmitting)
                    .opacity(s.selected.isEmpty ? 0.55 : 1)
                    .accessibilityIdentifier("reading.submit")
            } else {
                Button("回到今天") { store.goToRoot(.today) }
                    .buttonStyle(SecondaryButtonStyle())
                Button(store.nextActionTitle) { store.continueToNextSuggested() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("reading.next")
            }
        }
    }
}
