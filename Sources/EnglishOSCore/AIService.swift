import Foundation
import AVFoundation
import Security
import GRDB

// MARK: - Keychain

public enum KeychainStore {
    private static let service = "com.xuexin.EnglishOS"
    /// 在线服务 API 密钥在钥匙串中的账户名；测试可替换为独立账户避免触碰真实条目。
    public static var onlineAccount = "online_api_key"

    public static func set(_ value: String, account: String) -> Bool {
        let data = Data(value.utf8)
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
        SecItemDelete(query as CFDictionary)
        var attrs = query
        attrs[kSecValueData as String] = data
        attrs[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        return SecItemAdd(attrs as CFDictionary, nil) == errSecSuccess
    }

    public static func get(account: String) -> String? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account, kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    public static func delete(account: String) {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: account]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Network broker

public enum NetworkGateError: Error, LocalizedError, Equatable {
    case onlyLocalBlocked
    case modeBlocked
    case loopbackNotEnabled
    case permissionDenied(String)
    case budgetExhausted(String)
    case notEstimable
    case notConfigured(String)
    case invalidURL
    case redirectBlocked
    case timeoutPendingVerification

    public var errorDescription: String? {
        switch self {
        case .onlyLocalBlocked: return "「仅本机」已开启，已阻止外部请求。"
        case .modeBlocked: return "当前运行模式不允许此请求。"
        case .loopbackNotEnabled: return "未启用本机回环适配器。"
        case .permissionDenied(let what): return "尚未授权：\(what)。"
        case .budgetExhausted(let msg): return "已暂停付费请求：\(msg)"
        case .notEstimable: return "无法估算本次费用，未调用付费服务。"
        case .notConfigured(let msg): return "服务未配置：\(msg)"
        case .invalidURL: return "服务地址不合法。"
        case .redirectBlocked: return "服务发生重定向，需重新核对目的地后重试。"
        case .timeoutPendingVerification: return "请求超时，服务可能已经计费，已标记为待核实，不会自动重发。"
        }
    }
}

public struct BudgetStatus: Equatable, Sendable {
    public var dailyLimit: Double
    public var monthlyLimit: Double
    public var spentToday: Double
    public var spentMonth: Double
    public var reservedToday: Double
    public var reservedMonth: Double
    public var remaining: Double
    public var ratio: Double
    public var warning80: Bool
    public var requestCountToday: Int
}

public final class NetworkBroker {
    public let userDB: UserDatabase

    public init(userDB: UserDatabase) {
        self.userDB = userDB
    }

    // MARK: Gate

    public var onlyLocal: Bool { userDB.boolPreference("only_local", default: true) }
    public var mode: RunMode { RunMode(rawValue: userDB.preference("mode") ?? "basic") ?? .basic }
    public var ollamaEnabled: Bool { userDB.boolPreference("ollama_enabled", default: false) }

    public static func isLoopbackHost(_ host: String?) -> Bool {
        guard let host = host?.lowercased() else { return false }
        return host == "127.0.0.1" || host == "localhost" || host == "::1"
    }

    public static func urlHostIsLoopback(_ url: URL?) -> Bool {
        isLoopbackHost(url?.host)
    }

    /// 所有出站请求的统一门禁：模式 → 仅本机 → 授权代次 → 预算。
    public func authorizeLoopbackRequest(to url: URL) throws {
        guard NetworkBroker.urlHostIsLoopback(url) else { throw NetworkGateError.onlyLocalBlocked }
        guard mode == .localAI else { throw NetworkGateError.modeBlocked }
        guard ollamaEnabled else { throw NetworkGateError.loopbackNotEnabled }
    }

    public func authorizeOnlineRequest(to url: URL, estimatedCost: Double, now: Date = Date()) throws {
        guard url.scheme == "https" || NetworkBroker.urlHostIsLoopback(url) else { throw NetworkGateError.invalidURL }
        guard !onlyLocal else { throw NetworkGateError.onlyLocalBlocked }
        guard mode == .onlineAI else { throw NetworkGateError.modeBlocked }
        guard userDB.preference("online_base_url")?.isEmpty == false, userDB.preference("online_model")?.isEmpty == false else {
            throw NetworkGateError.notConfigured("在线服务地址或模型")
        }
        let textPerm = userDB.permission("ai.text")
        guard textPerm?.value == "1" else { throw NetworkGateError.permissionDenied("文本发送") }
        let inPrice = userDB.doublePreference("online_input_price_per_1k", default: 0)
        let outPrice = userDB.doublePreference("online_output_price_per_1k", default: 0)
        guard inPrice > 0, outPrice > 0 else { throw NetworkGateError.notEstimable }
        let status = budgetStatus(now: now)
        guard estimatedCost > 0 else { throw NetworkGateError.notEstimable }
        if status.dailyLimit <= 0 || status.monthlyLimit <= 0 { throw NetworkGateError.budgetExhausted("未设置日/月额度") }
        if status.spentToday + status.reservedToday + estimatedCost > status.dailyLimit + 0.000001 {
            throw NetworkGateError.budgetExhausted("今日额度不足，已切换到本机练习")
        }
        if status.spentMonth + status.reservedMonth + estimatedCost > status.monthlyLimit + 0.000001 {
            throw NetworkGateError.budgetExhausted("本月额度不足，已切换到本机练习")
        }
    }

    // MARK: Budget

    public func budgetStatus(now: Date = Date()) -> BudgetStatus {
        let day = DayClock.dayKey(for: now)
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: now)
        let month = String(format: "%04d-%02d", comps.year ?? 2026, comps.month ?? 1)
        let dailyLimit = userDB.doublePreference("budget_daily", default: 0)
        let monthlyLimit = userDB.doublePreference("budget_monthly", default: 0)
        var spentToday = 0.0, spentMonth = 0.0, reservedToday = 0.0, reservedMonth = 0.0
        var count = 0
        try? userDB.queue.read { db in
            let rows = try Row.fetchAll(db, sql: "SELECT local_day, local_month, estimated_cost, reserved_cost, status FROM usage_record WHERE status IN ('settled','pending_verification','reserved')")
            for row in rows {
                let d: String = row["local_day"] ?? ""
                let m: String = row["local_month"] ?? ""
                let est: Double = row["estimated_cost"] ?? 0
                let res: Double = row["reserved_cost"] ?? 0
                let st: String = row["status"] ?? ""
                if st == "reserved" {
                    if d == day { reservedToday += res }
                    if m == month { reservedMonth += res }
                } else {
                    if d == day { spentToday += est; count += 1 }
                    if m == month { spentMonth += est }
                }
            }
        }
        let remainingDaily = max(0, dailyLimit - spentToday - reservedToday)
        let remainingMonthly = max(0, monthlyLimit - spentMonth - reservedMonth)
        let remaining = min(remainingDaily, remainingMonthly)
        let ratio = dailyLimit > 0 ? (spentToday + reservedToday) / dailyLimit : 0
        return BudgetStatus(dailyLimit: dailyLimit, monthlyLimit: monthlyLimit, spentToday: spentToday, spentMonth: spentMonth, reservedToday: reservedToday, reservedMonth: reservedMonth, remaining: remaining, ratio: ratio, warning80: ratio >= 0.8, requestCountToday: count)
    }

    public func reserve(requestId: String, service: String, task: String, reservedCost: Double, generation: Int, now: Date = Date()) throws {
        let day = DayClock.dayKey(for: now)
        let comps = Calendar.current.dateComponents([.year, .month], from: now)
        let month = String(format: "%04d-%02d", comps.year ?? 2026, comps.month ?? 1)
        try userDB.queue.write { db in
            try db.execute(sql: "INSERT INTO usage_record(request_id, service, task, local_day, local_month, estimated_cost, reserved_cost, status, permission_generation, created_at) VALUES (?,?,?,?,?,0,?, 'reserved', ?, ?)", arguments: [requestId, service, task, day, month, reservedCost, generation, now.timeIntervalSince1970])
        }
    }

    public func settle(requestId: String, inputTokens: Int, outputTokens: Int, actualCost: Double, now: Date = Date()) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE usage_record SET input_units = ?, output_units = ?, estimated_cost = ?, status = 'settled', settled_at = ? WHERE request_id = ?", arguments: [inputTokens, outputTokens, actualCost, now.timeIntervalSince1970, requestId])
        }
    }

    public func releaseReservation(requestId: String) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE usage_record SET status = 'released', reserved_cost = 0 WHERE request_id = ? AND status = 'reserved'", arguments: [requestId])
        }
    }

    public func markPendingVerification(requestId: String) {
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE usage_record SET status = 'pending_verification' WHERE request_id = ? AND status = 'reserved'", arguments: [requestId])
        }
    }

    public func estimateCost(inputChars: Int, maxOutputTokens: Int) -> Double {
        let inPrice = userDB.doublePreference("online_input_price_per_1k", default: 0)
        let outPrice = userDB.doublePreference("online_output_price_per_1k", default: 0)
        let inputTokens = max(1, inputChars / 4)
        return Double(inputTokens) / 1000.0 * inPrice + Double(maxOutputTokens) / 1000.0 * outPrice
    }

    // MARK: Raw transport (single outbound path)

    public func perform(_ request: URLRequest, timeout: TimeInterval) async throws -> (Data, HTTPURLResponse) {
        var req = request
        req.timeoutInterval = timeout
        let config = URLSessionConfiguration.ephemeral
        config.httpCookieStorage = nil
        config.urlCache = nil
        let delegate = NoRedirectDelegate()
        let session = URLSession(configuration: config, delegate: delegate, delegateQueue: nil)
        defer { session.finishTasksAndInvalidate() }
        do {
            let (data, response) = try await session.data(for: req)
            guard let http = response as? HTTPURLResponse else { throw NetworkGateError.invalidURL }
            if (300..<400).contains(http.statusCode) { throw NetworkGateError.redirectBlocked }
            return (data, http)
        } catch let error as NetworkGateError {
            throw error
        } catch let error as URLError where error.code == .timedOut {
            throw NetworkGateError.timeoutPendingVerification
        }
    }
}

final class NoRedirectDelegate: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}

// MARK: - Capabilities

public struct AICapabilities: Equatable, Sendable {
    public var mode: RunMode
    public var onlyLocal: Bool
    public var ollamaEnabled: Bool
    public var localModelReady: Bool
    public var chatReady: Bool
    public var chatDetail: String
    public var chatSource: String   // builtin | local | online
    public var asrReady: Bool
    public var asrDetail: String
    public var ttsReady: Bool
    public var ttsDetail: String
    public var pronunciationEvalReady: Bool
    public var pronunciationDetail: String
    public var onlineConfigured: Bool
    public var onlineAuthorized: Bool
    public var hasOnlineKey: Bool
    public var lastProbeAt: Double?
    public var localModels: [String]
    public var selectedModel: String?
}

public struct LocalProbeResult: Codable, Equatable, Sendable {
    public var reachable: Bool
    public var models: [String]
    public var checkedAt: Double
    public var detail: String
}

public final class AICoordinator {
    public let userDB: UserDatabase
    public let broker: NetworkBroker

    public init(userDB: UserDatabase) {
        self.userDB = userDB
        self.broker = NetworkBroker(userDB: userDB)
    }

    public var ollamaEndpoint: String {
        userDB.preference("ollama_endpoint") ?? "http://127.0.0.1:11434"
    }

    public var onlineBaseURL: String { userDB.preference("online_base_url") ?? "" }
    public var onlineModel: String { userDB.preference("online_model") ?? "" }
    /// 只读取偏好表中的存在标志，避免能力检查/离线检查时触发钥匙串授权弹窗。
    public var onlineKeyPresent: Bool { userDB.boolPreference("online_key_present", default: false) }

    public func storedProbe() -> LocalProbeResult? {
        userDB.preference("ollama_last_probe").flatMap { JSONCoding.decode(LocalProbeResult.self, fromString: $0) }
    }

    public func ttsStatus() -> (ready: Bool, detail: String) {
        let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix("en") }
        if voices.isEmpty { return (false, "未安装英语系统声音") }
        return (true, "已安装 \(voices.count) 个英语系统声音，可用于动态朗读")
    }

    public func capabilities() -> AICapabilities {
        let mode = broker.mode
        let onlyLocal = broker.onlyLocal
        let tts = ttsStatus()
        let probe = storedProbe()
        let selected = userDB.preference("ollama_model") ?? ""
        let localReachable = probe?.reachable == true && !(probe?.models.isEmpty ?? true)

        var chatReady = false
        var chatDetail = ""
        var source = "builtin"
        switch mode {
        case .basic:
            chatReady = true
            chatDetail = "内置讲解、示范与规则批改"
            source = "builtin"
        case .localAI:
            if broker.ollamaEnabled && localReachable {
                chatReady = true
                chatDetail = "本机模型已就绪" + (selected.isEmpty ? "" : "（\(selected)）")
                source = "local"
            } else {
                chatReady = false
                chatDetail = broker.ollamaEnabled ? "未检测到本机模型服务，将使用内置课堂" : "未检测到受管本机模型，将使用内置课堂"
                source = "builtin"
            }
        case .onlineAI:
            if onlyLocal {
                chatReady = false
                chatDetail = "仅本机已开启，当前不可用"
                source = "builtin"
            } else if onlineBaseURL.isEmpty || onlineModel.isEmpty {
                chatReady = false
                chatDetail = "未配置在线服务"
                source = "builtin"
            } else if userDB.permission("ai.text")?.value != "1" {
                chatReady = false
                chatDetail = "未授权发送文本"
                source = "builtin"
            } else {
                chatReady = true
                chatDetail = "已授权在线服务（\(onlineModel)）"
                source = "online"
            }
        }
        return AICapabilities(
            mode: mode, onlyLocal: onlyLocal, ollamaEnabled: broker.ollamaEnabled,
            localModelReady: broker.ollamaEnabled && localReachable,
            chatReady: chatReady, chatDetail: chatDetail, chatSource: source,
            asrReady: false, asrDetail: "未安装本机语音识别组件，可用文字回答或自评",
            ttsReady: tts.ready, ttsDetail: tts.detail,
            pronunciationEvalReady: false, pronunciationDetail: "未安装",
            onlineConfigured: !onlineBaseURL.isEmpty && !onlineModel.isEmpty,
            onlineAuthorized: userDB.permission("ai.text")?.value == "1",
            hasOnlineKey: onlineKeyPresent,
            lastProbeAt: probe?.checkedAt, localModels: probe?.models ?? [], selectedModel: selected.isEmpty ? nil : selected
        )
    }

    // MARK: Probes

    /// 探测本机 Ollama 服务（仅回环地址，需用户显式启用适配器）。
    public func probeLocalModel() async -> LocalProbeResult {
        let now = Date().timeIntervalSince1970
        guard let url = URL(string: ollamaEndpoint.trimmingCharacters(in: .whitespaces) + "/api/tags"), NetworkBroker.urlHostIsLoopback(url) else {
            let r = LocalProbeResult(reachable: false, models: [], checkedAt: now, detail: "只允许连接本机 127.0.0.1 / localhost 地址")
            userDB.setPreference("ollama_last_probe", JSONCoding.encodeString(r))
            return r
        }
        guard broker.ollamaEnabled, broker.mode == .localAI else {
            let r = LocalProbeResult(reachable: false, models: [], checkedAt: now, detail: "未启用本机适配器或当前不是本机 AI 模式")
            userDB.setPreference("ollama_last_probe", JSONCoding.encodeString(r))
            return r
        }
        do {
            try broker.authorizeLoopbackRequest(to: url)
            var req = URLRequest(url: url)
            req.httpMethod = "GET"
            let (data, http) = try await broker.perform(req, timeout: 3)
            if http.statusCode == 200, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let models = obj["models"] as? [[String: Any]] {
                let names = models.compactMap { $0["name"] as? String }.sorted()
                let r = LocalProbeResult(reachable: true, models: names, checkedAt: now, detail: names.isEmpty ? "服务在线，但没有可用模型" : "已发现 \(names.count) 个本机模型")
                userDB.setPreference("ollama_last_probe", JSONCoding.encodeString(r))
                return r
            }
            let r = LocalProbeResult(reachable: false, models: [], checkedAt: now, detail: "本机服务返回异常状态")
            userDB.setPreference("ollama_last_probe", JSONCoding.encodeString(r))
            return r
        } catch {
            let r = LocalProbeResult(reachable: false, models: [], checkedAt: now, detail: "未检测到本机模型服务")
            userDB.setPreference("ollama_last_probe", JSONCoding.encodeString(r))
            return r
        }
    }

    // MARK: Chat transport

    public func chat(system: String, user: String, maxOutputTokens: Int = 300, task: String = "tutor") async throws -> String {
        switch broker.mode {
        case .basic:
            throw NetworkGateError.modeBlocked
        case .localAI:
            guard let url = URL(string: ollamaEndpoint.trimmingCharacters(in: .whitespaces) + "/api/chat") else { throw NetworkGateError.invalidURL }
            try broker.authorizeLoopbackRequest(to: url)
            let model = userDB.preference("ollama_model") ?? storedProbe()?.models.first ?? ""
            guard !model.isEmpty else { throw NetworkGateError.notConfigured("本机模型") }
            let body: [String: Any] = [
                "model": model, "stream": false, "format": "json",
                "messages": [["role": "system", "content": system], ["role": "user", "content": user]],
                "options": ["temperature": 0.3, "num_predict": maxOutputTokens]
            ]
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, http) = try await broker.perform(req, timeout: 45)
            guard http.statusCode == 200, let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let message = obj["message"] as? [String: Any], let content = message["content"] as? String else {
                throw NetworkGateError.invalidURL
            }
            return content
        case .onlineAI:
            guard let url = URL(string: onlineBaseURL.trimmingCharacters(in: .whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "/")) + "/chat/completions") else { throw NetworkGateError.invalidURL }
            let requestID = "req_\(Int(Date().timeIntervalSince1970 * 1000))_\(UUID().uuidString.prefix(6))"
            let estimated = broker.estimateCost(inputChars: system.count + user.count, maxOutputTokens: maxOutputTokens)
            try broker.authorizeOnlineRequest(to: url, estimatedCost: estimated)
            let generation = userDB.currentPermissionGeneration()
            try broker.reserve(requestId: requestID, service: "online_llm", task: task, reservedCost: estimated, generation: generation)
            guard let key = KeychainStore.get(account: KeychainStore.onlineAccount), !key.isEmpty else {
                broker.releaseReservation(requestId: requestID)
                throw NetworkGateError.notConfigured("API 密钥")
            }
            let body: [String: Any] = [
                "model": onlineModel, "temperature": 0.3, "max_tokens": maxOutputTokens,
                "messages": [["role": "system", "content": system], ["role": "user", "content": user]]
            ]
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            req.httpBody = try JSONSerialization.data(withJSONObject: body)
            do {
                let (data, http) = try await broker.perform(req, timeout: 25)
                // 撤权检查：许可代次变化后丢弃迟到结果
                if userDB.currentPermissionGeneration() != generation || userDB.permission("ai.text")?.value != "1" || broker.onlyLocal {
                    broker.releaseReservation(requestId: requestID)
                    throw NetworkGateError.permissionDenied("授权已撤回，迟到结果已丢弃")
                }
                guard http.statusCode == 200 else {
                    if (400..<500).contains(http.statusCode) { broker.releaseReservation(requestId: requestID) } else { broker.markPendingVerification(requestId: requestID) }
                    throw NetworkGateError.notConfigured("服务返回状态 \(http.statusCode)")
                }
                guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let choices = obj["choices"] as? [[String: Any]],
                      let message = choices.first?["message"] as? [String: Any],
                      let content = message["content"] as? String else {
                    broker.markPendingVerification(requestId: requestID)
                    throw NetworkGateError.invalidURL
                }
                let usage = obj["usage"] as? [String: Any]
                let inTokens = (usage?["prompt_tokens"] as? Int) ?? max(1, (system.count + user.count) / 4)
                let outTokens = (usage?["completion_tokens"] as? Int) ?? max(1, content.count / 4)
                let actual = Double(inTokens) / 1000.0 * userDB.doublePreference("online_input_price_per_1k", default: 0) + Double(outTokens) / 1000.0 * userDB.doublePreference("online_output_price_per_1k", default: 0)
                broker.settle(requestId: requestID, inputTokens: inTokens, outputTokens: outTokens, actualCost: actual)
                return content
            } catch let error as NetworkGateError {
                if error == .timeoutPendingVerification { broker.markPendingVerification(requestId: requestID) }
                throw error
            } catch {
                broker.markPendingVerification(requestId: requestID)
                throw NetworkGateError.timeoutPendingVerification
            }
        }
    }
}

// MARK: - Tutor response validation

public struct TutorSuggestion: Codable, Equatable, Sendable {
    public var action: String
    public var feedback: String
    public var example: String?
    public var evidence: String?
    public var needsConfirmation: Bool?
    public var knowledgePointId: String?

    public static let allowedActions: Set<String> = ["replay", "simplify", "ask", "model", "retry", "next", "wrap_up"]
}

public enum TutorResponseValidator {
    /// 校验模型返回的业务字段；失败或越权一律回退内置模板。
    public static func validate(_ raw: String) -> TutorSuggestion? {
        let cleaned = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let jsonString: String
        if let start = cleaned.firstIndex(of: "{"), let end = cleaned.lastIndex(of: "}"), start < end {
            jsonString = String(cleaned[start...end])
        } else {
            jsonString = cleaned
        }
        guard let suggestion = JSONCoding.decode(TutorSuggestion.self, fromString: jsonString) else { return nil }
        guard TutorSuggestion.allowedActions.contains(suggestion.action) else { return nil }
        let feedback = suggestion.feedback.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !feedback.isEmpty, feedback.count <= 240 else { return nil }
        return suggestion
    }
}

public struct TutorEnhancement: Equatable, Sendable {
    public var applied: Bool
    public var feedback: String
    public var note: String?
    public var source: String
}

public enum TutorEngine {
    public static let systemPrompt = """
    你是 EnglishOS 的英语老师，面向中文母语的程序开发者。只根据给定信息回应。
    只输出一个 JSON 对象，字段：action（只能是 replay/simplify/ask/model/retry/next/wrap_up 之一）、feedback（给用户的一到两句中文反馈，先肯定说清的部分，再指出一个最影响意思的问题；不超过 120 字）、example（可选，一句英文示范）、evidence（可选，引用用户原话中的依据）、needsConfirmation（可选布尔）、knowledgePointId（可选）。
    不要编造用户没说过的事实，不要修改课程、预算或权限，不要输出评分数字。
    """

    /// 结合规则结论与模型建议：规则与建议冲突时进入待确认，始终以规则为准。
    public static func enhance(outcome: EvaluationOutcome, question: QuestionInfo, answerText: String, lessonTitle: String, coordinator: AICoordinator) async -> TutorEnhancement {
        let caps = coordinator.capabilities()
        guard caps.chatReady, caps.chatSource != "builtin" else {
            return TutorEnhancement(applied: false, feedback: outcome.headline, note: nil, source: "builtin")
        }
        let ruleSuccess = outcome.classification == .independent || outcome.classification == .assisted
        let requiredLabels = (question.payload.points ?? []).filter { $0.trap != true && $0.required }.map { $0.label }
        let payloadInfo: [String: Any] = [
            "lesson": lessonTitle,
            "task": question.payload.promptZh ?? question.payload.taskZh ?? question.stem,
            "target": question.payload.modelAnswer ?? "",
            "requiredPoints": requiredLabels,
            "ruleResult": outcome.points.map { ["id": $0.id, "label": $0.label, "status": $0.status] },
            "ruleClassification": outcome.classification.rawValue,
            "ruleFeedback": outcome.headline,
            "answer": answerText
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: payloadInfo, options: [.sortedKeys]) else {
            return TutorEnhancement(applied: false, feedback: outcome.headline, note: nil, source: "builtin")
        }
        do {
            let raw = try await coordinator.chat(system: systemPrompt, user: "学习者刚刚作答，请给出下一步教学建议：\n" + (String(data: data, encoding: .utf8) ?? "{}"))
            guard let suggestion = TutorResponseValidator.validate(raw) else {
                return TutorEnhancement(applied: false, feedback: outcome.headline, note: "模型返回格式无效，已使用内置反馈。", source: "builtin")
            }
            let aiSaysSuccess = ["next", "wrap_up"].contains(suggestion.action)
            let aiSaysStruggle = ["simplify", "retry", "ask", "model", "replay"].contains(suggestion.action)
            if (ruleSuccess && aiSaysStruggle) || (!ruleSuccess && aiSaysSuccess) {
                return TutorEnhancement(applied: false, feedback: outcome.headline, note: "规则与模型建议不一致，已按规则显示并标记待确认。", source: "builtin")
            }
            let appendedExample = suggestion.example.map { " \($0)" } ?? ""
            return TutorEnhancement(applied: true, feedback: suggestion.feedback + appendedExample, note: suggestion.needsConfirmation == true ? "模型请求你确认一处歧义。" : nil, source: caps.chatSource)
        } catch {
            return TutorEnhancement(applied: false, feedback: outcome.headline, note: error.localizedDescription, source: "builtin")
        }
    }
}

public struct UsageRecordRow: Identifiable, Equatable, Sendable {
    public var id: Int64
    public var requestId: String
    public var service: String
    public var task: String
    public var day: String
    public var inputUnits: Int
    public var outputUnits: Int
    public var estimatedCost: Double
    public var status: String
    public var createdAt: Double
}

extension AICoordinator {
    public func usageRows(limit: Int = 20) -> [UsageRecordRow] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM usage_record ORDER BY id DESC LIMIT ?", arguments: [limit]).map { row in
                let id: Int64 = row["id"] ?? 0
                let input: Int = row["input_units"] ?? 0
                let output: Int = row["output_units"] ?? 0
                let estimated: Double = row["estimated_cost"] ?? 0
                let created: Double = row["created_at"] ?? 0
                let requestId: String = row["request_id"] ?? ""
                let service: String = row["service"] ?? ""
                let task: String = row["task"] ?? ""
                let day: String = row["local_day"] ?? ""
                let status: String = row["status"] ?? ""
                return UsageRecordRow(id: id, requestId: requestId, service: service, task: task, day: day, inputUnits: input, outputUnits: output, estimatedCost: estimated, status: status, createdAt: created)
            }
        }) ?? []
    }
}
