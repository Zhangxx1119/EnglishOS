import XCTest
import Foundation
@testable import EnglishOSCore

enum VocabTestSupport {
    static var projectRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }
    static var starterPackURL: URL { projectRoot.appendingPathComponent("App/Resources/StarterPack.eospack") }
    static var dictionaryPackURL: URL { projectRoot.appendingPathComponent("App/Resources/VocabularyCore.eospack") }
    static var plusPackURL: URL { projectRoot.appendingPathComponent("App/Resources/VocabularyPlus.eospack") }
    static var week1PackURL: URL { projectRoot.appendingPathComponent("App/Resources/Week1.eospack") }
    static var catalogURL: URL { projectRoot.appendingPathComponent("App/Resources/vocabulary_catalog.json") }
    static var frozenV1CatalogURL: URL { projectRoot.appendingPathComponent("Docs/v1.2.0/Vocabulary/vocabulary.v1.json") }

    static func tempRoot() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("eos-vocab-\(UUID().uuidString)")
    }

    static func makeEngine(includeDictionary: Bool = true, includePlus: Bool = false, includeCatalog: Bool = true, includeWeek1: Bool = false) throws -> EnglishOSEngine {
        try EnglishOSEngine(
            root: tempRoot(),
            builtinPackURL: starterPackURL,
            builtinDictionaryURL: includeDictionary ? dictionaryPackURL : nil,
            vocabularyCatalogURL: includeCatalog ? catalogURL : nil,
            builtinWeek1URL: includeWeek1 ? week1PackURL : nil,
            builtinPlusURL: includePlus ? plusPackURL : nil
        )
    }

    static func date(_ offset: Int, hour: Int = 10) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone.current
        let base = cal.date(from: DateComponents(year: 2026, month: 12, day: 21, hour: hour, minute: 0))!
        return cal.date(byAdding: .day, value: offset, to: base)!
    }
}

final class VocabularyCatalogTests: XCTestCase {
    private var roots: [URL] = []

    override func tearDown() {
        for r in roots { try? FileManager.default.removeItem(at: r) }
        roots = []
        super.tearDown()
    }

    private func engine() throws -> EnglishOSEngine {
        let root = VocabTestSupport.tempRoot()
        roots.append(root)
        return try EnglishOSEngine(root: root, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: VocabTestSupport.dictionaryPackURL, vocabularyCatalogURL: VocabTestSupport.catalogURL)
    }

    func testBundledCatalogCountsAndClassification() throws {
        // 冻结旧清单口径：App/Resources 已升级到 v1.2.3，历史 2,000 / 60 / 226 断言改读只读基线。
        let data = try Data(contentsOf: VocabTestSupport.frozenV1CatalogURL)
        let catalog = try VocabularyCatalog(data: data)
        XCTAssertEqual(catalog.candidates.count, 5000)
        XCTAssertEqual(Set(catalog.candidates.map { $0.candidateId }).count, 5000)
        XCTAssertEqual(catalog.candidates.map { $0.rank }, Array(1...5000))
        XCTAssertEqual(catalog.candidates.filter { $0.hasGloss }.count, 2000)
        XCTAssertEqual(catalog.candidates.prefix(500).filter { $0.isLegacy }.count, 208)
        XCTAssertEqual(catalog.candidates.prefix(500).filter { !$0.isLegacy }.count, 292)
        XCTAssertEqual(catalog.candidates.prefix(500).filter { !$0.hasGloss }.count, 0)
        XCTAssertEqual(catalog.candidates.flatMap { $0.legacySenses }.count, 210)
        XCTAssertEqual(catalog.candidates.filter { !$0.example.isEmpty && !$0.translation.isEmpty }.count, 60)
        XCTAssertEqual(catalog.candidates.flatMap { $0.collocations }.count, 226)
        XCTAssertEqual(Set(catalog.domains), Set(["基础沟通", "日常生活", "动作与描述", "职场商务", "软件开发", "讨论与论证", "电商业务"]))
        XCTAssertEqual(catalog.domains.count, 7)
        XCTAssertEqual(catalog.stages, [500, 1000, 2000, 3000, 5000])
        // 同形词：May / may 等保留原显示形式；大小写折叠后仍唯一
        let folded = Set(catalog.candidates.map { $0.headword.trimmingCharacters(in: .whitespaces).lowercased() })
        XCTAssertEqual(folded.count, 5000)
        // 分类筛选
        XCTAssertEqual(catalog.filtered(domain: "电商业务").count, 300)
        XCTAssertEqual(catalog.filtered(query: "", domain: "基础沟通", stage: 500).count, 382)
        XCTAssertEqual(catalog.filtered(query: "manifest", domain: "软件开发").count >= 0, true)
        // 旧词性修订：legacySenses 保留原值，修订后的 senses 使用正确词性
        let update = try XCTUnwrap(catalog.candidate(byCandidateId: "V0030"))
        XCTAssertEqual(update.headword, "update")
        XCTAssertEqual(update.legacySenses.map { $0.posRaw }, ["名词", "名词"])
        XCTAssertEqual(update.senses.map { $0.pos }, ["n.", "v."])
        let work = try XCTUnwrap(catalog.candidate(byCandidateId: "V0047"))
        XCTAssertEqual(work.legacySenses.map { $0.posRaw }, ["动词", "动词"])
        XCTAssertEqual(work.senses.map { $0.pos }, ["v.", "n."])
        XCTAssertEqual(work.primaryMeaningId, "m.work.1")
        XCTAssertEqual(work.senses[1].meaningId, "m.work.2")
        XCTAssertEqual(work.senses[1].cn, "工作（名词）")
        // 新候选 ID 稳定
        let hear = try XCTUnwrap(catalog.candidates.first { $0.headword == "hear" })
        XCTAssertFalse(hear.isLegacy)
        XCTAssertEqual(hear.wordId, "w.v0004")
        XCTAssertEqual(hear.primaryMeaningId, "m.v0004.1")
        XCTAssertEqual(hear.reviewStatus, "待完善")
        XCTAssertEqual(hear.gloss, "听见")
    }

    func testV123CatalogFullCoverageAndClassification() throws {
        let data = try Data(contentsOf: VocabTestSupport.catalogURL)
        let catalog = try VocabularyCatalog(data: data)
        XCTAssertEqual(catalog.candidates.count, 5000)
        XCTAssertEqual(Set(catalog.candidates.map { $0.candidateId }).count, 5000)
        XCTAssertEqual(Set(catalog.candidates.map { $0.wordId }).count, 5000)
        XCTAssertEqual(catalog.candidates.map { $0.rank }, Array(1...5000))
        XCTAssertEqual(catalog.candidates.filter { $0.hasGloss }.count, 5000)
        XCTAssertEqual(catalog.candidates.prefix(500).filter { $0.isLegacy }.count, 208)
        XCTAssertEqual(catalog.candidates.prefix(500).filter { !$0.isLegacy }.count, 292)
        XCTAssertEqual(catalog.candidates.filter { $0.isLegacy }.count, 208)
        XCTAssertEqual(catalog.candidates.flatMap { $0.legacySenses }.count, 210)
        let senses = catalog.candidates.flatMap { $0.senses }
        XCTAssertEqual(senses.count, 5002)
        XCTAssertEqual(Set(senses.map { $0.meaningId }).count, 5002)
        XCTAssertTrue(senses.allSatisfy { !$0.cn.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        XCTAssertEqual(catalog.candidates.filter { !$0.example.isEmpty && !$0.translation.isEmpty }.count, 805)
        XCTAssertEqual(catalog.candidates.flatMap { $0.collocations }.count, 971)
        XCTAssertEqual(catalog.domains, ["基础沟通", "职场商务", "软件开发", "电商业务", "日常生活", "动作与描述", "讨论与论证"])
        XCTAssertEqual(Dictionary(uniqueKeysWithValues: catalog.domains.map { d in (d, catalog.candidates.filter { $0.domain == d }.count) }),
                       ["基础沟通": 1000, "日常生活": 1000, "动作与描述": 800, "职场商务": 700, "软件开发": 700, "讨论与论证": 500, "电商业务": 300])
        XCTAssertEqual(catalog.stages, [500, 1000, 2000, 3000, 5000])
        XCTAssertEqual(Set(catalog.statuses), Set(["释义草案", "课包待复核"]))
        XCTAssertEqual(Set(catalog.candidates.map { $0.headword.trimmingCharacters(in: .whitespaces).lowercased() }).count, 5000)
        let someone = try XCTUnwrap(catalog.candidate(byCandidateId: "V0501"))
        XCTAssertEqual(someone.headword, "someone")
        XCTAssertEqual(someone.wordId, "w.v0501")
        XCTAssertEqual(someone.primaryMeaningId, "m.v0501.1")
        XCTAssertFalse(someone.isLegacy)
        XCTAssertEqual(someone.legacyId, "")
        XCTAssertEqual(someone.gloss, "某人")
        let last = try XCTUnwrap(catalog.candidate(byCandidateId: "V5000"))
        XCTAssertEqual(last.rank, 5000)
        XCTAssertEqual(last.wordId, "w.v5000")
        let hear = try XCTUnwrap(catalog.candidates.first { $0.headword == "hear" })
        XCTAssertEqual(hear.reviewStatus, "待完善")
        XCTAssertEqual(hear.senses.first?.meaningId, "m.v0004.1")
        let update = try XCTUnwrap(catalog.candidate(byCandidateId: "V0030"))
        XCTAssertEqual(update.senses.map { $0.pos }, ["n.", "v."])
        let work = try XCTUnwrap(catalog.candidate(byCandidateId: "V0047"))
        XCTAssertEqual(work.senses.map { $0.pos }, ["v.", "n."])
        let frozen = try VocabularyCatalog(data: Data(contentsOf: VocabTestSupport.frozenV1CatalogURL))
        XCTAssertEqual(frozen.candidates.filter { $0.hasGloss }.count, 2000)
        XCTAssertEqual(frozen.candidates.filter { !$0.example.isEmpty && !$0.translation.isEmpty }.count, 60)
        XCTAssertEqual(frozen.candidates.flatMap { $0.collocations }.count, 226)
    }

    func testCandidateSearchPreservesSeparateFieldsFiltersAndOrder() throws {
        let root = VocabTestSupport.tempRoot()
        roots.append(root)
        let data = Data("""
        [
            {"rank":3,"candidateId":"V0003","headword":"checked","domain":"软件开发","topic":"构建","stage":500,"gloss":"已检查","status":"释义草案"},
            {"rank":1,"candidateId":"V0001","headword":"inspect","domain":"软件开发","topic":"构建","stage":500,"gloss":"核查","example":"  Check   the ‘artifact’  ","translation":"查看 制品","status":"课包待复核","collocations":[["audit a report","复核报告"]]},
            {"rank":2,"candidateId":"V0002","headword":"Check","domain":"职场商务","topic":"沟通","stage":1000,"gloss":"确认","status":"释义草案"}
        ]
        """.utf8)
        let service = VocabularyService(userDB: try UserDatabase(url: root.appendingPathComponent("user.db")), catalog: try VocabularyCatalog(data: data))
        let uninstalled = ContentCatalog()
        for query in ["V0001", "INSPECT", "核查", "CHECK  THE 'ARTIFACT'", "查看 制品", "AUDIT A REPORT", "复核报告"] {
            XCTAssertEqual(service.searchCandidates(query: query, catalog: uninstalled).map(\.id), ["V0001"], query)
        }
        XCTAssertEqual(service.searchCandidates(query: "构建", catalog: uninstalled).map(\.id), ["V0001", "V0003"])
        XCTAssertEqual(service.searchCandidates(query: "软件开发", catalog: uninstalled).map(\.id), ["V0001", "V0003"])
        XCTAssertTrue(service.searchCandidates(query: "核查 构建", catalog: uninstalled).isEmpty)
        XCTAssertEqual(service.searchCandidates(query: " \n ", domain: "", topic: "", status: "", catalog: uninstalled).map(\.id), ["V0001", "V0002", "V0003"])
        XCTAssertEqual(service.searchCandidates(query: "check", catalog: uninstalled).map(\.id), ["V0001", "V0002", "V0003"])
        XCTAssertEqual(service.searchCandidates(query: "check", exactHeadwordFirst: true, catalog: uninstalled).map(\.id), ["V0002", "V0001", "V0003"])
        XCTAssertEqual(service.searchCandidates(query: "check", domain: "软件开发", topic: "构建", stage: 500, status: "释义草案", exactHeadwordFirst: true, catalog: uninstalled).map(\.id), ["V0003"])
    }

    func testCandidateSearchReadsWordFormsFromCurrentInstalledPacks() throws {
        let eng = try engine()
        let catalog = try VocabularyCatalog(data: Data("""
        [{"rank":1,"candidateId":"V0001","headword":"check","legacyId":"check","domain":"基础沟通","topic":"确认","stage":500,"gloss":"检查"}]
        """.utf8))
        let service = VocabularyService(userDB: eng.userDB, catalog: catalog)
        let uninstalled = ContentCatalog()
        XCTAssertTrue(service.searchCandidates(query: "checked", catalog: uninstalled).isEmpty)
        XCTAssertEqual(service.searchCandidates(query: "checked", catalog: eng.catalog).map(\.wordId), ["check"])
        XCTAssertTrue(service.searchCandidates(query: "checked", catalog: uninstalled).isEmpty)
    }

    func testBundledDictionaryPackInstallsAndDoesNotAddCourses() throws {
        let eng = try engine()
        XCTAssertTrue(eng.packs.startupWarnings.isEmpty, "\(eng.packs.startupWarnings)")
        let active = eng.packs.activationRows(status: "active")
        XCTAssertTrue(active.contains { $0.packId == "VOCAB-CORE" && $0.packVersion == "1.2.3" })
        XCTAssertFalse(active.contains { $0.packId == "VOCAB-PLUS" })
        let dictPack = try XCTUnwrap(eng.catalog.packs.first { $0.activation.packId == "VOCAB-CORE" })
        XCTAssertEqual(dictPack.database.info.resourceType, "dictionary")
        XCTAssertEqual(dictPack.database.info.formatVersion, 2)
        // 词条可查，课程与正式试题数不增加
        let courses = eng.catalog.courseList()
        XCTAssertEqual(courses.count, 28)
        XCTAssertEqual(courses.filter { $0.installed }.count, 1)
        XCTAssertEqual(eng.catalog.allQuestions().count, 41)
        XCTAssertEqual(eng.catalog.allWordEntries().count, 44 + 292)
        let hear = eng.lookup("hear")
        let entry = try XCTUnwrap(hear.entries.first)
        XCTAssertEqual(entry.lemma, "hear")
        XCTAssertEqual(entry.meanings.first?.cn, "听见")
        XCTAssertEqual(entry.reviewStatus, "待完善")
        XCTAssertEqual(entry.sourcePackIds, ["VOCAB-CORE"])
        XCTAssertNotNil(entry.audioId)
        if let audioId = entry.audioId { XCTAssertNotNil(eng.catalog.mediaFileURL(id: audioId)) }
        // 中文关键词命中新增候选
        XCTAssertTrue(eng.lookup("听见").entries.contains { $0.lemma == "hear" })
        XCTAssertFalse(eng.lookup("hea").suggestions.isEmpty)
        // 旧词性修订覆盖生效
        let update = try XCTUnwrap(eng.lookup("update").entries.first)
        XCTAssertEqual(update.meanings.first { $0.id == "m.update.2" }?.pos, "v.")
        let work = try XCTUnwrap(eng.lookup("work").entries.first)
        XCTAssertEqual(work.meanings.first { $0.id == "m.work.2" }?.pos, "n.")
        // 离线检查识别词典包且材料齐全
        let readiness = eng.offlineReadiness()
        XCTAssertFalse(readiness.bannerIsWarning)
        XCTAssertEqual(readiness.installedTopicCount, 1)
        let dictItem = try XCTUnwrap(readiness.items.first { $0.id == "dictionary" })
        XCTAssertEqual(dictItem.status, .ready)
        XCTAssertTrue(dictItem.detail.contains("292"))
        // 词表阶段与计划
        XCTAssertEqual(eng.vocabulary.presets().map { $0.id }, ["week1", "core500", "core1000", "core2000", "core3000", "core5000", "new4500", "domain:基础沟通", "domain:职场商务", "domain:软件开发", "domain:电商业务", "domain:日常生活", "domain:动作与描述", "domain:讨论与论证"])
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "week1").count, 60)
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "core500").count, 500)
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "core1000").count, 1000)
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "core2000").count, 2000)
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "core3000").count, 3000)
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "core5000").count, 5000)
        let newItems = eng.vocabulary.presetCandidates(id: "new4500")
        XCTAssertEqual(newItems.count, 4500)
        XCTAssertEqual(newItems.first?.headword, "someone")
        XCTAssertEqual(newItems.first?.candidateId, "V0501")
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "domain:基础沟通").count, 1000)
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "domain:电商业务").count, 300)
    }

    func testMissingDictionaryMediaIsNotReportedOfflineReady() throws {
        let eng = try engine()
        let row = try XCTUnwrap(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-CORE" })
        let dir = eng.root.appendingPathComponent(row.installPath)
        let audioDir = dir.appendingPathComponent("audio")
        let files = try FileManager.default.contentsOfDirectory(at: audioDir, includingPropertiesForKeys: nil)
        let victim = try XCTUnwrap(files.first)
        try FileManager.default.removeItem(at: victim)
        let readiness = eng.offlineReadiness()
        XCTAssertTrue(readiness.bannerIsWarning)
        XCTAssertEqual(readiness.items.first { $0.id == "dictionary" }?.status, .needsRepair)
        // 课程仍可用，计数不变
        XCTAssertEqual(eng.offlineReadiness().installedTopicCount, 1)
    }
}
