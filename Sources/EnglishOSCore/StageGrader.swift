import Foundation

public struct StageAnswer: Equatable, Sendable {
    public var text: String
    public var selectedOptionIds: [String]
    public var orderedTokens: [String]
    public var selfAssess: Bool
    public var selfAssessPassed: Bool?
    public var skipped: Bool
    public var deviceFailure: Bool
    public var textAssistedAudio: Bool

    public init(
        text: String = "",
        selectedOptionIds: [String] = [],
        orderedTokens: [String] = [],
        selfAssess: Bool = false,
        selfAssessPassed: Bool? = nil,
        skipped: Bool = false,
        deviceFailure: Bool = false,
        textAssistedAudio: Bool = false
    ) {
        self.text = text
        self.selectedOptionIds = selectedOptionIds
        self.orderedTokens = orderedTokens
        self.selfAssess = selfAssess
        self.selfAssessPassed = selfAssessPassed
        self.skipped = skipped
        self.deviceFailure = deviceFailure
        self.textAssistedAudio = textAssistedAudio
    }

    public static func choice(_ optionID: String) -> StageAnswer {
        StageAnswer(selectedOptionIds: [optionID])
    }

    public static func text(_ value: String) -> StageAnswer {
        StageAnswer(text: value)
    }

    public static func selfAssess(passed: Bool? = nil) -> StageAnswer {
        StageAnswer(selfAssess: true, selfAssessPassed: passed)
    }

    public var storedText: String {
        if !orderedTokens.isEmpty { return orderedTokens.joined(separator: " ") }
        if !selectedOptionIds.isEmpty { return selectedOptionIds.joined(separator: ",") }
        return text
    }
}

public struct StageGradeFlags: Equatable, Sendable {
    public var hintUsed: Bool
    public var answerRevealed: Bool
    public var transcriptRevealed: Bool
    public var dictionaryUsed: Bool
    public var priorSubmittedOnItem: Int
    public var itemVersionMatches: Bool
    public var mediaFailed: Bool
    public var audioAvailable: Bool

    public init(
        hintUsed: Bool = false,
        answerRevealed: Bool = false,
        transcriptRevealed: Bool = false,
        dictionaryUsed: Bool = false,
        priorSubmittedOnItem: Int = 0,
        itemVersionMatches: Bool = true,
        mediaFailed: Bool = false,
        audioAvailable: Bool = true
    ) {
        self.hintUsed = hintUsed
        self.answerRevealed = answerRevealed
        self.transcriptRevealed = transcriptRevealed
        self.dictionaryUsed = dictionaryUsed
        self.priorSubmittedOnItem = priorSubmittedOnItem
        self.itemVersionMatches = itemVersionMatches
        self.mediaFailed = mediaFailed
        self.audioAvailable = audioAvailable
    }

    public var helped: Bool {
        hintUsed || answerRevealed || transcriptRevealed || dictionaryUsed
    }
}

public struct StageFeedback: Codable, Equatable, Sendable {
    public var errorPoint: String
    public var reason: String
    public var sampleAnswer: String
    public var keyPoint: String
    public var avoidTip: String
    public var markedToken: String
    public var headline: String
    public var body: String

    public init(errorPoint: String, reason: String, sampleAnswer: String, keyPoint: String, avoidTip: String, markedToken: String = "", headline: String, body: String) {
        self.errorPoint = errorPoint
        self.reason = reason
        self.sampleAnswer = sampleAnswer
        self.keyPoint = keyPoint
        self.avoidTip = avoidTip
        self.markedToken = markedToken
        self.headline = headline
        self.body = body
    }
}

public struct StageGradeResult: Equatable, Sendable {
    public var attemptId: String
    public var itemId: String
    public var isCorrect: Bool?
    public var classification: Classification
    public var countsForLearning: Bool
    public var selfAssess: Bool
    public var skipped: Bool
    public var deviceFailure: Bool
    public var errorPoint: String
    public var feedback: StageFeedback
    public var evidenceLabel: String

    public var isIndependent: Bool { classification == .independent }
}

public enum StageGrader {
    public static let ruleVersion = "stage.grader/1"

    private static let irregularPastToBase: [String: String] = [
        "went": "go", "sent": "send", "wrote": "write", "did": "do", "was": "be", "were": "be",
        "had": "have", "made": "make", "took": "take", "bought": "buy", "came": "come", "found": "find",
        "got": "get", "told": "tell", "said": "say", "saw": "see", "knew": "know", "gave": "give",
        "ran": "run", "began": "begin", "kept": "keep", "left": "leave", "met": "meet", "paid": "pay",
        "spoke": "speak", "spent": "spend", "brought": "bring", "built": "build", "chose": "choose",
        "checked": "check"
    ]

    /// 与 Tools/stage_content/schema.py 的 normalize_answer 逐字节对齐。
    public static func normalize(_ text: String) -> String {
        var s = text
        for (a, b) in [("\u{2019}", "'"), ("\u{2018}", "'"), ("\u{201c}", "\""), ("\u{201d}", "\"")] {
            s = s.replacingOccurrences(of: a, with: b)
        }
        s = s.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        s = s.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        s = s.replacingOccurrences(of: #"\s+([.?!,])"#, with: "$1", options: .regularExpression)
        while let last = s.last, last == "." || last == "?" || last == "!" {
            s.removeLast()
        }
        s = s.replacingOccurrences(of: ",", with: "")
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func tokenize(_ text: String) -> [String] {
        let cleaned = normalize(text)
        guard !cleaned.isEmpty else { return [] }
        return cleaned.split(separator: " ").map(String.init)
    }

    public static func grade(item: StageItem, answer: StageAnswer, flags: StageGradeFlags = StageGradeFlags()) -> StageGradeResult {
        if !flags.itemVersionMatches {
            let fb = makeFeedback(
                item: item, errorPoint: "题目版本已更新", reason: "这道题在你作答期间换了新版本，旧草稿已保留为只读，不会在旧题上计分。请切换到新题重新作答。",
                markedToken: "", headline: "题目已换版，请在新题上作答", evidenceNote: ""
            )
            return StageGradeResult(attemptId: "", itemId: item.id, isCorrect: nil, classification: .notEvaluated, countsForLearning: false, selfAssess: false, skipped: false, deviceFailure: false, errorPoint: fb.errorPoint, feedback: fb, evidenceLabel: "题目换版·旧草稿只读")
        }

        if answer.skipped {
            let fb = makeFeedback(item: item, errorPoint: "", reason: "跳过不判错，也不会推进复习间隔。", markedToken: "", headline: "已跳过这道题", evidenceNote: "")
            return StageGradeResult(attemptId: "", itemId: item.id, isCorrect: nil, classification: .notEvaluated, countsForLearning: false, selfAssess: false, skipped: true, deviceFailure: false, errorPoint: "", feedback: fb, evidenceLabel: "跳过·未评估")
        }

        if answer.deviceFailure || flags.mediaFailed || (item.requiresListeningEvidence && !flags.audioAvailable && !answer.textAssistedAudio && !flags.transcriptRevealed) {
            let reason: String
            if answer.deviceFailure {
                reason = "录音或设备出现问题，这次不计分，也不当作答错。可以重试或改用文字。"
            } else {
                reason = "这条听力材料的声音文件暂不可用，不能把文字稿当听力成绩。可换文字策略题，或选择「文字辅助练习」（只记辅助练习，不记听辨证据）。"
            }
            let fb = makeFeedback(item: item, errorPoint: "设备或音频不可用", reason: reason, markedToken: "", headline: answer.deviceFailure ? "设备异常，未评分" : "缺少可用音频", evidenceNote: "")
            return StageGradeResult(attemptId: "", itemId: item.id, isCorrect: nil, classification: .notEvaluated, countsForLearning: false, selfAssess: false, skipped: false, deviceFailure: true, errorPoint: fb.errorPoint, feedback: fb, evidenceLabel: answer.deviceFailure ? "设备异常·未评估" : "缺音频·未评估")
        }

        if answer.selfAssess || item.gradingMode == "selfCheck" || item.type == "freeSentence" {
            let trimmed = answer.text.trimmingCharacters(in: .whitespacesAndNewlines)
            let hasResponse = !trimmed.isEmpty
            let label: String
            if answer.selfAssessPassed == true {
                label = "自评对照·待独立验证"
            } else if answer.selfAssessPassed == false {
                label = "自评需修改·已练习"
            } else {
                label = "自由表达·仅对照自评"
            }
            let rubricText = item.rubric.isEmpty ? "" : "\n对照要点：\n" + item.rubric.map { "• \($0)" }.joined(separator: "\n")
            let reason = "自由表达没有可靠的自动唯一标准，不做字符串唯一比对，也不把自评算作独立通过。请对照参考表达与要点自评，之后用客观新题或正式评阅验证。" + rubricText
            let fb = makeFeedback(item: item, errorPoint: hasResponse ? "" : "还没写下句子", reason: reason, markedToken: "", headline: label, evidenceNote: label)
            return StageGradeResult(attemptId: "", itemId: item.id, isCorrect: nil, classification: .notEvaluated, countsForLearning: hasResponse, selfAssess: true, skipped: false, deviceFailure: false, errorPoint: fb.errorPoint, feedback: fb, evidenceLabel: label)
        }

        let evaluation = objectiveCorrectness(item: item, answer: answer)
        guard evaluation.hasResponse else {
            let fb = makeFeedback(item: item, errorPoint: "", reason: "先写下或选一个答案再提交；还没作答不判错。", markedToken: "", headline: "还没有作答", evidenceNote: "")
            return StageGradeResult(attemptId: "", itemId: item.id, isCorrect: nil, classification: .notEvaluated, countsForLearning: false, selfAssess: false, skipped: false, deviceFailure: false, errorPoint: "", feedback: fb, evidenceLabel: "未作答")
        }

        let firstAttempt = flags.priorSubmittedOnItem == 0
        let isCorrect = evaluation.correct
        let classification: Classification
        let evidenceLabel: String
        if !isCorrect {
            classification = .retry
            evidenceLabel = flags.helped ? "答错·本次有辅助" : "答错·待复练"
        } else if flags.helped || answer.textAssistedAudio || !firstAttempt {
            classification = .assisted
            if flags.transcriptRevealed || answer.textAssistedAudio {
                evidenceLabel = "已看原文/文字辅助·非听辨独立证据"
            } else if flags.answerRevealed {
                evidenceLabel = "看过答案后完成·辅助"
            } else if flags.hintUsed || flags.dictionaryUsed {
                evidenceLabel = "使用提示/查词后完成·辅助"
            } else {
                evidenceLabel = "复练完成·非首次独立"
            }
        } else {
            classification = .independent
            evidenceLabel = "首次独立完成"
        }

        if isCorrect {
            let fb = makeFeedback(item: item, errorPoint: "", reason: item.explanation, markedToken: "", headline: "回答正确", evidenceNote: evidenceLabel)
            return StageGradeResult(attemptId: "", itemId: item.id, isCorrect: true, classification: classification, countsForLearning: true, selfAssess: false, skipped: false, deviceFailure: false, errorPoint: "", feedback: fb, evidenceLabel: evidenceLabel)
        }

        let diag = diagnose(item: item, answer: answer)
        let fb = makeFeedback(item: item, errorPoint: diag.errorPoint, reason: diag.reason, markedToken: diag.markedToken, headline: "再看一处：\(diag.errorPoint.isEmpty ? item.keyPoint : diag.errorPoint)", evidenceNote: evidenceLabel)
        return StageGradeResult(attemptId: "", itemId: item.id, isCorrect: false, classification: classification, countsForLearning: true, selfAssess: false, skipped: false, deviceFailure: false, errorPoint: fb.errorPoint, feedback: fb, evidenceLabel: evidenceLabel)
    }

    // MARK: - Objective correctness

    private static func resolveSelectedIDs(item: StageItem, answer: StageAnswer) -> [String] {
        if !answer.selectedOptionIds.isEmpty {
            return answer.selectedOptionIds.map { raw in
                if let exact = item.options.first(where: { $0.id == raw }) { return exact.id }
                let lower = raw.lowercased()
                if let byID = item.options.first(where: { $0.id.lowercased() == lower && $0.id != "true" && $0.id != "false" }) { return byID.id }
                if lower == "true" || lower == "false", item.options.contains(where: { $0.id == lower }) { return lower }
                if let byText = item.options.first(where: { normalize($0.text) == normalize(raw) }) { return byText.id }
                return raw
            }
        }
        let trimmed = answer.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        if let byID = item.options.first(where: { $0.id.lowercased() == trimmed.lowercased() && $0.id.count == 1 }) { return [byID.id] }
        if let byText = item.options.first(where: { normalize($0.text) == normalize(trimmed) }) { return [byText.id] }
        return []
    }

    private static func objectiveCorrectness(item: StageItem, answer: StageAnswer) -> (correct: Bool, hasResponse: Bool) {
        switch item.type {
        case "singleChoice", "trueFalse", "audioChoice":
            let ids = resolveSelectedIDs(item: item, answer: answer)
            guard !ids.isEmpty else { return (false, false) }
            return (ids.count == 1 && item.correctOptionIds.contains(ids[0]), true)
        case "multiChoice":
            let ids = Set(resolveSelectedIDs(item: item, answer: answer))
            guard !ids.isEmpty else { return (false, false) }
            return (ids == Set(item.correctOptionIds), true)
        case "wordOrder":
            let candidates = [answer.orderedTokens.joined(separator: " "), answer.text].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            guard !candidates.isEmpty else { return (false, false) }
            let accepted = Set(item.acceptedAnswers.map(normalize))
            let ok = candidates.contains { accepted.contains(normalize($0)) }
            return (ok, true)
        default:
            let trimmed = answer.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return (false, false) }
            let accepted = Set(item.acceptedAnswers.map(normalize))
            return (accepted.contains(normalize(trimmed)), true)
        }
    }

    // MARK: - Diagnostics

    private static func diagnose(item: StageItem, answer: StageAnswer) -> (errorPoint: String, reason: String, markedToken: String) {
        var specificReasons: [String] = []
        var errorPoint = ""
        var markedToken = ""

        switch item.type {
        case "singleChoice", "trueFalse", "audioChoice", "multiChoice":
            let ids = resolveSelectedIDs(item: item, answer: answer)
            let wrongTexts = ids.compactMap { id -> String? in
                item.options.first(where: { $0.id == id })?.text ?? (id.isEmpty ? nil : id)
            }
            for id in ids {
                let optionText = item.options.first(where: { $0.id == id })?.text ?? id
                if let msg = item.wrongAnswers[normalize(optionText)] ?? item.wrongAnswers[normalize(id)] {
                    specificReasons.append(msg)
                }
            }
            if specificReasons.isEmpty, let first = wrongTexts.first {
                errorPoint = "你选了「\(wrongTexts.joined(separator: "、"))」，正确是「\(item.sampleAnswer)」"
                markedToken = first
            } else if !specificReasons.isEmpty {
                errorPoint = "误选「\(wrongTexts.joined(separator: "、"))」"
            }
        default:
            let userRaw = answer.orderedTokens.isEmpty ? answer.text : answer.orderedTokens.joined(separator: " ")
            let normUser = normalize(userRaw)
            for r in item.diagnosticRules {
                if let regex = try? NSRegularExpression(pattern: r.pattern, options: [.caseInsensitive]),
                   regex.firstMatch(in: normUser, range: NSRange(normUser.startIndex..., in: normUser)) != nil {
                    specificReasons.append(r.message)
                }
            }
            if let exactMsg = item.wrongAnswers[normUser], !exactMsg.isEmpty {
                specificReasons.insert(exactMsg, at: 0)
            }

            let bestExpected = nearestAccepted(userRaw: normUser, item: item)
            let expectedRaw = item.type == "wordOrder" && item.tokens.isEmpty == false ? item.tokens.joined(separator: " ") : (bestExpected.isEmpty ? item.sampleAnswer : bestExpected)
            let diff = diffWords(user: userRaw, expected: expectedRaw)
            errorPoint = diff.summary
            markedToken = diff.markedToken

            if let didIssue = didBaseIssue(userRaw: userRaw, expectedRaw: expectedRaw) {
                errorPoint = "\(didIssue.userToken) → \(didIssue.expectedToken)"
                markedToken = didIssue.userToken
                specificReasons.insert(didIssue.explanation, at: 0)
            } else if let beIssue = beVsDidIssue(userRaw: userRaw) {
                errorPoint = beIssue.errorPoint
                markedToken = beIssue.markedToken
                specificReasons.insert(beIssue.explanation, at: 0)
            }
        }

        if errorPoint.isEmpty, item.type != "singleChoice", item.type != "multiChoice", item.type != "trueFalse", item.type != "audioChoice" {
            let expected = item.sampleAnswer.isEmpty ? item.acceptedAnswers.first ?? "" : item.sampleAnswer
            let diff = diffWords(user: answer.text, expected: expected)
            errorPoint = diff.summary
            if markedToken.isEmpty { markedToken = diff.markedToken }
        }

        var reason = specificReasons.isEmpty ? item.explanation : specificReasons.joined(separator: " ")
        if !item.explanation.isEmpty, !reason.contains(item.explanation) {
            reason = reason + "\n" + item.explanation
        }
        return (errorPoint, reason, markedToken)
    }

    private static func nearestAccepted(userRaw: String, item: StageItem) -> String {
        let candidates = item.acceptedAnswers.isEmpty ? [item.sampleAnswer] : item.acceptedAnswers
        let nonEmpty = candidates.filter { !$0.isEmpty }
        guard !nonEmpty.isEmpty else { return item.sampleAnswer }
        let userTokens = tokenize(userRaw)
        return nonEmpty.min { a, b in
            editDistance(userTokens, tokenize(a)) < editDistance(userTokens, tokenize(b))
        } ?? nonEmpty[0]
    }

    private static func makeFeedback(item: StageItem, errorPoint: String, reason: String, markedToken: String, headline: String, evidenceNote: String) -> StageFeedback {
        let sample = item.sampleAnswer.isEmpty ? item.correctOptionIds.compactMap { id in item.options.first(where: { $0.id == id })?.text }.joined(separator: "；") : item.sampleAnswer
        var bodyLines: [String] = []
        if !errorPoint.isEmpty { bodyLines.append("错在哪里：\(errorPoint)") }
        if !reason.isEmpty { bodyLines.append("为什么：\(reason)") }
        if !sample.isEmpty { bodyLines.append("建议表达：\(sample)") }
        if !item.keyPoint.isEmpty { bodyLines.append("对应知识点：\(item.keyPoint)") }
        if !item.avoidTip.isEmpty { bodyLines.append("如何避免：\(item.avoidTip)") }
        if !evidenceNote.isEmpty { bodyLines.append("证据标记：\(evidenceNote)") }
        return StageFeedback(
            errorPoint: errorPoint, reason: reason, sampleAnswer: sample, keyPoint: item.keyPoint,
            avoidTip: item.avoidTip, markedToken: markedToken, headline: headline, body: bodyLines.joined(separator: "\n")
        )
    }

    private static func tokenizeWords(_ text: String) -> [String] {
        let normalized = text
            .replacingOccurrences(of: "\u{2019}", with: "'")
            .lowercased()
        var result: [String] = []
        let separators = CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ".,?!;:\"（）()【】"))
        for part in normalized.components(separatedBy: separators) where !part.isEmpty {
            result.append(part)
        }
        return result
    }

    private static func diffWords(user: String, expected: String) -> (summary: String, markedToken: String) {
        let u = tokenizeWords(user)
        let e = tokenizeWords(expected)
        guard u != e else { return ("", "") }

        var lcs = Array(repeating: Array(repeating: 0, count: e.count + 1), count: u.count + 1)
        if !u.isEmpty && !e.isEmpty {
            for i in stride(from: u.count - 1, through: 0, by: -1) {
                for j in stride(from: e.count - 1, through: 0, by: -1) {
                    if u[i] == e[j] {
                        lcs[i][j] = lcs[i + 1][j + 1] + 1
                    } else {
                        lcs[i][j] = max(lcs[i + 1][j], lcs[i][j + 1])
                    }
                }
            }
        }

        var i = 0, j = 0
        var replacements: [(String, String)] = []
        var missing: [String] = []
        var extra: [String] = []
        while i < u.count || j < e.count {
            if i < u.count && j < e.count && u[i] == e[j] {
                i += 1; j += 1
            } else if i < u.count && j < e.count && (lcs[i + 1][j] == lcs[i][j + 1] || (lcs[i + 1][j] == 0 && lcs[i][j + 1] == 0 && i == j)) {
                // 判断是局部替换还是成段插入/删除
                if lcs[i + 1][j + 1] >= lcs[i + 1][j] || e.count - j == 1 || u.count - i == 1 {
                    replacements.append((u[i], e[j]))
                    i += 1; j += 1
                } else if lcs[i + 1][j] > lcs[i][j + 1] {
                    extra.append(u[i]); i += 1
                } else {
                    missing.append(e[j]); j += 1
                }
            } else if i < u.count && (j >= e.count || lcs[i + 1][j] >= lcs[i][j + 1]) {
                extra.append(u[i]); i += 1
            } else {
                missing.append(e[j]); j += 1
            }
        }

        var parts: [String] = []
        if !replacements.isEmpty {
            parts.append(replacements.prefix(3).map { "\($0.0) → \($0.1)" }.joined(separator: "；"))
        }
        if !missing.isEmpty { parts.append("缺少「\(missing.prefix(3).joined(separator: " "))」") }
        if !extra.isEmpty { parts.append("多了「\(extra.prefix(3).joined(separator: " "))」") }
        let marked = replacements.first?.0 ?? extra.first ?? ""
        return (parts.joined(separator: "；"), marked)
    }

    private static func editDistance(_ a: [String], _ b: [String]) -> Int {
        guard !a.isEmpty else { return b.count }
        guard !b.isEmpty else { return a.count }
        var prev = Array(0...b.count)
        var cur = Array(repeating: 0, count: b.count + 1)
        for i in 1...a.count {
            cur[0] = i
            for j in 1...b.count {
                cur[j] = min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1))
            }
            prev = cur
        }
        return prev[b.count]
    }

    private static func didBaseIssue(userRaw: String, expectedRaw: String) -> (userToken: String, expectedToken: String, explanation: String)? {
        let u = userRaw
            .replacingOccurrences(of: "\u{2019}", with: "'")
            .lowercased()
            .components(separatedBy: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "?.,!")))
            .filter { !$0.isEmpty }
        guard let didIdx = u.firstIndex(where: { $0 == "did" || $0 == "didn't" || $0 == "didnt" }), didIdx + 1 < u.count else { return nil }
        // did + 主语 + 动词（跳过紧接的主语代词/名词）
        var verbIdx = didIdx + 1
        if verbIdx < u.count, ["you", "he", "she", "it", "we", "they", "i", "the", "a", "an", "this", "that", "your", "my", "his", "her", "our", "their"].contains(u[verbIdx]) {
            verbIdx += 1
            while verbIdx < u.count, ["server", "report", "file", "team", "meeting", "service", "app", "system", "manager", "client", "project", "logs", "email", "mail", "script", "code", "build"].contains(u[verbIdx]) {
                verbIdx += 1
            }
        }
        // 若紧跟 did 的本身就是过去式实义动词（如 Did checked ... 不常见）也检查 didIdx+1
        let candidates = Array(Set([didIdx + 1, verbIdx].filter { $0 < u.count }))
        let expectedTokens = tokenizeWords(expectedRaw)
        for idx in candidates {
            let word = u[idx]
            guard let base = baseFormIfPast(word, expectedTokens: expectedTokens) else { continue }
            return (
                word, base,
                "did 已经表示过去，后面的动词用原形 \(base)。原句中的 \(word) 要还原成 \(base)（例如 Did you \(base) the logs?）。"
            )
        }
        return nil
    }

    private static func baseFormIfPast(_ word: String, expectedTokens: [String]) -> String? {
        if let mapped = irregularPastToBase[word] {
            if word == "did" { return nil }
            if expectedTokens.isEmpty || expectedTokens.contains(mapped) { return mapped }
        }
        if word.hasSuffix("ed") && word.count > 3 {
            let stripped = String(word.dropLast(2))
            let droppedDouble = word.hasSuffix("ied") ? String(word.dropLast(3)) + "y" : stripped
            let candidates = [word.dropLast(1).description, stripped, droppedDouble]
            for c in candidates where expectedTokens.contains(c) { return c }
            if expectedTokens.isEmpty || expectedTokens.contains(stripped) {
                return expectedTokens.first(where: { stripped.hasPrefix($0) || $0.hasPrefix(stripped) }) ?? stripped
            }
        }
        return nil
    }

    private static func beVsDidIssue(userRaw: String) -> (errorPoint: String, explanation: String, markedToken: String)? {
        let norm = userRaw.replacingOccurrences(of: "\u{2019}", with: "'").lowercased()
        let tokens = norm.components(separatedBy: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "?.,!"))).filter { !$0.isEmpty }
        let doAux: Set<String> = ["did", "didn't", "does", "doesn't", "do", "don't"]
        guard let first = tokens.first, doAux.contains(first) else { return nil }
        if let beWord = tokens.dropFirst().first(where: { ["am", "is", "are", "was", "were"].contains($0) }) {
            return (
                "\(first) 与 \(beWord) 混用",
                "be 动词（am/is/are/was/were）本身有自己的现在式和过去式：疑问句直接把 was/were 提到句首（如 Was the server down?），不用 did；普通实义动词（如 fail/check）才用 Did + 原形。",
                beWord
            )
        }
        return nil
    }
}
