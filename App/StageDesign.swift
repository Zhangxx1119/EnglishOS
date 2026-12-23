import SwiftUI
import EnglishOSCore

func stageRichText(_ s: String) -> Text {
    if let attr = try? AttributedString(markdown: s, options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
        return Text(attr)
    }
    return Text(s)
}

enum StageLabels {
    static func typeTitle(_ type: String) -> String {
        switch type {
        case "singleChoice": return "单选题"
        case "multiChoice": return "多选题"
        case "trueFalse": return "判断题"
        case "fillBlank": return "填空题"
        case "spelling": return "拼写题"
        case "errorCorrection": return "改错题"
        case "translation": return "翻译题"
        case "wordOrder": return "组句题"
        case "posTagging": return "词性标注"
        case "constituentAnalysis": return "句子成分分析"
        case "sentenceTransform": return "句式转换"
        case "verbForm": return "动词形式"
        case "tenseTransform": return "时态转换"
        case "audioChoice": return "听力选择"
        case "freeSentence": return "自由表达"
        case "teaching": return "微课讲解"
        default: return type
        }
    }

    static func typeSymbol(_ type: String) -> String {
        switch type {
        case "singleChoice", "trueFalse", "audioChoice": return "circle.circle"
        case "multiChoice": return "checklist"
        case "wordOrder": return "arrow.left.and.right.text.vertical"
        case "freeSentence": return "square.and.pencil"
        case "errorCorrection": return "exclamationmark.bubble"
        case "teaching": return "book.pages"
        default: return "pencil.line"
        }
    }

    static func sourceKindTitle(_ kind: String) -> String {
        switch kind {
        case "stage_teaching": return "阶段讲解"
        case "stage_practice": return "阶段练习"
        case "stage_review": return "阶段复习"
        case "stage_wrapup": return "阶段小结"
        case "stage_vocab": return "起步词汇"
        default: return kind
        }
    }

    static func classificationColor(_ c: Classification) -> Color {
        switch c {
        case .independent: return Theme.accent
        case .assisted: return Theme.amberText
        case .retry: return Theme.danger
        case .notEvaluated: return Theme.textSecondary
        }
    }

    static func contextTitle(_ raw: String) -> String {
        switch StageContext(rawValue: raw) {
        case .plan: return "今日计划"
        case .teaching: return "小节讲解"
        case .practice: return "小节练习"
        case .quick: return "5 分钟快练"
        case .check: return "学习检查"
        case .review: return "阶段复习"
        case .starter: return "起步词回忆"
        case nil: return raw
        }
    }
}

func stageHighlightedText(_ text: String, token: String, color: Color = Theme.danger) -> Text {
    let needle = token.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !needle.isEmpty, let range = text.range(of: needle, options: [.caseInsensitive]) else {
        return Text(text)
    }
    return Text(String(text[..<range.lowerBound]))
        + Text(String(text[range.lowerBound..<range.upperBound])).foregroundColor(color).fontWeight(.bold)
        + Text(String(text[range.upperBound...]))
}

struct StageScaffold<Content: View>: View {
    @EnvironmentObject var store: AppStore
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geometry in
            let hPad: CGFloat = geometry.size.width < 760 ? 16 : (geometry.size.width < 1100 ? 24 : 36)
            let innerW = max(280, min(1060, geometry.size.width - hPad * 2))
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    content()
                }
                .font(.system(size: store.v2LargeText ? 17 : 14))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: innerW, alignment: .leading)
                .padding(.top, 18)
                .padding(.bottom, 44)
                .frame(width: geometry.size.width, alignment: .center)
            }
            .background(Theme.contentBackground)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

struct StageHeaderView: View {
    @EnvironmentObject var store: AppStore
    let eyebrow: String
    let title: String
    var subtitle: String? = nil
    var badge: String? = nil
    var showsTitle: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                if !eyebrow.isEmpty {
                    Text(eyebrow).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                }
                if let badge, !badge.isEmpty {
                    StatusBadge(text: badge, foreground: Theme.accent, background: Theme.mintSoft)
                }
            }
            if showsTitle, !title.isEmpty {
                Text(title)
                    .font(.system(size: store.v2LargeText ? 24 : 21, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: store.v2LargeText ? 15 : 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct StageQuestionHeader: View {
    @EnvironmentObject var store: AppStore
    let item: StageItem
    var extraInfo: String? = nil
    var showPassage: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            V2Wrap(spacing: 8) {
                StatusBadge(text: StageLabels.typeTitle(item.type))
                if item.isKeyApplication {
                    StatusBadge(text: "重点应用", foreground: Theme.accentStrong, background: Theme.mintSoftStrong)
                }
                if item.gradingMode == "selfCheck" || item.type == "freeSentence" {
                    StatusBadge(text: "自评对照 · 不计独立通过", foreground: Theme.amberText, background: Theme.amberBg)
                }
                if item.requiresListeningEvidence && !item.isAudioDelivered {
                    StatusBadge(text: "音频未交付 · 可文字辅助", foreground: Theme.amberText, background: Theme.amberBg)
                }
            }
            if let extraInfo, !extraInfo.isEmpty {
                Text(extraInfo).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            }
            Text(item.prompt)
                .font(.system(size: store.v2LargeText ? 22 : 19, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            if showPassage, !item.passage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.gateReadingLabel).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    Text(item.passage)
                        .font(.system(size: store.v2LargeText ? 18 : 15, design: .serif))
                        .foregroundStyle(Theme.textPrimary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension StageItem {
    var gateReadingLabel: String {
        gateIdForLabel == "G29" ? "阅读材料（认读理解，不计听力）" : "题目材料"
    }
    var gateIdForLabel: String {
        sectionId.split(separator: ".").dropFirst().first.map(String.init) ?? ""
    }
}

struct StageAnswerInputView: View {
    let item: StageItem
    @Binding var answer: StageAnswer
    var isDisabled: Bool = false
    var onEdit: () -> Void = {}
    var onRevealSample: (() -> Bool)? = nil
    var sampleAlreadyRevealed: Bool = false
    @State private var sampleRevealed = false

    private var isSelfCheck: Bool { item.type == "freeSentence" || item.gradingMode == "selfCheck" }
    private var playerAlreadyRevealed: Bool { sampleAlreadyRevealed }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isSelfCheck {
                selfCheckEditor
            } else {
                switch item.type {
                case "singleChoice", "trueFalse", "audioChoice":
                    choiceList(multi: false)
                case "multiChoice":
                    Text("多选题：选出所有正确选项").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    choiceList(multi: true)
                case "wordOrder":
                    wordOrderEditor
                default:
                    textEditorBox(minHeight: 76, placeholder: placeholderText)
                    Text("使用下方「提交」按钮交卷；输入框内回车仅换行（支持中文输入法组合态）。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                }
            }
        }
    }

    private var placeholderText: String {
        switch item.type {
        case "spelling": return "输入完整英文拼写…"
        case "translation": return "输入英文译文或中文意思…"
        case "errorCorrection": return "输入改正后的完整句子或正确形式…"
        case "posTagging": return "按顺序标注词性，例如：pron v. det adj. n.…"
        case "constituentAnalysis": return "写出各成分划分…"
        default: return "在这里作答…"
        }
    }

    private var choiceOptions: [StageOption] {
        if !item.options.isEmpty { return item.options }
        if item.type == "trueFalse" {
            return [StageOption(id: "true", text: "正确"), StageOption(id: "false", text: "错误")]
        }
        return []
    }

    private func choiceList(multi: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(choiceOptions, id: \.id) { opt in
                let selected = answer.selectedOptionIds.contains(opt.id)
                Button {
                    guard !isDisabled else { return }
                    var next = answer
                    if multi {
                        if selected { next.selectedOptionIds.removeAll { $0 == opt.id } }
                        else { next.selectedOptionIds.append(opt.id) }
                    } else {
                        next.selectedOptionIds = [opt.id]
                    }
                    next.text = ""
                    answer = next
                    onEdit()
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: selected ? (multi ? "checkmark.square.fill" : "largecircle.fill.circle") : (multi ? "square" : "circle"))
                            .font(.system(size: 16))
                            .foregroundStyle(selected ? Theme.accent : Theme.textTertiary)
                            .padding(.top, 1)
                        Text(opt.text)
                            .font(Theme.bodyFont)
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(selected ? Theme.selection : Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(selected ? Theme.accent : Theme.border, lineWidth: selected ? 1.5 : 1))
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(isDisabled)
                .accessibilityIdentifier("stage.answer.option.\(opt.id)")
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    private var remainingTokens: [String] {
        var pool = item.tokens
        for token in answer.orderedTokens {
            if let idx = pool.firstIndex(of: token) { pool.remove(at: idx) }
        }
        return pool
    }

    private var wordOrderEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("点选下方词块按顺序组句，或直接输入完整句子。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            VStack(alignment: .leading, spacing: 6) {
                Text("当前顺序（点击词块移除）").font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                FlowTokensView(tokens: answer.orderedTokens, tint: Theme.accent, fill: Theme.mintSoft) { index in
                    guard !isDisabled, answer.orderedTokens.indices.contains(index) else { return }
                    var next = answer
                    next.orderedTokens.remove(at: index)
                    next.text = next.orderedTokens.joined(separator: " ")
                    answer = next
                    onEdit()
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 10))

            if !item.tokens.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("可选词块（点击加入）").font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                    FlowTokensView(tokens: remainingTokens, tint: Theme.textPrimary, fill: Theme.card) { index in
                        guard !isDisabled, remainingTokens.indices.contains(index) else { return }
                        let chosen = remainingTokens[index]
                        var next = answer
                        next.orderedTokens.append(chosen)
                        next.text = next.orderedTokens.joined(separator: " ")
                        answer = next
                        onEdit()
                    }
                }
                Button("清空重排", systemImage: "arrow.counterclockwise") {
                    guard !isDisabled else { return }
                    var next = answer
                    next.orderedTokens = []
                    next.text = ""
                    answer = next
                    onEdit()
                }
                .buttonStyle(LinkButtonStyle())
            }
            textEditorBox(minHeight: 60, placeholder: "或直接输入完整句子…", isWordOrder: true)
        }
    }

    private func textEditorBox(minHeight: CGFloat, placeholder: String, isWordOrder: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if answer.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(placeholder).font(Theme.captionFont).foregroundStyle(Theme.textFaint)
            }
            TextEditor(text: Binding(
                get: { answer.text },
                set: { newText in
                    guard !isDisabled else { return }
                    var next = answer
                    next.text = newText
                    if isWordOrder { next.orderedTokens = [] }
                    answer = next
                    onEdit()
                }
            ))
            .font(Theme.bodyFont)
            .scrollContentBackground(.hidden)
            .frame(minHeight: minHeight)
            .padding(8)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, lineWidth: 1))
            .disabled(isDisabled)
            .accessibilityIdentifier("stage.answer.text")
        }
    }

    private var selfCheckEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            textEditorBox(minHeight: 96, placeholder: "先独立写下你的英文句子或回应…")
            if !item.rubric.isEmpty {
                VStack(alignment: .leading, spacing: 5) {
                    Text("自评对照要点").font(Theme.smallFont).foregroundStyle(Theme.textPrimary).fontWeight(.semibold)
                    ForEach(item.rubric, id: \.self) { r in
                        Text("• \(r)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            VStack(alignment: .leading, spacing: 6) {
                Button(sampleRevealed || playerAlreadyRevealed ? "参考表达已展开（已记辅助）" : "展开参考表达对照（记看答案辅助）") {
                    guard !isDisabled, !sampleRevealed else { return }
                    if onRevealSample?() ?? true { sampleRevealed = true }
                }
                .buttonStyle(LinkButtonStyle())
                .disabled(isDisabled || sampleRevealed)
                .accessibilityIdentifier("stage.selfAssess.revealSample")
                if sampleRevealed || playerAlreadyRevealed {
                    Text(item.sampleAnswer.isEmpty ? "本题未附参考句，请对照要点自评。" : item.sampleAnswer)
                        .font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                        .padding(10).frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 8))
                        .textSelection(.enabled)
                }
            }
            V2Wrap(spacing: 10) {
                Button("自评：我做到了") {
                    guard !isDisabled else { return }
                    var next = answer
                    next.selfAssess = true
                    next.selfAssessPassed = true
                    answer = next
                    onEdit()
                }
                .buttonStyle(SecondaryButtonStyle())
                .background(answer.selfAssessPassed == true ? Theme.mintSoft : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityIdentifier("stage.selfAssess.pass")
                Button("自评：还需修改") {
                    guard !isDisabled else { return }
                    var next = answer
                    next.selfAssess = true
                    next.selfAssessPassed = false
                    answer = next
                    onEdit()
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.selfAssess.retry")
            }
            Text("自评结果会标为「待独立验证」，不算独立通过证据；仍需点击「提交」保存本次记录。")
                .font(Theme.captionFont).foregroundStyle(Theme.amberText)
        }
    }
}

struct FlowTokensView: View {
    let tokens: [String]
    var tint: Color = Theme.textPrimary
    var fill: Color = Theme.cardMuted
    let onTap: (Int) -> Void

    var body: some View {
        V2Wrap(spacing: 8) {
            ForEach(Array(tokens.enumerated()), id: \.offset) { index, token in
                Button(token) { onTap(index) }
                    .font(Theme.smallFont)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(fill)
                    .foregroundStyle(tint)
                    .clipShape(Capsule())
                    .buttonStyle(.plain)
            }
            if tokens.isEmpty {
                Text("（尚未选择词块）").font(Theme.captionFont).foregroundStyle(Theme.textFaint)
            }
        }
    }
}

struct StageFeedbackCard: View {
    @EnvironmentObject var store: AppStore
    let result: StageSubmitResult
    let item: StageItem
    let answer: StageAnswer
    var onNext: (() -> Void)? = nil
    var onRetryNew: (() -> Void)? = nil
    var retryTitle: String = "再试一次（新尝试号）"
    var nextTitle: String = "下一题"

    private var userAnswerDisplay: String {
        if !answer.selectedOptionIds.isEmpty {
            let texts = answer.selectedOptionIds.map { id in
                item.options.first(where: { $0.id == id })?.text ?? id
            }
            return texts.joined(separator: "、")
        }
        if !answer.orderedTokens.isEmpty { return answer.orderedTokens.joined(separator: " ") }
        if answer.skipped { return "（已跳过）" }
        if answer.deviceFailure { return "（设备异常提交）" }
        return answer.text.isEmpty ? "（未填写文字答案）" : answer.text
    }

    private var badgeColor: Color {
        if result.itemID.hasPrefix("teach.") { return Theme.accent }
        return StageLabels.classificationColor(result.classification)
    }

    private var badgeBg: Color {
        if result.classification == .independent || result.itemID.hasPrefix("teach.") { return Theme.mintSoft }
        if result.classification == .assisted { return Theme.amberBg }
        if result.classification == .retry { return Theme.dangerBg }
        return Theme.neutralBadgeBg
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: result.classification == .independent ? "checkmark.seal.fill" : (result.classification == .retry ? "arrow.triangle.2.circlepath.circle.fill" : "info.circle.fill"))
                    .foregroundStyle(badgeColor).font(.system(size: 20))
                    .padding(.top, 1)
                Text(result.feedback.headline.isEmpty ? result.evidenceLabel : result.feedback.headline)
                    .font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("stage.feedback.card")
                Spacer(minLength: 8)
                StatusBadge(text: result.classification == .notEvaluated && !result.itemID.hasPrefix("teach.") && !result.selfAssess ? "未评估" : (result.selfAssess ? "自评" : result.classification.displayName), foreground: badgeColor, background: badgeBg)
            }
            V2Wrap(spacing: 8) {
                Text(result.evidenceLabel).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                if result.formal {
                    StatusBadge(text: "正式验证回执", foreground: Theme.accent, background: Theme.mintSoft)
                }
                if result.alreadyExisted {
                    Text("已保存回执（重复提交不重复计分）").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }
                Text("用时 \(result.effectiveSeconds) 秒").font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
            }
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Text("你的答案").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                stageHighlightedText(userAnswerDisplay, token: result.feedback.markedToken)
                    .font(Theme.bodyFont)
                    .textSelection(.enabled)
                if !result.feedback.errorPoint.isEmpty {
                    (Text("错在哪里：").foregroundStyle(Theme.danger) + stageHighlightedText(result.feedback.errorPoint, token: result.feedback.markedToken, color: Theme.danger))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .font(Theme.smallFont)
            .foregroundStyle(Theme.textPrimary)

            if !result.feedback.sampleAnswer.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text("参考表达").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        Button { store.playSentenceText(result.feedback.sampleAnswer) } label: {
                            Image(systemName: "speaker.wave.2").foregroundStyle(Theme.accent)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("示范朗读参考表达（不计听力证据）")
                    }
                    Text(result.feedback.sampleAnswer).font(Theme.bodyFont).foregroundStyle(Theme.accent)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.mintSoft.opacity(0.45))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("题目解析").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                stageRichText(result.feedback.reason.isEmpty ? result.feedback.body : result.feedback.reason)
                    .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                if !result.feedback.keyPoint.isEmpty {
                    stageRichText("知识点：\(result.feedback.keyPoint)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !result.feedback.avoidTip.isEmpty {
                    stageRichText("避坑提醒：\(result.feedback.avoidTip)").font(Theme.smallFont).foregroundStyle(Theme.amberText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            V2Wrap(spacing: 10) {
                if let onNext {
                    Button(nextTitle, systemImage: "arrow.right") { onNext() }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("stage.feedback.next")
                }
                if let onRetryNew {
                    if onNext == nil {
                        Button(retryTitle, systemImage: "arrow.clockwise") { onRetryNew() }
                            .buttonStyle(PrimaryButtonStyle())
                            .accessibilityIdentifier("stage.feedback.retry")
                    } else {
                        Button(retryTitle, systemImage: "arrow.clockwise") { onRetryNew() }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("stage.feedback.retry")
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }
}

struct StageHelpBar: View {
    @EnvironmentObject var store: AppStore
    @ObservedObject var player: StagePlayerController
    @State private var showDictionary = false
    @State private var dictionarySeed = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            V2Wrap(spacing: 8) {
                helpButton(title: "提示", icon: "lightbulb", used: player.showHint, kind: .hint, idSuffix: "hint")
                helpButton(title: "看答案", icon: "eye", used: player.showModelAnswer, kind: .modelAnswer, idSuffix: "answer")
                if player.item.requiresListeningEvidence || !player.item.audioScript.isEmpty {
                    helpButton(title: "看原文", icon: "doc.text", used: player.transcriptRevealed, kind: .originalText, idSuffix: "transcript")
                }
                Button {
                    openDictionary()
                } label: {
                    Label(dictionaryTitle, systemImage: "character.book.closed")
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stage.help.dictionary")
                if player.showHint || player.showModelAnswer || player.transcriptRevealed || player.dictionaryUsed {
                    StatusBadge(text: "本次记为辅助完成", foreground: Theme.amberText, background: Theme.amberBg)
                }
            }
            Text(player.isReadOnly ? "本题已提交，以上为已记录的辅助状态（只读）。" : "使用提示/看答案/查词后答对记为「辅助完成」，答错记为「待复练」，均不计独立通过。")
                .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)

            if player.showHint {
                helpPanel(title: "提示", content: player.item.hint.isEmpty ? player.item.avoidTip : player.item.hint)
            }
            if player.showModelAnswer {
                helpPanel(title: "参考表达", content: player.item.sampleAnswer)
            }
            if player.transcriptRevealed {
                let content = !player.item.audioScript.isEmpty ? player.item.audioScript : (player.item.passage.isEmpty ? player.item.prompt : player.item.passage)
                helpPanel(title: "听力原文", content: content)
            }
            if let notice = player.noticeMessage {
                Text(notice).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: $showDictionary) {
            StageDictionarySheet(initialQuery: dictionarySeed).environmentObject(store)
        }
    }

    private var dictionaryTitle: String { player.dictionaryUsed ? "查词（已记辅助）" : "查词" }

    private func helpButton(title: String, icon: String, used: Bool, kind: HelpKind, idSuffix: String) -> some View {
        Button {
            _ = player.requestHelp(kind: kind)
        } label: {
            Label(used ? "\(title) ✓" : title, systemImage: icon)
        }
        .buttonStyle(SecondaryButtonStyle())
        .disabled(player.isReadOnly)
        .accessibilityIdentifier("stage.help.\(idSuffix)")
    }

    private func openDictionary() {
        dictionarySeed = extractLookupSeed()
        if player.isReadOnly {
            showDictionary = true
        } else if player.requestHelp(kind: .dictionary) {
            showDictionary = true
        }
    }

    private func extractLookupSeed() -> String {
        let tokens = player.item.prompt.components(separatedBy: CharacterSet.letters.inverted).filter { $0.count >= 4 && $0.lowercased() != "please" }
        return tokens.first ?? ""
    }

    private func helpPanel(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(Theme.captionFont).foregroundStyle(Theme.amberText)
            Text(content.isEmpty ? "（本题未附该项文字说明）" : content)
                .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.amberBg.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct StageDictionarySheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let initialQuery: String
    @State private var query: String = ""
    @State private var result: DictionaryLookupResult? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("本机离线查词").font(Theme.sectionFont)
                Spacer()
                Button("关闭", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly).buttonStyle(.plain)
            }
            Text("草稿已先保存在本机；查词只查本地词典，不联网，关闭后回到原题继续作答。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            HStack(spacing: 10) {
                TextField("输入英文单词或中文释义", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { performSearch() }
                    .accessibilityIdentifier("stage.dictionary.input")
                Button("查询") { performSearch() }.buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("stage.dictionary.search")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let result {
                        if let form = result.formExplanation, !form.isEmpty {
                            Text("词形说明：\(form)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        }
                        ForEach(result.entries) { entry in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(entry.lemma).font(.system(size: 19, weight: .bold))
                                    if !entry.pos.isEmpty { Text(entry.pos).font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
                                    if !entry.ipaUs.isEmpty { Text(entry.ipaUs).font(Theme.smallFont).foregroundStyle(Theme.textTertiary) }
                                    Spacer(minLength: 0)
                                }
                                ForEach(entry.meanings.prefix(5)) { m in
                                    Text("\(m.pos) \(m.cn)\(m.enGloss.isEmpty ? "" : " · " + m.enGloss)")
                                        .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                                }
                            }
                            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        if result.entries.isEmpty {
                            Text("本机词库未收录该词，可换个词形或英文关键词重试。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                            if !result.suggestions.isEmpty {
                                Text("你是不是想找：\(result.suggestions.prefix(6).joined(separator: "、"))").font(Theme.smallFont).foregroundStyle(Theme.accent)
                            }
                        }
                    } else {
                        Text("输入后按回车或点击「查询」。").font(Theme.smallFont).foregroundStyle(Theme.textTertiary)
                    }
                }
            }
            .frame(minHeight: 260)
        }
        .padding(24)
        .frame(width: 600, height: 480)
        .background(Theme.card)
        .onAppear {
            query = initialQuery
            if !query.isEmpty { performSearch() }
        }
    }

    private func performSearch() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        result = store.engine.lookup(trimmed)
    }
}

struct StageMicroLessonView: View {
    @EnvironmentObject var store: AppStore
    let section: StageSection
    var compact: Bool = false
    var hideEnglishExamples: Bool = false
    var onRevealExamples: (() -> Bool)? = nil
    @State private var revealExamples = false

    init(section: StageSection, compact: Bool = false, hideEnglishExamples: Bool = false, onRevealExamples: (() -> Bool)? = nil) {
        self.section = section
        self.compact = compact
        self.hideEnglishExamples = hideEnglishExamples
        self.onRevealExamples = onRevealExamples
    }

    private var examplesHidden: Bool { hideEnglishExamples && !revealExamples }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerCard
            if !section.objective.isEmpty || !section.why.isEmpty || !section.prerequisite.isEmpty {
                lessonCard(icon: "target", title: "学习目标", tint: Theme.accent) {
                    if !section.objective.isEmpty {
                        stageRichText(section.objective)
                            .font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !section.why.isEmpty {
                        labeledLine(label: "为什么学", text: section.why)
                    }
                    if !section.prerequisite.isEmpty {
                        labeledLine(label: "学前预备", text: section.prerequisite)
                    }
                }
            }
            if !section.explanation.isEmpty {
                lessonCard(icon: "book.pages.fill", title: "核心讲解", tint: Theme.accent) {
                    ForEach(Array(section.explanation.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }.enumerated()), id: \.offset) { _, para in
                        stageRichText(para)
                            .font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                    }
                }
            }
            if !section.rules.isEmpty || !section.scenarios.isEmpty {
                lessonCard(icon: "list.number", title: "规则要点", tint: Theme.accent) {
                    ForEach(Array(section.rules.enumerated()), id: \.offset) { idx, rule in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(idx + 1)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 22, height: 22)
                                .background(Theme.mintSoft)
                                .clipShape(Circle())
                            stageRichText(rule)
                                .font(Theme.bodyFont).foregroundStyle(Theme.textPrimary)
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled)
                        }
                    }
                    if !section.scenarios.isEmpty {
                        Divider().padding(.vertical, 2)
                        Text("什么时候用").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        ForEach(section.scenarios, id: \.self) { sc in
                            Text("• \(sc)")
                                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            if !section.examples.isEmpty {
                examplesCard
            }
            if !section.contrasts.isEmpty {
                contrastsCard
            }
            if !section.mistakes.isEmpty {
                mistakesCard
            }
            if !section.summary.isEmpty || !section.reviewTip.isEmpty {
                summaryCard
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                StatusBadge(text: section.isRequired ? "必修" : "选修", foreground: Theme.accent, background: Theme.mintSoft)
                if !section.topic.isEmpty {
                    Text(section.topic).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                }
            }
            if !compact {
                Text(section.title).font(.system(size: 20, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func lessonCard<Content: View>(icon: String, title: String, tint: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 18, radius: 14)
    }

    private func labeledLine(label: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            stageRichText(text).font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var examplesCard: some View {
        lessonCard(icon: "text.quote", title: "双语例句（点喇叭听示范）", tint: Theme.accent) {
            if examplesHidden {
                Button("显示英文例句（记看原文辅助）") {
                    if onRevealExamples?() ?? true { revealExamples = true }
                }
                .buttonStyle(LinkButtonStyle())
            }
            ForEach(Array(section.examples.enumerated()), id: \.offset) { _, ex in
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(examplesHidden ? "（英文例句已在盲听模式中隐藏）" : ex.en)
                            .font(.system(size: compact ? 14 : 15, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                        Text(ex.zh)
                            .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if let note = ex.note, !note.isEmpty {
                            Text(note).font(Theme.captionFont).foregroundStyle(Theme.accent)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 4)
                    if !examplesHidden, !ex.en.isEmpty {
                        Button { store.playSentenceText(ex.en) } label: {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(Theme.accent)
                                .frame(width: 32, height: 32)
                                .background(Theme.mintSoft)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .help("本机示范朗读，不计入听力证据")
                        .accessibilityLabel("示范朗读（不计听力证据）")
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            Text("示范朗读为本机语音合成，帮助理解发音，不计入听力证据。")
                .font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
        }
    }

    private var contrastsCard: some View {
        lessonCard(icon: "checkmark.circle", title: "正误对比", tint: Theme.accent) {
            ForEach(Array(section.contrasts.enumerated()), id: \.offset) { _, c in
                VStack(alignment: .leading, spacing: 5) {
                    Text(examplesHidden ? "✗（盲听中已隐藏）" : "✗  \(c.wrong)")
                        .font(Theme.smallFont).foregroundStyle(Theme.danger)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(examplesHidden ? "✓（盲听中已隐藏）" : "✓  \(c.right)")
                        .font(Theme.smallFont).fontWeight(.medium).foregroundStyle(Theme.accent)
                        .fixedSize(horizontal: false, vertical: true)
                    if !c.why.isEmpty {
                        Text("原因：\(c.why)")
                            .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private var mistakesCard: some View {
        lessonCard(icon: "exclamationmark.triangle", title: "避坑提醒", tint: Theme.amberText) {
            ForEach(Array(section.mistakes.enumerated()), id: \.offset) { _, m in
                VStack(alignment: .leading, spacing: 4) {
                    Text(examplesHidden ? "（盲听首听阶段已隐藏英文示例）" : m.error)
                        .font(Theme.smallFont).foregroundStyle(Theme.danger)
                        .fixedSize(horizontal: false, vertical: true)
                    if !m.reason.isEmpty {
                        Text("为什么错：\(m.reason)")
                            .font(Theme.smallFont).foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !m.avoid.isEmpty {
                        Text("正确做法：\(m.avoid)")
                            .font(Theme.captionFont).foregroundStyle(Theme.accent)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.amberBg.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("一句话记住", systemImage: "bookmark.fill")
                .font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.accent)
            Text(section.summary.isEmpty ? section.reviewTip : section.summary)
                .font(Theme.bodyFont).fontWeight(.medium).foregroundStyle(Theme.textPrimary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
            if !section.reviewTip.isEmpty && section.reviewTip != section.summary {
                Text("复习提示：\(section.reviewTip)")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.mintSoft.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.accent.opacity(0.25), lineWidth: 1))
    }
}
