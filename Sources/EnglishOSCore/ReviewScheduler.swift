import Foundation

public struct TargetKey: Hashable, Sendable {
    public var targetKind: String
    public var targetId: String
    public var ability: String
    public var difficulty: String
}

public struct EvidencePoint: Equatable, Sendable {
    public var classification: Classification
    public var day: String
    public var scenario: String
    public var attemptId: String

    public init(classification: Classification, day: String, scenario: String, attemptId: String = "") {
        self.classification = classification
        self.day = day
        self.scenario = scenario
        self.attemptId = attemptId
    }
}

public struct ReviewComputation: Equatable, Sendable {
    public var level: MasteryLevel
    public var intervalDays: Int
    public var independentCount: Int
    public var assistedCount: Int
    public var retryCount: Int
    public var notEvaluatedCount: Int
    public var independentDays: [String]
    public var independentScenarios: [String]
    public var lastEffectiveDay: String?
    public var lastAdvancedDay: String?
    public var dueDay: String?
    public var reason: String
    public var lastScenario: String?
}

/// 复习与掌握度调度规则（PRD 第 19 章）：
/// - 首次独立通过 → 3 天后复查
/// - 不同学习日且不同场景独立通过 → 标记可独立使用，7 天后复查
/// - 继续独立通过 → 14 天、30 天，之后按 30 天抽查
/// - 辅助完成 / 待复练 → 缩短间隔，下一学习日优先
/// - 未评估（自评、设备异常、跳过、争议）不推进间隔、不记错
/// - 同目标同能力同难度每天最多推进一个间隔
public enum ReviewScheduler {
    public static func targetKey(for kp: KnowledgePointInfo) -> TargetKey {
        if kp.kind == "word", let wordId = kp.targetId {
            return TargetKey(targetKind: "word", targetId: wordId, ability: kp.ability.rawValue, difficulty: kp.difficulty)
        }
        return TargetKey(targetKind: kp.kind == "grammar" ? "grammar" : "intent", targetId: kp.id, ability: kp.ability.rawValue, difficulty: kp.difficulty)
    }

    public static func compute(evidence: [EvidencePoint]) -> ReviewComputation {
        let sorted = evidence.sorted { $0.day < $1.day }
        var level: MasteryLevel = .unseen
        var interval = 0
        var independentCount = 0
        var assistedCount = 0
        var retryCount = 0
        var notEvaluatedCount = 0
        var days: [String] = []
        var scenarios: [String] = []
        var lastEffectiveDay: String?
        var lastAdvancedDay: String?
        var lastScenario: String?
        var reason = ""

        for item in sorted {
            notEvaluatedCount += item.classification == .notEvaluated ? 1 : 0
            if item.classification == .notEvaluated {
                continue
            }
            lastEffectiveDay = item.day
            lastScenario = item.scenario
            switch item.classification {
            case .independent:
                independentCount += 1
                let distinctDays = Set(days + [item.day])
                let distinctScenarios = Set(scenarios + [item.scenario])
                if interval == 0 {
                    interval = 3
                    lastAdvancedDay = item.day
                    level = .initialIndependent
                } else if lastAdvancedDay == item.day {
                    // 同一学习日最多推进一次复习间隔
                } else if interval == 3 {
                    if distinctDays.count >= 2 && distinctScenarios.count >= 2 {
                        interval = 7
                        lastAdvancedDay = item.day
                        level = .independent
                    } else {
                        level = .initialIndependent
                    }
                } else if interval == 7 {
                    interval = 14
                    lastAdvancedDay = item.day
                    level = .independent
                } else if interval >= 14 {
                    interval = 30
                    lastAdvancedDay = item.day
                    level = .independent
                }
                if !days.contains(item.day) { days.append(item.day) }
                if !scenarios.contains(item.scenario) { scenarios.append(item.scenario) }
            case .assisted:
                assistedCount += 1
                level = .needsHelp
                interval = 0
            case .retry:
                retryCount += 1
                level = .needsRetrain
                interval = 0
            case .notEvaluated:
                break
            }
        }

        var dueDay: String? = nil
        switch level {
        case .unseen:
            dueDay = nil
            reason = ""
        case .needsRetrain:
            dueDay = DayClock.addDays(1, to: lastEffectiveDay ?? DayClock.dayKey())
            reason = "上次还没完全答对，下一学习日换一条新材料再练"
        case .needsHelp:
            dueDay = DayClock.addDays(1, to: lastEffectiveDay ?? DayClock.dayKey())
            reason = "上次需要提示，下一学习日换新材料再试一次"
        case .initialIndependent:
            dueDay = DayClock.addDays(interval > 0 ? interval : 3, to: lastEffectiveDay ?? DayClock.dayKey())
            reason = "首次独立完成，\(interval > 0 ? interval : 3) 天后换一句新材料复查"
        case .independent:
            dueDay = DayClock.addDays(interval > 0 ? interval : 7, to: lastEffectiveDay ?? DayClock.dayKey())
            reason = "已在不同日期和场景独立完成，\(interval > 0 ? interval : 7) 天后复查"
        case .practiced:
            dueDay = DayClock.addDays(1, to: lastEffectiveDay ?? DayClock.dayKey())
            reason = "下一学习日再练"
        }

        return ReviewComputation(
            level: level, intervalDays: interval,
            independentCount: independentCount, assistedCount: assistedCount, retryCount: retryCount, notEvaluatedCount: notEvaluatedCount,
            independentDays: days, independentScenarios: scenarios,
            lastEffectiveDay: lastEffectiveDay, lastAdvancedDay: lastAdvancedDay,
            dueDay: dueDay, reason: reason, lastScenario: lastScenario
        )
    }

    public static func isDue(_ task: ReviewTaskRow, on day: String) -> Bool {
        task.state == .active && task.dueDay <= day
    }
}

public struct ReviewTaskRow: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var targetKind: String
    public var targetId: String
    public var ability: String
    public var difficulty: String
    public var dueDay: String
    public var intervalDays: Int
    public var state: ReviewState
    public var origin: ReviewOrigin
    public var reason: String
    public var knowledgePointId: String?
    public var lessonId: String?
    public var questionHint: String?
    public var sourceAttemptId: String?
}

public struct MasteryRow: Equatable, Sendable {
    public var targetKind: String
    public var targetId: String
    public var ability: String
    public var difficulty: String
    public var level: MasteryLevel
    public var intervalDays: Int
    public var independentCount: Int
    public var assistedCount: Int
    public var retryCount: Int
    public var notEvaluatedCount: Int
    public var lastEffectiveDay: String?
    public var dueDay: String?
    public var reason: String
    public var lastScenario: String?
}
