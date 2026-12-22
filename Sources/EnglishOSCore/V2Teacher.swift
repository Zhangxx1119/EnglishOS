import Foundation

public struct V2TeacherReply: Equatable, Sendable {
    public var text: String
    /// offline | local | online
    public var source: String
    public var usedModel: Bool
    public var note: String?
}

public struct V2TeacherRequest: Equatable, Sendable {
    public var question: String
    public var stepKey: String?
    public var questionID: String?
    /// 学习者自己的作答文本，属于个人学习材料。
    public var learnerText: String?

    public init(question: String, stepKey: String? = nil, questionID: String? = nil, learnerText: String? = nil) {
        self.question = question; self.stepKey = stepKey; self.questionID = questionID; self.learnerText = learnerText
    }
}

/// 2.0 教师：离线讲解始终可用；模型讲解受独立开关控制，任何失败都回退离线内容。
/// 讲解不写成绩、不写掌握度，也不直接给出答案内容。
public final class V2Teacher {
    public static let aiSwitchKey = "v2_teacher_ai_enabled"
    public static let sendLearnerTextKey = "v2_teacher_send_learner_text"

    public let userDB: UserDatabase
    public let curriculum: V2Curriculum
    public let catalog: ContentCatalog
    public let graph: V2SkillGraph?
    public let coordinator: AICoordinator

    public init(userDB: UserDatabase, curriculum: V2Curriculum, catalog: ContentCatalog, graph: V2SkillGraph?, coordinator: AICoordinator) {
        self.userDB = userDB
        self.curriculum = curriculum
        self.catalog = catalog
        self.graph = graph
        self.coordinator = coordinator
    }

    /// AI 讲解独立开关，默认关闭。关闭时只使用本地教学资源。
    public var aiEnabled: Bool { userDB.boolPreference(V2Teacher.aiSwitchKey, default: false) }

    public func setAIEnabled(_ enabled: Bool) {
        userDB.setPreference(V2Teacher.aiSwitchKey, enabled ? "1" : "0")
    }

    /// 是否允许把学习者作答文本发给模型。需要独立授权，默认关闭。
    public var sendsLearnerText: Bool { userDB.boolPreference(V2Teacher.sendLearnerTextKey, default: false) }

    public func setSendsLearnerText(_ enabled: Bool) {
        userDB.setPreference(V2Teacher.sendLearnerTextKey, enabled ? "1" : "0")
    }

    // MARK: - 离线讲解

    /// 只使用任务说明、教学提示与知识地图目标，不含原文、译文、板书、提示或范句。
    /// 这些内容必须经由题目内的帮助入口查看，查看前会落库并记为辅助完成。
    public func offlineExplanation(stepKey: String?, questionID: String?) -> V2TeacherReply {
        var lines: [String] = []
        let step = stepKey.flatMap { curriculum.step($0) }
        let question = questionID.flatMap { catalog.question(id: $0) } ?? step.flatMap { catalog.question(id: $0.questionID) }
        if let step {
            lines.append("本步目标：\(step.prompt)")
            if let ability = step.evidenceAbilityValue { lines.append("训练能力：\(ability.masteryLabel)") }
            if !step.teacherNote.isEmpty { lines.append("讲解要点：\(step.teacherNote)") }
            if let graph, let topic = step.topicsInModule.first, let submodule = graph.submodule(ofTopic: topic) {
                lines.append("所属模块：\(submodule.name)——\(submodule.objective)")
            }
        }
        if let question {
            let task = question.payload.promptZh ?? question.payload.taskZh ?? question.stem
            if !task.isEmpty { lines.append("任务：\(task)") }
        }
        if lines.isEmpty { lines.append("这一步暂时没有可用的离线讲解。") }
        lines.append("原文、译文、板书与范句请在题目内用帮助按钮查看，查看后会记为辅助完成。")
        return V2TeacherReply(text: lines.joined(separator: "\n"), source: "offline", usedModel: false, note: nil)
    }

    // MARK: - 讲解入口

    public func explain(_ request: V2TeacherRequest) async -> V2TeacherReply {
        let offline = offlineExplanation(stepKey: request.stepKey, questionID: request.questionID)
        guard aiEnabled else { return offline }
        let caps = coordinator.capabilities()
        guard caps.chatReady, caps.chatSource != "builtin" else {
            return V2TeacherReply(text: offline.text, source: "offline", usedModel: false, note: "模型不可用，已使用本地教学资源。")
        }
        let maySendText = sendsLearnerText && userDB.permission("ai.text")?.value == "1"
        var payload: [String: Any] = ["question": maySendText ? request.question : "请讲解这一步的练习目标和思路。"]
        if let stepKey = request.stepKey, let step = curriculum.step(stepKey) {
            payload["goal"] = step.prompt
            payload["teacherNote"] = step.teacherNote
        }
        if let questionID = request.questionID ?? request.stepKey.flatMap({ curriculum.step($0)?.questionID }),
           let question = catalog.question(id: questionID) {
            payload["task"] = question.payload.promptZh ?? question.payload.taskZh ?? question.stem
        }
        var note: String?
        if let learnerText = request.learnerText, !learnerText.isEmpty {
            if sendsLearnerText, userDB.permission("ai.text")?.value == "1" {
                payload["learnerText"] = learnerText
            } else {
                note = "未授权发送个人学习材料，本次只讲解题目本身。"
            }
        }
        guard let data = try? JSONSerialization.data(withJSONObject: payload, options: [.sortedKeys]),
              let body = String(data: data, encoding: .utf8) else { return offline }
        do {
            let raw = try await coordinator.chat(system: V2Teacher.systemPrompt, user: body, maxOutputTokens: 400, task: "v2_teacher")
            let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty, text.count <= 800 else {
                return V2TeacherReply(text: offline.text, source: "offline", usedModel: false, note: "模型回复无效，已使用本地教学资源。")
            }
            if revealsAnswer(text, stepKey: request.stepKey, questionID: request.questionID) {
                return V2TeacherReply(text: offline.text, source: "offline", usedModel: false, note: "模型回复包含答案内容，已改用本地教学资源。")
            }
            return V2TeacherReply(text: text, source: caps.chatSource, usedModel: true, note: note)
        } catch {
            return V2TeacherReply(text: offline.text, source: "offline", usedModel: false, note: "模型不可用，已使用本地教学资源。")
        }
    }

    /// 模型回复若包含原文、译文或范句，一律丢弃，避免绕过帮助记录。
    private func revealsAnswer(_ text: String, stepKey: String?, questionID: String?) -> Bool {
        let step = stepKey.flatMap { curriculum.step($0) }
        let question = questionID.flatMap { catalog.question(id: $0) } ?? step.flatMap { catalog.question(id: $0.questionID) }
        var secrets: [String] = []
        if let question {
            if let value = question.payload.modelAnswer { secrets.append(value) }
            if let value = question.payload.audioText { secrets.append(value) }
            if let value = question.payload.audioZh { secrets.append(value) }
            for item in question.payload.board ?? [] { secrets.append(item.en) }
        }
        if let step {
            if let value = step.audioText { secrets.append(value) }
            if let value = step.audioZh { secrets.append(value) }
        }
        let haystack = WordNormalizer.normalize(text)
        return secrets.contains { secret in
            let needle = WordNormalizer.normalize(secret)
            return needle.count >= 8 && haystack.contains(needle)
        }
    }

    static let systemPrompt = """
    你是 EnglishOS 的英语老师，面向中文母语的学习者。只根据给定信息回答，用中文讲解。
    不要给出题目答案、原文、译文或范句，不要输出任何分数或能力评价，不要编造学习者没提供的内容。
    回答不超过 200 字。
    """
}
