import Foundation

public struct EvaluationOutcome: Equatable, Sendable {
    public var classification: Classification
    public var tag: String?
    public var headline: String
    public var body: String
    public var points: [InfoPointResult]
    public var pointSummary: String?

    public init(classification: Classification, tag: String?, headline: String, body: String, points: [InfoPointResult], pointSummary: String? = nil) {
        self.classification = classification
        self.tag = tag
        self.headline = headline
        self.body = body
        self.points = points
        self.pointSummary = pointSummary
    }
}

/// 只改变显示顺序。草稿、断点、评分和反馈始终使用课包原下标。
/// 每次新作答使用独立 ID，同一作答在重启和重试后保持顺序。
public enum ChoiceOrder {
    public static func indices(count: Int, attemptID: String) -> [Int] {
        guard count > 0 else { return [] }
        let keys = (0..<count).map { Hashing.sha256Hex(Data("\(attemptID):\($0)".utf8)) }
        return keys.indices.sorted { keys[$0] < keys[$1] }
    }
}

/// 规则评估器：基于信息点、首次尝试与帮助证据给出分类。
/// 模型（本机或联网）只提供候选语义匹配，是否采纳由这里的规则决定。
public enum Evaluator {
    public static func helpUsed(helpKinds: [HelpKind]) -> Bool {
        helpKinds.contains { kind in
            switch kind {
            case .replay, .slow, .subtitle, .originalText, .translation, .hint, .modelAnswer, .board, .dictionary, .priorAnswer:
                return true
            }
        }
    }

    // MARK: - Objective choice questions

    public static func evaluateChoice(question: QuestionInfo, selected: [Int], helpKinds: [HelpKind], firstAttempt: Bool) -> EvaluationOutcome {
        let payload = question.payload
        let options = payload.options ?? []
        let correct = Set(payload.correctIndices ?? [])
        let chosen = Set(selected)
        let helped = helpUsed(helpKinds: helpKinds)
        let isCorrect = chosen == correct && !chosen.isEmpty

        if question.kind == .readingChoice {
            var points: [InfoPointResult] = []
            var wrongNotes: [String] = []
            for (index, option) in options.enumerated() {
                let label = payload.readingPointLabels?[safe: index] ?? option.text
                if correct.contains(index) {
                    let met = chosen.contains(index)
                    points.append(InfoPointResult(id: "opt_\(index)", label: label, status: met ? "met" : "missing", evidence: met ? option.text : nil, hint: met ? nil : (payload.optionFeedback?[safe: index] ?? "再看一遍原文，确认这条信息。")))
                } else if chosen.contains(index) {
                    let note = payload.optionFeedback?[safe: index] ?? "选项里有与原文不符的说法。"
                    points.append(InfoPointResult(id: "opt_\(index)", label: option.text, status: "violated", evidence: option.text, hint: note))
                    wrongNotes.append(note)
                }
            }
            if isCorrect {
                let cls: Classification = (helped || !firstAttempt) ? .assisted : .independent
                return EvaluationOutcome(classification: cls, tag: nil, headline: payload.successZh ?? "读懂了这条消息。", body: payload.explanationZh ?? "", points: points, pointSummary: "信息点 \(correct.count)/\(max(correct.count, 1))")
            }
            let missing = points.filter { $0.status == "missing" }
            var headline: String
            var bodyParts: [String] = []
            if let note = wrongNotes.first {
                headline = note
                if let m = missing.first, let hint = m.hint { bodyParts.append(hint) }
            } else if let m = missing.first {
                headline = m.hint ?? "还有一处信息没读到。"
                bodyParts.append("你已经读懂了：\(points.filter { $0.status == "met" }.map { $0.label }.joined(separator: "、"))" )
            } else {
                headline = "再读一遍原文，找齐关键信息。"
            }
            if let detail = payload.explanationZh, !detail.isEmpty { bodyParts.append(detail) }
            return EvaluationOutcome(classification: .retry, tag: nil, headline: headline, body: bodyParts.joined(separator: "\n"), points: points, pointSummary: "信息点 \(points.filter { $0.status == "met" }.count)/\(max(correct.count, 1))")
        }

        // 听力 / 单项选择
        if isCorrect {
            let cls: Classification = (helped || !firstAttempt) ? .assisted : .independent
            let correctText = correct.sorted().compactMap { options[safe: $0]?.text }.joined(separator: " / ")
            let body = [payload.explanationZh ?? "", helped ? "本次用到了提示，结果记为辅助完成。" : ""].filter { !$0.isEmpty }.joined(separator: " ")
            return EvaluationOutcome(classification: cls, tag: nil, headline: payload.successZh ?? "听对了：\(correctText)", body: body, points: [], pointSummary: nil)
        }
        let picked = selected.first
        let feedback = picked.flatMap { payload.optionFeedback?[safe: $0] } ?? "没听出最接近的意思。"
        let body = payload.explanationZh ?? ""
        return EvaluationOutcome(classification: .retry, tag: nil, headline: feedback, body: body, points: [], pointSummary: nil)
    }

    // MARK: - Free text (speaking / writing)

    public static func evaluateText(question: QuestionInfo, text: String, helpKinds: [HelpKind], firstAttempt: Bool) -> EvaluationOutcome {
        let payload = question.payload
        let normalized = WordNormalizer.normalize(text)
        let helped = helpUsed(helpKinds: helpKinds)

        guard question.kind == .speakingResponse || question.kind == .writingPrompt,
              (payload.points ?? []).contains(where: { $0.required && $0.trap != true }) else {
            return EvaluationOutcome(classification: .notEvaluated, tag: nil, headline: "此题无法按文字评分。", body: "请核对题型和评分规则。", points: [])
        }
        if normalized.isEmpty {
            return EvaluationOutcome(classification: .retry, tag: nil, headline: "还没有作答。", body: "先试着说或写一句，哪怕是简短的回应。", points: [])
        }

        let rules = payload.points ?? []
        var points: [InfoPointResult] = []
        var violated: [InfoPointRule] = []
        var missing: [InfoPointRule] = []

        for rule in rules {
            let hit = rule.anyOf.compactMap { TextMatch.firstMatch($0, in: normalized) }.first
            if rule.trap == true {
                if let hit {
                    violated.append(rule)
                    points.append(InfoPointResult(id: rule.id, label: rule.label, status: "violated", evidence: hit, hint: rule.hintZh, kind: rule.kind))
                }
                continue
            }
            if let hit {
                points.append(InfoPointResult(id: rule.id, label: rule.label, status: "met", evidence: hit, hint: nil, kind: rule.kind))
            } else if rule.required {
                missing.append(rule)
                points.append(InfoPointResult(id: rule.id, label: rule.label, status: "missing", evidence: nil, hint: rule.hintZh, kind: rule.kind))
            } else {
                points.append(InfoPointResult(id: rule.id, label: rule.label, status: "optional", evidence: nil, hint: nil, kind: rule.kind))
            }
        }

        let requiredRules = rules.filter { $0.trap != true && $0.required }
        let requiredIDs = Set(requiredRules.map { $0.id })
        let metRequired = points.filter { $0.status == "met" && requiredIDs.contains($0.id) }.count
        let pointSummary = "信息点 \(metRequired)/\(max(requiredRules.count, 1))"

        // 关键事实说反：优先于其他缺失
        if !violated.isEmpty {
            let first = violated[0]
            let headline: String
            if let note = payload.feedbackNoteZh, !note.isEmpty {
                headline = note
            } else {
                headline = first.hintZh ?? "和任务要表达的意思不一致"
            }
            var bodyParts: [String] = []
            if let detail = payload.feedbackDetailZh, !detail.isEmpty {
                bodyParts.append(detail)
            } else if let trapHint = first.hintZh, trapHint != headline {
                bodyParts.append(trapHint)
            }
            return EvaluationOutcome(classification: .retry, tag: payload.feedbackTitleZh, headline: headline, body: bodyParts.joined(separator: "\n"), points: points, pointSummary: pointSummary)
        }

        if !missing.isEmpty {
            let first = missing[0]
            let headline = first.hintZh ?? payload.feedbackNoteZh ?? "还差一点信息"
            var bodyParts: [String] = []
            let others = missing.dropFirst().compactMap { $0.hintZh }
            bodyParts.append(contentsOf: others)
            if bodyParts.isEmpty {
                if let sentenceStart = payload.sentenceStart, !sentenceStart.isEmpty {
                    bodyParts.append("可以试着从「\(sentenceStart)」开始。")
                } else if let explanation = payload.explanationZh, !explanation.isEmpty {
                    bodyParts.append(explanation)
                }
            }
            return EvaluationOutcome(classification: .retry, tag: nil, headline: headline, body: bodyParts.joined(separator: "\n"), points: points, pointSummary: pointSummary)
        }

        let cls: Classification = (helped || !firstAttempt) ? .assisted : .independent
        var bodyParts: [String] = []
        if let explanation = payload.explanationZh, !explanation.isEmpty { bodyParts.append(explanation) }
        if firstAttempt == false && helped == false { bodyParts.append("这次是在反馈后重说/重写完成的，记为辅助完成。") }
        if helped { bodyParts.append("本次用到了提示，记为辅助完成。") }
        return EvaluationOutcome(classification: cls, tag: nil, headline: payload.successZh ?? "表达清楚，完成了任务。", body: bodyParts.joined(separator: "\n"), points: points, pointSummary: pointSummary)
    }

    public static func evaluate(question: QuestionInfo, answer: AttemptAnswer, helpKinds: [HelpKind], firstAttempt: Bool) -> EvaluationOutcome {
        switch answer {
        case .choice(let indices):
            return evaluateChoice(question: question, selected: indices, helpKinds: helpKinds, firstAttempt: firstAttempt)
        case .text(let text):
            return evaluateText(question: question, text: text, helpKinds: helpKinds, firstAttempt: firstAttempt)
        case .selfAssess:
            return EvaluationOutcome(classification: .notEvaluated, tag: nil, headline: "已记录你的自评。", body: "自评不计入独立通过，下次换一句新材料再验证。", points: [])
        case .skipped:
            return EvaluationOutcome(classification: .notEvaluated, tag: nil, headline: "已跳过这道题。", body: "跳过不判错，也不会推进复习间隔。", points: [])
        case .deviceFailure:
            return EvaluationOutcome(classification: .notEvaluated, tag: nil, headline: "录音或设备出现问题，这次不计分。", body: "已记为设备异常，不当作答错。可以重录或改用文字。", points: [])
        }
    }
}

public enum AttemptAnswer: Equatable, Sendable {
    case choice([Int])
    case text(String)
    case selfAssess(Bool)
    case skipped
    case deviceFailure

    public var answerKind: AnswerKind {
        switch self {
        case .choice: return .choice
        case .text: return .text
        case .selfAssess: return .selfAssess
        case .skipped: return .skipped
        case .deviceFailure: return .deviceFailure
        }
    }

    public var storedText: String {
        switch self {
        case .choice(let idx): return JSONCoding.encodeString(idx)
        case .text(let text): return text
        case .selfAssess(let ok): return ok ? "self:good" : "self:needs_work"
        case .skipped: return ""
        case .deviceFailure: return ""
        }
    }

    public static func selection(fromStored stored: String) -> [Int] {
        JSONCoding.decode([Int].self, fromString: stored) ?? []
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
