import Foundation

public struct ExpressionTask {
    public let prompt: String
    public let answers: [String]

    public init(_ prompt: String, _ answers: String...) {
        self.prompt = prompt
        self.answers = answers
    }

    private func normalized(_ input: String) -> String {
        var text = input.lowercased().replacingOccurrences(of: "’", with: "'")
        for (short, full) in [("i'm", "i am"), ("you're", "you are"), ("he's", "he is"),
                              ("she's", "she is"), ("we're", "we are"), ("they're", "they are"),
                              ("isn't", "is not"), ("aren't", "are not"), ("don't", "do not"),
                              ("can't", "cannot"), ("i'll", "i will"), ("it's", "it is")] {
            text = text.replacingOccurrences(of: "\\b" + short + "\\b", with: full, options: .regularExpression)
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".?!。？！")))
            .replacingOccurrences(of: ",", with: " ").split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
    }

    public func matches(_ input: String) -> Bool {
        let value = normalized(input)
        return !value.isEmpty && answers.contains { normalized($0) == value }
    }
}

public struct ExpressionLesson: Identifiable {
    public let id: String
    public let stage: Int
    public let title: String
    public let example: String
    public let words: String
    public let why: String
    public let pitfall: String
    public let tasks: [ExpressionTask]
    public let writing: String
    public let sample: String

    init(_ id: String, _ stage: Int, _ title: String, _ example: String, _ words: String,
         _ why: String, _ pitfall: String, _ tasks: [ExpressionTask], _ writing: String, _ sample: String) {
        self.id = id; self.stage = stage; self.title = title; self.example = example
        self.words = words; self.why = why; self.pitfall = pitfall; self.tasks = tasks
        self.writing = writing; self.sample = sample
    }

    public func feedback(_ input: String) -> String {
        let text = input.lowercased().split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        let parts = text.split(whereSeparator: { !$0.isLetter })
        if parts.first == "i", let state = parts.dropFirst().first(where: { ["busy", "happy", "tired", "free", "ready"].contains($0) }),
           parts.dropFirst().first == state || parts.dropFirst().first == "do" {
            return "\(state) 说明状态，不是动作。I 和 \(state) 之间需要 am，不用 do。"
        }
        if ["i is ", "i are ", "you is ", "she are ", "he are ", "they is ", "we is "].contains(where: text.hasPrefix) {
            return "先看主语：I 配 am，he / she / it 配 is，you / we / they 配 are。"
        }
        if text.hasPrefix("did ") && text.contains(" sent") { return "Did 已经表示过去，后面用原形 send。" }
        return "这和本题的参考写法不同。" + pitfall
    }
}

/// Practice only. A completed lesson is not an assessment or a mastery event.
public struct ExpressionProgress: Codable {
    public enum Step: String, Codable { case teach, practice, write, compare, summary }
    public var step: Step = .teach
    public var task = 0
    public var draft = ""
    // Optional so journals saved before per-question drafts remain readable.
    public private(set) var deferredDrafts: [Int: String]?
    public var writing = ""
    public var submitted = false
    public var missed = Set<Int>()
    public var completed: Date?
    public var due: Date?
    public var reviewCount = 0
    public var reviewing = false
    public var assisted = false
    public var solved = Set<Int>()
    public init() {}

    public mutating func begin(_ lesson: ExpressionLesson, review: Bool = false) {
        step = review ? .practice : .teach
        reviewing = review
        deferredDrafts = nil
        task = review ? (missed.min() ?? reviewCount % lesson.tasks.count) : 0
        solved = []; submitted = false; assisted = false; draft = ""
    }

    public mutating func submit(_ lesson: ExpressionLesson) {
        guard step == .practice, !submitted, !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        submitted = true
        if !lesson.tasks[task].matches(draft) { missed.insert(task); assisted = true }
    }

    public mutating func retry() { submitted = false; draft = "" }

    public mutating func changeQuestion(_ lesson: ExpressionLesson) {
        guard step == .practice, !reviewing, !submitted || solved.contains(task) else { return }
        let choices = lesson.tasks.indices.filter { !solved.contains($0) && $0 != task }
        guard let next = choices.first(where: { $0 > task }) ?? choices.first else { return }
        if !solved.contains(task), !draft.isEmpty {
            if deferredDrafts == nil { deferredDrafts = [:] }
            deferredDrafts?[task] = draft
        }
        task = next
        submitted = false
        draft = deferredDrafts?.removeValue(forKey: next) ?? ""
    }

    public mutating func advance(_ lesson: ExpressionLesson, now: Date = Date()) {
        switch step {
        case .teach: step = .practice
        case .practice:
            guard submitted, lesson.tasks[task].matches(draft) else { return }
            solved.insert(task)
            if reviewing {
                if assisted {
                    reviewCount = 0
                    schedule(now)
                } else if due.map({ $0 <= now }) ?? true {
                    missed.remove(task)
                    reviewCount = min(reviewCount + 1, 3)
                    schedule(now)
                }
                step = .summary
            } else if solved.count == lesson.tasks.count {
                step = .write
            } else {
                changeQuestion(lesson)
                return
            }
        case .write:
            guard draft.range(of: "[A-Za-z]", options: .regularExpression) != nil else { return }
            step = .compare
            return
        case .compare:
            writing = draft
            completed = completed ?? now
            if assisted { reviewCount = 0 }
            if due == nil || assisted { schedule(now) }
            step = .summary
        case .summary: return
        }
        retry()
    }

    private mutating func schedule(_ now: Date) {
        let days = assisted || !missed.isEmpty ? 1 : [3, 7, 14, 30][min(reviewCount, 3)]
        due = Calendar.current.date(byAdding: .day, value: days, to: Calendar.current.startOfDay(for: now))
    }
}

public struct ExpressionJournal: Codable {
    public var records: [String: ExpressionProgress] = [:]
    public var lastID: String?
    public init() {}

    public var next: ExpressionLesson? {
        let lessons = ExpressionLesson.firstStage
        if let id = lastID, let current = records[id], current.step != .summary,
           let lesson = lessons.first(where: { $0.id == id }) { return lesson }
        return lessons.first { lesson in
            guard let record = records[lesson.id] else { return false }
            return record.step != .summary
        } ?? lessons.first { records[$0.id]?.completed == nil }
    }

    public func valid() -> Bool {
        ExpressionLesson.firstStage.allSatisfy { lesson in
            guard let record = records[lesson.id] else { return true }
            return lesson.tasks.indices.contains(record.task) && (0...3).contains(record.reviewCount) &&
                record.missed.isSubset(of: lesson.tasks.indices) && record.solved.isSubset(of: lesson.tasks.indices)
        }
    }
}

/// G01–03 and the 300-word list remain available for lookup, never prerequisites.
public struct ExpressionStage {
    public let title: String
    public let gates: [String]
    public let selected: [String]
    init(_ title: String, _ gates: [String], _ selected: [String] = []) {
        self.title = title; self.gates = gates; self.selected = selected
    }
    public static let continuation: [Self] = [
        .init("表达动作和需求", ["G07", "G09", "G13"]),
        .init("描述人和事物", ["G11"], ["G11.plural", "G11.countability", "G11.possessive", "G11.case", "G11.possessive-reflexive-pronouns", "G11.articles"]),
        .init("否定、提问和回答", ["G10"]),
        .init("说清时间和地点", ["G12"], ["G12.time-prepositions", "G12.place-prepositions", "G12.dates-timezones", "G12.frequency"]),
        .init("过去、现在和将来", ["G14", "G15", "G16", "G17", "G18", "G19", "G20"]),
        .init("表达能力、意愿与建议", ["G21"]),
        .init("比较、数量与程度", ["G11", "G12"], ["G12.comparative", "G12.superlative", "G11.quantifiers", "G12.manner"]),
        .init("连接多个意思", ["G24"], ["G24.compound", "G24.object-clause", "G24.adverbial-clause"]),
        .init("表达复杂意思", ["G22", "G23", "G24", "G25"]),
        .init("自然地表达", ["G26", "G27"]),
        .init("独立翻译、造句和写作", ["G28"]),
        .init("读懂消息和文档", ["G29"]),
        .init("听懂并回答", ["G30", "G31"]),
        .init("日常与工作交流", ["G32"])
    ]

    public static func routes(requiredIDs: [String: [String]]) -> [[String]] {
        var seen = Set<String>()
        return continuation.map { stage in
            let available = stage.gates.flatMap { requiredIDs[$0] ?? [] }
            let ordered = stage.selected.isEmpty ? available : stage.selected.map { "foundation." + $0 }.filter(available.contains)
            return ordered.filter { seen.insert($0).inserted }
        }
    }
}
