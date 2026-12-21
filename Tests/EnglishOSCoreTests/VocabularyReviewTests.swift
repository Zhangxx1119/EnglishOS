import XCTest
@testable import EnglishOSCore

final class VocabularyReviewTests: XCTestCase {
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

    private func candidate(_ engine: EnglishOSEngine, _ headword: String) throws -> VocabularyCandidate {
        try XCTUnwrap(engine.vocabulary.catalog.candidates.first { $0.headword == headword })
    }

    private func practiceTask(_ engine: EnglishOSEngine, _ c: VocabularyCandidate, _ type: VocabularyTaskType, kind: String = "practice") throws -> VocabularyTask {
        let sense = try XCTUnwrap(c.senses.first)
        return engine.vocabulary.makeTask(candidate: c, sense: sense, taskType: type, kind: kind, catalog: engine.catalog, isNew: false, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: "自由练习")
    }

    func testPlanOverviewNewRecognitionRetryAndIdempotency() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let d1 = VocabTestSupport.date(1)
        let d3 = VocabTestSupport.date(3)
        let plan = try XCTUnwrap(eng.vocabulary.ensureDefaultPlan())
        XCTAssertEqual(plan.planId, "week1")
        XCTAssertEqual(plan.totalItems, 60)
        XCTAssertEqual(plan.title, "首周 60 词")
        let preview = try XCTUnwrap(eng.vocabulary.planPreview(presetId: "week1", now: d0))
        XCTAssertEqual(preview.total, 60)
        XCTAssertEqual(preview.newItems, 60)
        XCTAssertEqual(preview.mastered, 0)
        XCTAssertEqual(preview.pendingCount, 0)

        var overview = eng.vocabulary.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(overview.planTitle, "首周 60 词")
        XCTAssertEqual(overview.dailyNewLimit, 10)
        XCTAssertEqual(overview.newIntroducedToday, 0)
        XCTAssertEqual(overview.newTasks.count, 10)
        XCTAssertEqual(overview.newTasks.map { $0.lemma }, ["sorry", "repeat", "slowly", "hear", "again", "say", "mean", "spell", "check", "need"])
        XCTAssertEqual(overview.weekDay, 1)
        XCTAssertEqual(overview.sentencePatterns.count, 1)
        XCTAssertEqual(overview.sentencePatterns[0].promptFrame, "Could you ___?")
        XCTAssertEqual(overview.collocations.count, 3)
        XCTAssertEqual(overview.dueTasks.count, 0)

        // W09：作答前先保存 attempt，提交一次后重复提交同一 attemptId 不产生新记录/新调度
        let first = overview.newTasks[0]
        let start = try eng.vocabulary.startAttempt(task: first, catalog: eng.catalog, now: d0)
        XCTAssertTrue(start.isNew)
        XCTAssertFalse(start.isReview)
        XCTAssertEqual(start.taskType, .recognition)
        XCTAssertEqual(start.options.count, 4)
        XCTAssertEqual(start.options[try XCTUnwrap(start.correctIndex)], "抱歉，对不起")
        // 未提交前可恢复同一 attempt（断点）
        XCTAssertEqual(eng.vocabulary.loadActiveAttempt()?.attemptId, start.attemptId)
        let outcome = try eng.vocabulary.submitAttempt(attemptId: start.attemptId, answer: start.options[try XCTUnwrap(start.correctIndex)], catalog: eng.catalog, now: d0)
        XCTAssertEqual(outcome.classification, .independent)
        XCTAssertEqual(outcome.correct, true)
        XCTAssertEqual(outcome.intervalDays, 3)
        XCTAssertEqual(outcome.nextDueDay, DayClock.addDays(3, to: DayClock.dayKey(for: d0)))
        XCTAssertFalse(outcome.alreadyExisted)
        XCTAssertNil(eng.vocabulary.loadActiveAttempt())
        let mastery = try XCTUnwrap(eng.learning.masteryRow(targetKind: "word_meaning", targetId: "m.sorry.1", ability: "reading"))
        XCTAssertEqual(mastery.level, .initialIndependent)
        XCTAssertEqual(mastery.intervalDays, 3)

        // 重复提交同一 attemptId：返回原结果，不新增调度
        let duplicate = try eng.vocabulary.submitAttempt(attemptId: start.attemptId, answer: "错误答案", catalog: eng.catalog, now: d0)
        XCTAssertTrue(duplicate.alreadyExisted)
        XCTAssertEqual(duplicate.classification, .independent)
        XCTAssertEqual(eng.vocabulary.activeMeaningReviewTasks().count, 1)
        let masteryAfter = try XCTUnwrap(eng.learning.masteryRow(targetKind: "word_meaning", targetId: "m.sorry.1", ability: "reading"))
        XCTAssertEqual(masteryAfter.independentCount, 1)
        XCTAssertEqual(masteryAfter.level, .initialIndependent)

        overview = eng.vocabulary.overview(catalog: eng.catalog, now: d0)
        XCTAssertEqual(overview.newIntroducedToday, 1)
        XCTAssertEqual(overview.newTasks.count, 9)
        XCTAssertEqual(overview.newTasks.first?.lemma, "repeat")
        XCTAssertEqual(overview.dueTasks.count, 0)
        XCTAssertEqual(overview.upcomingCount, 1)
        XCTAssertEqual(overview.weekDay, 1)

        // 待复练：下一学习日换场景再练
        let repeatTask = overview.newTasks[0]
        let retryStart = try eng.vocabulary.startAttempt(task: repeatTask, catalog: eng.catalog, now: d0)
        let wrongIndex = (try XCTUnwrap(retryStart.correctIndex) + 1) % retryStart.options.count
        let retryOutcome = try eng.vocabulary.submitAttempt(attemptId: retryStart.attemptId, answer: retryStart.options[wrongIndex], catalog: eng.catalog, now: d0)
        XCTAssertEqual(retryOutcome.classification, .retry)
        XCTAssertEqual(retryOutcome.correct, false)
        XCTAssertEqual(retryOutcome.nextDueDay, DayClock.dayKey(for: d1))
        let retryMastery = try XCTUnwrap(eng.learning.masteryRow(targetKind: "word_meaning", targetId: "m.repeat.1", ability: "reading"))
        XCTAssertEqual(retryMastery.level, .needsRetrain)
        XCTAssertEqual(retryMastery.retryCount, 1)

        overview = eng.vocabulary.overview(catalog: eng.catalog, now: d1)
        XCTAssertEqual(overview.dueTasks.map { $0.lemma }, ["repeat"])
        XCTAssertEqual(overview.dueTasks.first?.taskType, .recognition)
        XCTAssertTrue(overview.dueTasks.first?.isReview ?? false)
        XCTAssertNotNil(overview.dueTasks.first?.reviewTaskId)
        let reviewTask = try XCTUnwrap(overview.dueTasks.first)
        let reviewStart = try eng.vocabulary.startAttempt(task: reviewTask, catalog: eng.catalog, now: d1)
        XCTAssertEqual(reviewStart.options[try XCTUnwrap(reviewStart.correctIndex)], retryOutcome.cn)
        let reviewOutcome = try eng.vocabulary.submitAttempt(attemptId: reviewStart.attemptId, answer: reviewStart.options[try XCTUnwrap(reviewStart.correctIndex)], catalog: eng.catalog, now: d1)
        XCTAssertEqual(reviewOutcome.classification, .independent)
        XCTAssertEqual(reviewOutcome.nextDueDay, DayClock.addDays(3, to: DayClock.dayKey(for: d1)))
        // 已到期的 sorry 仍在计划内，d3 到期
        let overviewD3 = eng.vocabulary.overview(catalog: eng.catalog, now: d3)
        XCTAssertTrue(overviewD3.dueTasks.contains { $0.lemma == "sorry" })
    }

    func testMultiAbilityEvidenceW02W10W18() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let c = try candidate(eng, "check")
        let sense = try XCTUnwrap(c.senses.first)
        let meaningId = sense.meaningId

        // 看词识义独立
        let readStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, c, .recognition), catalog: eng.catalog, now: d0)
        let readOut = try eng.vocabulary.submitAttempt(attemptId: readStart.attemptId, answer: readStart.options[try XCTUnwrap(readStart.correctIndex)], catalog: eng.catalog, now: d0)
        XCTAssertEqual(readOut.classification, .independent)
        // 拼写独立（大小写不敏感由 WordNormalizer 归一）
        let spellStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, c, .spelling), catalog: eng.catalog, now: d0)
        XCTAssertTrue(spellStart.options.isEmpty)
        XCTAssertNil(spellStart.correctIndex)
        let spellOut = try eng.vocabulary.submitAttempt(attemptId: spellStart.attemptId, answer: "  CHECK ", catalog: eng.catalog, now: d0)
        XCTAssertEqual(spellOut.classification, .independent)
        // 听音识义：答错 → 待复练，保留看/拼证据
        let listenStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, c, .listening), catalog: eng.catalog, now: d0)
        XCTAssertNotNil(listenStart.audioId)
        eng.vocabulary.markAudioPlayed(attemptId: listenStart.attemptId)
        let wrongIndex = (try XCTUnwrap(listenStart.correctIndex) + 1) % listenStart.options.count
        let listenOut = try eng.vocabulary.submitAttempt(attemptId: listenStart.attemptId, answer: listenStart.options[wrongIndex], catalog: eng.catalog, now: d0)
        XCTAssertEqual(listenOut.classification, .retry)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: meaningId, ability: "reading")?.level, .initialIndependent)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: meaningId, ability: "spelling")?.level, .initialIndependent)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: meaningId, ability: "listening")?.level, .needsRetrain)
        // W02：读懂且拼对但听不出，下次优先推荐听辨
        XCTAssertEqual(eng.vocabulary.recommendedPracticeAbility(meaningId: meaningId), .listening)
        // W18：只对目标义项记证据，不影响同词其他义项
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: "m.update.2", ability: "reading"))

        // 主动口语：自评/文字替代只记未评估，不产生独立口语证据（W10）
        let speakStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, c, .speaking), catalog: eng.catalog, now: d0)
        XCTAssertTrue(speakStart.options.isEmpty)
        let speakOut = try eng.vocabulary.submitAttempt(attemptId: speakStart.attemptId, answer: "check", selfRating: "said", catalog: eng.catalog, now: d0)
        XCTAssertEqual(speakOut.classification, .notEvaluated)
        XCTAssertNil(speakOut.correct)
        XCTAssertTrue(speakOut.headline.contains("自评"))
        let speakAgain = try eng.vocabulary.startAttempt(task: practiceTask(eng, c, .speaking), catalog: eng.catalog, now: d0)
        let speakOut2 = try eng.vocabulary.submitAttempt(attemptId: speakAgain.attemptId, answer: "", selfRating: "unsure", catalog: eng.catalog, now: d0)
        XCTAssertEqual(speakOut2.classification, .notEvaluated)
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: meaningId, ability: "speaking"))

        // W14：4 个有效检查 + 2 个自评：只显示次数，不显示小样本百分比
        var growth = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: d0)
        let speakingRow = try XCTUnwrap(growth.rows.first { $0.label == "能说出" })
        XCTAssertEqual(speakingRow.valid, 0)
        XCTAssertEqual(speakingRow.notEvaluated, 2)
        XCTAssertEqual(speakingRow.selfAssessed, 2)
        XCTAssertFalse(speakingRow.showsRate)
        XCTAssertNil(speakingRow.rateText)
        let readingRow = try XCTUnwrap(growth.rows.first { $0.label == "能看懂" })
        XCTAssertEqual(readingRow.valid, 1)
        XCTAssertFalse(readingRow.showsRate)
        // 其余 3 个有效检查（拼写、听辨待复练与另一词读）→ 用 sorry 再完成两词练习
        let sorry = try candidate(eng, "sorry")
        for type in [VocabularyTaskType.recognition, .recognition] {
            let s = try eng.vocabulary.startAttempt(task: practiceTask(eng, sorry, type), catalog: eng.catalog, now: d0)
            let ans = s.options[try XCTUnwrap(s.correctIndex)]
            _ = try eng.vocabulary.submitAttempt(attemptId: s.attemptId, answer: ans, catalog: eng.catalog, now: d0)
        }
        print("NOTE growth check placeholder")
        growth = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: d0)
        XCTAssertGreaterThanOrEqual(growth.totalValid, 4)
        XCTAssertEqual(growth.rows.count, 4)
        XCTAssertEqual(growth.rows.map { $0.label }, ["能看懂", "能听懂", "能说出", "能写出"])
        XCTAssertGreaterThan(growth.trainableCandidates, 0)
        XCTAssertGreaterThan(growth.resolvedCandidates, 0)

        // 场景搭配：只对具备搭配的词开放；正确则记 writing 证据
        let sorryForColloc = sorry
        let collocStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, sorryForColloc, .collocation), catalog: eng.catalog, now: d0)
        XCTAssertEqual(collocStart.options.count, 4)
        let collocOut = try eng.vocabulary.submitAttempt(attemptId: collocStart.attemptId, answer: collocStart.options[try XCTUnwrap(collocStart.correctIndex)], catalog: eng.catalog, now: d0)
        XCTAssertEqual(collocOut.classification, .independent)
        XCTAssertNotNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: sorry.primaryMeaningId, ability: "writing"))
        // 新候选没有搭配材料：明确拒绝，不伪造
        let hear = try candidate(eng, "hear")
        XCTAssertThrowsError(try eng.vocabulary.startAttempt(task: practiceTask(eng, hear, .collocation), catalog: eng.catalog, now: d0)) { error in
            XCTAssertEqual(error as? VocabularyError, .materialMissing("搭配材料"))
        }
    }

    func testHelpUsedRecordsAssistedW06() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let c = try candidate(eng, "ready")
        let task = try practiceTask(eng, c, .recognition)
        let start = try eng.vocabulary.startAttempt(task: task, catalog: eng.catalog, now: d0)
        let outcome = try eng.vocabulary.submitAttempt(attemptId: start.attemptId, answer: start.options[try XCTUnwrap(start.correctIndex)], helpUsed: true, catalog: eng.catalog, now: d0)
        XCTAssertEqual(outcome.classification, .assisted)
        XCTAssertEqual(eng.learning.masteryRow(targetKind: "word_meaning", targetId: c.primaryMeaningId, ability: "reading")?.level, .needsHelp)
        XCTAssertEqual(outcome.intervalDays, 0)
        // 正式检查期间所有可检索句子仍不含试题/参考答案（W06 依赖既有隔离与帮助留痕）
        for query in ["ready", "update", "work", "check"] {
            let result = eng.lookup(query)
            for example in result.entries.flatMap({ $0.examples }) + result.sentenceMatches {
                XCTAssertTrue(["teaching", "example"].contains(example.role))
                XCTAssertFalse(example.sentenceId.hasPrefix("s.ex.model"))
            }
        }
    }

    func testFavoritesSourcesNotesAndMeaningIsolationW03W04() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let update = try XCTUnwrap(eng.vocabulary.catalog.candidate(byCandidateId: "V0030"))
        let noun = try XCTUnwrap(update.senses.first { $0.meaningId == "m.update.1" })
        let verb = try XCTUnwrap(update.senses.first { $0.meaningId == "m.update.2" })
        XCTAssertEqual(noun.pos, "n.")
        XCTAssertEqual(verb.pos, "v.")

        // W03：名词 update 从两处材料收藏，再加动词义 → 两个义项，两处名词来源，名词复习不重复
        XCTAssertTrue(eng.vocabulary.addFavoriteMeaning(wordId: update.wordId, meaningId: noun.meaningId, title: "update", subtitle: "n. · \(noun.cn)", sourceKind: "course", sourceId: "B01", sourceLesson: "B01-02", now: d0))
        XCTAssertFalse(eng.vocabulary.addFavoriteMeaning(wordId: update.wordId, meaningId: noun.meaningId, title: "update", subtitle: "n. · \(noun.cn)", sourceKind: "lesson", sourceId: "B01-02", sourceLesson: "B01-02", now: d0))
        XCTAssertTrue(eng.vocabulary.addFavoriteMeaning(wordId: update.wordId, meaningId: verb.meaningId, title: "update", subtitle: "v. · \(verb.cn)", sourceKind: "vocab", sourceId: update.candidateId, now: d0))
        XCTAssertEqual(eng.vocabulary.favoriteMeanings().count, 2)
        XCTAssertEqual(eng.vocabulary.favoriteSources(meaningId: noun.meaningId).count, 2)
        XCTAssertEqual(eng.vocabulary.favoriteSources(meaningId: verb.meaningId).count, 1)
        let nounTask1 = try XCTUnwrap(eng.vocabulary.addMeaningReview(wordId: update.wordId, meaningId: noun.meaningId, title: "update \(noun.cn)", now: d0))
        let nounTask2 = try XCTUnwrap(eng.vocabulary.addMeaningReview(wordId: update.wordId, meaningId: noun.meaningId, title: "update \(noun.cn)", now: d0))
        XCTAssertEqual(nounTask1, nounTask2)
        XCTAssertEqual(eng.vocabulary.activeMeaningReviewTasks().filter { $0.targetId == noun.meaningId }.count, 1)
        let verbTask = try XCTUnwrap(eng.vocabulary.addMeaningReview(wordId: update.wordId, meaningId: verb.meaningId, title: "update \(verb.cn)", ability: .speaking, now: d0))
        XCTAssertNotEqual(verbTask, nounTask1)
        XCTAssertEqual(eng.vocabulary.activeTasks(forMeaningId: verb.meaningId).first?.ability, "speaking")
        // 取消收藏保留学习历史（此处验证收藏移除但任务与来源隔离）
        XCTAssertFalse(eng.vocabulary.toggleFavoriteMeaning(wordId: update.wordId, meaningId: noun.meaningId, title: "update", subtitle: "n.", sourceKind: "course", sourceId: "B01"))
        XCTAssertFalse(eng.vocabulary.isFavoriteMeaning(noun.meaningId))
        XCTAssertTrue(eng.vocabulary.isFavoriteMeaning(verb.meaningId))
        XCTAssertTrue(eng.vocabulary.favoriteSources(meaningId: noun.meaningId).isEmpty)
        XCTAssertEqual(eng.vocabulary.activeTasks(forMeaningId: noun.meaningId).count, 1)

        // W04：选中 work 名词义后收藏、朗读、重开；引用正确义项和词性，动词历史不受影响
        let work = try XCTUnwrap(eng.vocabulary.catalog.candidate(byCandidateId: "V0047"))
        let workVerb = try XCTUnwrap(work.senses.first { $0.meaningId == "m.work.1" })
        let workNoun = try XCTUnwrap(work.senses.first { $0.meaningId == "m.work.2" })
        XCTAssertEqual(workNoun.pos, "n.")
        XCTAssertEqual(workNoun.cn, "工作（名词）")
        let detail = try XCTUnwrap(eng.vocabulary.wordDetail(wordId: work.wordId, catalog: eng.catalog))
        XCTAssertEqual(detail.senses.map { $0.pos }, ["v.", "n."])
        XCTAssertNotNil(detail.audioId)
        let nounDetail = try XCTUnwrap(eng.vocabulary.meaningDetail(meaningId: workNoun.meaningId, catalog: eng.catalog))
        XCTAssertEqual(nounDetail.wordId, "work")
        XCTAssertEqual(nounDetail.pos, "n.")
        XCTAssertEqual(nounDetail.cn, "工作（名词）")
        XCTAssertTrue(eng.vocabulary.addFavoriteMeaning(wordId: work.wordId, meaningId: workNoun.meaningId, title: "work", subtitle: "n. · \(workNoun.cn)", sourceKind: "vocab", sourceId: work.candidateId, now: d0))
        // 重开（重新查询）后收藏引用仍是名词义
        let favorite = try XCTUnwrap(eng.vocabulary.favoriteMeanings().first { $0.meaningId == workNoun.meaningId })
        XCTAssertEqual(favorite.subtitle, "n. · 工作（名词）")
        let reopened = try XCTUnwrap(eng.vocabulary.meaningDetail(meaningId: favorite.meaningId, catalog: eng.catalog))
        XCTAssertEqual(reopened.pos, "n.")
        XCTAssertEqual(reopened.cn, "工作（名词）")
        // 在动词义上产生历史，不影响名词义
        let verbStart = try eng.vocabulary.startAttempt(task: practiceTask(eng, work, .recognition), catalog: eng.catalog, now: d0) // primary sense m.work.1
        XCTAssertEqual(verbStart.meaningId, workVerb.meaningId)
        let nounStart = try eng.vocabulary.startAttempt(task: eng.vocabulary.makeTask(candidate: work, sense: workNoun, taskType: .recognition, kind: "practice", catalog: eng.catalog, isNew: false, reviewTaskId: nil, dueDay: nil, intervalDays: 0, reason: ""), catalog: eng.catalog, now: d0)
        XCTAssertEqual(nounStart.options[try XCTUnwrap(nounStart.correctIndex)], "工作（名词）")
        let nounOutcome = try eng.vocabulary.submitAttempt(attemptId: nounStart.attemptId, answer: "工作（名词）", catalog: eng.catalog, now: d0)
        XCTAssertEqual(nounOutcome.classification, .independent)
        XCTAssertNotNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: workNoun.meaningId, ability: "reading"))
        XCTAssertNil(eng.learning.masteryRow(targetKind: "word_meaning", targetId: workVerb.meaningId, ability: "reading"))
        // 个人笔记绑定义项
        eng.vocabulary.saveNote(meaningId: workNoun.meaningId, body: "名词：一份工作 / 工作内容", now: d0)
        XCTAssertEqual(eng.vocabulary.noteBody(meaningId: workNoun.meaningId), "名词：一份工作 / 工作内容")
        XCTAssertEqual(eng.vocabulary.noteBody(meaningId: workVerb.meaningId), "")
        XCTAssertEqual(eng.vocabulary.noteRows().count, 1)
    }

    func testDiagnosisTW01RemindersAndGrowth() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let session = eng.vocabulary.diagnosisSession(catalog: eng.catalog, now: d0)
        XCTAssertEqual(session.items.count, 12)
        XCTAssertEqual(session.deadlineSeconds, 300)
        let counts = Dictionary(grouping: session.items, by: { $0.domain }).mapValues { $0.count }
        XCTAssertEqual(counts["基础沟通"], 6)
        XCTAssertEqual(counts["职场商务"], 3)
        XCTAssertEqual(counts["软件开发"], 2)
        XCTAssertEqual(counts["电商业务"], 1)
        for item in session.items {
            XCTAssertEqual(item.listeningOptions.count, 4)
            XCTAssertEqual(item.readingOptions.count, 4)
            XCTAssertEqual(item.listeningOptions[try XCTUnwrap(item.listeningCorrectIndex)], item.cn)
            XCTAssertEqual(item.readingOptions[try XCTUnwrap(item.readingCorrectIndex)], item.cn)
        }
        // 未完成全部：先测 5 个听、4 个看
        var listening: [String: Bool] = [:]
        var reading: [String: Bool] = [:]
        for (i, item) in session.items.enumerated() {
            if i < 5 { listening[item.candidateId] = i < 3 }
            if i < 4 { reading[item.candidateId] = i < 3 }
        }
        let partial = eng.vocabulary.recordDiagnosis(items: session.items, listening: listening, reading: reading, speakingSelfReports: session.items.prefix(3).reduce(into: [:]) { $0[$1.candidateId] = "said" }, now: d0)
        XCTAssertEqual(partial.totalItems, 12)
        XCTAssertEqual(partial.testedItems, 5) // 前 5 个都有听/看至少一项；第 5 个只听
        XCTAssertEqual(partial.listeningUnderstood, 3)
        XCTAssertEqual(partial.readingUnderstood, 3)
        XCTAssertEqual(partial.speakingTested, 3)
        XCTAssertEqual(partial.untestedItems, 7)
        XCTAssertTrue(partial.advice.contains("看懂 3 个，听懂 3 个"), partial.advice)
        XCTAssertFalse(partial.advice.contains("你的词汇量有"))
        XCTAssertFalse(partial.advice.contains("%"))
        XCTAssertTrue(partial.advice.contains("未完成项按未测记录"))
        XCTAssertFalse(partial.weakListening.isEmpty)
        let latest = try XCTUnwrap(eng.vocabulary.latestDiagnosis())
        XCTAssertEqual(latest.id, 1)
        XCTAssertEqual(latest.advice, partial.advice)
        XCTAssertEqual(latest.testedItems, 5)

        // 全完成 + 输入建议输出
        var fullL: [String: Bool] = [:]
        var fullR: [String: Bool] = [:]
        for item in session.items { fullL[item.candidateId] = true; fullR[item.candidateId] = true }
        let full = eng.vocabulary.recordDiagnosis(items: session.items, listening: fullL, reading: fullR, now: d0)
        XCTAssertEqual(full.testedItems, 12)
        XCTAssertEqual(full.listeningUnderstood, 12)
        XCTAssertEqual(full.readingUnderstood, 12)
        XCTAssertEqual(full.untestedItems, 0)
        XCTAssertTrue(full.advice.contains("看懂 12 个，听懂 12 个"))
        XCTAssertEqual(eng.vocabulary.latestDiagnosis()?.id, 2)
    }

    func testGrowthReportRateThresholdAndReviewCapBoundaries() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let candidates = ["sorry", "repeat", "slowly", "hear", "again"].map { try! candidate(eng, $0) }
        // 4 个独立有效检查：< 5 只显示次数
        for c in candidates.prefix(4) {
            let s = try eng.vocabulary.startAttempt(task: practiceTask(eng, c, .recognition), catalog: eng.catalog, now: d0)
            _ = try eng.vocabulary.submitAttempt(attemptId: s.attemptId, answer: s.options[try XCTUnwrap(s.correctIndex)], catalog: eng.catalog, now: d0)
        }
        var report = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: d0)
        var reading = try XCTUnwrap(report.rows.first { $0.label == "能看懂" })
        XCTAssertEqual(reading.valid, 4)
        XCTAssertFalse(reading.showsRate)
        XCTAssertNil(reading.rateText)
        XCTAssertEqual(report.totalValid, 4)
        XCTAssertEqual(report.rows.count, 4)
        // 第 5 个有效样本后显示比例
        let fifth = candidates[4]
        let s5 = try eng.vocabulary.startAttempt(task: practiceTask(eng, fifth, .recognition), catalog: eng.catalog, now: d0)
        _ = try eng.vocabulary.submitAttempt(attemptId: s5.attemptId, answer: s5.options[try XCTUnwrap(s5.correctIndex)], catalog: eng.catalog, now: d0)
        report = eng.vocabulary.growthReport(days: 7, catalog: eng.catalog, now: d0)
        reading = try XCTUnwrap(report.rows.first { $0.label == "能看懂" })
        XCTAssertEqual(reading.valid, 5)
        XCTAssertTrue(reading.showsRate)
        XCTAssertEqual(reading.rateText, "5/5")
        XCTAssertEqual(report.totalValid, 5)
        XCTAssertGreaterThanOrEqual(report.resolvedCandidates, 292)
        XCTAssertGreaterThanOrEqual(report.trainableCandidates, 292)
        // 记录可追溯到具体词与证据
        XCTAssertEqual(reading.evidences.count, 5)
        XCTAssertTrue(reading.evidences.allSatisfy { $0.classification == .independent })
        // 计划进度同步
        let preview = try XCTUnwrap(eng.vocabulary.planPreview(presetId: "week1", now: d0))
        XCTAssertEqual(preview.learning + preview.mastered, 5)
    }

    func testMeaningReviewOfflineAndMissingDictionaryPack() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let hear = try candidate(eng, "hear")
        _ = eng.vocabulary.addMeaningReview(wordId: hear.wordId, meaningId: hear.primaryMeaningId, title: "hear 听见", ability: .listening, now: d0)
        XCTAssertFalse(eng.offlineReadiness(now: d0).bannerIsWarning)
        let review = try eng.learning.reviewQueue(catalog: eng.catalog, now: d0)
        XCTAssertTrue(review.contains { $0.isVocabularyTask && $0.title.contains("hear") })
        // 不装词典包：新课包词条不在命中中，词义复习被视为缺材料
        let root = VocabTestSupport.tempRoot()
        roots.append(root)
        let noDict = try EnglishOSEngine(root: root, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: nil, vocabularyCatalogURL: VocabTestSupport.catalogURL)
        XCTAssertTrue(noDict.lookup("hear").entries.isEmpty)
        _ = noDict.vocabulary.addMeaningReview(wordId: hear.wordId, meaningId: hear.primaryMeaningId, title: "hear 听见", ability: .listening, now: d0)
        XCTAssertTrue(noDict.offlineReadiness(now: d0).bannerIsWarning)
    }
}
