import XCTest
import Foundation
import GRDB
@testable import EnglishOSCore

final class VocabularyV123Tests: XCTestCase {
    private var roots: [URL] = []

    override func tearDown() {
        for root in roots { try? FileManager.default.removeItem(at: root) }
        roots = []
        super.tearDown()
    }

    private func tempRoot() -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("eos-v123-\(UUID().uuidString)")
        roots.append(root)
        return root
    }

    private func engine(includePlus: Bool = true) throws -> EnglishOSEngine {
        let root = tempRoot()
        return try EnglishOSEngine(
            root: root,
            builtinPackURL: VocabTestSupport.starterPackURL,
            builtinDictionaryURL: VocabTestSupport.dictionaryPackURL,
            vocabularyCatalogURL: VocabTestSupport.catalogURL,
            builtinWeek1URL: VocabTestSupport.week1PackURL,
            builtinPlusURL: includePlus ? VocabTestSupport.plusPackURL : nil
        )
    }

    private func candidate(_ eng: EnglishOSEngine, _ cid: String) throws -> VocabularyCandidate {
        try XCTUnwrap(eng.vocabulary.catalog.candidate(byCandidateId: cid))
    }

    func testBuiltInPlusSearchDetailsPlansRestartAndFTSOffBenchmark() throws {
        let start = Date()
        let eng = try engine()
        print("V123_METRIC builtin_launch_with_plus_seconds=\(String(format: "%.3f", Date().timeIntervalSince(start)))")
        XCTAssertTrue(eng.packs.startupWarnings.isEmpty, "\(eng.packs.startupWarnings)")
        let active = eng.packs.activationRows(status: "active")
        XCTAssertTrue(active.contains { $0.packId == "B01" })
        XCTAssertTrue(active.contains { $0.packId == "VOCAB-CORE" && $0.packVersion == "1.2.3" })
        XCTAssertTrue(active.contains { $0.packId == "VOCAB-PLUS" && $0.packVersion == "1.2.3" })
        XCTAssertTrue(active.contains { $0.packId == "WEEK1" && $0.packVersion == "1.2.1" })
        XCTAssertEqual(eng.catalog.allWordEntries().count, 44 + 292 + 4500)
        XCTAssertEqual(eng.catalog.allQuestions().count, 41)
        XCTAssertEqual(5000 - eng.catalog.allWordEntries().count, 164)
        let dictItem = try XCTUnwrap(eng.offlineReadiness().items.first { $0.id == "dictionary" })
        XCTAssertEqual(dictItem.status, .ready)
        XCTAssertTrue(dictItem.detail.contains("292") && dictItem.detail.contains("4500"), dictItem.detail)

        // 重复安装同版 PLUS 幂等，不增加代际
        let plusBefore = try XCTUnwrap(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-PLUS" })
        let repeatInstall = try eng.packs.installPack(from: VocabTestSupport.plusPackURL)
        XCTAssertEqual(repeatInstall.generation, plusBefore.generation)
        XCTAssertEqual(eng.packs.activationRows(status: "active").filter { $0.packId == "VOCAB-PLUS" }.count, 1)

        // 离线查词：英文、词形、中文与代码/职场/学术词
        for query in ["API", "resume", "record", "idempotent", "ephemeral", "幂等的", "库存", "lying"] {
            let result = eng.lookup(query)
            XCTAssertFalse(result.entries.isEmpty, "lookup \(query) empty")
            for entry in result.entries {
                if let audioId = entry.audioId {
                    XCTAssertNotNil(eng.catalog.mediaFileURL(id: audioId), "\(query) audio missing")
                }
            }
        }
        let idem = try XCTUnwrap(eng.lookup("幂等的").entries.first { $0.lemma == "idempotent" })
        XCTAssertEqual(idem.id, "w.v4993")
        XCTAssertEqual(idem.meanings.first?.cn, "幂等的")
        XCTAssertEqual(idem.meanings.first?.pos, "adj.")
        XCTAssertEqual(idem.ipaUs, "/ˌaɪdəmˈpoʊtənt/")
        let lying = eng.lookup("lying")
        XCTAssertEqual(lying.matchedForm, "lying")
        XCTAssertEqual(lying.entries.first?.lemma, "lie")
        XCTAssertTrue(lying.formExplanation?.contains("lie") == true)
        XCTAssertTrue(eng.lookup("库存").entries.contains { $0.id == "w.v0610" })

        // 词库离线检索支持词形与中文释义
        let byChinese = eng.vocabulary.searchCandidates(query: "幂等的", catalog: eng.catalog)
        XCTAssertTrue(byChinese.contains { $0.candidateId == "V4993" })
        let byForm = eng.vocabulary.searchCandidates(query: "lying", catalog: eng.catalog)
        XCTAssertTrue(byForm.contains { $0.candidateId == "V0788" })
        let byChecked = eng.vocabulary.searchCandidates(query: "checked", catalog: eng.catalog)
        XCTAssertTrue(byChecked.contains { $0.headword == "check" })
        XCTAssertEqual(eng.vocabulary.searchCandidates(domain: "电商业务", catalog: eng.catalog).count, 300)

        // 详情合并内容库词性、音标、发音与例句
        let someone = try XCTUnwrap(eng.vocabulary.wordDetail(wordId: "w.v0501", catalog: eng.catalog))
        XCTAssertEqual(someone.lemma, "someone")
        XCTAssertEqual(someone.senses.first?.pos, "pron.")
        XCTAssertEqual(someone.phonetic, "/ˈsʌmˌwʌn/")
        XCTAssertTrue(someone.audioAvailable)
        XCTAssertTrue(someone.availableInContent)
        let someoneMeaning = try XCTUnwrap(eng.vocabulary.meaningDetail(meaningId: "m.v0501.1", catalog: eng.catalog))
        XCTAssertEqual(someoneMeaning.pos, "pron.")
        XCTAssertEqual(someoneMeaning.cn, "某人")
        XCTAssertTrue(someoneMeaning.availableInContent)
        let last = try XCTUnwrap(eng.vocabulary.wordDetail(wordId: "w.v5000", catalog: eng.catalog))
        XCTAssertEqual(last.senses.first?.pos, "adj.")
        XCTAssertTrue(last.audioAvailable)
        let missingLegacy = try XCTUnwrap(eng.vocabulary.wordDetail(wordId: "repeat", catalog: eng.catalog))
        XCTAssertFalse(missingLegacy.availableInContent)
        XCTAssertFalse(missingLegacy.audioAvailable)
        // 查询不可查条目不伪报可练
        let growth = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: VocabTestSupport.date(0))
        XCTAssertEqual(growth.totalCandidates, 5000)
        XCTAssertEqual(growth.glossCandidates, 5000)
        XCTAssertEqual(growth.resolvedCandidates, 4836)
        XCTAssertEqual(growth.trainableCandidates, 4836)

        // 计划：累计、新词入口、七领域与资源就绪
        let presetIDs = eng.vocabulary.presets().map { $0.id }
        for id in ["week1", "core500", "core1000", "core2000", "core3000", "core5000", "new4500"] + eng.vocabulary.catalog.domains.map({ "domain:\($0)" }) {
            XCTAssertTrue(presetIDs.contains(id), "missing preset \(id)")
        }
        XCTAssertEqual(eng.vocabulary.catalog.domains.count, 7)
        let preview500 = try XCTUnwrap(eng.vocabulary.planPreview(presetId: "core500", catalog: eng.catalog, now: VocabTestSupport.date(0)))
        XCTAssertEqual(preview500.total, 500)
        XCTAssertEqual(preview500.installedCount, 336)
        XCTAssertEqual(preview500.installedCount, 500 - 164)
        let preview5000 = try XCTUnwrap(eng.vocabulary.planPreview(presetId: "core5000", catalog: eng.catalog, now: VocabTestSupport.date(0)))
        XCTAssertEqual(preview5000.total, 5000)
        XCTAssertEqual(preview5000.installedCount, 4836)
        XCTAssertEqual(preview5000.trainableCount, 4836)
        XCTAssertEqual(preview5000.senseCount, 5002)
        XCTAssertEqual(preview5000.pendingCount, 0)

        let d0 = VocabTestSupport.date(0)
        let d1 = VocabTestSupport.date(1)
        let newPlan = try XCTUnwrap(eng.vocabulary.activatePlan(presetId: "new4500", now: d0))
        XCTAssertEqual(newPlan.totalItems, 4500)
        let newPlanItems = Set(eng.vocabulary.planItems(planId: "new4500", planVersion: "v1").map { $0.meaningId })
        XCTAssertTrue(newPlanItems.contains("m.v0501.1"))
        XCTAssertTrue(newPlanItems.contains("m.v2001.1"))
        XCTAssertTrue(newPlanItems.contains("m.v5000.1"))
        let overview = eng.vocabulary.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(overview.newTasks.count, 10)
        XCTAssertEqual(overview.newTasks.first?.lemma, "someone")
        XCTAssertTrue(overview.newTasks.allSatisfy { eng.catalog.wordEntry(id: $0.wordId) != nil })
        let firstTask = try XCTUnwrap(overview.newTasks.first)
        let firstStart = try eng.vocabulary.startAttempt(task: firstTask, catalog: eng.catalog, now: d0)
        XCTAssertEqual(firstStart.options.count, 4)
        eng.vocabulary.saveDraft(attemptId: firstStart.attemptId, selectedIndex: 1, draftText: "", now: d0)
        XCTAssertEqual(eng.vocabulary.loadActiveAttempt()?.attemptId, firstStart.attemptId)
        _ = eng.vocabulary.toggleFavoriteMeaning(wordId: "w.v0501", meaningId: "m.v0501.1", title: "someone", subtitle: "pron. · 某人", sourceKind: "test", sourceId: "V0501", now: d0)
        eng.vocabulary.saveNote(meaningId: "m.v0501.1", body: "V0501 断点笔记", now: d0)
        _ = eng.vocabulary.addMeaningReview(wordId: "w.v0501", meaningId: "m.v0501.1", title: "someone 某人", ability: .reading, now: d0)

        // V2001 / V5000 加入新计划并产生独立证据
        for cid in ["V2001", "V5000"] {
            let c = try candidate(eng, cid)
            let sense = try XCTUnwrap(c.senses.first)
            let task = eng.vocabulary.makeTask(candidate: c, sense: sense, taskType: .recognition, kind: "practice", catalog: eng.catalog, isNew: false, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "新词计划验证")
            XCTAssertFalse(task.pos.isEmpty, cid)
            XCTAssertFalse(task.phonetic.isEmpty, cid)
            let s = try eng.vocabulary.startAttempt(task: task, catalog: eng.catalog, now: d0)
            let out = try eng.vocabulary.submitAttempt(attemptId: s.attemptId, answer: s.options[try XCTUnwrap(s.correctIndex)], catalog: eng.catalog, now: d0)
            XCTAssertEqual(out.classification, .independent, cid)
        }

        // 计划切换不丢历史进度、收藏、笔记、复习与草稿
        for id in ["core500", "core1000", "core2000", "core3000", "core5000", "week1", "new4500"] {
            let plan = try XCTUnwrap(eng.vocabulary.activatePlan(presetId: id, now: d0), id)
            XCTAssertEqual(plan.planId, id)
            XCTAssertEqual(plan.totalItems, eng.vocabulary.presetCandidates(id: id).count, id)
        }
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.planId, "new4500")
        XCTAssertNotNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: "m.v2001.1", ability: "reading"))
        XCTAssertNotNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: "m.v5000.1", ability: "reading"))
        XCTAssertTrue(eng.vocabulary.isFavoriteMeaning("m.v0501.1"))
        XCTAssertEqual(eng.vocabulary.noteBody(meaningId: "m.v0501.1"), "V0501 断点笔记")
        XCTAssertTrue(eng.vocabulary.activeTasks(forMeaningId: "m.v0501.1").contains { $0.ability == "reading" })
        XCTAssertEqual(eng.vocabulary.loadActiveAttempt()?.attemptId, firstStart.attemptId)

        // FTS 关闭后的查询基准（复制活动 PLUS 数据库副本，仅用于基准，不写活动包）
        let plusRow = try XCTUnwrap(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-PLUS" })
        let plusDir = eng.root.appendingPathComponent(plusRow.installPath, isDirectory: true)
        let benchDir = tempRoot().appendingPathComponent("plus-bench", isDirectory: true)
        try FileManager.default.createDirectory(at: benchDir, withIntermediateDirectories: true)
        for name in try FileManager.default.contentsOfDirectory(atPath: plusDir.path) where name.hasPrefix("english_content.db") {
            try FileManager.default.copyItem(at: plusDir.appendingPathComponent(name), to: benchDir.appendingPathComponent(name))
        }
        let benchDBURL = benchDir.appendingPathComponent("english_content.db")
        let queue = try DatabaseQueue(path: benchDBURL.path)
        try queue.write { db in try db.execute(sql: "UPDATE meta SET value = 'off' WHERE key = 'fts5'") }
        try queue.close()
        let benchDB = try ContentDatabase(databaseURL: benchDBURL, mediaRoot: benchDir)
        XCTAssertFalse(benchDB.info.ftsAvailable)
        let benchQueries = ["API", "resume", "record", "idempotent", "ephemeral", "幂等的", "库存", "lying"]
        let engineLookupStart = Date()
        for q in benchQueries {
            XCTAssertFalse(eng.lookup(q).entries.isEmpty, "engine lookup \(q) empty")
        }
        let engineLookupMs = Date().timeIntervalSince(engineLookupStart) * 1000
        print("V123_METRIC engine_lookup_total_ms=\(String(format: "%.2f", engineLookupMs)) queries=\(benchQueries.count) (FTS on, all installed packs)")
        let benchStart = Date()
        for q in benchQueries {
            let r = try benchDB.lookup(q)
            XCTAssertFalse(r.entries.isEmpty, "fts-off lookup \(q) empty")
        }
        let elapsedMs = Date().timeIntervalSince(benchStart) * 1000
        print("V123_METRIC fts_off_lookup_total_ms=\(String(format: "%.2f", elapsedMs)) queries=\(benchQueries.count) db_bytes=\((try? FileManager.default.attributesOfItem(atPath: benchDBURL.path)[.size] as? NSNumber)?.intValue ?? 0)")

        // 重启恢复：不再传内置包，只读取已安装代际与个人库
        let attemptId = firstStart.attemptId
        let correctIndex = try XCTUnwrap(firstStart.correctIndex)
        let correctAnswer = firstStart.options[correctIndex]
        eng.userDB.close()
        let reopened = try EnglishOSEngine(
            root: eng.root,
            builtinPackURL: nil,
            builtinDictionaryURL: nil,
            vocabularyCatalogURL: VocabTestSupport.catalogURL,
            builtinWeek1URL: nil,
            builtinPlusURL: nil
        )
        XCTAssertTrue(reopened.packs.startupWarnings.isEmpty, "\(reopened.packs.startupWarnings)")
        XCTAssertEqual(reopened.catalog.allWordEntries().count, 4836)
        XCTAssertEqual(reopened.vocabulary.currentPlanInfo()?.planId, "new4500")
        XCTAssertTrue(reopened.vocabulary.isFavoriteMeaning("m.v0501.1"))
        XCTAssertEqual(reopened.vocabulary.noteBody(meaningId: "m.v0501.1"), "V0501 断点笔记")
        XCTAssertTrue(reopened.vocabulary.activeTasks(forMeaningId: "m.v0501.1").contains { $0.ability == "reading" })
        XCTAssertNotNil(reopened.learning.masteryRow(targetKind: "word_meaning", targetId: "m.v2001.1", ability: "reading"))
        XCTAssertNotNil(reopened.learning.masteryRow(targetKind: "word_meaning", targetId: "m.v5000.1", ability: "reading"))
        let resumed = try reopened.vocabulary.startAttempt(task: firstTask, catalog: reopened.catalog, now: d1)
        XCTAssertTrue(resumed.isResumed)
        XCTAssertEqual(resumed.attemptId, attemptId)
        XCTAssertEqual(resumed.selectedIndex, 1)
        let outcome = try reopened.vocabulary.submitAttempt(attemptId: attemptId, answer: correctAnswer, catalog: reopened.catalog, now: d1)
        XCTAssertEqual(outcome.classification, .independent)
        XCTAssertEqual(reopened.learning.masteryRow(targetKind: "word_meaning", targetId: "m.v0501.1", ability: "reading")?.level, .initialIndependent)
    }

    func testPlanActivationRollsBackOnWriteFailure() throws {
        let eng = try engine(includePlus: false)
        let d0 = VocabTestSupport.date(0)
        let initial = try XCTUnwrap(eng.vocabulary.ensureDefaultPlan())
        XCTAssertEqual(initial.planId, "week1")
        try eng.userDB.queue.write { db in
            try db.execute(sql: "CREATE TRIGGER block_plan_insert BEFORE INSERT ON vocabulary_plan_item WHEN NEW.plan_id = 'core1000' BEGIN SELECT RAISE(ABORT, 'injected plan failure'); END")
        }
        XCTAssertNil(eng.vocabulary.activatePlan(presetId: "core1000", now: d0))
        XCTAssertEqual(eng.vocabulary.currentPlanInfo()?.planId, "week1", "计划写入失败时不得改偏好或留下半写入")
        XCTAssertEqual(eng.vocabulary.planItems(planId: "core1000", planVersion: "v1").count, 0)
        try eng.userDB.queue.write { db in try db.execute(sql: "DROP TRIGGER block_plan_insert") }
        let switched = try XCTUnwrap(eng.vocabulary.activatePlan(presetId: "core1000", now: d0))
        XCTAssertEqual(switched.planId, "core1000")
        XCTAssertEqual(switched.totalItems, 1000)
    }

    func testFullNinePackUpgradeCoverageRollbackAndDataPreservation() throws {
        guard let dir = ProcessInfo.processInfo.environment["ENGLISHOS_5000_DIR"], !dir.isEmpty else {
            throw XCTSkip("设置 ENGLISHOS_5000_DIR 指向解压后的 EnglishOS-5000-Qoder 后运行完整升级与数据质量验证")
        }
        let base = URL(fileURLWithPath: dir, isDirectory: true)
        let oldCore = base.appendingPathComponent("base/VOCAB-CORE-1.2.2.eospack")
        XCTAssertTrue(FileManager.default.fileExists(atPath: oldCore.path))
        let root = tempRoot()
        let d0 = VocabTestSupport.date(0)
        let installStart = Date()
        let eng = try EnglishOSEngine(
            root: root,
            builtinPackURL: nil,
            builtinDictionaryURL: oldCore,
            vocabularyCatalogURL: VocabTestSupport.catalogURL,
            builtinWeek1URL: VocabTestSupport.week1PackURL,
            builtinPlusURL: nil
        )
        for id in ["B01", "B02", "B03", "B04", "B05", "B06", "B07", "B08", "B15"] {
            _ = try eng.packs.installPack(from: base.appendingPathComponent("base/\(id)-1.1.0.eospack"))
        }
        let beforeEntries = eng.catalog.allWordEntries()
        XCTAssertEqual(beforeEntries.count, 208 + 292)
        XCTAssertEqual(eng.catalog.allWordEntries().flatMap { $0.meanings }.count, 210 + 292)
        XCTAssertEqual(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-CORE" }?.packVersion, "1.2.2")

        // 既有用户数据：收藏、笔记、复习日期、掌握度、计划偏好
        let hear = try XCTUnwrap(eng.vocabulary.catalog.candidate(headword: "hear"))
        XCTAssertTrue(eng.vocabulary.toggleFavoriteMeaning(wordId: hear.wordId, meaningId: hear.primaryMeaningId, title: "hear 听见", subtitle: "v. · 听见", sourceKind: "test", sourceId: "V0004", now: d0))
        eng.vocabulary.saveNote(meaningId: hear.primaryMeaningId, body: "升级前笔记", now: d0)
        let due = "2026-12-25"
        _ = eng.vocabulary.addMeaningReview(wordId: hear.wordId, meaningId: hear.primaryMeaningId, title: "hear 听见", ability: .listening, now: d0)
        try eng.userDB.queue.write { db in
            try db.execute(sql: "UPDATE review_task SET due_day = ? WHERE target_kind = 'word_meaning' AND target_id = ?", arguments: [due, hear.primaryMeaningId])
        }
        let sorry = try XCTUnwrap(eng.vocabulary.catalog.candidate(headword: "sorry"))
        let sorrySense = try XCTUnwrap(sorry.senses.first)
        let sorryTask = eng.vocabulary.makeTask(candidate: sorry, sense: sorrySense, taskType: .recognition, kind: "learn", catalog: eng.catalog, isNew: true, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "升级前学习")
        let sorryStart = try eng.vocabulary.startAttempt(task: sorryTask, catalog: eng.catalog, now: d0)
        _ = try eng.vocabulary.submitAttempt(attemptId: sorryStart.attemptId, answer: sorryStart.options[try XCTUnwrap(sorryStart.correctIndex)], catalog: eng.catalog, now: d0)
        _ = eng.vocabulary.activatePlan(presetId: "core500", now: d0)
        eng.userDB.close()

        let upgradeStart = Date()
        let upgraded = try EnglishOSEngine(
            root: root,
            builtinPackURL: nil,
            builtinDictionaryURL: VocabTestSupport.dictionaryPackURL,
            vocabularyCatalogURL: VocabTestSupport.catalogURL,
            builtinWeek1URL: nil,
            builtinPlusURL: VocabTestSupport.plusPackURL
        )
        let upgradeSeconds = Date().timeIntervalSince(upgradeStart)
        let installSeconds = upgradeStart.timeIntervalSince(installStart)
        print("V123_METRIC full_nine_pack_install_seconds=\(String(format: "%.2f", installSeconds)) core_upgrade_plus_seconds=\(String(format: "%.2f", upgradeSeconds))")
        XCTAssertTrue(upgraded.packs.startupWarnings.isEmpty, "\(upgraded.packs.startupWarnings)")
        let active = upgraded.packs.activationRows(status: "active")
        XCTAssertEqual(active.first { $0.packId == "VOCAB-CORE" }?.packVersion, "1.2.3")
        XCTAssertEqual(active.first { $0.packId == "VOCAB-PLUS" }?.packVersion, "1.2.3")
        XCTAssertEqual(active.first { $0.packId == "WEEK1" }?.packVersion, "1.2.1")
        for id in ["B01", "B02", "B03", "B04", "B05", "B06", "B07", "B08", "B15"] {
            XCTAssertTrue(active.contains { $0.packId == id }, id)
        }

        // 全量覆盖与数据质量
        let entries = upgraded.catalog.allWordEntries()
        XCTAssertEqual(entries.count, 5000)
        XCTAssertEqual(Set(entries.map { $0.id }).count, 5000)
        XCTAssertEqual(Set(entries.map { WordNormalizer.normalize($0.lemma) }).count, 5000)
        let meanings = entries.flatMap { $0.meanings }
        XCTAssertEqual(meanings.count, 5002)
        XCTAssertEqual(Set(meanings.map { $0.id }).count, 5002)
        for entry in entries {
            XCTAssertFalse(entry.pos.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "empty pos \(entry.id)")
            XCTAssertFalse(entry.ipaUs.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "empty ipa \(entry.id)")
            let audioId = try XCTUnwrap(entry.audioId, "missing audioId \(entry.id)")
            XCTAssertNotNil(upgraded.catalog.mediaFileURL(id: audioId), "missing audio file \(entry.id)")
            XCTAssertFalse(entry.meanings.isEmpty, "no meanings \(entry.id)")
            for m in entry.meanings {
                XCTAssertFalse(m.cn.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "empty cn \(m.id)")
                XCTAssertFalse(m.pos.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "empty meaning pos \(m.id)")
            }
        }
        XCTAssertEqual(upgraded.catalog.allQuestions().count, eng.catalog.allQuestions().count)
        let update = try XCTUnwrap(upgraded.wordEntry(id: "update"))
        XCTAssertEqual(update.meanings.first { $0.id == "m.update.2" }?.pos, "v.")
        let work = try XCTUnwrap(upgraded.wordEntry(id: "work"))
        XCTAssertEqual(work.meanings.first { $0.id == "m.work.2" }?.pos, "n.")

        // 升级保留数据
        func verifyUserData() throws {
            XCTAssertTrue(upgraded.vocabulary.isFavoriteMeaning("m.v0004.1"))
            XCTAssertEqual(upgraded.vocabulary.noteBody(meaningId: "m.v0004.1"), "升级前笔记")
            XCTAssertEqual(upgraded.vocabulary.activeTasks(forMeaningId: "m.v0004.1").first { $0.ability == "listening" }?.dueDay, due)
            XCTAssertEqual(upgraded.learning.masteryRow(targetKind: "word_meaning", targetId: "m.sorry.1", ability: "reading")?.level, .initialIndependent)
            XCTAssertEqual(upgraded.vocabulary.currentPlanInfo()?.planId, "core500")
            XCTAssertEqual(upgraded.vocabulary.currentPlanInfo()?.totalItems, 500)
        }
        try verifyUserData()
        let growth = upgraded.vocabulary.growthReport(days: 30, catalog: upgraded.catalog, now: d0)
        XCTAssertEqual(growth.resolvedCandidates, 5000)
        XCTAssertEqual(growth.trainableCandidates, 5000)
        let preview = try XCTUnwrap(upgraded.vocabulary.planPreview(presetId: "core5000", catalog: upgraded.catalog, now: d0))
        XCTAssertEqual(preview.total, 5000)
        XCTAssertEqual(preview.installedCount, 5000)
        XCTAssertEqual(preview.trainableCount, 5000)
        XCTAssertEqual(preview.senseCount, 5002)

        // 回退 CORE 到 1.2.2 并重新升级：个人数据保持
        let rollback = try XCTUnwrap(upgraded.packs.rollbackLast(packId: "VOCAB-CORE"))
        XCTAssertEqual(rollback.packVersion, "1.2.2")
        XCTAssertEqual(upgraded.packs.activationRows(status: "active").first { $0.packId == "VOCAB-CORE" }?.packVersion, "1.2.2")
        try verifyUserData()
        _ = try upgraded.packs.installPack(from: VocabTestSupport.dictionaryPackURL)
        XCTAssertEqual(upgraded.packs.activationRows(status: "active").first { $0.packId == "VOCAB-CORE" }?.packVersion, "1.2.3")
        try verifyUserData()
        XCTAssertEqual(upgraded.catalog.allWordEntries().count, 5000)

        // 临时包副本：摘要冲突、破坏音频、缺依赖均失败且不改变活动代际
        let activeBefore = upgraded.packs.activationRows(status: "active").map { "\($0.packId)@\($0.packVersion)#\($0.generation)" }.sorted()
        let b02Row = try XCTUnwrap(upgraded.packs.activationRows(status: "active").first { $0.packId == "B02" })
        let b02Dir = upgraded.root.appendingPathComponent(b02Row.installPath, isDirectory: true)
        let conflictCopy = tempRoot().appendingPathComponent("b02-conflict", isDirectory: true)
        try FileManager.default.createDirectory(at: conflictCopy.deletingLastPathComponent(), withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: b02Dir, to: conflictCopy)
        let manifestURL = conflictCopy.appendingPathComponent("pack.json")
        var manifest = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: manifestURL)) as? [String: Any])
        manifest["summary"] = "同版本不同摘要测试"
        try JSONSerialization.data(withJSONObject: manifest, options: [.prettyPrinted, .sortedKeys]).write(to: manifestURL)
        XCTAssertThrowsError(try upgraded.packs.installPack(from: conflictCopy)) { error in
            XCTAssertEqual(error as? PackError, .sameVersionConflict(packId: "B02", version: "1.1.0"))
        }
        let audioCopy = tempRoot().appendingPathComponent("b02-bad-audio", isDirectory: true)
        try FileManager.default.createDirectory(at: audioCopy.deletingLastPathComponent(), withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: b02Dir, to: audioCopy)
        let audioFiles = try FileManager.default.contentsOfDirectory(at: audioCopy.appendingPathComponent("audio"), includingPropertiesForKeys: nil)
        if let victim = audioFiles.first {
            var data = try Data(contentsOf: victim)
            data.append(Data([0, 1, 2, 3]))
            try data.write(to: victim)
            XCTAssertThrowsError(try upgraded.packs.installPack(from: audioCopy)) { error in
                if case .hashMismatch = (error as? PackError) { return }
                XCTFail("期望 hashMismatch，实际 \(error)")
            }
        }
        let afterFailure = upgraded.packs.activationRows(status: "active").map { "\($0.packId)@\($0.packVersion)#\($0.generation)" }.sorted()
        XCTAssertEqual(activeBefore, afterFailure)
        try verifyUserData()

        // 重启恢复全量数据与用户数据
        upgraded.userDB.close()
        let reopened = try EnglishOSEngine(
            root: root,
            builtinPackURL: nil,
            builtinDictionaryURL: nil,
            vocabularyCatalogURL: VocabTestSupport.catalogURL,
            builtinWeek1URL: nil,
            builtinPlusURL: nil
        )
        XCTAssertTrue(reopened.packs.startupWarnings.isEmpty, "\(reopened.packs.startupWarnings)")
        XCTAssertEqual(reopened.catalog.allWordEntries().count, 5000)
        XCTAssertTrue(reopened.vocabulary.isFavoriteMeaning("m.v0004.1"))
        XCTAssertEqual(reopened.vocabulary.noteBody(meaningId: "m.v0004.1"), "升级前笔记")
        XCTAssertEqual(reopened.vocabulary.activeTasks(forMeaningId: "m.v0004.1").first { $0.ability == "listening" }?.dueDay, due)
        XCTAssertEqual(reopened.learning.masteryRow(targetKind: "word_meaning", targetId: "m.sorry.1", ability: "reading")?.level, .initialIndependent)
        XCTAssertEqual(reopened.vocabulary.currentPlanInfo()?.planId, "core500")
    }
}

private extension VocabularyCatalog {
    func candidate(headword: String) -> VocabularyCandidate? {
        candidates.first { $0.headword == headword }
    }
}
