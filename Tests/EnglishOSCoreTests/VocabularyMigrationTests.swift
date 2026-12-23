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
        XCTAssertEqual(UserDatabase.currentSchemaVersion, 6)
        let versions = try db.queue.read { db in try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations ORDER BY rowid") }
        XCTAssertEqual(versions, ["v1_initial", "v2_wordbook", "v3_vocabulary", "v4_week1_and_attempt_drafts", "v5_eos2_plan_and_evidence", "v6_stage_learning"])
        let tables = try db.queue.read { db in try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type = 'table'") }
        for t in ["vocabulary_source", "vocabulary_plan_item", "vocabulary_attempt", "vocabulary_diagnosis", "user_word", "word_study_attempt"] {
            XCTAssertTrue(tables.contains(t), "missing \(t)")
        }
        // 模拟从 v2 升级：保留偏好/权限，移除 v3/v4/v5/v6 表与迁移记录
        db.setPreference("keep_me", "v2")
        _ = db.setPermission("ai.text", value: "1")
        try db.queue.write { db in
            for t in ["stage_check_session", "stage_attempt", "stage_section_progress", "stage_gate_state", "stage_profile", "eos2_resume", "eos2_exposure", "eos2_attempt_link", "eos2_step", "eos2_plan", "week1_transfer_attempt", "week1_transfer_session", "week1_progress", "vocabulary_diagnosis", "vocabulary_attempt", "vocabulary_plan_item", "vocabulary_source"] {
                try db.execute(sql: "DROP TABLE \(t)")
            }
            try db.execute(sql: "DELETE FROM grdb_migrations WHERE identifier IN ('v3_vocabulary', 'v4_week1_and_attempt_drafts', 'v5_eos2_plan_and_evidence', 'v6_stage_learning')")
            try db.execute(sql: "UPDATE app_meta SET value = '2' WHERE key = 'schema_version'")
        }
        db.close()
        let reopened = try UserDatabase(url: dbURL)
        XCTAssertEqual(UserDatabase.currentSchemaVersion, 6)
        XCTAssertEqual(reopened.preference("keep_me"), "v2")
        XCTAssertEqual(reopened.permission("ai.text")?.value, "1")
        let versions2 = try reopened.queue.read { db in try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations ORDER BY rowid") }
        XCTAssertEqual(Set(versions2), Set(["v1_initial", "v2_wordbook", "v3_vocabulary", "v4_week1_and_attempt_drafts", "v5_eos2_plan_and_evidence", "v6_stage_learning"]))
        XCTAssertEqual(try reopened.queue.read { db in try String.fetchOne(db, sql: "SELECT value FROM app_meta WHERE key = 'schema_version'") }, "6")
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
        XCTAssertEqual(backup.manifest.formatVersion, 1)
        XCTAssertEqual(backup.manifest.schemaVersion, UserDatabase.currentSchemaVersion)
        let preview = eng.previewBackup(url: backup.url)
        XCTAssertTrue(preview.valid, "\(preview.issues)")
        // 备份后切换计划并再产生一条记录
        _ = eng.vocabulary.activatePlan(presetId: "core500")
        let c2 = try XCTUnwrap(eng.vocabulary.catalog.candidates.first { $0.headword == "repeat" })
        let s2 = try XCTUnwrap(c2.senses.first)
        let task2 = eng.vocabulary.makeTask(candidate: c2, sense: s2, taskType: .recognition, kind: "learn", catalog: eng.catalog, isNew: true, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "新词")
        let start2 = try eng.vocabulary.startAttempt(task: task2, catalog: eng.catalog, now: d0)
        _ = try eng.vocabulary.submitAttempt(attemptId: start2.attemptId, answer: "错误", catalog: eng.catalog, now: d0)
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.planId, "core500")

        var credentialClears = 0
        let restored = try BackupService.restoreBackup(url: backup.url, sourceName: backup.fileName, userDB: eng.userDB, packs: eng.packs, now: d0) {
            credentialClears += 1
        }
        XCTAssertTrue(restored.success)
        XCTAssertEqual(credentialClears, 1)
        let rollback = try XCTUnwrap(restored.rollbackBackupPath)
        XCTAssertTrue(eng.previewBackup(url: rollback).valid)
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.planId, "week1")
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.totalItems, 60)
        XCTAssertEqual(eng.vocabulary.favoriteMeanings().count, 1)
        XCTAssertEqual(eng.vocabulary.noteBody(meaningId: sense.meaningId), "首周第一天")
        XCTAssertEqual(eng.vocabulary.latestDiagnosis()?.takenAt ?? 0, d0.timeIntervalSince1970)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: sense.meaningId, ability: "reading")?.level, .initialIndependent)
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: s2.meaningId, ability: "reading"))
        XCTAssertTrue(eng.packs.activationRows(status: "active").contains { $0.packId == "VOCAB-CORE" })

        try BackupService.clearPersonalData(userDB: eng.userDB, packs: eng.packs, now: d0) {
            credentialClears += 1
        }
        XCTAssertEqual(credentialClears, 2)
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

    // M6-01 / U09 / R14
    func testRestoreV2BackupMigratesAndKeepsLegacyState() throws {
        let legacy = try DatabaseQueue()
        try UserDatabase.migrate(queue: legacy, upTo: "v2_wordbook")
        try legacy.write { db in
            try db.execute(sql: "INSERT INTO app_meta(key, value) VALUES ('schema_version', '2')")
            try db.execute(sql: "INSERT INTO preference(key, value, updated_at) VALUES ('legacy_pref', 'from_v2', 1000)")
            try db.execute(sql: """
                INSERT INTO user_word(word_id, lemma, lemma_key, meaning, created_at, updated_at)
                VALUES ('uw.legacy', 'hello', 'hello', '你好', 1000, 1000)
                """)
        }
        let backupURL = try archiveSnapshot(legacy, manifest: manifest(schemaVersion: 2))
        let eng = try EnglishOSEngine(root: tempRoot(), builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: VocabTestSupport.dictionaryPackURL, vocabularyCatalogURL: VocabTestSupport.catalogURL)
        let preview = eng.previewBackup(url: backupURL)
        XCTAssertTrue(preview.valid, "\(preview.issues)")
        XCTAssertEqual(preview.manifest?.formatVersion, 1)
        XCTAssertEqual(preview.manifest?.schemaVersion, 2)
        let result = try BackupService.restoreBackup(url: backupURL, userDB: eng.userDB, packs: eng.packs, now: VocabTestSupport.date(0), clearOnlineKey: {})
        XCTAssertTrue(result.success)
        XCTAssertEqual(eng.userDB.preference("legacy_pref"), "from_v2")
        XCTAssertEqual(eng.wordbook.userWord(wordId: "uw.legacy")?.meaning, "你好")
        XCTAssertNil(eng.vocabulary.currentPlanInfo())
        XCTAssertTrue(eng.vocabulary.favoriteMeanings().isEmpty)
        _ = eng.vocabulary.ensureDefaultPlan()
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.totalItems, 60)
        // 恢复阶段的迁移只发生在暂存库，不改写原备份。
        XCTAssertEqual(eng.previewBackup(url: backupURL), preview)
    }

    func testRestoreKeepsClassicOpenDraftAndKeepsModelConsentOff() throws {
        let source = try EnglishOSEngine(root: tempRoot(), builtinPackURL: VocabTestSupport.starterPackURL)
        let now = VocabTestSupport.date(0)
        let (start, question) = try source.startAttempt(questionId: "q.b01_01.l1", sessionKind: .check, now: now)
        let breakpoint = Breakpoint(attemptId: start.started.attemptId, questionId: question.id, lessonId: question.lessonId,
                                    kind: question.kind.rawValue, startedAt: now.timeIntervalSince1970, localDay: DayClock.dayKey(for: now),
                                    helpKinds: [], selected: [1], draftText: "draft", playCount: 1, sessionKind: SessionKind.check.rawValue,
                                    route: "lesson", reviewTaskId: nil, hintLevel: 0, subtitleMode: "off")
        source.learning.saveBreakpoint(breakpoint)
        source.userDB.setPreference("v2_budget", "15")
        source.userDB.setPreference("appearance", "dark")
        source.userDB.setPreference(V2Teacher.aiSwitchKey, "1")
        source.userDB.setPreference(V2Teacher.sendLearnerTextKey, "1")
        _ = source.userDB.setPermission("ai.text", value: "1")
        let archive = try source.exportBackup(now: now)

        let target = try makeRestoreTarget()
        let restored = try BackupService.restoreBackup(url: archive.url, userDB: target.userDB, packs: target.packs, now: now, clearOnlineKey: {})
        XCTAssertTrue(restored.success)
        XCTAssertEqual(target.learning.loadBreakpoint(), breakpoint)
        XCTAssertNil(target.learning.attempt(attemptId: breakpoint.attemptId)?.submittedAt)
        XCTAssertNotNil(target.learning.attempt(attemptId: breakpoint.attemptId))
        XCTAssertEqual(target.userDB.preference("v2_budget"), "15")
        XCTAssertEqual(target.userDB.preference("appearance"), "dark")
        XCTAssertFalse(target.userDB.boolPreference(V2Teacher.aiSwitchKey, default: false))
        XCTAssertFalse(target.userDB.boolPreference(V2Teacher.sendLearnerTextKey, default: false))
        XCTAssertNotEqual(target.userDB.permission("ai.text")?.value, "1")
    }

    func testRejectsUnsupportedBackupVersionsWithoutChangingTarget() throws {
        let target = try makeRestoreTarget()
        let source = try UserDatabase(url: tempRoot().appendingPathComponent("english_user.db"))
        let cases = [
            (manifest(formatVersion: 2), "不支持备份格式版本 2"),
            (manifest(formatVersion: 0), "不支持备份格式版本 0"),
            (manifest(schemaVersion: UserDatabase.currentSchemaVersion + 1), "来自更新版本的客户端"),
            (manifest(schemaVersion: 0), "备份结构版本 0 无效")
        ]
        for (manifest, issue) in cases {
            let url = try archiveSnapshot(source.queue, manifest: manifest)
            try assertRejectedBackup(url, issue: issue, target: target)
        }
    }

    func testRejectsInconsistentBackupSnapshotsWithoutChangingTarget() throws {
        let target = try makeRestoreTarget()
        let cases = [
            ("UPDATE app_meta SET value = '999' WHERE key = 'schema_version'", "结构版本与清单不一致"),
            ("DELETE FROM grdb_migrations WHERE identifier = 'v5_eos2_plan_and_evidence'", "迁移记录与结构版本不一致"),
            ("ALTER TABLE note RENAME COLUMN body TO different_body", "note 表结构不一致")
        ]
        for (sql, issue) in cases {
            let source = try UserDatabase(url: tempRoot().appendingPathComponent("english_user.db"))
            try source.queue.write { db in try db.execute(sql: sql) }
            XCTAssertEqual(try source.queue.read { db in try String.fetchOne(db, sql: "PRAGMA integrity_check") }, "ok")
            let url = try archiveSnapshot(source.queue, manifest: manifest())
            try assertRejectedBackup(url, issue: issue, target: target)
        }
    }

    func testInstalledV2PreviewAudioHealthAndRepair() throws {
        let engine = try EnglishOSEngine(root: tempRoot(), builtinPackURL: VocabTestSupport.starterPackURL)
        let packURL = VocabTestSupport.projectRoot.appendingPathComponent("App/Resources/V2Preview.eospack")
        func offline() -> OfflineReadiness {
            OfflineChecker.check(catalog: engine.catalog, learning: engine.learning, packs: engine.packs, aiReady: true, aiDetail: "")
        }
        XCTAssertFalse(offline().items.contains { $0.id == "v2_preview" })
        let install = try engine.packs.installPack(from: packURL)
        XCTAssertEqual(install.packId, PackManager.v2PreviewPackId)
        let active = engine.packs.activationRows(status: "active")
        let pack = try XCTUnwrap(engine.catalog.packs.first { $0.activation.packId == install.packId })
        let question = try XCTUnwrap(engine.catalog.question(id: "q.eos2.u02.s01"))
        XCTAssertEqual(question.status, "editorial-preview")
        let audioID = try XCTUnwrap(question.payload.audioId)
        let media = try XCTUnwrap(pack.database.media(id: audioID))
        let installedAudio = pack.database.mediaFileURL(relPath: media.relPath)
        var audio = try Data(contentsOf: installedAudio)

        let healthy = offline()
        XCTAssertEqual(healthy.items.first { $0.id == "v2_preview" }?.status, .ready)
        XCTAssertFalse(healthy.bannerIsWarning, "\(healthy.items)")
        try FileManager.default.removeItem(at: installedAudio)
        XCTAssertNil(engine.catalog.mediaFileURL(id: audioID))
        let missing = offline()
        XCTAssertEqual(missing.items.first { $0.id == "v2_preview" }?.status, .needsRepair)
        XCTAssertEqual(missing.missingRequiredCount, 1)
        XCTAssertTrue(missing.bannerIsWarning)

        audio[audio.startIndex] = try XCTUnwrap(audio.first) ^ 0xFF
        try audio.write(to: installedAudio)
        XCTAssertNotNil(engine.catalog.mediaFileURL(id: audioID), "同大小坏文件仍能通过存在性检查")
        let corrupt = offline()
        XCTAssertEqual(corrupt.items.first { $0.id == "v2_preview" }?.status, .needsRepair)
        XCTAssertEqual(corrupt.items.first { $0.id == "course_B01" }?.status, .ready)
        XCTAssertEqual(corrupt.missingRequiredCount, 1)
        XCTAssertTrue(corrupt.bannerIsWarning)
        XCTAssertEqual(engine.packs.activationRows(status: "active"), active, "检查不得切换课包代次")

        engine.packs.activateBundledIfNeeded(from: packURL)
        XCTAssertEqual(engine.packs.activationRows(status: "active").first { $0.packId == install.packId }?.generation, install.generation + 1)
        let repaired = offline()
        XCTAssertEqual(repaired.items.first { $0.id == "v2_preview" }?.status, .ready)
        XCTAssertFalse(repaired.bannerIsWarning, "\(repaired.items)")
    }

    private func manifest(formatVersion: Int = 1, schemaVersion: Int = UserDatabase.currentSchemaVersion) -> BackupManifest {
        BackupManifest(formatVersion: formatVersion, createdAt: 1000, schemaVersion: schemaVersion, appVersion: "1.0.0", records: 0, favoritesAndNotes: 0, dueReviews: 0, packs: [])
    }

    private func archiveSnapshot(_ queue: DatabaseQueue, manifest: BackupManifest) throws -> URL {
        let root = tempRoot()
        let payload = root.appendingPathComponent("snapshot", isDirectory: true)
        try FileManager.default.createDirectory(at: payload, withIntermediateDirectories: true)
        try queue.vacuum(into: payload.appendingPathComponent("english_user.db").path)
        try JSONCoding.encode(manifest).write(to: payload.appendingPathComponent("manifest.json"))
        let archive = root.appendingPathComponent("synthetic.englishbackup")
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-c", "-k", "--norsrc", payload.path, archive.path]
        try process.run()
        process.waitUntilExit()
        XCTAssertEqual(process.terminationStatus, 0)
        return archive
    }

    private func makeRestoreTarget() throws -> EnglishOSEngine {
        let target = try EnglishOSEngine(root: tempRoot(), builtinPackURL: VocabTestSupport.starterPackURL)
        target.userDB.setPreference("retained", "target")
        _ = target.userDB.setPermission("ai.text", value: "1")
        target.learning.saveNote(refKind: "word", refId: "w.check", body: "local note")
        let now = VocabTestSupport.date(0)
        let (attempt, _) = try target.startAttempt(questionId: "q.b01_01.l1", sessionKind: .check, now: now)
        _ = try target.submit(attemptId: attempt.started.attemptId, answer: .choice([0]), now: now)
        return target
    }

    private func assertRejectedBackup(_ url: URL, issue: String, target: EnglishOSEngine, file: StaticString = #filePath, line: UInt = #line) throws {
        let packs = target.packs.activationRows()
        let preview = target.previewBackup(url: url)
        XCTAssertFalse(preview.valid, file: file, line: line)
        XCTAssertTrue(preview.issues.joined().contains(issue), "\(preview.issues)", file: file, line: line)
        XCTAssertThrowsError(try BackupService.restoreBackup(url: url, userDB: target.userDB, packs: target.packs, now: VocabTestSupport.date(0), clearOnlineKey: {
            XCTFail("预检拒绝不得清除凭据", file: file, line: line)
        }), file: file, line: line) { error in
            XCTAssertEqual((error as NSError).code, 2, file: file, line: line)
            XCTAssertTrue(error.localizedDescription.contains(issue), "\(error)", file: file, line: line)
        }
        XCTAssertEqual(target.userDB.preference("retained"), "target", file: file, line: line)
        XCTAssertEqual(target.userDB.permission("ai.text")?.value, "1", file: file, line: line)
        XCTAssertEqual(target.learning.noteBody(refKind: "word", refId: "w.check"), "local note", file: file, line: line)
        XCTAssertEqual(target.learning.formalRecords().count, 1, file: file, line: line)
        XCTAssertEqual(target.packs.activationRows(), packs, file: file, line: line)
        XCTAssertTrue(target.backupHistory().isEmpty, file: file, line: line)
        for dir in [target.packs.stagingDirectory, target.packs.backupsDirectory] {
            XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: dir.path).isEmpty, file: file, line: line)
        }
    }
}
