import Foundation

public struct Week1FactIssue: Equatable, Sendable {
    public var field: String
    public var kind: String
    public var expected: String
    public var actual: String

    public init(field: String, kind: String, expected: String, actual: String) {
        self.field = field
        self.kind = kind
        self.expected = expected
        self.actual = actual
    }
}

public struct Week1EvaluationDetail: Equatable, Sendable {
    public var evaluation: Week1Evaluation
    public var issues: [Week1FactIssue]
    public var explanation: String
    public var semanticScore: Double

    public init(evaluation: Week1Evaluation, issues: [Week1FactIssue] = [], explanation: String = "", semanticScore: Double = 0) {
        self.evaluation = evaluation
        self.issues = issues
        self.explanation = explanation
        self.semanticScore = semanticScore
    }

    public var conflicts: [String] { issues.filter { $0.kind == "conflict" }.map { $0.field } }
    public var missing: [String] { issues.filter { $0.kind == "missing" }.map { $0.field } }
}

enum Week1TextNormalizer {
    static let contractionMap: [(String, String)] = [
        ("i'll", "i will"), ("we'll", "we will"), ("you'll", "you will"), ("they'll", "they will"),
        ("won't", "will not"), ("can't", "cannot"), ("don't", "do not"), ("doesn't", "does not"),
        ("didn't", "did not"), ("isn't", "is not"), ("aren't", "are not"), ("wasn't", "was not"),
        ("weren't", "were not"), ("i'm", "i am"), ("we're", "we are"), ("they're", "they are"),
        ("it's", "it is"), ("that's", "that is"), ("there's", "there is"), ("i've", "i have"),
        ("we've", "we have"), ("you've", "you have"), ("they've", "they have"),
        ("hasn't", "has not"), ("haven't", "have not"), ("hadn't", "had not"),
        ("mustn't", "must not"), ("shouldn't", "should not"), ("couldn't", "could not"),
        ("wouldn't", "would not")
    ]

    static let numberWords: [String: String] = [
        "zero": "0", "one": "1", "two": "2", "three": "3", "four": "4", "five": "5", "six": "6",
        "seven": "7", "eight": "8", "nine": "9", "ten": "10", "eleven": "11", "twelve": "12",
        "thirteen": "13", "fourteen": "14", "fifteen": "15", "sixteen": "16", "seventeen": "17",
        "eighteen": "18", "nineteen": "19", "twenty": "20", "thirty": "30", "forty": "40",
        "fifty": "50", "sixty": "60", "seventy": "70", "eighty": "80", "ninety": "90"
    ]

    static let stopWords: Set<String> = [
        "the", "a", "an", "i", "we", "you", "they", "he", "she", "it", "is", "are", "am", "be",
        "to", "for", "of", "and", "that", "this", "sure", "ok", "okay", "just", "please", "do",
        "does", "did", "so", "right", "correct", "yes", "will", "would", "can", "could"
    ]

    static let negationTokens: Set<String> = ["not", "no", "never", "only", "instead", "without"]

    static func fullTokens(_ text: String) -> [String] {
        var s = text.lowercased().replacingOccurrences(of: "’", with: "'")
        s = s.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        for (from, to) in contractionMap {
            s = s.replacingOccurrences(of: "\\b\(NSRegularExpression.escapedPattern(for: from))\\b", with: to, options: .regularExpression)
        }
        for (word, digit) in numberWords {
            s = s.replacingOccurrences(of: "\\b\(word)\\b", with: digit, options: .regularExpression)
        }
        let rawTokens = s.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
        var merged: [String] = []
        var digits: [String] = []
        func flushDigits() {
            guard !digits.isEmpty else { return }
            if digits.count >= 2 && digits.allSatisfy({ $0.count == 1 }) {
                merged.append(digits.joined())
            } else {
                merged.append(contentsOf: digits)
            }
            digits.removeAll()
        }
        for token in rawTokens {
            if token.count == 1, token.first?.isNumber == true {
                digits.append(token)
            } else {
                flushDigits()
                merged.append(token)
            }
        }
        flushDigits()
        return merged
    }

    static func normalizedTokens(_ text: String) -> [String] {
        fullTokens(text).filter { !stopWords.contains($0) }
    }
}

enum TransferFactEvaluator {
    enum Mode { case message, oral }

    private struct FactText {
        let raw: String
        let tokens: [String]
        let content: [String]
        let tokenSet: Set<String>

        init(_ raw: String) {
            self.raw = raw
            self.tokens = Week1TextNormalizer.fullTokens(raw)
            self.content = Week1TextNormalizer.normalizedTokens(raw)
            self.tokenSet = Set(tokens)
        }

        static func parseInt(_ token: String) -> Int? {
            if let value = Int(token) { return value }
            let lower = token.lowercased()
            if lower.hasSuffix("am") || lower.hasSuffix("pm") {
                return Int(lower.dropLast(2))
            }
            for suffix in ["minutes", "minute", "mins", "min"] where lower.hasSuffix(suffix) {
                return Int(lower.dropLast(suffix.count))
            }
            return nil
        }

        func ints() -> [Int] {
            tokens.compactMap(Self.parseInt)
        }

        func number(after keyword: String, within: Int = 3) -> Int? {
            guard let idx = tokens.firstIndex(of: keyword) else { return nil }
            var seen = 0
            var cursor = idx + 1
            while cursor < tokens.count && seen < within {
                if let value = Self.parseInt(tokens[cursor]) { return value }
                if !["number", "no", "is", "are", "at", "of"].contains(tokens[cursor]) {
                    seen += 1
                }
                cursor += 1
            }
            return nil
        }

        var weekdays: [String] {
            let names = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"]
            var result: [String] = []
            for token in tokens where names.contains(token) && !result.contains(token) {
                result.append(token)
            }
            return result
        }

        func durationMinutes() -> Int? {
            let units: Set<String> = ["minute", "minutes", "min", "mins"]
            for i in tokens.indices where i + 1 < tokens.count {
                if let value = Self.parseInt(tokens[i]), units.contains(tokens[i + 1]) {
                    return value
                }
            }
            return nil
        }

        func hourAfterPreposition() -> Int? {
            let preps: Set<String> = ["by", "at", "before", "until", "till"]
            for i in tokens.indices where preps.contains(tokens[i]) && i + 1 < tokens.count {
                if let value = Self.parseInt(tokens[i + 1]) { return value }
            }
            return nil
        }

        func has(_ words: String...) -> Bool {
            words.contains { tokenSet.contains($0) }
        }

        func hasAny(_ words: Set<String>) -> Bool {
            !tokenSet.isDisjoint(with: words)
        }

        func index(of token: String) -> Int? { tokens.firstIndex(of: token) }

        func isExcluded(_ target: String) -> Bool? {
            let indices = tokens.indices.filter { tokens[$0] == target }
            guard !indices.isEmpty else { return nil }
            let exclusion: Set<String> = ["without", "excluding", "excluded", "exclude", "omit", "omitted", "omitting", "skip", "skipping", "skipped", "leave", "leaving", "out", "not", "no", "never", "optional", "optionally"]
            let inclusion: Set<String> = ["include", "includes", "included", "including", "with", "attach", "attached", "add", "adding"]
            var sawInclusion = false
            for idx in indices {
                let start = max(0, idx - 3)
                let end = min(tokens.count - 1, idx + 2)
                let window = Array(tokens[start...end])
                let windowSet = Set(window)
                if !windowSet.isDisjoint(with: exclusion) { return true }
                if !windowSet.isDisjoint(with: inclusion) { sawInclusion = true }
            }
            return sawInclusion ? false : nil
        }

        func hasPositiveToken(_ words: Set<String>) -> String? {
            for (i, token) in tokens.enumerated() where words.contains(token) {
                let start = max(0, i - 2)
                let before = Set(tokens[start..<i])
                if before.isDisjoint(with: ["not", "no", "never", "without", "don't", "won't"]) {
                    return token
                }
            }
            return nil
        }
    }

    private struct Collector {
        var issues: [Week1FactIssue] = []

        mutating func conflict(_ field: String, _ expected: String, _ actual: String) {
            issues.append(Week1FactIssue(field: field, kind: "conflict", expected: expected, actual: actual))
        }

        mutating func missing(_ field: String, _ expected: String) {
            issues.append(Week1FactIssue(field: field, kind: "missing", expected: expected, actual: "未提供"))
        }
    }

    static func evaluate(text: String, record: Week1TransferRecord, mode: Mode) -> Week1EvaluationDetail {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return Week1EvaluationDetail(
                evaluation: mode == .oral ? .notEvaluated : .pending,
                issues: [Week1FactIssue(field: "answer", kind: "missing", expected: "作答内容", actual: "空白")],
                explanation: mode == .oral ? "未作答，口语记未评估。" : "短消息为空，待补充。",
                semanticScore: 0
            )
        }
        let fact = FactText(trimmed)
        var collector = Collector()
        switch record.family {
        case "w1.transfer.1": evaluateRoom(fact, record: record, mode: mode, collector: &collector)
        case "w1.transfer.2": evaluateReturns(fact, record: record, mode: mode, collector: &collector)
        case "w1.transfer.3": evaluateStatusUpdate(fact, record: record, mode: mode, collector: &collector)
        case "w1.transfer.4": evaluateOutage(fact, record: record, mode: mode, collector: &collector)
        case "w1.transfer.5": evaluatePrinter(fact, record: record, mode: mode, collector: &collector)
        case "w1.transfer.6": evaluateHandoff(fact, record: record, mode: mode, collector: &collector)
        default:
            fallbackSemantic(fact, record: record, mode: mode, collector: &collector)
        }
        let conflicts = collector.issues.filter { $0.kind == "conflict" }
        if !conflicts.isEmpty {
            let text = conflicts.map { "\($0.field)：期望「\($0.expected)」，实际「\($0.actual)」" }.joined(separator: "；")
            return Week1EvaluationDetail(evaluation: .incorrect, issues: collector.issues, explanation: "冲突字段 — \(text)", semanticScore: 0)
        }
        let missing = collector.issues.filter { $0.kind == "missing" && $0.field != "semantic" }
        if !missing.isEmpty {
            let text = missing.map { "\($0.field)（\($0.expected)）" }.joined(separator: "、")
            return Week1EvaluationDetail(evaluation: .pending, issues: collector.issues, explanation: "缺少或待确认字段 — \(text)", semanticScore: 0)
        }
        let score = bestSemanticScore(fact.content, record: record, mode: mode)
        if score.f1 < 0.30 || score.recall < 0.30 {
            var issues = collector.issues
            issues.append(Week1FactIssue(field: "semantic", kind: "missing", expected: "表达与任务语义接近", actual: String(format: "F1 %.2f / 召回 %.2f", score.f1, score.recall)))
            return Week1EvaluationDetail(evaluation: .pending, issues: issues, explanation: "事实字段齐全，但语义匹配不足，进入待确认。", semanticScore: score.f1)
        }
        return Week1EvaluationDetail(evaluation: .accepted, issues: [], explanation: "必需事实均已满足（语义匹配 \(String(format: "%.2f", score.f1))）。", semanticScore: score.f1)
    }

    private static func fallbackSemantic(_ fact: FactText, record: Week1TransferRecord, mode: Mode, collector: inout Collector) {
        let score = bestSemanticScore(fact.content, record: record, mode: mode)
        if score.f1 < 0.60 || score.recall < 0.60 {
            collector.missing("semantic", "语义与参考表达接近")
        }
    }

    private static func bestSemanticScore(_ tokens: [String], record: Week1TransferRecord, mode: Mode) -> (f1: Double, recall: Double) {
        let refs = mode == .message ? [record.message] : record.oral
        var best = (f1: 0.0, recall: 0.0)
        for ref in refs {
            let m = metrics(tokens, against: ref)
            if m.f1 > best.f1 { best = m }
        }
        return best
    }

    private static func metrics(_ tokens: [String], against reference: String) -> (f1: Double, recall: Double) {
        let a = Set(tokens)
        let b = Set(Week1TextNormalizer.normalizedTokens(reference))
        guard !a.isEmpty, !b.isEmpty else { return (0, 0) }
        let inter = a.intersection(b).count
        let precision = Double(inter) / Double(a.count)
        let recall = Double(inter) / Double(b.count)
        guard precision + recall > 0 else { return (0, recall) }
        return (2 * precision * recall / (precision + recall), recall)
    }

    // MARK: Family facts

    private static func evaluateRoom(_ fact: FactText, record: Week1TransferRecord, mode: Mode, collector: inout Collector) {
        if let room = fact.number(after: "room") {
            if room != 14 { collector.conflict("room", "14", "\(room)") }
        } else {
            collector.missing("room", "房间号 14")
        }
        if mode == .oral {
            let has40 = fact.ints().contains(40)
            let negated = fact.has("not", "no", "instead", "rather")
            if has40 && negated {
                // 明确区分 40
            } else if has40 {
                collector.conflict("distinguish_40", "明确排除 40", "提到 40 未否定")
            } else {
                collector.missing("distinguish_40", "明确区分 40 号房")
            }
        }
        if mode == .message {
            if !fact.has("book", "books", "booked", "booking", "reserve", "reserved", "reserving", "reservation") {
                collector.missing("action", "预订动作")
            }
            if !fact.has("team") {
                collector.missing("object", "团队房间")
            }
        }
    }

    private static func evaluateReturns(_ fact: FactText, record: Week1TransferRecord, mode: Mode, collector: inout Collector) {
        let days = fact.weekdays
        if days.isEmpty {
            collector.missing("deadline", "Thursday")
        } else if let wrong = days.first(where: { $0 != "thursday" }) {
            collector.conflict("deadline", "Thursday", days.joined(separator: "/"))
            _ = wrong
        }
        if let afterIdx = fact.index(of: "after"), let dayIdx = fact.tokens.firstIndex(where: { $0 == "thursday" || $0 == "friday" || $0 == "monday" || $0 == "tuesday" || $0 == "wednesday" || $0 == "saturday" || $0 == "sunday" }), afterIdx < dayIdx {
            collector.conflict("deadline", "最迟 Thursday 前", "after \(fact.tokens[dayIdx])")
        }
        if mode == .message {
            if !fact.has("return", "returns", "returned") || !fact.has("list") {
                collector.missing("scope", "退货清单")
            }
            if !fact.has("send", "sends", "sending") {
                collector.missing("action", "发送清单")
            }
        } else if !fact.has("return", "returns", "returned", "list") {
            collector.missing("scope", "退货清单")
        }
        if let excluded = fact.isExcluded("damaged") {
            if !excluded { collector.conflict("exclusion", "排除损坏商品", "包含损坏商品") }
        } else {
            collector.missing("exclusion", "排除损坏商品")
        }
        if fact.has("photos", "photo") {
            if let excluded = fact.isExcluded("photos") ?? fact.isExcluded("photo") {
                if !excluded { collector.conflict("photos", "照片可选/不带照片", "要求附带照片") }
            } else if !fact.has("optional", "optionally") {
                collector.missing("photos", "照片可选")
            }
        } else {
            collector.missing("photos", "照片可选")
        }
    }

    private static func evaluateStatusUpdate(_ fact: FactText, record: Week1TransferRecord, mode: Mode, collector: inout Collector) {
        let runningWords: Set<String> = ["running", "working", "ongoing", "progress"]
        let finishedWords: Set<String> = ["finished", "complete", "completed", "done", "fixed", "resolved", "solved"]
        let isRunning: Bool = {
            if fact.has("still") && fact.hasAny(runningWords) { return true }
            if let idx = fact.index(of: "not"), idx + 1 < fact.tokens.count, finishedWords.contains(fact.tokens[idx + 1]) { return true }
            if fact.has("in", "progress") && (fact.has("still") || fact.has("running")) { return true }
            return false
        }()
        if isRunning {
            // ok
        } else if let wrong = fact.hasPositiveToken(finishedWords) {
            collector.conflict("status", "仍在检查中", "声称已 \(wrong)")
        } else if fact.has("still", "in", "progress") || fact.has("still") {
            collector.missing("status", "仍在检查中")
        } else {
            collector.missing("status", "仍在检查中")
        }
        if let hour = fact.hourAfterPreposition() {
            if hour != 11 { collector.conflict("deadline", "11", "\(hour)") }
        } else if fact.ints().contains(11) {
            // 出现 11 但缺少截止介词，仍按缺少截止时间处理
            collector.missing("deadline", "最迟 11 点前")
        } else {
            collector.missing("deadline", "最迟 11 点前")
        }
        let completionWords: Set<String> = ["finish", "finishes", "finished", "finishing", "fix", "fixes", "fixed", "fixing", "solve", "solves", "solved", "solve", "resolve", "resolved", "complete", "completed", "completing", "guarantee", "guaranteed", "ensure", "assure", "repair", "repaired"]
        if let wrong = fact.hasPositiveToken(completionWords) {
            collector.conflict("commitment", "承诺同步进展", "承诺完成/修好（\(wrong)）")
        } else if !fact.has("update", "updates", "progress", "report", "status") {
            collector.missing("commitment", "同步进展 update")
        }
    }

    private static func evaluateOutage(_ fact: FactText, record: Week1TransferRecord, mode: Mode, collector: inout Collector) {
        let days = fact.weekdays
        if days.isEmpty {
            collector.missing("since", "Monday")
        } else if let wrong = days.first(where: { $0 != "monday" }) {
            collector.conflict("since", "Monday", days.joined(separator: "/"))
            _ = wrong
        }
        let scopeWords = ["all", "everyone", "everybody", "existing"]
        var positiveAll: String?
        for word in scopeWords {
            let indices = fact.tokens.indices.filter { fact.tokens[$0] == word }
            for idx in indices {
                let negated = idx > 0 && ["not", "no", "never"].contains(fact.tokens[idx - 1])
                if !negated { positiveAll = word; break }
            }
            if positiveAll != nil { break }
        }
        let hasNewUsers = fact.has("new") && fact.has("user", "users")
        let hasOnly = fact.has("only")
        if let wrong = positiveAll {
            collector.conflict("scope", "仅新用户", "扩大到 \(wrong) 用户")
        } else if !hasNewUsers || !hasOnly {
            collector.missing("scope", "仅新用户")
        }
        let upload = fact.has("upload", "uploads", "uploaded", "uploading")
        let photo = fact.has("photo", "photos")
        let wrongAction = fact.hasPositiveToken(["signing", "sign", "login", "log"]) ?? fact.hasPositiveToken(["signin"])
        if wrongAction != nil && !upload {
            collector.conflict("action", "上传照片时报错", "登录/其他动作")
        } else if !upload || !photo {
            collector.missing("action", "上传照片")
        }
        if !fact.has("error", "errors", "trouble", "problem", "issue") {
            collector.missing("trigger", "报错/异常")
        }
    }

    private static func evaluatePrinter(_ fact: FactText, record: Week1TransferRecord, mode: Mode, collector: inout Collector) {
        if fact.has("backup", "backups", "spare", "secondary") {
            if mode == .message && !fact.has("printer", "printers") {
                collector.missing("device", "备用打印机")
            }
        } else {
            collector.missing("device", "备用打印机")
        }
        let monitors = fact.has("monitor", "monitors", "monitoring", "monitored", "watch", "watches", "watching", "watched", "observe", "observing")
        if !monitors || !fact.has("main") {
            collector.missing("monitoring", "观察主打印机")
        }
        if let minutes = fact.durationMinutes() {
            if minutes != 20 { collector.conflict("duration", "20 minutes", "\(minutes) minutes") }
        } else {
            collector.missing("duration", "20 minutes")
        }
        let switchIdx = fact.tokens.firstIndex { $0 == "switch" || $0 == "switching" || $0 == "switched" }
        let backIdx = fact.tokens.firstIndex(of: "back")
        let hasSwitchBack = switchIdx != nil && backIdx != nil
        if hasSwitchBack {
            let immediateIdx = fact.tokens.firstIndex { $0 == "now" || $0 == "immediately" || $0 == "right" }
            if let s = switchIdx, let immediate = immediateIdx, immediate > s {
                collector.conflict("sequence", "观察 20 分钟后再切回", "立即切回")
            } else if !fact.has("before") {
                collector.missing("sequence", "切回前先观察")
            }
        } else {
            collector.missing("sequence", "观察后再切回")
        }
    }

    private static func evaluateHandoff(_ fact: FactText, record: Week1TransferRecord, mode: Mode, collector: inout Collector) {
        let recipients = extractRecipients(fact.raw)
        if recipients.isEmpty {
            collector.missing("recipient", "Mia")
        } else if recipients != ["mia"] {
            collector.conflict("recipient", "Mia", recipients.joined(separator: "/"))
        }
        let demoIdx = fact.index(of: "demo")
        let beforeIdx = fact.index(of: "before")
        let afterIdx = fact.index(of: "after")
        let hasOver = fact.has("over")
        if let d = demoIdx, let b = beforeIdx, b < d {
            collector.conflict("timing", "演示结束后", "演示前")
        } else if let d = demoIdx, let a = afterIdx, a < d {
            _ = d
        } else if (demoIdx != nil && (afterIdx != nil || hasOver)) {
            // ok: after demo / demo is over
        } else if afterIdx != nil && demoIdx == nil {
            collector.missing("timing", "演示结束后")
        } else {
            collector.missing("timing", "演示结束后")
        }
        if !(fact.has("latest") && fact.has("price") && fact.has("list")) {
            if fact.has("price") && fact.has("list") && fact.has("old", "previous", "earlier") {
                collector.conflict("content", "最新版价目表", "旧版价目表")
            } else {
                collector.missing("content", "最新版价目表")
            }
        }
        let hasFile = fact.has("file", "files", "attached", "attach", "attachment", "attachments")
        let linkIdx = fact.index(of: "link") ?? fact.index(of: "links")
        let hasLink = linkIdx != nil
        let linkNegated: Bool = {
            guard let idx = linkIdx else { return false }
            let start = max(0, idx - 2)
            return !Set(fact.tokens[start..<idx]).isDisjoint(with: ["not", "no", "never"])
        }()
        if hasFile && (!hasLink || linkNegated) {
            // ok
        } else if hasFile && hasLink && !linkNegated {
            collector.conflict("medium", "文件附件（不是链接）", "同时包含链接")
        } else if !hasFile && hasLink {
            collector.conflict("medium", "文件附件（不是链接）", "链接")
        } else {
            collector.missing("medium", "文件附件")
        }
        let hasConfirm = fact.has("confirm", "confirms", "confirmed", "confirming", "confirmation")
        let hasReceipt = fact.has("receipt", "receive", "received", "receiving", "got")
        if !(hasConfirm && hasReceipt) {
            collector.missing("confirmation", "请对方确认收到")
        }
    }

    private static func extractRecipients(_ raw: String) -> [String] {
        let ignored: Set<String> = [
            "the", "a", "an", "it", "her", "him", "them", "us", "you", "me", "our", "latest", "price", "list",
            "file", "link", "demo", "today", "tomorrow", "please", "hi", "hello", "dear", "so", "after", "before",
            "now", "that", "this", "is", "are", "was", "were", "have", "has", "had", "will", "can", "could",
            "should", "would", "send", "sent", "sending", "ask", "tell", "email", "message", "confirm", "receipt",
            "received", "attach", "attached", "latest", "new", "only", "not", "all", "users", "user", "data",
            "check", "still", "running", "progress", "update", "backup", "printer", "main", "use", "monitor",
            "watch", "switch", "switching", "back", "room", "book", "reserve", "team", "monday", "tuesday",
            "wednesday", "thursday", "friday", "saturday", "sunday", "correct", "right", "ok", "okay", "yes",
            "sure", "thanks", "thank", "good", "great", "maybe", "also", "then", "when", "where", "what", "why",
            "how", "who", "which"
        ]
        var names = Set<String>()
        let ns = raw as NSString
        let range = NSRange(location: 0, length: ns.length)
        if let regex = try? NSRegularExpression(pattern: "\\b([A-Z][a-z]+)\\b") {
            for match in regex.matches(in: raw, range: range) where match.numberOfRanges > 1 {
                let name = ns.substring(with: match.range(at: 1)).lowercased()
                if !ignored.contains(name) { names.insert(name) }
            }
        }
        return names.sorted()
    }
}
