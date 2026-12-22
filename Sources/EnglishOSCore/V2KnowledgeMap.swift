import Foundation

/// 2.0 知识地图的只读结构。清单由 Tools/build_knowledge_map.py 从 Knowledge-Map.csv 编译，
/// 应用侧只做结构校验与查询，不在运行期改写。
public struct V2DemoRef: Codable, Equatable, Sendable {
    public var kind: String
    public var index: Int?
    public var label: String

    public init(kind: String, index: Int?, label: String) {
        self.kind = kind; self.index = index; self.label = label
    }

    public static let kinds: Set<String> = ["practice", "dictionary", "scene", "placement", "center", "teacher", "outline"]

    /// 示范练习编号范围：U02 九步 + 静默改写 + 五道补充练习。
    public static let practiceRange = 0...14
}

public struct V2Topic: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var level: String
    public var demo: V2DemoRef
}

public struct V2Submodule: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var level: String
    public var objective: String
    public var topics: [V2Topic]
}

public struct V2Module: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String
    public var kind: String
    public var submodules: [V2Submodule]

    public static let kinds: Set<String> = ["specialty", "scenario", "assessment", "teacher"]
}

public struct V2KnowledgeMapManifest: Codable, Equatable, Sendable {
    public var schema: String
    public var version: String
    public var levels: [String]
    public var modules: [V2Module]
}

public enum V2MapError: Error, LocalizedError {
    case unreadable(String)
    case invalid(String)

    public var errorDescription: String? {
        switch self {
        case .unreadable(let detail): return "知识地图无法读取：\(detail)"
        case .invalid(let detail): return "知识地图结构无效：\(detail)"
        }
    }
}

/// 校验通过后的不可变技能图。按 ID 精确查询，避免按行号或顺序推断结构。
public struct V2SkillGraph: Equatable, Sendable {
    public let manifest: V2KnowledgeMapManifest
    public let signature: String

    private let moduleByID: [String: V2Module]
    private let submoduleByID: [String: V2Submodule]
    private let topicByID: [String: V2Topic]
    private let submoduleOfTopic: [String: String]
    private let moduleOfSubmodule: [String: String]

    init(manifest: V2KnowledgeMapManifest, signature: String) throws {
        try V2SkillGraph.validate(manifest)
        self.manifest = manifest
        self.signature = signature
        var modules: [String: V2Module] = [:]
        var submodules: [String: V2Submodule] = [:]
        var topics: [String: V2Topic] = [:]
        var topicParent: [String: String] = [:]
        var submoduleParent: [String: String] = [:]
        for module in manifest.modules {
            modules[module.id] = module
            for submodule in module.submodules {
                submodules[submodule.id] = submodule
                submoduleParent[submodule.id] = module.id
                for topic in submodule.topics {
                    topics[topic.id] = topic
                    topicParent[topic.id] = submodule.id
                }
            }
        }
        self.moduleByID = modules
        self.submoduleByID = submodules
        self.topicByID = topics
        self.submoduleOfTopic = topicParent
        self.moduleOfSubmodule = submoduleParent
    }

    public var modules: [V2Module] { manifest.modules }
    public var moduleCount: Int { manifest.modules.count }
    public var submoduleCount: Int { submoduleByID.count }
    public var topicCount: Int { topicByID.count }
    public var levels: [String] { manifest.levels }

    public func module(id: String) -> V2Module? { moduleByID[id] }
    public func submodule(id: String) -> V2Submodule? { submoduleByID[id] }
    public func topic(id: String) -> V2Topic? { topicByID[id] }
    public func submodule(ofTopic topicID: String) -> V2Submodule? { submoduleOfTopic[topicID].flatMap { submoduleByID[$0] } }
    public func module(ofSubmodule submoduleID: String) -> V2Module? { moduleOfSubmodule[submoduleID].flatMap { moduleByID[$0] } }
    public func module(ofTopic topicID: String) -> V2Module? {
        guard let submoduleID = submoduleOfTopic[topicID] else { return nil }
        return module(ofSubmodule: submoduleID)
    }

    public func modules(kind: String) -> [V2Module] { manifest.modules.filter { $0.kind == kind } }

    /// 八个专项：发音、词汇、语法、句子、听力、口语、阅读、写作。
    public var specialtyModules: [V2Module] { modules(kind: "specialty") }

    public func topics(level: String) -> [V2Topic] {
        manifest.modules.flatMap { $0.submodules.flatMap { $0.topics.filter { $0.level == level } } }
    }

    public func topics(inSubmodule submoduleID: String) -> [V2Topic] { submoduleByID[submoduleID]?.topics ?? [] }

    /// 中英文名称与观察目标检索。返回按模块、二级、三级顺序排列的稳定结果。
    public func search(_ query: String) -> [V2Topic] {
        let needle = WordNormalizer.normalize(query)
        guard !needle.isEmpty else { return [] }
        var hits: [V2Topic] = []
        for module in manifest.modules {
            for submodule in module.submodules {
                let parentHit = WordNormalizer.normalize(submodule.name).contains(needle)
                    || WordNormalizer.normalize(submodule.objective).contains(needle)
                    || WordNormalizer.normalize(module.name).contains(needle)
                for topic in submodule.topics where parentHit || WordNormalizer.normalize(topic.name).contains(needle) || topic.id.lowercased().contains(needle) {
                    hits.append(topic)
                }
            }
        }
        return hits
    }

    static func validate(_ manifest: V2KnowledgeMapManifest) throws {
        guard manifest.schema == "englishos.knowledge-map/2" else {
            throw V2MapError.invalid("未知的清单版本 \(manifest.schema)")
        }
        guard !manifest.levels.isEmpty else { throw V2MapError.invalid("缺少级别列表") }
        let levels = Set(manifest.levels)
        var moduleIDs = Set<String>()
        var submoduleIDs = Set<String>()
        var topicIDs = Set<String>()
        for module in manifest.modules {
            guard moduleIDs.insert(module.id).inserted else { throw V2MapError.invalid("一级模块重复：\(module.id)") }
            guard V2Module.kinds.contains(module.kind) else { throw V2MapError.invalid("模块类型非法：\(module.id)") }
            guard !module.name.isEmpty else { throw V2MapError.invalid("模块缺少名称：\(module.id)") }
            guard !module.submodules.isEmpty else { throw V2MapError.invalid("模块没有二级模块：\(module.id)") }
            for submodule in module.submodules {
                guard submoduleIDs.insert(submodule.id).inserted else { throw V2MapError.invalid("二级模块重复：\(submodule.id)") }
                guard submodule.id.hasPrefix(module.id + ".") else {
                    throw V2MapError.invalid("二级模块 \(submodule.id) 不属于 \(module.id)")
                }
                guard levels.contains(submodule.level) else { throw V2MapError.invalid("起始段非法：\(submodule.id)") }
                guard !submodule.objective.isEmpty else { throw V2MapError.invalid("二级模块缺少观察目标：\(submodule.id)") }
                guard !submodule.topics.isEmpty else { throw V2MapError.invalid("二级模块没有三级知识点：\(submodule.id)") }
                for topic in submodule.topics {
                    guard topicIDs.insert(topic.id).inserted else { throw V2MapError.invalid("三级知识点重复：\(topic.id)") }
                    guard topic.id.hasPrefix(submodule.id + ".") else {
                        throw V2MapError.invalid("三级知识点 \(topic.id) 不属于 \(submodule.id)")
                    }
                    guard levels.contains(topic.level) else { throw V2MapError.invalid("起始段非法：\(topic.id)") }
                    guard !topic.name.isEmpty else { throw V2MapError.invalid("三级知识点缺少名称：\(topic.id)") }
                    guard V2DemoRef.kinds.contains(topic.demo.kind) else {
                        throw V2MapError.invalid("示范入口类型非法：\(topic.id)")
                    }
                    if topic.demo.kind == "practice" {
                        guard let index = topic.demo.index, V2DemoRef.practiceRange.contains(index) else {
                            throw V2MapError.invalid("示范练习编号超出范围：\(topic.id)")
                        }
                    }
                }
            }
        }
        guard !moduleIDs.isEmpty else { throw V2MapError.invalid("清单没有模块") }
    }
}

/// 清单读取与按内容摘要缓存。同一份清单只解析一次；文件变化后摘要不同，自动重新校验。
public final class LearningMapRepository {
    public let manifestURL: URL
    private let lock = NSLock()
    private var cached: V2SkillGraph?

    public init(manifestURL: URL) {
        self.manifestURL = manifestURL
    }

    public func graph() throws -> V2SkillGraph {
        lock.lock()
        defer { lock.unlock() }
        if let cached { return cached }
        guard let data = try? Data(contentsOf: manifestURL) else {
            throw V2MapError.unreadable(manifestURL.lastPathComponent)
        }
        guard let manifest = JSONCoding.decode(V2KnowledgeMapManifest.self, from: data) else {
            throw V2MapError.unreadable("清单不是可解析的 JSON")
        }
        let graph = try V2SkillGraph(manifest: manifest, signature: Hashing.sha256Hex(data))
        cached = graph
        return graph
    }

    /// 丢弃缓存，用于内容代切换后重新读取。
    public func invalidate() {
        lock.lock()
        cached = nil
        lock.unlock()
    }
}
