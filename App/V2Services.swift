import Foundation
import EnglishOSCore

/// 2.0 运行期服务。全部由已安装课包、2.0 预览清单与知识地图构建。
/// 评分仍由 LearningService 完成，这里不产生第二套成绩。
final class V2Services {
    let curriculum: V2Curriculum
    let graph: V2SkillGraph?
    let planner: V2Planner
    let session: V2Session
    let scenes: V2Scenes
    let teacher: V2Teacher
    let progress: V2Progress
    let contentStatus: V2ContentStatus
    let warnings: [String]

    init(curriculum: V2Curriculum, graph: V2SkillGraph?, engine: EnglishOSEngine, catalog: ContentCatalog, warnings: [String]) {
        self.curriculum = curriculum
        self.graph = graph
        self.contentStatus = curriculum.contentStatus(catalog: catalog, graph: graph)
        self.warnings = warnings
        let planner = V2Planner(userDB: engine.userDB, learning: engine.learning, curriculum: curriculum)
        self.planner = planner
        self.session = V2Session(userDB: engine.userDB, learning: engine.learning, planner: planner, curriculum: curriculum)
        self.scenes = V2Scenes(userDB: engine.userDB, curriculum: curriculum)
        self.teacher = V2Teacher(userDB: engine.userDB, curriculum: curriculum, catalog: catalog, graph: graph, coordinator: engine.ai)
        self.progress = V2Progress(userDB: engine.userDB)
    }

    func refreshedContent(engine: EnglishOSEngine) -> V2Services? {
        let catalog = engine.catalog
        guard !contentStatus.isCurrent(in: catalog) else { return nil }
        return V2Services(curriculum: curriculum, graph: graph, engine: engine, catalog: catalog, warnings: warnings)
    }
}

enum V2LoadError: Error, LocalizedError {
    case manifestMissing

    var errorDescription: String? {
        switch self {
        case .manifestMissing: return "应用包内缺少 2.0 预览清单 v2_preview_manifest.json"
        }
    }
}

enum V2Loader {
    static var bundledPackURL: URL? { Bundle.main.url(forResource: "V2Preview", withExtension: "eospack") }

    /// 载入 2.0 服务。installPack 为假时只读清单与知识地图，不改动课包注册表。
    static func load(engine: EnglishOSEngine, installPack: Bool) throws -> V2Services {
        let before = Set(engine.packs.startupWarnings)
        if installPack, let packURL = bundledPackURL {
            engine.packs.activateBundledIfNeeded(from: packURL)
        }
        let warnings = engine.packs.startupWarnings.filter { !before.contains($0) }
        guard let manifestURL = Bundle.main.url(forResource: "v2_preview_manifest", withExtension: "json") else {
            throw V2LoadError.manifestMissing
        }
        let curriculum = try V2Curriculum(manifestURL: manifestURL)
        var graph: V2SkillGraph?
        if let mapURL = Bundle.main.url(forResource: "knowledge_map_v2", withExtension: "json") {
            graph = try? LearningMapRepository(manifestURL: mapURL).graph()
        }
        let services = V2Services(curriculum: curriculum, graph: graph, engine: engine, catalog: engine.catalog, warnings: warnings)
        if installPack { try services.session.repairSubmittedProjections() }
        return services
    }
}
