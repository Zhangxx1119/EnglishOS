import Foundation
import XCTest
@testable import EnglishOSCore

final class Vocabulary5000ImportTests: XCTestCase {
    func testImport5000() throws {
        guard let source = ProcessInfo.processInfo.environment["ENGLISHOS_5000_DIR"] else {
            throw XCTSkip("Set ENGLISHOS_5000_DIR to the extracted handoff directory")
        }
        let base = URL(fileURLWithPath: source, isDirectory: true)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("eos5-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: root.appendingPathComponent("database"),
                                                withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let db = try UserDatabase(url: root.appendingPathComponent("database/english_user.db"))
        defer { db.close() }
        let p = PackManager(root: root, userDB: db)
        let catalog = try VocabularyCatalog(data: Data(contentsOf: base.appendingPathComponent("data/vocabulary_catalog.json")))
        XCTAssertEqual(catalog.candidates.filter { $0.hasGloss }.count, 5000)
        for id in ["B01","B02","B03","B04","B05","B06","B07","B08","B15"] {
            _ = try p.installPack(from: base.appendingPathComponent("base/\(id)-1.1.0.eospack"))
        }
        let qCount = p.catalog.allQuestions().count
        XCTAssertEqual(p.catalog.allWordEntries().count, 208)
        _ = try p.installPack(from: base.appendingPathComponent("base/VOCAB-CORE-1.2.2.eospack"))
        XCTAssertEqual(p.catalog.allWordEntries().count, 500)
        let core = base.appendingPathComponent("packs/VOCAB-CORE-1.2.3.eospack")
        let plus = base.appendingPathComponent("packs/VOCAB-PLUS-1.2.3.eospack")
        _ = try p.installPack(from: core)
        _ = try p.installPack(from: plus)
        _ = try p.installPack(from: plus)
        let words = p.catalog.allWordEntries()
        XCTAssertEqual(words.count, 5000)
        XCTAssertEqual(Set(words.map { $0.lemma.lowercased() }).count, 5000)
        XCTAssertEqual(Set(words.flatMap { $0.meanings.map { $0.id } }).count, 5002)
        XCTAssertEqual(Set(words.map { $0.id }), Set(catalog.candidates.map { $0.wordId }))
        XCTAssertEqual(p.catalog.allQuestions().count, qCount)
        XCTAssertEqual(p.activationRows(status: "active").filter { $0.packId == "VOCAB-PLUS" }.count, 1)
        for w in words {
            let audio = try XCTUnwrap(w.audioId, w.lemma)
            let file = try XCTUnwrap(p.catalog.mediaFileURL(id: audio), w.lemma)
            XCTAssertTrue(FileManager.default.fileExists(atPath: file.path), w.lemma)
        }
        for term in ["rollback","API","idempotent","ephemeral"] {
            XCTAssertTrue(p.catalog.lookup(term).entries.contains { $0.lemma == term }, term)
        }
        XCTAssertTrue(p.catalog.lookup("幂等的").entries.contains { $0.lemma == "idempotent" })
        XCTAssertNotNil(p.rollbackLast(packId: "VOCAB-CORE"))
        XCTAssertEqual(p.catalog.allWordEntries().count, 5000)
        _ = try p.installPack(from: core)
        XCTAssertEqual(p.catalog.allWordEntries().count, 5000)
    }
}
