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
    static var week1PackURL: URL { projectRoot.appendingPathComponent("App/Resources/Week1.eospack") }
    static var catalogURL: URL { projectRoot.appendingPathComponent("App/Resources/vocabulary_catalog.json") }

    static func tempRoot() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("eos-vocab-\(UUID().uuidString)")
    }

    static func makeEngine(includeDictionary: Bool = true, includeCatalog: Bool = true, includeWeek1: Bool = false) throws -> EnglishOSEngine {
        try EnglishOSEngine(
            root: tempRoot(),
            builtinPackURL: starterPackURL,
            builtinDictionaryURL: includeDictionary ? dictionaryPackURL : nil,
            vocabularyCatalogURL: includeCatalog ? catalogURL : nil,
            builtinWeek1URL: includeWeek1 ? week1PackURL : nil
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
        let data = try Data(contentsOf: VocabTestSupport.catalogURL)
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

    func testBundledDictionaryPackInstallsAndDoesNotAddCourses() throws {
        let eng = try engine()
        XCTAssertTrue(eng.packs.startupWarnings.isEmpty, "\(eng.packs.startupWarnings)")
        let active = eng.packs.activationRows(status: "active")
        XCTAssertTrue(active.contains { $0.packId == "VOCAB-CORE" && $0.packVersion == "1.2.0" })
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
        XCTAssertEqual(eng.vocabulary.presets().map { $0.id }, ["week1", "core500", "domain:基础沟通", "domain:职场商务", "domain:软件开发", "domain:电商业务"])
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "week1").count, 60)
        XCTAssertEqual(eng.vocabulary.presetCandidates(id: "core500").count, 500)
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
