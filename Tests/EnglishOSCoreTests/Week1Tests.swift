import XCTest
import Foundation
import GRDB
@testable import EnglishOSCore

final class P0AndWeek1Tests: XCTestCase {
    private var roots: [URL] = []

    override func tearDown() {
        for root in roots { try? FileManager.default.removeItem(at: root) }
        roots = []
        super.tearDown()
    }

    private func engine(includeDictionary: Bool = true, includeWeek1: Bool = false) throws -> EnglishOSEngine {
        let root = VocabTestSupport.tempRoot()
        roots.append(root)
        return try EnglishOSEngine(
            root: root,
            builtinPackURL: VocabTestSupport.starterPackURL,
            builtinDictionaryURL: includeDictionary ? VocabTestSupport.dictionaryPackURL : nil,
            vocabularyCatalogURL: VocabTestSupport.catalogURL,
            builtinWeek1URL: includeWeek1 ? VocabTestSupport.week1PackURL : nil
        )
    }

    private func candidate(_ eng: EnglishOSEngine, _ headword: String) throws -> VocabularyCandidate {
        try XCTUnwrap(eng.vocabulary.catalog.candidates.first { $0.headword == headword })
    }

    private func practiceTask(_ eng: EnglishOSEngine, _ c: VocabularyCandidate, _ type: VocabularyTaskType, kind: String = "practice") -> VocabularyTask {
        let sense = c.senses[0]
        return eng.vocabulary.makeTask(candidate: c, sense: sense, taskType: type, kind: kind, catalog: eng.catalog, isNew: false, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "练习")
    }

    private func unlockAllDays(_ eng: EnglishOSEngine) {
        for day in 1...6 {
            for item in eng.week1.listeningItems(forDay: day, catalog: eng.catalog) {
                eng.week1.skipListening(day: day, family: item.family, now: VocabTestSupport.date(day - 1))
            }
        }
    }

    private func scalar(_ eng: EnglishOSEngine, _ sql: String) -> Int {
        (try? eng.userDB.queue.read { db in try Int.fetchOne(db, sql: sql) ?? 0 }) ?? 0
    }

    // MARK: A1

    func testA1DiagnosisOnlyUsesPlayableItemsAndReportsEffectiveCounts() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let session = eng.vocabulary.diagnosisSession(catalog: eng.catalog, now: d0)
        XCTAssertEqual(session.items.count, 12)
        let counts = Dictionary(grouping: session.items, by: { $0.domain }).mapValues { $0.count }
        XCTAssertEqual(counts["基础沟通"], 6)
        XCTAssertEqual(counts["职场商务"], 3)
        XCTAssertEqual(counts["软件开发"], 2)
        XCTAssertEqual(counts["电商业务"], 1)
        for item in session.items {
            let audioId = try XCTUnwrap(item.audioId, "\(item.candidateId) 无音频")
            XCTAssertNotNil(eng.catalog.mediaFileURL(id: audioId), "\(item.candidateId) 音频不可播")
            XCTAssertNotEqual(item.cn, "")
            XCTAssertFalse(["repeat", "slowly", "scope", "error", "price"].contains(item.lemma))
        }
        // 音频未播：不记录听辨结果；阅读全部完成仍可继续
        var reading: [String: Bool] = [:]
        for item in session.items { reading[item.candidateId] = true }
        let result = eng.vocabulary.recordDiagnosis(items: session.items, listening: [:], reading: reading, now: d0)
        XCTAssertEqual(result.listeningTested, 0)
        XCTAssertEqual(result.readingTested, 12)
        XCTAssertEqual(result.listeningUnderstood, 0)
        XCTAssertEqual(result.readingUnderstood, 12)
        XCTAssertEqual(result.testedItems, 12)
        XCTAssertTrue(result.advice.contains("有效听辨 0 题"), result.advice)
        let latest = try XCTUnwrap(eng.vocabulary.latestDiagnosis())
        XCTAssertEqual(latest.effectiveListeningTested, 0)
        XCTAssertEqual(latest.effectiveReadingTested, 12)
        // 即使调用方误传无音频项的听辨结果，也不计入有效听辨
        var fake = session.items[0]
        fake.audioId = nil
        let guarded = eng.vocabulary.recordDiagnosis(items: [fake], listening: [fake.candidateId: true], reading: [fake.candidateId: true], now: d0)
        XCTAssertEqual(guarded.listeningTested, 0)
        XCTAssertEqual(guarded.readingTested, 1)
        XCTAssertEqual(guarded.listeningUnderstood, 0)
    }

    // MARK: A3

    func testA3DraftRestoresAndDoesNotDeleteOtherAbilityDrafts() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let sorry = try candidate(eng, "sorry")
        let recognition = practiceTask(eng, sorry, .recognition)
        let first = try eng.vocabulary.startAttempt(task: recognition, catalog: eng.catalog, now: d0)
        XCTAssertFalse(first.isResumed)
        let chosen = try XCTUnwrap(first.correctIndex)
        eng.vocabulary.saveDraft(attemptId: first.attemptId, selectedIndex: chosen, draftText: "半截输入", now: d0)
        eng.vocabulary.recordHelpEvent(attemptId: first.attemptId, kind: "hint", detail: "test", now: d0)
        // 同义项另一种能力：独立开新草稿，不删除原草稿
        let spelling = practiceTask(eng, sorry, .spelling)
        let spellStart = try eng.vocabulary.startAttempt(task: spelling, catalog: eng.catalog, now: d0)
        XCTAssertNotEqual(spellStart.attemptId, first.attemptId)
        eng.vocabulary.saveDraft(attemptId: spellStart.attemptId, selectedIndex: nil, draftText: "sorr", now: d0)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE submitted_at IS NULL AND meaning_id = 'm.sorry.1'"), 2)
        // 退出后重进：恢复原 attemptId、选项顺序、输入、提示、题目版本与材料族
        let resumed = try eng.vocabulary.startAttempt(task: recognition, catalog: eng.catalog, now: d0.addingTimeInterval(120))
        XCTAssertEqual(resumed.attemptId, first.attemptId)
        XCTAssertTrue(resumed.isResumed)
        XCTAssertEqual(resumed.options, first.options)
        XCTAssertEqual(resumed.selectedIndex, chosen)
        XCTAssertEqual(resumed.draftText, "半截输入")
        XCTAssertTrue(resumed.hintShown)
        XCTAssertTrue(resumed.helpUsed)
        XCTAssertEqual(resumed.promptVersion, first.promptVersion)
        XCTAssertEqual(resumed.contentVersion, first.contentVersion)
        let active = try XCTUnwrap(eng.vocabulary.activeAttempt(attemptId: first.attemptId))
        XCTAssertEqual(active.options, first.options)
        XCTAssertEqual(active.selectedIndex, chosen)
        XCTAssertEqual(active.draftText, "半截输入")
        XCTAssertTrue(active.hintShown)
        // spelling 草稿仍在
        let spellResumed = try eng.vocabulary.startAttempt(task: spelling, catalog: eng.catalog, now: d0.addingTimeInterval(120))
        XCTAssertEqual(spellResumed.attemptId, spellStart.attemptId)
        XCTAssertEqual(spellResumed.draftText, "sorr")
        // 提交时提示留痕仍生效
        let outcome = try eng.vocabulary.submitAttempt(attemptId: first.attemptId, answer: first.options[chosen], catalog: eng.catalog, now: d0.addingTimeInterval(130))
        XCTAssertEqual(outcome.classification, .assisted)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE submitted_at IS NULL AND meaning_id = 'm.sorry.1'"), 1)
    }

    func testA3MissingPackKeepsOriginalDraft() throws {
        let eng = try engine(includeWeek1: true)
        let d0 = VocabTestSupport.date(0)
        let family = "w1.v0003.a"
        let start = try eng.week1.startListeningAttempt(family: family, day: 1, catalog: eng.catalog, now: d0)
        eng.vocabulary.saveDraft(attemptId: start.attemptId, selectedIndex: 1, draftText: "", now: d0)
        let media = try XCTUnwrap(eng.catalog.week1Database).mediaRoot.appendingPathComponent("audio/check/\(family).m4a")
        try FileManager.default.removeItem(at: media)
        XCTAssertThrowsError(try eng.week1.startListeningAttempt(family: family, day: 1, catalog: eng.catalog, now: d0))
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE attempt_id = '\(start.attemptId)' AND submitted_at IS NULL"), 1)
        let active = try XCTUnwrap(eng.vocabulary.activeAttempt(attemptId: start.attemptId))
        XCTAssertEqual(active.selectedIndex, 1)
        XCTAssertEqual(active.planId, "week1")
        XCTAssertEqual(active.materialFamily, family)
    }

    // MARK: A4

    func testA4SubmitIsSingleTransactionAndIdempotent() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let sorry = try candidate(eng, "sorry")
        let start = try eng.vocabulary.startAttempt(task: practiceTask(eng, sorry, .recognition), catalog: eng.catalog, now: d0)
        let correctOption = start.options[try XCTUnwrap(start.correctIndex)]
        // 注入事务中间失败：复习任务写入失败时，作答、统计、掌握度必须全部回滚
        try eng.userDB.queue.write { db in
            try db.execute(sql: "CREATE TRIGGER block_review BEFORE INSERT ON review_task BEGIN SELECT RAISE(ABORT, 'injected'); END")
        }
        XCTAssertThrowsError(try eng.vocabulary.submitAttempt(attemptId: start.attemptId, answer: correctOption, catalog: eng.catalog, now: d0))
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE attempt_id = '\(start.attemptId)' AND submitted_at IS NULL"), 1)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM daily_statistics WHERE local_day = '\(DayClock.dayKey(for: d0))'"), 0)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM knowledge_mastery"), 0)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM review_task"), 0)
        try eng.userDB.queue.write { db in try db.execute(sql: "DROP TRIGGER block_review") }
        // 正常提交一次
        let outcome = try eng.vocabulary.submitAttempt(attemptId: start.attemptId, answer: correctOption, catalog: eng.catalog, now: d0)
        XCTAssertEqual(outcome.classification, .independent)
        XCTAssertFalse(outcome.alreadyExisted)
        let nextDue = try XCTUnwrap(outcome.nextDueDay)
        XCTAssertEqual(scalar(eng, "SELECT attempts_count FROM daily_statistics WHERE local_day = '\(DayClock.dayKey(for: d0))'"), 1)
        XCTAssertEqual(scalar(eng, "SELECT completed_tasks FROM daily_statistics WHERE local_day = '\(DayClock.dayKey(for: d0))'"), 1)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM review_task"), 1)
        XCTAssertEqual(scalar(eng, "SELECT independent_count FROM knowledge_mastery WHERE target_id = 'm.sorry.1' AND ability = 'reading'"), 1)
        // 重复/并发双击提交：返回同一回执，不重复计分和调度
        let duplicate = try eng.vocabulary.submitAttempt(attemptId: start.attemptId, answer: "错误答案", catalog: eng.catalog, now: d0)
        XCTAssertTrue(duplicate.alreadyExisted)
        XCTAssertEqual(duplicate.classification, .independent)
        XCTAssertEqual(duplicate.answer, correctOption)
        XCTAssertEqual(duplicate.nextDueDay, nextDue)
        XCTAssertEqual(duplicate.intervalDays, 3)
        XCTAssertEqual(scalar(eng, "SELECT attempts_count FROM daily_statistics WHERE local_day = '\(DayClock.dayKey(for: d0))'"), 1)
        XCTAssertEqual(scalar(eng, "SELECT completed_tasks FROM daily_statistics WHERE local_day = '\(DayClock.dayKey(for: d0))'"), 1)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM review_task"), 1)
        XCTAssertEqual(scalar(eng, "SELECT independent_count FROM knowledge_mastery WHERE target_id = 'm.sorry.1' AND ability = 'reading'"), 1)
        // 听力未播放音频：不能记录对错，也不产生统计
        let hear = try candidate(eng, "hear")
        let listen = try eng.vocabulary.startAttempt(task: practiceTask(eng, hear, .listening), catalog: eng.catalog, now: d0)
        XCTAssertThrowsError(try eng.vocabulary.submitAttempt(attemptId: listen.attemptId, answer: listen.options[try XCTUnwrap(listen.correctIndex)], catalog: eng.catalog, now: d0)) { error in
            XCTAssertEqual(error as? VocabularyError, .audioNotPlayed)
        }
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE attempt_id = '\(listen.attemptId)' AND submitted_at IS NULL"), 1)
        eng.vocabulary.markAudioPlayed(attemptId: listen.attemptId, now: d0)
        let wrongIndex = (try XCTUnwrap(listen.correctIndex) + 1) % listen.options.count
        let wrong = try eng.vocabulary.submitAttempt(attemptId: listen.attemptId, answer: listen.options[wrongIndex], catalog: eng.catalog, now: d0)
        XCTAssertEqual(wrong.classification, .retry)
    }

    // MARK: A5

    func testA5InitialStableAssistedAndNotEvaluatedStaySeparate() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let d1 = VocabTestSupport.date(1)
        _ = eng.vocabulary.activatePlan(presetId: "week1", now: d0)
        let sorry = try candidate(eng, "sorry")
        let sense = sorry.senses[0]
        let s0 = try eng.vocabulary.startAttempt(task: practiceTask(eng, sorry, .recognition), catalog: eng.catalog, now: d0)
        _ = try eng.vocabulary.submitAttempt(attemptId: s0.attemptId, answer: s0.options[try XCTUnwrap(s0.correctIndex)], catalog: eng.catalog, now: d0)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: sense.meaningId, ability: "reading")?.level, .initialIndependent)
        var growth = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: d0)
        var reading = try XCTUnwrap(growth.rows.first { $0.id == "reading" })
        XCTAssertEqual(reading.independent, 1)
        XCTAssertEqual(reading.initialIndependent, 1)
        XCTAssertEqual(reading.stable, 0)
        var preview = try XCTUnwrap(eng.vocabulary.planPreview(presetId: "week1", now: d0))
        XCTAssertEqual(preview.initialIndependent, 1)
        XCTAssertEqual(preview.stable, 0)
        var overview = eng.vocabulary.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(overview.planInitialIndependent, 1)
        XCTAssertEqual(overview.planStable, 0)
        // 跨学习日、不同情境再次独立 → 稳定通过
        let task2 = practiceTask(eng, sorry, .recognition)
        let s1 = try eng.vocabulary.startAttempt(task: task2, catalog: eng.catalog, now: d1, planId: nil, materialFamily: nil, customScenario: "recognition:transfer")
        _ = try eng.vocabulary.submitAttempt(attemptId: s1.attemptId, answer: s1.options[try XCTUnwrap(s1.correctIndex)], catalog: eng.catalog, now: d1)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: sense.meaningId, ability: "reading")?.level, .independent)
        growth = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: d1)
        reading = try XCTUnwrap(growth.rows.first { $0.id == "reading" })
        XCTAssertEqual(reading.initialIndependent, 0)
        XCTAssertEqual(reading.stable, 1)
        preview = try XCTUnwrap(eng.vocabulary.planPreview(presetId: "week1", now: d1))
        XCTAssertEqual(preview.initialIndependent, 0)
        XCTAssertEqual(preview.stable, 1)
        overview = eng.vocabulary.overview(catalog: eng.catalog, now: d1)
        XCTAssertEqual(overview.planInitialIndependent, 0)
        XCTAssertEqual(overview.planStable, 1)
        // 协助完成保留在有效分母，但不算独立
        let hear = try candidate(eng, "hear")
        let assistStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, hear, .recognition), catalog: eng.catalog, now: d0)
        eng.vocabulary.recordHelpEvent(attemptId: assistStart.attemptId, kind: "hint")
        let assisted = try eng.vocabulary.submitAttempt(attemptId: assistStart.attemptId, answer: assistStart.options[try XCTUnwrap(assistStart.correctIndex)], catalog: eng.catalog, now: d0)
        XCTAssertEqual(assisted.classification, .assisted)
        // 口语自评只记未评估
        let speakStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, hear, .speaking), catalog: eng.catalog, now: d0)
        let spoken = try eng.vocabulary.submitAttempt(attemptId: speakStart.attemptId, answer: "hear", selfRating: "said", catalog: eng.catalog, now: d0)
        XCTAssertEqual(spoken.classification, .notEvaluated)
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: hear.primaryMeaningId, ability: "speaking"))
        growth = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: d0)
        reading = try XCTUnwrap(growth.rows.first { $0.id == "reading" })
        XCTAssertEqual(reading.independent, 1)
        XCTAssertEqual(reading.assisted, 1)
        XCTAssertEqual(reading.valid, 2)
        let speaking = try XCTUnwrap(growth.rows.first { $0.id == "speaking" })
        XCTAssertEqual(speaking.notEvaluated, 1)
        XCTAssertEqual(speaking.selfAssessed, 1)
        XCTAssertEqual(speaking.valid, 0)
        // 推荐按能力分离：读懂但没听 → 推荐听辨
        XCTAssertEqual(eng.vocabulary.recommendedPracticeAbility(meaningId: sense.meaningId), .listening)
    }

    // MARK: Week 1 content / search isolation

    func testWeek1PackContentSearchIsolationAndLegacyDependencies() throws {
        let eng = try engine(includeWeek1: true)
        XCTAssertTrue(eng.packs.startupWarnings.isEmpty, "\(eng.packs.startupWarnings)")
        let active = eng.packs.activationRows(status: "active")
        XCTAssertTrue(active.contains { $0.packId == "WEEK1" && $0.packVersion == "1.2.1" })
        XCTAssertTrue(eng.catalog.hasWeek1)
        let lessons = eng.catalog.week1Lessons()
        let cards = eng.catalog.week1Cards()
        let dialogue = eng.catalog.week1Dialogues()
        let listening = eng.catalog.week1Listening()
        let transfers = eng.catalog.week1Transfers()
        XCTAssertEqual(lessons.count, 6)
        XCTAssertEqual(cards.count, 60)
        XCTAssertEqual(dialogue.count, 24)
        XCTAssertEqual(listening.count, 120)
        XCTAssertEqual(transfers.count, 6)
        XCTAssertEqual(cards.reduce(0) { $0 + $1.forms.count }, 122)
        let pack = try XCTUnwrap(eng.catalog.week1Database)
        XCTAssertEqual((try pack.allMedia()).count, 210)
        for item in listening {
            XCTAssertNotNil(pack.mediaFileURL(id: item.audioId), item.family)
        }
        for t in transfers {
            XCTAssertNotNil(pack.mediaFileURL(id: t.audioId), t.family)
        }
        let byCandidate = Dictionary(uniqueKeysWithValues: cards.map { ($0.candidateId, $0) })
        let hearCard = try XCTUnwrap(byCandidate["V0004"])
        XCTAssertEqual(hearCard.wordId, "w.v0004")
        XCTAssertEqual(hearCard.meaningId, "m.v0004.1")
        XCTAssertEqual(hearCard.lemma, "hear")
        XCTAssertNotNil(eng.catalog.wordEntry(id: "w.v0004"))
        // V0002 依赖旧课包 B02：不装时词条发音缺失并给出导入提示
        let repeatCard = try XCTUnwrap(byCandidate["V0002"])
        let repeatMedia = eng.week1.cardMedia(card: repeatCard, catalog: eng.catalog)
        XCTAssertEqual(repeatCard.meaningId, "m.repeat.1")
        XCTAssertFalse(repeatMedia.wordAudioAvailable)
        XCTAssertEqual(repeatMedia.wordSourcePack, "B02")
        XCTAssertTrue(repeatMedia.missingWordAudioHint?.contains("B02") == true)
        XCTAssertTrue(repeatMedia.exampleAudioAvailable)
        // V0030 多义项不串义
        let updateCard = try XCTUnwrap(byCandidate["V0030"])
        XCTAssertEqual(updateCard.meaningId, "m.update.1")
        let updateDetail = try XCTUnwrap(eng.vocabulary.meaningDetail(meaningId: "m.update.1", catalog: eng.catalog))
        XCTAssertEqual(updateDetail.cn, "更新，最新进展")
        let updateVerb = try XCTUnwrap(eng.vocabulary.meaningDetail(meaningId: "m.update.2", catalog: eng.catalog))
        XCTAssertEqual(updateVerb.pos, "v.")
        XCTAssertNotEqual(updateDetail.meaningId, updateVerb.meaningId)
        // 教学例句可查；听辨/对话/复测脚本和答案不可
        let teach = eng.lookup("I can't hear you clearly")
        XCTAssertTrue(teach.sentenceMatches.contains { $0.sentenceId == "w1.ex.m.v0004.1" }, "\(teach.sentenceMatches)")
        for query in ["I can hear Sam but not Jo", "Can you hear that noise outside", "Please book room fourteen for the team, not room forty", "Please send me fifteen labels", "只听得到 Sam"] {
            let r = eng.lookup(query)
            XCTAssertFalse(r.sentenceMatches.contains { $0.en.contains("Sam") || $0.en.contains("noise outside") || $0.en.contains("book room fourteen") || $0.en.contains("fifteen labels") }, "\(query): \(r.sentenceMatches)")
        }
        let noise = eng.lookup("noise outside")
        XCTAssertTrue(noise.sentenceMatches.isEmpty, "\(noise.sentenceMatches)")
        let transferQuery = eng.lookup("book room fourteen")
        XCTAssertFalse(transferQuery.sentenceMatches.contains { $0.en.contains("room fourteen") })
        // 首周包校验拒绝把听辨脚本放入句子表或引用缺失音频
        let dir = try XCTUnwrap(eng.catalog.packs.first { $0.activation.packId == "WEEK1" }?.database.mediaRoot)
        var content = try JSONDecoder().decode(PackContent.self, from: Data(contentsOf: dir.appendingPathComponent("content.json")))
        XCTAssertTrue(PackBuilder.validate(content, resourceType: "course").isEmpty)
        if let first = content.week1?.listening.first {
            content.sentences.append(SentenceRecord(id: "s.leak", text: first.script, zh: first.correctZh, role: "teaching"))
            XCTAssertTrue(PackBuilder.validate(content, resourceType: "course").contains { $0.contains("首周听辨脚本或答案进入了普通句子搜索") })
        }
        var broken = try JSONDecoder().decode(PackContent.self, from: Data(contentsOf: dir.appendingPathComponent("content.json")))
        broken.week1?.listening[0].audioId = "missing.audio"
        XCTAssertTrue(PackBuilder.validate(broken, resourceType: "course").contains { $0.contains("首周听辨音频缺失") })
        // 离线检查报告首周课程齐全
        let offline = eng.offlineReadiness(now: VocabTestSupport.date(0))
        XCTAssertFalse(offline.bannerIsWarning, "\(offline.items)")
        XCTAssertTrue(offline.items.contains { $0.id == "week1" && $0.status == .ready })
    }

    // MARK: Week 1 D1-D6

    func testWeek1DaysUnlockByMaterialAndListeningDraftFlow() throws {
        let eng = try engine(includeWeek1: true)
        let d0 = VocabTestSupport.date(0)
        let d1 = VocabTestSupport.date(1)
        var summary = eng.week1.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(summary.days.count, 6)
        XCTAssertEqual(summary.currentDay, 1)
        XCTAssertTrue(summary.days[0].unlocked)
        XCTAssertFalse(summary.days[1].unlocked)
        XCTAssertFalse(summary.d7Unlocked)
        XCTAssertEqual(summary.days[0].listeningTotal, 20)
        XCTAssertEqual(summary.days[0].cardTotal, 10)
        // 只打开不推进
        _ = eng.week1.breakpoint(day: 1, catalog: eng.catalog, now: d0)
        XCTAssertEqual(eng.week1.overview(catalog: eng.catalog, now: d0).currentDay, 1)
        // 听辨：音频播放前不可提交；选项两条且持久化恢复
        let familyA = "w1.v0001.a"
        let recordA = try XCTUnwrap(eng.week1.listeningRecord(family: familyA, catalog: eng.catalog))
        let startA = try eng.week1.startListeningAttempt(family: familyA, day: 1, catalog: eng.catalog, now: d0)
        XCTAssertEqual(startA.attemptId.hasPrefix("vatt_"), true)
        XCTAssertEqual(startA.options.count, 2)
        XCTAssertTrue(startA.options.contains(recordA.correctZh))
        XCTAssertTrue(startA.options.contains(recordA.distractorZh))
        XCTAssertEqual(startA.prompt, "这句话表达了什么？")
        XCTAssertEqual(startA.planId, "week1")
        XCTAssertEqual(startA.materialFamily, familyA)
        XCTAssertEqual(startA.audioId, familyA)
        XCTAssertThrowsError(try eng.week1.submitListeningAttempt(attemptId: startA.attemptId, family: familyA, day: 1, answer: recordA.correctZh, catalog: eng.catalog, now: d0)) { error in
            XCTAssertEqual(error as? VocabularyError, .audioNotPlayed)
        }
        XCTAssertEqual(eng.week1.listeningState(day: 1, family: familyA), nil)
        eng.vocabulary.saveDraft(attemptId: startA.attemptId, selectedIndex: 1, draftText: "", now: d0)
        // 断点恢复原 attempt 与选项
        let resumed = try eng.week1.startListeningAttempt(family: familyA, day: 1, catalog: eng.catalog, now: d0.addingTimeInterval(60))
        XCTAssertEqual(resumed.attemptId, startA.attemptId)
        XCTAssertTrue(resumed.isResumed)
        XCTAssertEqual(resumed.options, startA.options)
        XCTAssertEqual(resumed.selectedIndex, 1)
        eng.week1.markListeningAudioPlayed(attemptId: startA.attemptId, now: d0)
        let option = try XCTUnwrap(startA.options.first { $0 == recordA.correctZh })
        let outcome = try eng.week1.submitListeningAttempt(attemptId: startA.attemptId, family: familyA, day: 1, answer: option, catalog: eng.catalog, now: d0)
        XCTAssertEqual(outcome.classification, .independent)
        XCTAssertEqual(outcome.materialFamily, familyA)
        XCTAssertEqual(outcome.planId, "week1")
        XCTAssertEqual(eng.week1.listeningState(day: 1, family: familyA), "done")
        XCTAssertTrue(eng.week1.listeningFeedback(outcome: outcome, catalog: eng.catalog).contains(recordA.distractorZh))
        summary = eng.week1.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(summary.days[0].listeningDone, 1)
        XCTAssertFalse(summary.days[0].completed)
        XCTAssertFalse(summary.days[1].unlocked)
        // 真实来源族参与 ReviewScheduler：同日同能力另一材料（不同来源族）次日独立 → 稳定通过 7 天
        let familyB = "w1.v0001.b"
        let recordB = try XCTUnwrap(eng.week1.listeningRecord(family: familyB, catalog: eng.catalog))
        let startB = try eng.week1.startListeningAttempt(family: familyB, day: 1, catalog: eng.catalog, now: d1)
        XCTAssertNotEqual(startB.attemptId, startA.attemptId)
        eng.week1.markListeningAudioPlayed(attemptId: startB.attemptId, now: d1)
        let outB = try eng.week1.submitListeningAttempt(attemptId: startB.attemptId, family: familyB, day: 1, answer: recordB.correctZh, catalog: eng.catalog, now: d1)
        XCTAssertEqual(outB.classification, .independent)
        let mastery = try XCTUnwrap(eng.learning.masteryRow(targetKind: "word_meaning", targetId: recordA.meaningId, ability: "listening"))
        XCTAssertEqual(mastery.level, .independent)
        XCTAssertEqual(mastery.intervalDays, 7)
        // 其余材料跳过可推进 D2；跳过不计听力证据
        let remaining = eng.week1.listeningItems(forDay: 1, catalog: eng.catalog).map { $0.family }.filter { $0 != familyA && $0 != familyB }
        for family in remaining { eng.week1.skipListening(day: 1, family: family, now: d1) }
        summary = eng.week1.overview(catalog: eng.catalog, now: d1)
        XCTAssertTrue(summary.days[0].completed)
        XCTAssertTrue(summary.days[1].unlocked)
        XCTAssertEqual(summary.currentDay, 2)
        XCTAssertNil(eng.week1.breakpoint(day: 1, catalog: eng.catalog, now: d1))
        // 文本替代练习记未评估，不计听力证据
        let textFamily = eng.week1.listeningItems(forDay: 2, catalog: eng.catalog)[0].family
        let textRecord = try XCTUnwrap(eng.week1.listeningRecord(family: textFamily, catalog: eng.catalog))
        let correct = try eng.week1.submitListeningTextPractice(day: 2, family: textFamily, answer: textRecord.correctZh, catalog: eng.catalog, now: d1)
        XCTAssertTrue(correct)
        XCTAssertEqual(eng.week1.listeningState(day: 2, family: textFamily), "skipped")
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE material_family = '\(textFamily)' AND classification = 'not_evaluated'"), 1)
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: textRecord.meaningId, ability: "listening"))
    }

    func testA2TaskInputsHiddenFromSearchInGeneratedContent() throws {
        let eng = try engine(includeWeek1: true)
        let dir = try XCTUnwrap(eng.catalog.packs.first { $0.activation.packId == "WEEK1" }?.database.mediaRoot)
        let content = try JSONDecoder().decode(PackContent.self, from: Data(contentsOf: dir.appendingPathComponent("content.json")))
        let scripts = Set((content.week1?.listening ?? []).map { $0.script })
        for sentence in content.sentences {
            XCTAssertFalse(scripts.contains(sentence.text), sentence.id)
            XCTAssertEqual(sentence.role, "teaching")
        }
        // 听辨/复测音频文本只能通过 media_resource 引用，普通词典与句子检索只命中 60 条教学例句
        let pack = try XCTUnwrap(eng.catalog.week1Database)
        for query in ["Sam", "forty", "noise outside", "room fourteen"] {
            let matches = (try pack.lookup(query)).sentenceMatches
            XCTAssertFalse(matches.contains { scripts.contains($0.en) }, "\(query): \(matches)")
        }
    }

    // MARK: Shared budget

    func testSharedAutoReviewBudgetDeductsVocabularyAndCapsScheduling() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let sorry = try candidate(eng, "sorry")
        let sense = sorry.senses[0]
        // 5 条自动词汇复习已完成（每条按 3 分钟计）→ 用满 15 分钟上限
        eng.userDB.setPreference("day_budget_minutes", "60")
        eng.userDB.setPreference("session_minutes", "5")
        for i in 0..<5 {
            let now = d0.addingTimeInterval(Double(i * 60))
            try eng.userDB.queue.write { db in
                try db.execute(sql: """
                    INSERT INTO vocabulary_attempt(attempt_id, meaning_id, word_id, ability, difficulty, session_kind, task_type, source_scenario, is_new, answer, classification, local_day, started_at, submitted_at, review_auto)
                    VALUES (?, 'm.sorry.1', 'sorry', 'reading', 'basic', 'review', 'recognition', 'review', 0, '抱歉，对不起', 'independent', ?, ?, ?, 1)
                    """, arguments: ["budget.\(i)", DayClock.dayKey(for: now), now.timeIntervalSince1970, now.timeIntervalSince1970])
            }
        }
        var budget = eng.learning.dailyReviewBudget(now: d0, availableMinutes: 5)
        XCTAssertEqual(budget.autoReviewCapMinutes, 15)
        XCTAssertEqual(budget.autoReviewCompletedMinutes, 15)
        XCTAssertEqual(budget.autoReviewRemainingMinutes, 0)
        XCTAssertEqual(budget.availableForAutoReviewMinutes, 0)
        // 自动到期词义被预算推迟，不加入今日自动复习；手动加练不受自动上限影响
        let autoID = try XCTUnwrap(eng.vocabulary.addMeaningReview(wordId: sorry.wordId, meaningId: sense.meaningId, title: "sorry 抱歉，对不起", ability: .reading, now: d0))
        try eng.userDB.queue.write { db in
            try db.execute(sql: "UPDATE review_task SET due_day = ?, origin = 'auto' WHERE id = ?", arguments: [DayClock.dayKey(for: d0), autoID])
        }
        let manualID = try XCTUnwrap(eng.vocabulary.addMeaningReview(wordId: sorry.wordId, meaningId: sense.meaningId, title: "sorry 手动", ability: .listening, now: d0))
        var overview = eng.vocabulary.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(overview.autoReviewRemainingMinutes, 0)
        XCTAssertEqual(overview.deferredAutoReviewCount, 1)
        XCTAssertEqual(overview.dueTasks.map { $0.reviewTaskId }, [manualID])
        // 日预算剩余与本次可用共同约束：预算 60 分钟，已学 55 分钟 → 当日只剩 5 分钟
        let secondsNow = DayClock.dayKey(for: d0)
        eng.userDB.addEffectiveSeconds(55 * 60, day: secondsNow, startAt: d0.addingTimeInterval(-3600), endAt: d0)
        budget = eng.learning.dailyReviewBudget(now: d0, availableMinutes: 5)
        XCTAssertEqual(budget.dayRemainingMinutes, 5)
        XCTAssertEqual(budget.availableForAutoReviewMinutes, 0) // 自动上限仍为 0
        try eng.userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM vocabulary_attempt WHERE attempt_id = 'budget.4'")
        }
        budget = eng.learning.dailyReviewBudget(now: d0, availableMinutes: 5)
        XCTAssertEqual(budget.autoReviewCompletedMinutes, 12)
        XCTAssertEqual(budget.autoReviewRemainingMinutes, 3)
        XCTAssertEqual(budget.availableForAutoReviewMinutes, 3)
        overview = eng.vocabulary.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(overview.deferredAutoReviewCount, 0)
        XCTAssertTrue(overview.dueTasks.contains { $0.reviewTaskId == autoID })
        XCTAssertTrue(overview.dueTasks.contains { $0.reviewTaskId == manualID })
    }

    // MARK: Day 7

    func testWeek1Day7FormalEvaluationPracticeAndResume() throws {
        let eng = try engine(includeWeek1: true)
        let d0 = VocabTestSupport.date(0)
        unlockAllDays(eng)
        let overview = eng.week1.overview(catalog: eng.catalog, now: d0)
        XCTAssertTrue(overview.d7Unlocked)
        XCTAssertEqual(overview.currentDay, 7)
        var transfer = eng.week1.transferOverview(catalog: eng.catalog, now: d0)
        XCTAssertTrue(transfer.unlocked)
        XCTAssertTrue(transfer.formalAvailable)
        XCTAssertEqual(transfer.unseenFamilies.count, 6)
        let session = try eng.week1.startTransferSession(catalog: eng.catalog, now: d0)
        XCTAssertTrue(session.isFormal)
        XCTAssertEqual(session.families.count, 6)
        let firstFamily = session.families[0]
        let start = try eng.week1.startTransfer(family: firstFamily, sessionId: session.sessionId, catalog: eng.catalog, now: d0)
        XCTAssertTrue(start.isUnseen)
        XCTAssertEqual(start.mode, "formal")
        XCTAssertFalse(start.prompt.isEmpty)
        XCTAssertThrowsError(try eng.week1.submitTransfer(attemptId: start.attemptId, oralText: "", messageText: "", catalog: eng.catalog, now: d0)) { error in
            XCTAssertEqual(error as? Week1Error, .audioNotPlayed)
        }
        eng.week1.markTransferAudioPlayed(attemptId: start.attemptId, now: d0)
        eng.week1.saveTransferDraft(attemptId: start.attemptId, oralText: "half", messageText: "draft", hintShown: false, now: d0)
        let resumed = try eng.week1.startTransfer(family: firstFamily, sessionId: session.sessionId, catalog: eng.catalog, now: d0.addingTimeInterval(30))
        XCTAssertEqual(resumed.attemptId, start.attemptId)
        XCTAssertTrue(resumed.isResumed)
        XCTAssertEqual(resumed.oralText, "half")
        XCTAssertEqual(resumed.messageText, "draft")
        XCTAssertTrue(resumed.audioPlayed)
        let record1 = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == firstFamily })
        XCTAssertEqual(record1.family, "w1.transfer.1")
        // 语义等价与拒绝句
        XCTAssertEqual(Week1Service.evaluateOral(text: "Room 14, one four, not 40, right?", record: record1), .accepted)
        XCTAssertEqual(Week1Service.evaluateMessage(text: "I will reserve room 14 for the team.", record: record1), .accepted)
        XCTAssertEqual(Week1Service.evaluateMessage(text: "I'll book room forty.", record: record1), .incorrect)
        XCTAssertEqual(Week1Service.evaluateMessage(text: "I will book the room.", record: record1), .pending)
        let result = try eng.week1.submitTransfer(attemptId: start.attemptId, oralText: record1.oral[0], messageText: record1.message, recordingAvailable: true, catalog: eng.catalog, now: d0.addingTimeInterval(60))
        XCTAssertEqual(result.classification, .notEvaluated)
        XCTAssertEqual(result.oralStatus, .notEvaluated)
        XCTAssertEqual(result.oralMatchStatus, .accepted)
        XCTAssertEqual(result.messageStatus, .accepted)
        XCTAssertEqual(result.script, record1.script)
        XCTAssertEqual(result.reject, record1.reject)
        XCTAssertEqual(result.why, record1.why)
        XCTAssertEqual(result.must, record1.must)
        XCTAssertEqual(result.oralAccepted, record1.oral)
        XCTAssertTrue(result.isUnseen)
        let duplicate = try eng.week1.submitTransfer(attemptId: start.attemptId, oralText: "changed", messageText: "changed", catalog: eng.catalog, now: d0)
        XCTAssertTrue(duplicate.alreadyExisted)
        XCTAssertEqual(duplicate.classification, .notEvaluated)
        XCTAssertEqual(duplicate.oralText, record1.oral[0])
        // 无录音条件打字：口语未评估，不能用写作替代
        let secondFamily = session.families[1]
        let second = try eng.week1.startTransfer(family: secondFamily, sessionId: session.sessionId, catalog: eng.catalog, now: d0)
        let record2 = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == secondFamily })
        eng.week1.markTransferAudioPlayed(attemptId: second.attemptId, now: d0)
        let typed = try eng.week1.submitTransfer(attemptId: second.attemptId, oralText: record2.oral[0], messageText: record2.message, recordingAvailable: false, catalog: eng.catalog, now: d0)
        XCTAssertEqual(typed.oralMatchStatus, .accepted)
        XCTAssertEqual(typed.oralStatus, .notEvaluated)
        XCTAssertEqual(typed.messageStatus, .accepted)
        XCTAssertEqual(typed.classification, .notEvaluated)
        XCTAssertTrue(typed.statusNote.contains("未评估"), typed.statusNote)
        // 跳过口语同样不能由短消息替代评估
        let thirdFamily = session.families[2]
        let third = try eng.week1.startTransfer(family: thirdFamily, sessionId: session.sessionId, catalog: eng.catalog, now: d0)
        let record3 = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == thirdFamily })
        eng.week1.markTransferAudioPlayed(attemptId: third.attemptId, now: d0)
        let skippedOral = try eng.week1.submitTransfer(attemptId: third.attemptId, oralText: "", messageText: record3.message, oralSkipped: true, recordingAvailable: true, catalog: eng.catalog, now: d0)
        XCTAssertEqual(skippedOral.oralStatus, .notEvaluated)
        XCTAssertEqual(skippedOral.classification, .notEvaluated)
        // 完成剩余三组后，新会话材料已使用 → 不再算未见题，改做练习
        for family in session.families.dropFirst(3) {
            let attempt = try eng.week1.startTransfer(family: family, sessionId: session.sessionId, catalog: eng.catalog, now: d0)
            let rec = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == family })
            eng.week1.markTransferAudioPlayed(attemptId: attempt.attemptId, now: d0)
            _ = try eng.week1.submitTransfer(attemptId: attempt.attemptId, oralText: rec.oral[0], messageText: rec.message, recordingAvailable: true, catalog: eng.catalog, now: d0)
        }
        let nextSession = try eng.week1.startTransferSession(catalog: eng.catalog, now: d0.addingTimeInterval(90))
        XCTAssertEqual(nextSession.mode, "practice")
        let practiceAttempt = try eng.week1.startTransfer(family: thirdFamily, sessionId: nextSession.sessionId, catalog: eng.catalog, now: d0.addingTimeInterval(90))
        XCTAssertFalse(practiceAttempt.isUnseen)
    }

    func testWeek1PreviewInvalidatesFormalRetest() throws {
        let eng = try engine(includeWeek1: true)
        let d0 = VocabTestSupport.date(0)
        unlockAllDays(eng)
        eng.week1.recordTransferPreview(family: "w1.transfer.3", catalog: eng.catalog, now: d0)
        let transfer = eng.week1.transferOverview(catalog: eng.catalog, now: d0)
        XCTAssertFalse(transfer.formalAvailable)
        XCTAssertEqual(transfer.previewedFamilies, ["w1.transfer.3"])
        XCTAssertEqual(transfer.unseenFamilies.count, 5)
        XCTAssertTrue(transfer.reason.contains("练习"))
        let session = try eng.week1.startTransferSession(catalog: eng.catalog, now: d0)
        XCTAssertEqual(session.mode, "practice")
        let start = try eng.week1.startTransfer(family: "w1.transfer.3", sessionId: session.sessionId, catalog: eng.catalog, now: d0)
        XCTAssertFalse(start.isUnseen)
    }

    func testWeek1Day7LockedUntilSixDaysCompleted() throws {
        let eng = try engine(includeWeek1: true)
        let d0 = VocabTestSupport.date(0)
        XCTAssertThrowsError(try eng.week1.startTransferSession(catalog: eng.catalog, now: d0)) { error in
            XCTAssertEqual(error as? Week1Error, .dayLocked(7))
        }
        // 逐日跳过，必须按顺序解锁
        for day in 1...5 {
            let items = eng.week1.listeningItems(forDay: day, catalog: eng.catalog)
            for item in items { eng.week1.skipListening(day: day, family: item.family, now: d0) }
            let summary = eng.week1.overview(catalog: eng.catalog, now: d0)
            XCTAssertTrue(summary.days[day - 1].completed)
            XCTAssertEqual(summary.currentDay, day + 1)
        }
        XCTAssertFalse(eng.week1.overview(catalog: eng.catalog, now: d0).d7Unlocked)
        for item in eng.week1.listeningItems(forDay: 6, catalog: eng.catalog) {
            eng.week1.skipListening(day: 6, family: item.family, now: d0)
        }
        XCTAssertTrue(eng.week1.overview(catalog: eng.catalog, now: d0).d7Unlocked)
    }

    // MARK: Pack version guard / update preservation

    private func dictionaryPackContent(wordId: String = "w.shared", lemma: String = "shared", meanings: [(String, String)]) -> PackContent {
        var records: [WordMeaningRecord] = []
        var keywords: [WordKeywordRecord] = []
        for (i, item) in meanings.enumerated() {
            records.append(WordMeaningRecord(id: item.0, wordId: wordId, pos: "", cn: item.1, enGloss: "", senseOrder: i + 1, isPrimary: i == 0, reviewStatus: "待完善"))
            keywords.append(WordKeywordRecord(keyword: item.1, meaningId: item.0, weight: 10))
        }
        return PackContent(
            catalogVersion: "1.0", courses: [], lessons: [], knowledgePoints: [],
            words: [WordRecord(id: wordId, lemma: lemma, pos: "", ipaUs: "", audioId: nil, reviewStatus: "待完善")],
            wordMeanings: records, wordForms: [], wordPhonetics: [], wordKeywords: keywords,
            phrases: [], sentences: [], wordExamples: [], questions: [], media: [], sources: [], answerVariants: [],
            idMappings: [IdMappingRecord(fromId: "VX", toId: wordId, kind: "candidate_word")]
        )
    }

    @discardableResult
    private func writeDictPack(dir: URL, packId: String, version: String, content: PackContent, title: String = "测试词典") throws -> URL {
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let contentData = JSONCoding.encode(content)
        try contentData.write(to: dir.appendingPathComponent("content.json"))
        let file = ManifestFile(path: "content.json", sha256: Hashing.sha256Hex(contentData), bytes: contentData.count, kind: "content")
        let manifest = PackManifest(packId: packId, packVersion: version, formatVersion: 2, minClientVersion: "1.0.0", title: title, summary: "测试", license: "test", attribution: "test", releasedAt: "2026-12-21", contentVersionId: "cv.\(packId).\(version)", files: [file], resourceType: "dictionary")
        try JSONCoding.encode(manifest).write(to: dir.appendingPathComponent("pack.json"))
        return dir
    }

    func testPackVersionGuardAndDictionaryUpdatePreservesUserData() throws {
        let root = VocabTestSupport.tempRoot()
        roots.append(root)
        let eng = try EnglishOSEngine(root: root, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: nil, vocabularyCatalogURL: VocabTestSupport.catalogURL)
        let v11 = try writeDictPack(dir: VocabTestSupport.tempRoot().appendingPathComponent("v11"), packId: "VOCAB-TEST", version: "1.1.0", content: dictionaryPackContent(meanings: [("m.shared.1", "共享一")]))
        let v12 = try writeDictPack(dir: VocabTestSupport.tempRoot().appendingPathComponent("v12"), packId: "VOCAB-TEST", version: "1.2.0", content: dictionaryPackContent(meanings: [("m.shared.1", "共享一"), ("m.shared.2", "共享二")]))
        let v13 = try writeDictPack(dir: VocabTestSupport.tempRoot().appendingPathComponent("v13"), packId: "VOCAB-TEST", version: "1.3.0", content: dictionaryPackContent(meanings: [("m.shared.1", "共享一"), ("m.shared.2", "共享二"), ("m.shared.3", "共享三")]))
        let sameVersionDifferent = try writeDictPack(dir: VocabTestSupport.tempRoot().appendingPathComponent("v12b"), packId: "VOCAB-TEST", version: "1.2.0", content: dictionaryPackContent(meanings: [("m.shared.1", "共享一改")]))
        _ = try eng.packs.installPack(from: v11)
        XCTAssertEqual(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.1.0")
        // 写个人笔记、收藏与到期复习
        let due = "2026-12-25"
        try eng.userDB.queue.write { db in
            try db.execute(sql: "INSERT INTO favorite(kind, ref_id, title, subtitle, created_at) VALUES ('word', 'w.shared', 'shared', '共享一', 100)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word', 'w.shared', '我的笔记', 100, 100)")
            try db.execute(sql: "INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, created_at, updated_at) VALUES ('word', 'w.shared', 'reading', 'basic', ?, 3, 'active', 'auto', '复习', 100, 100)", arguments: [due])
        }
        _ = try eng.packs.installPack(from: v12)
        XCTAssertEqual(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.2.0")
        XCTAssertEqual(eng.catalog.wordEntry(id: "w.shared")?.meanings.count, 2)
        // 同版本不同内容：拒绝并保留当前版本
        XCTAssertThrowsError(try eng.packs.installPack(from: sameVersionDifferent)) { error in
            XCTAssertEqual(error as? PackError, .sameVersionConflict(packId: "VOCAB-TEST", version: "1.2.0"))
        }
        XCTAssertEqual(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.2.0")
        // 降级：拒绝
        XCTAssertThrowsError(try eng.packs.installPack(from: v11)) { error in
            XCTAssertEqual(error as? PackError, .versionDowngrade(packId: "VOCAB-TEST", current: "1.2.0", incoming: "1.1.0"))
        }
        XCTAssertEqual(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.2.0")
        // 同版本同内容：幂等
        let again = try eng.packs.installPack(from: v12)
        XCTAssertEqual(again.note, "本机已安装相同课包")
        // 更新后个人数据与到期日不变
        func userDataCheck() throws {
            let favorite = try eng.userDB.queue.read { db in try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM favorite WHERE ref_id = 'w.shared'") ?? 0 }
            let note = try eng.userDB.queue.read { db in try String.fetchOne(db, sql: "SELECT body FROM note WHERE ref_id = 'w.shared'") }
            let dueDay = try eng.userDB.queue.read { db in try String.fetchOne(db, sql: "SELECT due_day FROM review_task WHERE target_id = 'w.shared'") }
            XCTAssertEqual(favorite, 1)
            XCTAssertEqual(note, "我的笔记")
            XCTAssertEqual(dueDay, due)
        }
        try userDataCheck()
        // 回退到上一完整版本也保留个人数据
        let rollback = try XCTUnwrap(eng.packs.rollbackLast(packId: "VOCAB-TEST"))
        XCTAssertEqual(rollback.packVersion, "1.1.0")
        try userDataCheck()
        // 启动时内置词典：本机较新不降级，新版本才升级；同版本异内容给可见提示并保留本机
        let root2 = VocabTestSupport.tempRoot()
        roots.append(root2)
        let e1 = try EnglishOSEngine(root: root2, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: v12, vocabularyCatalogURL: nil)
        XCTAssertEqual(e1.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.2.0")
        e1.userDB.close()
        let e2 = try EnglishOSEngine(root: root2, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: v11, vocabularyCatalogURL: nil)
        XCTAssertEqual(e2.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.2.0")
        e2.userDB.close()
        let e3 = try EnglishOSEngine(root: root2, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: sameVersionDifferent, vocabularyCatalogURL: nil)
        XCTAssertEqual(e3.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.2.0")
        XCTAssertTrue(e3.packs.startupWarnings.contains { $0.contains("同版本内容不同") }, "\(e3.packs.startupWarnings)")
        e3.userDB.close()
        let e4 = try EnglishOSEngine(root: root2, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: v13, vocabularyCatalogURL: nil)
        XCTAssertEqual(e4.packs.activationRows(status: "active").first { $0.packId == "VOCAB-TEST" }?.packVersion, "1.3.0")
        XCTAssertTrue(e4.packs.startupWarnings.isEmpty, "\(e4.packs.startupWarnings)")
        e4.userDB.close()
    }
}
