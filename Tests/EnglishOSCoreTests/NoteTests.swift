import XCTest
import GRDB
@testable import EnglishOSCore

final class NoteTests: XCTestCase {
    private var tempRoots: [URL] = []

    override func tearDown() {
        for root in tempRoots { try? FileManager.default.removeItem(at: root) }
        tempRoots = []
        super.tearDown()
    }

    private var repoRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }

    private var starterPackURL: URL { repoRoot.appendingPathComponent("App/Resources/StarterPack.eospack") }

    private func makeRoot() -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("eos-notes-\(UUID().uuidString)")
        tempRoots.append(root)
        return root
    }

    private func makeDatabase() throws -> UserDatabase {
        try UserDatabase(url: makeRoot().appendingPathComponent("database/english_user.db"))
    }

    private func makeEngine() throws -> EnglishOSEngine {
        try EnglishOSEngine(root: makeRoot(), builtinPackURL: starterPackURL)
    }

    func testSaveUpdateAndReadForEveryKind() throws {
        let db = try makeDatabase()
        let notes = NoteService(userDB: db)
        let first = Date(timeIntervalSince1970: 1_000)
        let second = Date(timeIntervalSince1970: 2_000)

        for (index, kind) in NoteKind.allCases.enumerated() {
            let refID = "ref-\(kind.rawValue)"
            let saved = try XCTUnwrap(notes.save(kind: kind, refID: refID, body: "  第一版 \(kind.rawValue)  ", now: first))
            XCTAssertEqual(saved.kind, kind.rawValue)
            XCTAssertEqual(saved.body, "第一版 \(kind.rawValue)")
            XCTAssertEqual(saved.createdAt, first.timeIntervalSince1970)
            XCTAssertEqual(saved.updatedAt, first.timeIntervalSince1970)
            XCTAssertEqual(notes.body(kind: kind, refID: refID), saved.body)

            let updated = try XCTUnwrap(notes.save(kind: kind, refID: refID, body: "第二版 \(index)", now: second.addingTimeInterval(Double(index))))
            XCTAssertEqual(updated.id, saved.id)
            XCTAssertEqual(updated.createdAt, saved.createdAt)
            XCTAssertGreaterThan(updated.updatedAt, saved.updatedAt)
            XCTAssertEqual(notes.body(kind: kind, refID: refID), "第二版 \(index)")
        }

        XCTAssertEqual(notes.count(), NoteKind.allCases.count)
        XCTAssertEqual(notes.all().count, NoteKind.allCases.count)
        let ordered = notes.all().map(\.updatedAt)
        XCTAssertEqual(ordered, ordered.sorted(by: >), "列表按更新时间倒序")
        XCTAssertEqual(notes.rows(kind: .lesson).map(\.refID), ["ref-v2_lesson"])

        if let lesson = notes.rows(kind: .lesson).first {
            try notes.delete(kind: .lesson, refID: lesson.refID)
            XCTAssertEqual(notes.body(kind: .lesson, refID: lesson.refID), "")
            XCTAssertEqual(notes.count(), NoteKind.allCases.count - 1)
            XCTAssertNoThrow(try notes.delete(kind: .lesson, refID: lesson.refID))
        }
    }

    func testNormalizationLengthBoundaryAndInvalidTargets() throws {
        let db = try makeDatabase()
        let notes = NoteService(userDB: db)
        let saved = try XCTUnwrap(notes.save(kind: .step, refID: "u02.s01", body: "  第一行\r\n第二行\r第三行  "))
        XCTAssertEqual(saved.body, "第一行\n第二行\n第三行")

        let limitBody = String(repeating: "a", count: NoteService.maxBodyLength)
        XCTAssertEqual(NoteService.maxBodyLength, 2000)
        XCTAssertNotNil(try notes.save(kind: .step, refID: "u02.s01", body: limitBody))
        XCTAssertEqual(notes.body(kind: .step, refID: "u02.s01").count, 2000)

        let tooLong = String(repeating: "b", count: 2001)
        XCTAssertThrowsError(try notes.save(kind: .step, refID: "u02.s01", body: tooLong)) { error in
            XCTAssertEqual(error as? NoteServiceError, .bodyTooLong(max: 2000))
            XCTAssertTrue(error.localizedDescription.contains("2000"))
        }
        XCTAssertEqual(notes.body(kind: .step, refID: "u02.s01"), limitBody, "超长写入不得覆盖原笔记")

        for (kind, ref) in [("", "ref"), ("   ", "ref"), ("v2_step", ""), ("v2_step", "  ")] {
            XCTAssertThrowsError(try notes.save(refKind: kind, refID: ref, body: "x")) { error in
                XCTAssertEqual(error as? NoteServiceError, .invalidTarget)
            }
            XCTAssertThrowsError(try notes.delete(refKind: kind, refID: ref)) { error in
                XCTAssertEqual(error as? NoteServiceError, .invalidTarget)
            }
        }
        XCTAssertEqual(notes.body(refKind: " ", refID: "ref"), "")
    }

    func testBlankBodyDeletesTargetAndLeavesOthers() throws {
        let db = try makeDatabase()
        let notes = NoteService(userDB: db)
        _ = try notes.save(kind: .expression, refID: "u02", body: "表达笔记", now: Date(timeIntervalSince1970: 100))
        _ = try notes.save(kind: .expression, refID: "u03", body: "另一课", now: Date(timeIntervalSince1970: 101))
        try db.queue.write { db in
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('v2_expression','u02','旧重复行',50,50)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('v2_expression','u02','   ',60,60)")
        }
        XCTAssertEqual(notes.all().filter { $0.kind == "v2_expression" && $0.refID == "u02" }.count, 1)

        XCTAssertNil(try notes.save(kind: .expression, refID: "u02", body: " \r\n\t "))
        let remaining = try db.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM note WHERE ref_kind = 'v2_expression' AND ref_id = 'u02'") ?? -1
        }
        XCTAssertEqual(remaining, 0)
        XCTAssertEqual(notes.body(kind: .expression, refID: "u03"), "另一课")
        XCTAssertEqual(notes.count(), 1)
    }

    func testLegacyDuplicatesAndEmptyRowsAreHiddenAndCompactedOnSave() throws {
        let db = try makeDatabase()
        let notes = NoteService(userDB: db)
        try db.queue.write { db in
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word_meaning','m.1','旧版正文',10,200)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word_meaning','m.1','新版正文',20,300)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word_meaning','m.1','   ',30,400)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word_meaning','m.2','另一个词义',40,250)")
        }
        XCTAssertEqual(notes.all().count, 2)
        XCTAssertEqual(notes.body(kind: .wordMeaning, refID: "m.1"), "新版正文", "空旧行不得遮蔽已有正文")
        XCTAssertEqual(notes.rows(kind: .wordMeaning).map(\.refID), ["m.1", "m.2"])

        let compacted = try XCTUnwrap(notes.save(kind: .wordMeaning, refID: "m.1", body: "整理后的正文", now: Date(timeIntervalSince1970: 500)))
        XCTAssertEqual(compacted.createdAt, 30, "保留最新一行原创建时间")
        XCTAssertEqual(compacted.updatedAt, 500)
        let rows = try db.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT id, body, created_at, updated_at FROM note WHERE ref_kind = 'word_meaning' AND ref_id = 'm.1'")
        }
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows[0]["body"] as String, "整理后的正文")
        XCTAssertEqual(rows[0]["created_at"] as Double, 30)
        XCTAssertEqual(notes.count(), 2)
    }

    func testLegacyServicesDelegateAndUnknownKindsStayReadable() throws {
        let db = try makeDatabase()
        let notes = NoteService(userDB: db)
        let learning = LearningService(userDB: db)
        let vocabulary = VocabularyService(userDB: db, catalog: try VocabularyCatalog(data: Data("[]".utf8)))

        learning.saveNote(refKind: "word", refId: "uw.legacy", body: "  旧词笔记  ", now: Date(timeIntervalSince1970: 10))
        XCTAssertEqual(learning.noteBody(refKind: "word", refId: "uw.legacy"), "旧词笔记")
        XCTAssertEqual(notes.body(kind: .word, refID: "uw.legacy"), "旧词笔记")

        vocabulary.saveNote(meaningId: "m.legacy", body: "  词义笔记  ", now: Date(timeIntervalSince1970: 20))
        try db.queue.write { db in
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word_meaning','m.legacy','重复旧行',5,5)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('custom_legacy','legacy.ref','其他类型正文',1,30)")
        }
        XCTAssertEqual(vocabulary.noteBody(meaningId: "m.legacy"), "词义笔记")
        let vocabularyRows = vocabulary.noteRows()
        XCTAssertEqual(vocabularyRows.count, 1)
        XCTAssertEqual(vocabularyRows.first?.meaningId, "m.legacy")
        XCTAssertEqual(vocabularyRows.first?.body, "词义笔记")

        XCTAssertTrue(notes.all().contains { $0.kind == "custom_legacy" && $0.refID == "legacy.ref" })
        XCTAssertEqual(notes.search("   ").count, 3)
        XCTAssertEqual(notes.search("LEGACY.REF").map(\.refID), ["legacy.ref"])
        XCTAssertEqual(notes.search("其他类型").map(\.refID), ["legacy.ref"])
        XCTAssertEqual(notes.search("步骤").count, 0)
        XCTAssertTrue(notes.search("不存在的关键字").isEmpty)

        learning.saveNote(refKind: "word", refId: "uw.legacy", body: "   ")
        XCTAssertEqual(learning.noteBody(refKind: "word", refId: "uw.legacy"), "")
        XCTAssertFalse(notes.all().contains { $0.refID == "uw.legacy" })
    }

    func testNotesKeepSchemaVersionAndDoNotAffectLearningTables() throws {
        let engine = try makeEngine()
        XCTAssertEqual(UserDatabase.currentSchemaVersion, 6)
        let columns = try engine.userDB.queue.read { db in
            try String.fetchAll(db, sql: "SELECT name FROM pragma_table_info('note') ORDER BY cid")
        }
        XCTAssertEqual(columns, ["id", "ref_kind", "ref_id", "body", "created_at", "updated_at"])
        let migrationsBefore = try engine.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM grdb_migrations") ?? 0
        }

        _ = try engine.notes.save(kind: .lesson, refID: "eos2.work.u02.l01", body: "本课笔记")
        _ = try engine.notes.save(kind: .step, refID: "u02.s01", body: "步骤笔记")
        _ = try engine.notes.save(kind: .expression, refID: "eos2.work.u02.l01", body: "表达笔记")
        _ = try engine.notes.save(kind: .wordMeaning, refID: "m.1", body: "词义笔记")
        _ = try engine.notes.save(kind: .stageSection, refID: "foundation.G17.negation", body: "did 后用原形")

        let counts = try engine.userDB.queue.read { db in
            [
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM learning_record") ?? -1,
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM knowledge_mastery") ?? -1,
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM eos2_plan") ?? -1,
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM eos2_step") ?? -1,
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task") ?? -1,
                try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM stage_attempt") ?? -1
            ]
        }
        XCTAssertEqual(counts, [0, 0, 0, 0, 0, 0])
        XCTAssertEqual(engine.notes.count(), 5)
        let migrationsAfter = try engine.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM grdb_migrations") ?? 0
        }
        XCTAssertEqual(migrationsAfter, migrationsBefore)
    }

    func testBackupRoundTripKeepsAllNoteKinds() throws {
        let engine = try makeEngine()
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        _ = try engine.notes.save(kind: .lesson, refID: "eos2.work.u02.l01", body: "本课笔记", now: now)
        _ = try engine.notes.save(kind: .step, refID: "u02.s02", body: "步骤笔记", now: now)
        _ = try engine.notes.save(kind: .expression, refID: "eos2.work.u02.l01", body: "表达笔记", now: now)
        _ = try engine.notes.save(kind: .word, refID: "uw.1", body: "旧词笔记", now: now)

        let backup = try engine.exportBackup(now: now)
        XCTAssertEqual(backup.manifest.favoritesAndNotes, 4)
        try engine.notes.delete(kind: .step, refID: "u02.s02")
        _ = try engine.notes.save(kind: .lesson, refID: "eos2.work.u02.l01", body: "备份后的改动", now: now.addingTimeInterval(10))
        XCTAssertEqual(engine.notes.count(), 3)

        let result = try BackupService.restoreBackup(url: backup.url, userDB: engine.userDB, packs: engine.packs, now: now.addingTimeInterval(20), clearOnlineKey: {})
        XCTAssertTrue(result.success)
        XCTAssertEqual(engine.notes.count(), 4)
        XCTAssertEqual(engine.notes.body(kind: .lesson, refID: "eos2.work.u02.l01"), "本课笔记")
        XCTAssertEqual(engine.notes.body(kind: .step, refID: "u02.s02"), "步骤笔记")
        XCTAssertEqual(engine.notes.body(kind: .expression, refID: "eos2.work.u02.l01"), "表达笔记")
        XCTAssertEqual(engine.notes.body(kind: .word, refID: "uw.1"), "旧词笔记")
    }

    func testClearPersonalDataRemovesNotesAndKeepsSchema() throws {
        let engine = try makeEngine()
        let now = Date(timeIntervalSince1970: 1_700_100_000)
        _ = try engine.notes.save(kind: .lesson, refID: "eos2.work.u02.l01", body: "本课笔记", now: now)
        _ = try engine.notes.save(kind: .wordMeaning, refID: "m.1", body: "词义笔记", now: now)
        XCTAssertEqual(engine.notes.count(), 2)

        try BackupService.clearPersonalData(userDB: engine.userDB, packs: engine.packs, now: now, clearOnlineKey: {})
        XCTAssertEqual(engine.notes.count(), 0)
        XCTAssertEqual(engine.notes.all().count, 0)
        XCTAssertEqual(UserDatabase.currentSchemaVersion, 6)
    }
}
