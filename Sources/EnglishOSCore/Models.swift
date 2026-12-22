import Foundation

public enum Ability: String, Codable, CaseIterable, Sendable {
    case listening, speaking, reading, writing, pronunciation, spelling

    public var reportLabel: String {
        switch self {
        case .listening: return "听懂请求"
        case .speaking: return "口头回应"
        case .reading: return "读懂消息"
        case .writing: return "独立写作"
        case .pronunciation: return "发音"
        case .spelling: return "拼写"
        }
    }

    public var masteryLabel: String {
        switch self {
        case .listening: return "听辨"
        case .speaking: return "口头使用"
        case .reading: return "认读"
        case .writing: return "书面使用"
        case .pronunciation: return "发音"
        case .spelling: return "拼写"
        }
    }

    public var symbolName: String {
        switch self {
        case .listening: return "headphones"
        case .speaking: return "mic"
        case .reading: return "book"
        case .writing: return "pencil"
        case .pronunciation: return "waveform"
        case .spelling: return "character.cursor.ibeam"
        }
    }

    public static let reportSkills: [Ability] = [.listening, .speaking, .reading, .writing]
    public static let wordMasteryOrder: [Ability] = [.reading, .listening, .pronunciation, .spelling, .speaking, .writing]
}

public enum Classification: String, Codable, CaseIterable, Sendable {
    case independent
    case assisted
    case retry
    case notEvaluated = "not_evaluated"

    public var displayName: String {
        switch self {
        case .independent: return "独立完成"
        case .assisted: return "辅助完成"
        case .retry: return "待复练"
        case .notEvaluated: return "未评估"
        }
    }

    public var columnTitle: String {
        switch self {
        case .independent: return "独立完成"
        case .assisted: return "辅助完成"
        case .retry: return "待复练"
        case .notEvaluated: return "未评估"
        }
    }

    public var countsInDenominator: Bool { self != .notEvaluated }
}

public enum HelpKind: String, Codable, CaseIterable, Sendable {
    case replay
    case slow
    case subtitle
    case originalText = "original_text"
    case translation
    case hint
    case modelAnswer = "model_answer"
    case board
    case dictionary
    case priorAnswer = "prior_answer"

    public var displayName: String {
        switch self {
        case .replay: return "重播"
        case .slow: return "慢放"
        case .subtitle: return "目标字幕"
        case .originalText: return "查看原文"
        case .translation: return "查看译文"
        case .hint: return "提示"
        case .modelAnswer: return "查看范句"
        case .board: return "课堂板书"
        case .dictionary: return "查词"
        case .priorAnswer: return "已见过答案"
        }
    }
}

public enum SessionKind: String, Codable, Sendable {
    case practice
    case check
    case review
    case comprehensive
}

public enum RunMode: String, Codable, CaseIterable, Sendable {
    case basic
    case localAI = "local_ai"
    case onlineAI = "online_ai"

    public var displayName: String {
        switch self {
        case .basic: return "基础离线"
        case .localAI: return "本机 AI"
        case .onlineAI: return "联网 AI"
        }
    }

    public var caption: String {
        switch self {
        case .basic: return "内置教材与录音回放"
        case .localAI: return "本机模型与语音能力"
        case .onlineAI: return "经授权的在线服务"
        }
    }
}

public enum MasteryLevel: String, Codable, CaseIterable, Sendable {
    case unseen
    case practiced
    case needsHelp = "needs_help"
    case initialIndependent = "initial_independent"
    case independent
    case needsRetrain = "needs_retrain"

    public func label(for ability: Ability) -> String {
        switch self {
        case .unseen: return "未评估"
        case .practiced: return "已练习"
        case .needsHelp:
            switch ability {
            case .listening: return "需要慢放"
            case .speaking: return "仍需提示"
            default: return "需要帮助"
            }
        case .initialIndependent: return "初步独立"
        case .independent: return "可独立使用"
        case .needsRetrain: return "待复练"
        }
    }

    public var isPositive: Bool { self == .independent || self == .initialIndependent }
    public var isWarning: Bool { self == .needsHelp || self == .needsRetrain || self == .practiced }
}

public enum ReviewState: String, Codable, Sendable {
    case active
    case suspended
    case done
}

public enum ReviewOrigin: String, Codable, Sendable {
    case auto
    case manual
    case favorite
}

public enum QuestionKind: String, Codable, Sendable {
    case listeningChoice = "listening_choice"
    case speakingResponse = "speaking_response"
    case readingChoice = "reading_choice"
    case writingPrompt = "writing_prompt"
}

public struct AnswerKind: RawRepresentable, Equatable, Sendable {
    public var rawValue: String
    public init(rawValue: String) { self.rawValue = rawValue }
    public static let choice = AnswerKind(rawValue: "choice")
    public static let text = AnswerKind(rawValue: "text")
    public static let selfAssess = AnswerKind(rawValue: "self")
    public static let skipped = AnswerKind(rawValue: "skipped")
    public static let deviceFailure = AnswerKind(rawValue: "device_failure")
}

public struct AttemptReceipt: Equatable, Sendable {
    public var attemptId: String
    public var classification: Classification
    public var firstClassification: Classification
    public var effectiveClassification: Classification
    public var isFormal: Bool
    public var practiceOnlyReason: String?
    public var feedbackTitle: String
    public var feedbackBody: String
    public var tag: String?
    public var points: [InfoPointResult]
    public var modelAnswer: String?
    public var explanation: String?
    public var audioText: String?
    public var audioZh: String?
    public var pointSummary: String?
    public var alreadyExisted: Bool

    public init(attemptId: String, classification: Classification, firstClassification: Classification, effectiveClassification: Classification, isFormal: Bool, practiceOnlyReason: String?, feedbackTitle: String, feedbackBody: String, tag: String? = nil, points: [InfoPointResult], modelAnswer: String?, explanation: String?, audioText: String?, audioZh: String?, pointSummary: String?, alreadyExisted: Bool) {
        self.attemptId = attemptId
        self.classification = classification
        self.firstClassification = firstClassification
        self.effectiveClassification = effectiveClassification
        self.isFormal = isFormal
        self.practiceOnlyReason = practiceOnlyReason
        self.feedbackTitle = feedbackTitle
        self.feedbackBody = feedbackBody
        self.tag = tag
        self.points = points
        self.modelAnswer = modelAnswer
        self.explanation = explanation
        self.audioText = audioText
        self.audioZh = audioZh
        self.pointSummary = pointSummary
        self.alreadyExisted = alreadyExisted
    }
}

public struct InfoPointResult: Codable, Equatable, Sendable {
    public var id: String
    public var label: String
    public var status: String  // met | missing | violated
    public var evidence: String?
    public var hint: String?
    public var kind: String?

    public init(id: String, label: String, status: String, evidence: String? = nil, hint: String? = nil, kind: String? = nil) {
        self.id = id
        self.label = label
        self.status = status
        self.evidence = evidence
        self.hint = hint
        self.kind = kind
    }
}

public enum ClassificationHelper {
    public static func compute(points: [InfoPointResult], objectiveCorrect: Bool?, helpUsed: Bool, firstAttempt: Bool) -> Classification {
        if let objectiveCorrect {
            if !objectiveCorrect { return .retry }
            if helpUsed || !firstAttempt { return .assisted }
            return .independent
        }
        let violated = points.contains { $0.status == "violated" }
        let missingRequired = points.contains { $0.status == "missing" }
        if violated || missingRequired { return .retry }
        if helpUsed || !firstAttempt { return .assisted }
        return .independent
    }
}
