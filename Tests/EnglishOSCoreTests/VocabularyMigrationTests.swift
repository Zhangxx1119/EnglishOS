import XCTest
import GRDB
@testable import EnglishOSCore

final class VocabularyMigrationTests: XCTestCase {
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

    func testSchemaVersion3AndUpgradeFromV2PreservesData() throws {
        let root = tempRoot()
        let dbURL = root.appendingPathComponent("database/english_user.db")
        let db = try UserDatabase(url: dbURL)
        XCTAssertEqual(UserDatabase.currentSchemaVersion, 5)
        let versions = try db.queue.read { db in try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations ORDER BY rowid") }
        XCTAssertEqual(versions, ["v1_initial", "v2_wordbook", "v3_vocabulary", "v4_week1_and_attempt_drafts", "v5_eos2_plan_and_evidence"])
        let tables = try db.queue.read { db in try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type = 'table'") }
        for t in ["vocabulary_source", "vocabulary_plan_item", "vocabulary_attempt", "vocabulary_diagnosis", "user_word", "word_study_attempt"] {
            XCTAssertTrue(tables.contains(t), "missing \(t)")
        }
        // 模拟从 v2 升级：保留偏好/权限，移除 v3/v4 表与迁移记录
        db.setPreference("keep_me", "v2")
        _ = db.setPermission("ai.text", value: "1")
        try db.queue.write { db in
            for t in ["eos2_resume", "eos2_exposure", "eos2_attempt_link", "eos2_step", "eos2_plan", "week1_transfer_attempt", "week1_transfer_session", "week1_progress", "vocabulary_diagnosis", "vocabulary_attempt", "vocabulary_plan_item", "vocabulary_source"] {
                try db.execute(sql: "DROP TABLE \(t)")
            }
            try db.execute(sql: "DELETE FROM grdb_migrations WHERE identifier IN ('v3_vocabulary', 'v4_week1_and_attempt_drafts', 'v5_eos2_plan_and_evidence')")
            try db.execute(sql: "UPDATE app_meta SET value = '2' WHERE key = 'schema_version'")
        }
        db.close()
        let reopened = try UserDatabase(url: dbURL)
        XCTAssertEqual(UserDatabase.currentSchemaVersion, 5)
        XCTAssertEqual(reopened.preference("keep_me"), "v2")
        XCTAssertEqual(reopened.permission("ai.text")?.value, "1")
        let versions2 = try reopened.queue.read { db in try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations ORDER BY rowid") }
        XCTAssertEqual(Set(versions2), Set(["v1_initial", "v2_wordbook", "v3_vocabulary", "v4_week1_and_attempt_drafts", "v5_eos2_plan_and_evidence"]))
        XCTAssertEqual(try reopened.queue.read { db in try String.fetchOne(db, sql: "SELECT value FROM app_meta WHERE key = 'schema_version'") }, "5")
        let tables2 = try reopened.queue.read { db in try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type = 'table'") }
        for t in ["vocabulary_source", "vocabulary_plan_item", "vocabulary_attempt", "vocabulary_diagnosis"] {
            XCTAssertTrue(tables2.contains(t), "missing \(t)")
        }
        reopened.close()
    }

    func testVocabularyBackupRestoreAndClear() throws {
        let root = tempRoot()
        let eng = try EnglishOSEngine(root: root, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: VocabTestSupport.dictionaryPackURL, vocabularyCatalogURL: VocabTestSupport.catalogURL)
        let d0 = VocabTestSupport.date(0)
        let plan = try XCTUnwrap(eng.vocabulary.ensureDefaultPlan())
        XCTAssertEqual(plan.planId, "week1")
        let c = try XCTUnwrap(eng.vocabulary.catalog.candidates.first { $0.headword == "sorry" })
        let sense = try XCTUnwrap(c.senses.first)
        let task = eng.vocabulary.makeTask(candidate: c, sense: sense, taskType: .recognition, kind: "learn", catalog: eng.catalog, isNew: true, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "新词")
        let start = try eng.vocabulary.startAttempt(task: task, catalog: eng.catalog, now: d0)
        _ = try eng.vocabulary.submitAttempt(attemptId: start.attemptId, answer: start.options[try XCTUnwrap(start.correctIndex)], catalog: eng.catalog, now: d0)
        _ = eng.vocabulary.addFavoriteMeaning(wordId: c.wordId, meaningId: sense.meaningId, title: c.headword, subtitle: sense.cn, sourceKind: "vocab", sourceId: c.candidateId, now: d0)
        eng.vocabulary.saveNote(meaningId: sense.meaningId, body: "首周第一天", now: d0)
        _ = eng.vocabulary.recordDiagnosis(items: [], listening: [:], reading: [:], now: d0)

        let backup = try eng.exportBackup(now: d0)
        XCTAssertEqual(backup.manifest.schemaVersion, 5)
        // 备份后切换计划并再产生一条记录
        _ = eng.vocabulary.activatePlan(presetId: "core500")
        let c2 = try XCTUnwrap(eng.vocabulary.catalog.candidates.first { $0.headword == "repeat" })
        let s2 = try XCTUnwrap(c2.senses.first)
        let task2 = eng.vocabulary.makeTask(candidate: c2, sense: s2, taskType: .recognition, kind: "learn", catalog: eng.catalog, isNew: true, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "新词")
        let start2 = try eng.vocabulary.startAttempt(task: task2, catalog: eng.catalog, now: d0)
        _ = try eng.vocabulary.submitAttempt(attemptId: start2.attemptId, answer: "错误", catalog: eng.catalog, now: d0)
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.planId, "core500")

        let restored = try eng.restoreBackup(url: backup.url, sourceName: backup.fileName, now: d0)
        XCTAssertTrue(restored.success)
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.planId, "week1")
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.totalItems, 60)
        XCTAssertEqual(eng.vocabulary.favoriteMeanings().count, 1)
        XCTAssertEqual(eng.vocabulary.noteBody(meaningId: sense.meaningId), "首周第一天")
        XCTAssertEqual(eng.vocabulary.latestDiagnosis()?.takenAt ?? 0, d0.timeIntervalSince1970)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: sense.meaningId, ability: "reading")?.level, .initialIndependent)
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: s2.meaningId, ability: "reading"))
        XCTAssertTrue(eng.packs.activationRows(status: "active").contains { $0.packId == "VOCAB-CORE" })

        try eng.clearPersonalData(now: d0)
        XCTAssertNil(eng.vocabulary.currentPlanInfo())
        XCTAssertTrue(eng.vocabulary.favoriteMeanings().isEmpty)
        XCTAssertTrue(eng.vocabulary.noteRows().isEmpty)
        XCTAssertNil(eng.vocabulary.latestDiagnosis())
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: sense.meaningId, ability: "reading"))
        XCTAssertTrue(eng.vocabulary.activeMeaningReviewTasks().isEmpty)
        XCTAssertEqual(eng.vocabulary.growthReport(days: 30, catalog: eng.catalog, now: d0).totalValid, 0)
        XCTAssertTrue(eng.packs.activationRows(status: "active").contains { $0.packId == "VOCAB-CORE" })
        XCTAssertTrue(eng.packs.activationRows(status: "active").contains { $0.packId == "B01" })
    }

    func testRestoreV2BackupMigratesAndKeepsLegacyState() throws {
        let root = tempRoot()
        // 造一份 schema v2 的备份（不含 v3 词汇表）
        let srcDir = tempRoot().appendingPathComponent("legacy-src", isDirectory: true)
        try FileManager.default.createDirectory(at: srcDir, withIntermediateDirectories: true)
        let legacyURL = srcDir.appendingPathComponent("english_user.db")
        let legacy = try UserDatabase(url: legacyURL)
        legacy.setPreference("legacy_pref", "from_v2")
        try legacy.queue.write { db in
            for t in ["eos2_resume", "eos2_exposure", "eos2_attempt_link", "eos2_step", "eos2_plan", "week1_transfer_attempt", "week1_transfer_session", "week1_progress", "vocabulary_diagnosis", "vocabulary_attempt", "vocabulary_plan_item", "vocabulary_source"] {
                try db.execute(sql: "DROP TABLE \(t)")
            }
            try db.execute(sql: "DELETE FROM grdb_migrations WHERE identifier IN ('v3_vocabulary', 'v4_week1_and_attempt_drafts', 'v5_eos2_plan_and_evidence')")
            try db.execute(sql: "UPDATE app_meta SET value = '2' WHERE key = 'schema_version'")
        }
        legacy.close()
        let manifest = BackupManifest(formatVersion: 1, createdAt: 1000, schemaVersion: 2, appVersion: "1.0.0", records: 0, favoritesAndNotes: 0, dueReviews: 0, packs: [], includesCredentials: false)
        try JSONCoding.encode(manifest).write(to: srcDir.appendingPathComponent("manifest.json"))
        let backupURL = tempRoot().appendingPathComponent("legacy-v2.englishbackup")
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        p.arguments = ["-c", "-k", "--norsrc", srcDir.path, backupURL.path]
        try p.run()
        p.waitUntilExit()
        XCTAssertEqual(p.terminationStatus, 0)

        let eng = try EnglishOSEngine(root: root, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: VocabTestSupport.dictionaryPackURL, vocabularyCatalogURL: VocabTestSupport.catalogURL)
        let preview = eng.previewBackup(url: backupURL)
        XCTAssertTrue(preview.valid, "\(preview.issues)")
        let result = try eng.restoreBackup(url: backupURL, sourceName: "legacy-v2.englishbackup", now: VocabTestSupport.date(0))
        XCTAssertTrue(result.success)
        XCTAssertEqual(eng.userDB.preference("legacy_pref"), "from_v2")
        XCTAssertEqual(eng.vocabulary.currentPlanInfo(), nil)
        XCTAssertTrue(eng.vocabulary.favoriteMeanings().isEmpty)
        // 恢复后源库已升级到 v3，新表可正常写入
        _ = eng.vocabulary.ensureDefaultPlan()
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.totalItems, 60)
    }
}
