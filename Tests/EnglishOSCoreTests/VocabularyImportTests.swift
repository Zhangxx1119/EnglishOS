import XCTest
import Foundation
@testable import EnglishOSCore

final class VocabularyImportTests: XCTestCase {
    private var roots: [URL] = []

    override func tearDown() {
        for r in roots { try? FileManager.default.removeItem(at: r) }
        roots = []
        super.tearDown()
    }

    private func tempRoot() -> URL {
        let r = VocabTestSupport.tempRoot()
        roots.append(r)
        return r
    }

    private func dictContent(wordId: String = "w.test", lemma: String = "glimmer", meaningId: String = "m.test.1", cn: String = "微光", audioId: String? = nil) -> PackContent {
        PackContent(
            catalogVersion: "1.0", courses: [], lessons: [], knowledgePoints: [],
            words: [WordRecord(id: wordId, lemma: lemma, pos: "", ipaUs: "", audioId: audioId, reviewStatus: "待完善")],
            wordMeanings: [WordMeaningRecord(id: meaningId, wordId: wordId, pos: "", cn: cn, enGloss: "", reviewStatus: "待完善")],
            wordForms: [], wordPhonetics: [], wordKeywords: [WordKeywordRecord(keyword: cn, meaningId: meaningId, weight: 10)],
            phrases: [], sentences: [], wordExamples: [], questions: [], media: [], sources: [], answerVariants: [],
            idMappings: [IdMappingRecord(fromId: "VX", toId: wordId, kind: "candidate_word")]
        )
    }

    @discardableResult
    private func writeDictionaryPack(into dir: URL, packId: String = "VOCAB-TEST", content: PackContent, resourceType: String? = "dictionary", formatVersion: Int = 2) throws -> PackManifest {
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let contentData = JSONCoding.encode(content)
        try contentData.write(to: dir.appendingPathComponent("content.json"))
        let file = ManifestFile(path: "content.json", sha256: Hashing.sha256Hex(contentData), bytes: contentData.count, kind: "content")
        let manifest = PackManifest(packId: packId, packVersion: "1.0.0", formatVersion: formatVersion, minClientVersion: "1.0.0", title: "测试词典", summary: "测试", license: "test", attribution: "test", releasedAt: "2026-12-21", contentVersionId: "cv.\(packId).1", files: [file], resourceType: resourceType)
        try JSONCoding.encode(manifest).write(to: dir.appendingPathComponent("pack.json"))
        return manifest
    }

    func testDictionaryFormat2ValidationRejectsMixedAndInvalidContent() {
        var content = dictContent()
        XCTAssertTrue(PackBuilder.validate(content, resourceType: "dictionary").isEmpty)
        content.courses = [CourseRecord(id: "X1", stage: "core", seq: 1, title: "混入课程", summary: "", installed: true, kind: "core")]
        let mixed = PackBuilder.validate(content, resourceType: "dictionary")
        XCTAssertTrue(mixed.contains { $0.contains("词典包不能混入课程") }, "\(mixed)")
        let empty = PackContent(catalogVersion: "1.0", courses: [], lessons: [], knowledgePoints: [], words: [], wordMeanings: [], wordForms: [], wordPhonetics: [], wordKeywords: [], phrases: [], sentences: [], questions: [], media: [], sources: [], answerVariants: [])
        XCTAssertTrue(PackBuilder.validate(empty, resourceType: "dictionary").contains { $0.contains("词典包缺少词条") })
        let noMeaning = dictContent(cn: "  ")
        XCTAssertTrue(PackBuilder.validate(noMeaning, resourceType: "dictionary").contains { $0.contains("缺少中文释义") })
        XCTAssertTrue(PackBuilder.validate(dictContent(), resourceType: "unknown").contains { $0.contains("未识别的资源类型") })
    }

    func testManifestFormatRules() throws {
        var root = tempRoot()
        var userDB = try UserDatabase(url: root.appendingPathComponent("database/english_user.db"))
        var packs = PackManager(root: root, userDB: userDB)
        let missingType = tempRoot()
        try writeDictionaryPack(into: missingType, packId: "VOCAB-NOTYPE", content: dictContent(), resourceType: nil, formatVersion: 2)
        XCTAssertThrowsError(try packs.installPack(from: missingType)) { error in
            guard case PackError.invalidManifest(let msg) = error else { return XCTFail("\(error)") }
            XCTAssertTrue(msg.contains("resourceType"), msg)
        }
        let oldFormatDict = tempRoot()
        try writeDictionaryPack(into: oldFormatDict, packId: "VOCAB-F1", content: dictContent(), resourceType: "dictionary", formatVersion: 1)
        XCTAssertThrowsError(try packs.installPack(from: oldFormatDict)) { error in
            guard case PackError.invalidManifest(let msg) = error else { return XCTFail("\(error)") }
            XCTAssertTrue(msg.contains("格式 2"), msg)
        }
        let badType = tempRoot()
        try writeDictionaryPack(into: badType, packId: "VOCAB-BADTYPE", content: dictContent(), resourceType: "glossary", formatVersion: 2)
        XCTAssertThrowsError(try packs.installPack(from: badType)) { error in
            guard case PackError.invalidManifest(let msg) = error else { return XCTFail("\(error)") }
            XCTAssertTrue(msg.contains("未识别的资源类型"), msg)
        }
        XCTAssertTrue(packs.activationRows().isEmpty)
        userDB.close()
    }

    func testDictionaryFirstThenCourseAndRollbackSafe() throws {
        // 词典先装、课程后装：两条路径都可用，词典不影响课程计数
        let root = tempRoot()
        let userDB = try UserDatabase(url: root.appendingPathComponent("database/english_user.db"))
        let packs = PackManager(root: root, userDB: userDB)
        let dictDir = tempRoot()
        try writeDictionaryPack(into: dictDir, packId: "VOCAB-FIRST", content: dictContent(wordId: "w.first", meaningId: "m.first.1", cn: "第一缕光"))
        let installed = try packs.installPack(from: dictDir)
        XCTAssertEqual(installed.packId, "VOCAB-FIRST")
        XCTAssertEqual(packs.catalog.courseList().count, 0)
        XCTAssertEqual(packs.catalog.wordEntry(id: "w.first")?.lemma, "glimmer")
        XCTAssertTrue(packs.catalog.lookup("第一缕光").entries.contains { $0.id == "w.first" })

        _ = try packs.installPack(from: VocabTestSupport.starterPackURL)
        XCTAssertEqual(packs.catalog.courseList().filter { $0.installed }.count, 1)
        XCTAssertEqual(packs.catalog.courseList().count, 28)
        XCTAssertEqual(packs.catalog.allQuestions().count, 41)
        XCTAssertEqual(packs.catalog.wordEntry(id: "w.first")?.meanings.first?.cn, "第一缕光")
        XCTAssertNotNil(packs.catalog.wordEntry(id: "update"))
        XCTAssertEqual(Set(packs.activationRows(status: "active").map { $0.packId }).count, 2)

        // 词典包升级失败时旧包仍可用
        let bad = tempRoot()
        try writeDictionaryPack(into: bad, packId: "VOCAB-FIRST", content: {
            var c = dictContent(wordId: "w.first", meaningId: "m.first.1", cn: "冲突的新释义")
            c.courses = [CourseRecord(id: "BAD", stage: "core", seq: 1, title: "混入", summary: "", installed: true, kind: "core")]
            return c
        }())
        XCTAssertThrowsError(try packs.installPack(from: bad))
        XCTAssertEqual(packs.activationRows(status: "active").first { $0.packId == "VOCAB-FIRST" }?.packVersion, "1.0.0")
        XCTAssertEqual(packs.catalog.wordEntry(id: "w.first")?.meanings.first?.cn, "第一缕光")
        userDB.close()
    }

    func testConflictSameMeaningDifferentSemanticsIsRejected() throws {
        let root = tempRoot()
        let userDB = try UserDatabase(url: root.appendingPathComponent("database/english_user.db"))
        let packs = PackManager(root: root, userDB: userDB)
        let a = tempRoot()
        try writeDictionaryPack(into: a, packId: "DICT-A", content: dictContent(wordId: "w.dict", meaningId: "m.shared.1", cn: "共享释义甲"))
        _ = try packs.installPack(from: a)
        // 同 ID 同语义、不同包：允许并合并来源
        let same = tempRoot()
        try writeDictionaryPack(into: same, packId: "DICT-SAME", content: dictContent(wordId: "w.dict", meaningId: "m.shared.1", cn: "共享释义甲"))
        _ = try packs.installPack(from: same)
        XCTAssertEqual(packs.catalog.wordEntry(id: "w.dict")?.meanings.first?.cn, "共享释义甲")
        // 同 ID 异义：拒绝激活并保留旧包
        let conflict = tempRoot()
        try writeDictionaryPack(into: conflict, packId: "DICT-B", content: dictContent(wordId: "w.dict", meaningId: "m.shared.1", cn: "共享释义乙"))
        XCTAssertThrowsError(try packs.installPack(from: conflict)) { error in
            guard case PackError.validationFailed(let issues) = error else { return XCTFail("\(error)") }
            XCTAssertTrue(issues.contains { $0.contains("语义冲突") }, "\(issues)")
        }
        XCTAssertFalse(packs.activationRows(status: "active").contains { $0.packId == "DICT-B" })
        XCTAssertEqual(packs.catalog.wordEntry(id: "w.dict")?.meanings.first?.cn, "共享释义甲")
        // 同词形不同词 ID（同形词）不冲突
        let homo = tempRoot()
        try writeDictionaryPack(into: homo, packId: "DICT-HOMO", content: dictContent(wordId: "w.may", lemma: "May", meaningId: "m.may.1", cn: "五月"))
        _ = try packs.installPack(from: homo)
        XCTAssertEqual(packs.catalog.lookup("may").entries.count, 1)
        userDB.close()
    }
}
