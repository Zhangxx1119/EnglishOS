import XCTest
import GRDB
@testable import EnglishOSCore

final class StageLearningTests: StageTestCase {

    // MARK: - SL-A01 / SL-A02 目录、预算与内容清单

    func testCatalogShapeBudgetsAndInventory() throws {
        let catalog = try StageCatalog.loadBundled()
        XCTAssertEqual(catalog.stages.count, 10)
        XCTAssertEqual(catalog.gates.count, 32)
        XCTAssertEqual(Set(catalog.gates.map(\.id)).count, 32)
        XCTAssertEqual(catalog.gates.map(\.id).sorted(), (1...32).map { String(format: "G%02d", $0) })

        let budgets = catalog.budgets
        XCTAssertEqual(budgets.map(\.minutes), [5, 15, 30, 60])
        let expected: [(Int, Int, Int, Int, Int, Int)] = [
            (5, 0, 0, 1, 3, 1),
            (15, 2, 3, 4, 5, 1),
            (30, 5, 5, 9, 8, 3),
            (60, 10, 15, 20, 10, 5)
        ]
        for (b, e) in zip(budgets, expected) {
            XCTAssertEqual(b.minutes, e.0)
            XCTAssertEqual(b.review, e.1)
            XCTAssertEqual(b.vocab, e.2)
            XCTAssertEqual(b.teaching, e.3)
            XCTAssertEqual(b.practice, e.4)
            XCTAssertEqual(b.wrapUp, e.5)
            XCTAssertEqual(b.review + b.vocab + b.teaching + b.practice + b.wrapUp, b.minutes)
            XCTAssertEqual(catalog.budget(minutes: b.minutes), b)
        }

        XCTAssertTrue(catalog.isEditorialPreview, "内置内容当前为教研预览稿，必须如实标记")
        XCTAssertEqual(catalog.gates.flatMap(\.checkItems).filter(\.isApprovedForFormalCheck).count, 0, "内置教研预览检查题已审数为 0")

        for gate in catalog.gates {
            XCTAssertFalse(gate.sections.isEmpty, "\(gate.id) 必须有小节")
            for sec in gate.sections {
                XCTAssertTrue(sec.id.hasPrefix("foundation.\(gate.id)."), "小节锚点必须稳定且不带日期/尝试号：\(sec.id)")
                XCTAssertFalse(sec.id.contains("2026"))
                XCTAssertFalse(sec.explanation.isEmpty || sec.practice.isEmpty, "\(sec.id) 必须有讲解与练习")
            }
        }

        let f = try makeFixture()
        let overview = f.progress.overviewSummary()
        XCTAssertEqual(overview.totalGates, 32)
        XCTAssertEqual(overview.learnableGateCount, 32)
        XCTAssertEqual(overview.approvedCheckItemCount, 0)
        XCTAssertEqual(overview.totalCheckItems, catalog.gates.flatMap(\.checkItems).count)
        XCTAssertEqual(overview.learnedGateCount, 0)
        XCTAssertEqual(overview.verifiedGateCount, 0)
        XCTAssertTrue(overview.suggestsFoundation, "首次进入未开始时给出阶段主线建议，不改原主线")
        XCTAssertFalse(overview.mainlineIsFoundation)
        XCTAssertTrue(overview.nextActionText.contains("G01") || overview.nextActionText.contains(f.catalog.gate(id: "G01")!.title))
    }

    func testG20OptionalExcludedAndG28OrderedGoalsAndG29G32Content() throws {
        let catalog = try StageCatalog.loadBundled()
        let f = try makeFixture()

        let g20 = try XCTUnwrap(catalog.gate(id: "G20"))
        let req20 = g20.requiredSections
        XCTAssertEqual(req20.count, 1)
        XCTAssertEqual(req20.first?.slug, "past-continuous")
        XCTAssertEqual(g20.sections.filter { !$0.isRequired }.count, 3)
        let gp20Before = try XCTUnwrap(f.progress.gateProgress(gateID: "G20"))
        XCTAssertEqual(gp20Before.requiredSectionCount, 1)
        XCTAssertEqual(gp20Before.optionalSectionCount, 3)
        XCTAssertFalse(gp20Before.isLearned)

        // 仅学 3 个拓展小节不能替代必修
        for opt in g20.sections.filter({ !$0.isRequired }) {
            try learnSection(opt, in: f)
        }
        let gp20OptOnly = try XCTUnwrap(f.progress.gateProgress(gateID: "G20"))
        XCTAssertEqual(gp20OptOnly.learnedRequiredSectionCount, 0)
        XCTAssertEqual(gp20OptOnly.learnedOptionalSectionCount, 3)
        XCTAssertFalse(gp20OptOnly.isLearned, "拓展小节不计入必修分母，也不能替代必修")

        // 完成唯一必修后即使拓展已学或其余场景下未学拓展均判已学
        try learnSection(try XCTUnwrap(req20.first), in: f)
        let gp20Learned = try XCTUnwrap(f.progress.gateProgress(gateID: "G20"))
        XCTAssertTrue(gp20Learned.isLearned)
        XCTAssertEqual(gp20Learned.learnedRequiredSectionCount, 1)
        XCTAssertFalse(gp20Learned.isVerified, "已学不等于独立验证")

        // G20 新建一个未学拓展不影响必修判定（上面已全学拓展，再用 G20 的 req 数量核对分母即可）
        XCTAssertEqual(f.progress.overviewSummary().totalRequiredSections,
                       catalog.gates.reduce(0) { $0 + $1.requiredSections.count })

        // G28 八个小目标固定顺序，每次推进一个
        let g28 = try XCTUnwrap(catalog.gate(id: "G28"))
        let expectedSlugs = ["step-word", "step-phrase", "step-sentence", "step-tense", "step-pattern", "step-clause", "step-paragraph", "step-message"]
        let req28 = catalog.sections(gateID: "G28", requiredOnly: true)
        XCTAssertEqual(req28.map(\.slug), expectedSlugs)
        XCTAssertTrue(req28.allSatisfy(\.isRequired))
        XCTAssertEqual(f.progress.currentGoalIndex(forGate: "G28"), 0)

        var dayOffset = 0
        for (idx, sec) in req28.enumerated() {
            XCTAssertEqual(f.progress.currentGoalIndex(forGate: "G28"), idx)
            let now = Date(timeIntervalSince1970: 1_798_000_000 + Double(dayOffset * 86_400))
            try learnSection(sec, in: f, now: now)
            XCTAssertEqual(f.progress.currentGoalIndex(forGate: "G28"), idx + 1, "每次只推进一个小目标")
            dayOffset += 1
        }
        XCTAssertEqual(f.progress.currentGoalIndex(forGate: "G28"), 8)
        XCTAssertTrue(f.progress.gateProgress(gateID: "G28")?.isLearned == true)

        // G29 篇章与 G32 两轮跟进/负责人/更新时间内容真实存在
        let g29 = try XCTUnwrap(catalog.gate(id: "G29"))
        XCTAssertTrue(g29.sections.flatMap(\.allItems).contains { !$0.passage.isEmpty })
        let g32 = try XCTUnwrap(catalog.gate(id: "G32"))
        let g32Text = g32.sections.map { ($0.title + $0.explanation + $0.rules.joined() + $0.practice.map(\.prompt).joined() + $0.transfer.map(\.prompt).joined()) }.joined()
        XCTAssertTrue(g32Text.contains("负责人") || g32Text.contains("owner") || g32Text.lowercased().contains("owner"))
        XCTAssertTrue(g32Text.contains("更新") || g32Text.lowercased().contains("update"))
        XCTAssertFalse(g32.sections.flatMap(\.allItems).filter { $0.type == "freeSentence" }.isEmpty)
    }

    // MARK: - SL-A03 G17 诊断反馈

    func testG17GraderDiagnostics() throws {
        let catalog = try StageCatalog.loadBundled()
        let didP01 = try XCTUnwrap(catalog.item(id: "foundation.G17.did-questions.p01"))
        XCTAssertTrue(didP01.isKeyApplication)
        let r1 = StageGrader.grade(item: didP01, answer: StageAnswer.text("Did you checked the logs?"))
        XCTAssertEqual(r1.classification, .retry)
        XCTAssertEqual(r1.isCorrect, false)
        XCTAssertEqual(r1.feedback.markedToken, "checked")
        XCTAssertTrue(r1.feedback.errorPoint.contains("checked") && r1.feedback.errorPoint.contains("check"))
        XCTAssertTrue(r1.feedback.reason.contains("原形") || r1.feedback.reason.contains("did"), "原因须指出 Did 后用原形")

        let beP03 = try XCTUnwrap(catalog.item(id: "foundation.G17.be-branch.p03"))
        let r2 = StageGrader.grade(item: beP03, answer: StageAnswer.text("Did the server was down?"))
        XCTAssertEqual(r2.classification, .retry)
        XCTAssertFalse(r2.feedback.reason.isEmpty)
        XCTAssertTrue(r2.feedback.reason.contains("was") || r2.feedback.errorPoint.contains("was"))

        let didntP03 = try XCTUnwrap(catalog.item(id: "foundation.G17.didnt-negation.p03"))
        let r3 = StageGrader.grade(item: didntP03, answer: StageAnswer.text("sent"))
        XCTAssertEqual(r3.classification, .retry)
        XCTAssertTrue(r3.feedback.reason.contains("send") && r3.feedback.reason.contains("didn't") || r3.feedback.reason.contains("原形"))

        let irrP01 = try XCTUnwrap(catalog.item(id: "foundation.G17.irregular-past.p01"))
        let r4 = StageGrader.grade(item: irrP01, answer: StageAnswer.text("We sended the file"))
        XCTAssertEqual(r4.classification, .retry)
        XCTAssertTrue(r4.feedback.reason.contains("sent"), "send 的不规则过去式提示须给出 sent")

        // 辅助提示后答对仍标辅助，不算独立
        let r5 = StageGrader.grade(item: didP01, answer: correctAnswer(for: didP01), flags: StageGradeFlags(hintUsed: true))
        XCTAssertEqual(r5.classification, .assisted)
        XCTAssertTrue(r5.countsForLearning)

        // 自评不算独立
        let freeItem = try XCTUnwrap(catalog.gate(id: "G17")?.sections.flatMap(\.allItems).first { $0.type == "freeSentence" })
        let r6 = StageGrader.grade(item: freeItem, answer: StageAnswer(text: "I checked it yesterday.", selfAssess: true, selfAssessPassed: true))
        XCTAssertTrue(r6.selfAssess)
        XCTAssertEqual(r6.classification, .notEvaluated)
        XCTAssertTrue(r6.countsForLearning)
        XCTAssertEqual(r6.evidenceLabel, "自评对照·待独立验证")
    }

    // MARK: - SL-A04 位置、回看、设为当前、从这里开始、跳过与撤销

    func testPositionBrowseSetCurrentStartHereSkipUnskip() throws {
        let f = try makeFixture()
        f.userDB.setPreference("v2_lesson", "eos2.work.u02.l01")
        let initialCurrent = f.progress.profile().currentGateID
        XCTAssertEqual(initialCurrent, "G01")

        try f.progress.browse(gateID: "G17")
        XCTAssertEqual(f.progress.profile().browseGateID, "G17")
        XCTAssertEqual(f.progress.profile().currentGateID, "G01", "回看旧关只改 browseGateID")
        XCTAssertEqual(f.progress.gateProgress(gateID: "G17")?.isBrowse, true)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G17")?.isLearned, false)
        try f.progress.clearBrowse()
        XCTAssertNil(f.progress.profile().browseGateID)

        // 撤销跳过后保留原因与时间（用 G07，避免后续 startHere("G08") 重写）
        try f.progress.skipGate(gateID: "G07", reason: "已在前司学过")
        let gpSkip = try XCTUnwrap(f.progress.gateProgress(gateID: "G07"))
        XCTAssertTrue(gpSkip.isSkipped)
        XCTAssertEqual(gpSkip.skipReason, "已在前司学过")
        XCTAssertNotNil(gpSkip.skippedAt)
        XCTAssertFalse(gpSkip.isLearned)
        XCTAssertFalse(gpSkip.isVerified)
        XCTAssertEqual(gpSkip.statusText, "已跳过")
        XCTAssertTrue(gpSkip.lastCheckLabel.contains("跳过"))

        try f.progress.unskipGate(gateID: "G07")
        let gpUnskip = try XCTUnwrap(f.progress.gateProgress(gateID: "G07"))
        XCTAssertFalse(gpUnskip.isSkipped)
        XCTAssertEqual(gpUnskip.skipReason, "已在前司学过", "撤销跳过保留原跳过原因")
        XCTAssertNotNil(gpUnskip.skippedAt, "撤销跳过保留原跳过时间")
        XCTAssertEqual(f.progress.profile().currentGateID, "G01")

        // 单独保留 G06 为已跳过，验证「从这里开始」不覆盖原有跳过原因与时间
        try f.progress.skipGate(gateID: "G06", reason: "已在前司学过")
        let g06SkippedAtBefore = f.progress.gateProgress(gateID: "G06")?.skippedAt

        // 先学 G02 全部必修小节，验证「从这里开始」不跳过已学旧关、不授予跳过未学关已学/验证/掌握
        for g02Sec in f.catalog.sections(gateID: "G02", requiredOnly: true) {
            try learnSection(g02Sec, in: f)
        }
        XCTAssertTrue(f.progress.gateProgress(gateID: "G02")?.isLearned == true)

        try f.progress.startHere(gateID: "G08", reason: "项目组直接用到现在进度")
        let p = f.progress.profile()
        XCTAssertEqual(p.currentGateID, "G08")
        XCTAssertEqual(p.browseGateID, nil)
        let gpG08 = try XCTUnwrap(f.progress.gateProgress(gateID: "G08"))
        XCTAssertTrue(gpG08.startedHere)
        XCTAssertFalse(gpG08.isSkipped)
        XCTAssertFalse(gpG08.isLearned, "从这里开始不授予已学")
        XCTAssertFalse(gpG08.isVerified, "从这里开始不授予验证")

        for gid in ["G01", "G03", "G04", "G05", "G06", "G07"] {
            let gp = try XCTUnwrap(f.progress.gateProgress(gateID: gid))
            XCTAssertTrue(gp.isSkipped, "\(gid) 未学未验证应标跳过")
            XCTAssertFalse(gp.isLearned, "\(gid) 跳过不计已学")
            XCTAssertFalse(gp.isVerified, "\(gid) 跳过不计独立验证")
            XCTAssertEqual(gp.mastery.formalEvidenceCount, 0)
        }
        XCTAssertEqual(f.progress.gateProgress(gateID: "G02")?.isSkipped, false, "已学前关不被标记跳过")
        XCTAssertEqual(f.progress.gateProgress(gateID: "G06")?.skipReason, "已在前司学过", "原本已跳过的保留原原因")
        XCTAssertEqual(f.progress.gateProgress(gateID: "G06")?.skippedAt, g06SkippedAtBefore, "原本已跳过的保留原跳过时间")

        let stageInfo = try XCTUnwrap(f.progress.stageProgress(stageID: p.currentStageID))
        XCTAssertEqual(stageInfo.summaryText, "已学 \(stageInfo.learnedGates)/\(stageInfo.totalGates)，跳过 \(stageInfo.skippedGates)，独立验证 \(stageInfo.verifiedGates)/\(stageInfo.totalGates)")
        XCTAssertEqual(f.userDB.preference("v2_lesson"), "eos2.work.u02.l01", "位置操作绝不写 v2_lesson")
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
        let activePlans = countRows("eos2_plan", where: "status = 'active'", in: f.engine)
        XCTAssertEqual(activePlans, 0, "位置操作不自动生成或替换教材计划")

        // 设为当前关只改当前位置，不批量标跳过
        try f.progress.setCurrentGate(gateID: "G10")
        XCTAssertEqual(f.progress.profile().currentGateID, "G10")
        XCTAssertEqual(f.progress.gateProgress(gateID: "G09")?.isSkipped, false)
        XCTAssertFalse(f.progress.gateProgress(gateID: "G10")?.isLearned ?? true)
        XCTAssertEqual(f.userDB.preference("v2_lesson"), "eos2.work.u02.l01")
    }

    func testSetCurrentGateClearsOwnSkippedFlagOnly() throws {
        let f = try makeFixture()
        f.userDB.setPreference("v2_lesson", "eos2.work.u02.l01")
        try f.progress.startHere(gateID: "G06", reason: "从 G06 开始")
        XCTAssertEqual(f.progress.gateProgress(gateID: "G05")?.isSkipped, true)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G05")?.startedHere, false)

        // 手动把已被略过的 G05 设为当前关：只取消 G05 自身略过，不改动 G04 等其他关略过状态
        try f.progress.setCurrentGate(gateID: "G05")
        XCTAssertEqual(f.progress.profile().currentGateID, "G05")
        XCTAssertEqual(f.progress.gateProgress(gateID: "G05")?.isSkipped, false)
        XCTAssertFalse(f.progress.gateProgress(gateID: "G05")?.isLearned ?? true)
        XCTAssertFalse(f.progress.gateProgress(gateID: "G05")?.isVerified ?? true)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G04")?.isSkipped, true)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G04")?.skipReason, "从 G06 开始")
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
        XCTAssertEqual(f.userDB.preference("v2_lesson"), "eos2.work.u02.l01")
    }

    // MARK: - SL-A05 G04 Starter-300

    func testStarterCoverageMissingPacksAndWordPlanIsolation() throws {
        let f = try makeFixture() // 仅 B01 内置包激活
        let now = Date()
        try f.userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO user_word(word_id, lemma, lemma_key, meaning, created_at, updated_at)
                VALUES ('custom.w1', 'custom', 'custom', '自定义词', 1, 1)
                """)
            try db.execute(sql: """
                INSERT INTO vocabulary_plan_item(plan_id, plan_version, meaning_id, word_id, ordinal, state)
                VALUES ('vp.user', 'v1', 'm.keep', 'w.keep', 1, 'active')
                """)
        }
        func userWordSnapshot() -> [String] {
            (try? f.userDB.queue.read { db in
                try Row.fetchAll(db, sql: "SELECT * FROM user_word ORDER BY id").map { r in
                    "\(r["word_id"] as String? ?? "")|\(r["lemma"] as String? ?? "")|\(r["meaning"] as String? ?? "")"
                }
            }) ?? []
        }
        func vocabPlanSnapshot() -> [String] {
            (try? f.userDB.queue.read { db in
                try Row.fetchAll(db, sql: "SELECT * FROM vocabulary_plan_item ORDER BY ordinal").map { r in
                    "\(r["plan_id"] as String? ?? "")|\(r["meaning_id"] as String? ?? "")|\(r["state"] as String? ?? "")"
                }
            }) ?? []
        }
        let userWordBefore = userWordSnapshot()
        let vocabPlanBefore = vocabPlanSnapshot()
        XCTAssertEqual(userWordBefore.count, 1)
        XCTAssertEqual(vocabPlanBefore.count, 1)

        let installed = f.progress.installedPackIDs()
        XCTAssertTrue(installed.contains("B01"))
        XCTAssertFalse(installed.contains("VOCAB-CORE"))

        let snap0 = f.progress.starterSnapshot()
        XCTAssertEqual(snap0.batches.count, 15)
        XCTAssertEqual(snap0.builtInTotal, 226)
        XCTAssertEqual(snap0.extensionTotal, 74)
        XCTAssertEqual(Set(snap0.batches.flatMap(\.items).map(\.wordId)).count, 300)
        XCTAssertEqual(snap0.subBatchSize, 5, "默认小批 5 词")
        XCTAssertEqual(snap0.words.count, 5)
        XCTAssertEqual(snap0.builtInReadyCount, 37, "仅装 B01 时内置就绪 37 词")
        XCTAssertEqual(snap0.extensionReadyCount, 0, "未装扩展包时 74 扩展词不就绪")
        XCTAssertGreaterThan(snap0.extensionTotal - snap0.extensionReadyCount, 0)

        let missingInAll = snap0.allWords.filter(\.missingPack)
        XCTAssertEqual(missingInAll.count, 263, "仅装 B01 时对应包未激活的词共 263 个（含全部 74 个拓展词）")
        let extensionWords = snap0.allWords.filter { !$0.item.builtInGroup }
        XCTAssertEqual(extensionWords.count, 74)
        XCTAssertTrue(extensionWords.allSatisfy(\.missingPack))
        for m in missingInAll {
            XCTAssertFalse(m.packReady, "packReady 仍如实反映词包未激活事实")
            XCTAssertTrue(m.canLearnOffline, "未装对应词包的词均有内置离线词卡，可直接离线学习")
            XCTAssertNotEqual(m.statusLabel, "未装扩展包·不判错")
            XCTAssertFalse(m.satisfied, "未学习前不计已掌握/回忆正确")
        }

        // 减量到 3 与 1
        try f.progress.setStarterSubBatchSize(3, now: now)
        XCTAssertEqual(f.progress.starterSnapshot().subBatchSize, 3)
        XCTAssertEqual(f.progress.starterSnapshot().words.count, 3)
        try f.progress.setStarterSubBatchSize(1, now: now)
        XCTAssertEqual(f.progress.starterSnapshot().words.count, 1)
        try f.progress.setStarterSubBatchSize(5, now: now)

        // 主题切换保留已学标记与去重进度
        let firstBatch = f.catalog.starterBatchesSorted()[0]
        let secondBatch = f.catalog.starterBatchesSorted()[2]
        let probeWord = firstBatch.items[0].wordId
        try f.progress.markStarterWordStudied(wordID: probeWord, now: now)
        try f.progress.selectStarterTheme(batchID: secondBatch.batchId, now: now)
        XCTAssertEqual(f.progress.starterSnapshot().selectedBatchID, secondBatch.batchId)
        try f.progress.startSubBatchFromSelectedTheme(now: now)
        XCTAssertEqual(f.progress.starterSnapshot().activeBatchID, secondBatch.batchId)
        try f.progress.selectStarterTheme(batchID: firstBatch.batchId, now: now)
        try f.progress.startSubBatchFromSelectedTheme(now: now)
        let backSnap = f.progress.starterSnapshot()
        XCTAssertEqual(backSnap.activeBatchID, firstBatch.batchId)
        XCTAssertTrue(backSnap.allWords.first(where: { $0.item.wordId == probeWord })?.studied == true, "切回主题已学去重进度保留")

        // 部分完成推进：未学词滚入下一小批，已回忆正确词不重复出现
        let fresh = try makeFixture()
        try fresh.progress.setStarterSubBatchSize(4, now: now)
        let w0 = fresh.progress.starterSnapshot().words
        XCTAssertEqual(w0.count, 4)
        XCTAssertTrue(w0.allSatisfy { $0.canLearnOffline }, "小批内全部词均可离线学习")
        let unsatisfiedWord = try XCTUnwrap(w0.last).item.wordId
        var answeredWordIDs = Set<String>()
        for w in w0.dropLast() where w.canLearnOffline {
            let recall = fresh.progress.starterRecallItem(for: w.item)
            let started = try fresh.progress.startOrResumeAttempt(item: recall, context: .starter, contextRef: recall.sectionId, resumeExisting: false, now: now)
            _ = try fresh.progress.submit(attemptID: started.attemptID, item: recall, answer: correctAnswer(for: recall), elapsedSeconds: 10, now: now)
            answeredWordIDs.insert(w.item.wordId)
        }
        XCTAssertEqual(answeredWordIDs.count, 3)
        let partialSnap = fresh.progress.starterSnapshot()
        XCTAssertFalse(partialSnap.isCurrentSubBatchComplete)
        XCTAssertFalse(partialSnap.canContinueToG05)
        try fresh.progress.advanceStarterSubBatch(now: now)
        let rolledSnap = fresh.progress.starterSnapshot()
        XCTAssertTrue(rolledSnap.words.contains { $0.item.wordId == unsatisfiedWord }, "剩余未学词滚入后续小批")
        XCTAssertTrue(Set(rolledSnap.words.map(\.item.wordId)).isDisjoint(with: answeredWordIDs), "已回忆正确词不重复排入下一小批")

        // 完成当前小批学习+回忆（全部离线可学词均计入）即可继续 G05，但不授予正式验证
        var guardLoop = 0
        while !fresh.progress.starterSnapshot().isCurrentSubBatchComplete && guardLoop < 10 {
            guardLoop += 1
            for w in fresh.progress.starterSnapshot().words where w.canLearnOffline {
                try fresh.progress.markStarterWordStudied(wordID: w.item.wordId, now: now)
                let recall = fresh.progress.starterRecallItem(for: w.item)
                let started = try fresh.progress.startOrResumeAttempt(item: recall, context: .starter, contextRef: recall.sectionId, resumeExisting: false, now: now)
                _ = try fresh.progress.submit(attemptID: started.attemptID, item: recall, answer: correctAnswer(for: recall), elapsedSeconds: 10, now: now)
            }
        }
        let doneSnap = fresh.progress.starterSnapshot()
        XCTAssertTrue(doneSnap.isCurrentSubBatchComplete)
        XCTAssertTrue(doneSnap.canContinueToG05, "完成一个小批学习+回忆即可继续 G05")
        let g04p = try XCTUnwrap(fresh.progress.gateProgress(gateID: "G04"))
        XCTAssertTrue(g04p.isLearned)
        XCTAssertFalse(g04p.isVerified, "G04 起步批次规则不等于关卡独立验证")
        XCTAssertFalse(g04p.isSkipped)

        // 原五档词计划与自定义词书分毫未动；starter 流程也不改写 user_word / vocabulary_plan_item；不污染 knowledge_mastery
        XCTAssertEqual(userWordSnapshot(), userWordBefore)
        XCTAssertEqual(vocabPlanSnapshot(), vocabPlanBefore)
        XCTAssertEqual(countRows("user_word", in: fresh.engine), 0)
        XCTAssertEqual(countRows("vocabulary_plan_item", in: fresh.engine), 0)
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
        XCTAssertEqual(countRows("knowledge_mastery", in: fresh.engine), 0)

        // 安装完整内置三包后 226 内置词全部就绪
        let fullF = try makeFixture(installCoreAndPlus: true)
        let fullSnap = fullF.progress.starterSnapshot()
        XCTAssertEqual(fullSnap.installedPackIDs.intersection(StageCatalog.defaultBuiltInPackIDs).count, 3)
        XCTAssertEqual(fullSnap.builtInReadyCount, 226)
        XCTAssertEqual(fullSnap.builtInTotal, 226)
    }

    // MARK: - SL-A06 草稿、求助原子性、换版只读、幂等回执、中断恢复与真实时长

    func testDraftHelpAtomicityVersionMismatchIdempotencyAndRecovery() throws {
        let f = try makeFixture()
        let sec = try XCTUnwrap(f.catalog.sections(gateID: "G01", requiredOnly: true).first)
        let item = try XCTUnwrap(sec.practice.first)
        let day = DayClock.dayKey()
        f.userDB.setPreference("v2_lesson", "eos2.work.u02.l01")

        // 预先存在一条经典命名空间的 eos2_attempt_link，阶段绝不写入也不得改动它
        try f.userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO eos2_attempt_link(namespace, attempt_id, objective_id, family, content_version, submitted_at)
                VALUES ('eos2', 'eos2.keep.attempt1', 'obj.keep', 'fam.keep', 'v1', 1)
                """)
        }
        func linkSnapshot() -> [String: String] {
            (try? f.userDB.queue.read { db -> [String: String] in
                guard let r = try Row.fetchOne(db, sql: "SELECT * FROM eos2_attempt_link WHERE attempt_id = 'eos2.keep.attempt1'") else { return [:] }
                var out: [String: String] = [:]
                for name in r.columnNames {
                    let v: DatabaseValue = r[name]
                    switch v.storage {
                    case .null: out[name] = "null"
                    case .int64(let n): out[name] = "i:\(n)"
                    case .double(let d): out[name] = "d:\(d)"
                    case .string(let s): out[name] = "s:\(s)"
                    case .blob(let b): out[name] = "b:\(b.count)"
                    }
                }
                return out
            }) ?? [:]
        }
        let linkBefore = linkSnapshot()
        XCTAssertEqual(linkBefore["attempt_id"], "s:eos2.keep.attempt1")

        let started = try f.progress.startOrResumeAttempt(item: item, context: .practice, contextRef: sec.id)
        let resumed = try f.progress.startOrResumeAttempt(item: item, context: .practice, contextRef: sec.id)
        XCTAssertEqual(resumed.attemptID, started.attemptID, "同一入口未提交尝试恢复同一 attemptID")
        XCTAssertTrue(resumed.resumed)

        let draftAns = correctAnswer(for: item)
        try f.progress.saveDraft(attemptID: started.attemptID, answer: draftAns)
        let loaded = try XCTUnwrap(f.progress.loadDraft(attemptID: started.attemptID))
        XCTAssertEqual(loaded.answer.storedText, draftAns.storedText)
        XCTAssertEqual(loaded.answer.selectedOptionIds, draftAns.selectedOptionIds)
        XCTAssertFalse(loaded.isSubmitted)
        XCTAssertFalse(loaded.isReadOnly)

        // 求助事务注入失败：不返回 true、不写 assistance_event、不置标志
        struct InjectedError: Error {}
        let beforeHelpCount = countRows("assistance_event", where: "attempt_id = '\(started.attemptID)'", in: f.engine)
        XCTAssertThrowsError(
            try f.progress.requestHelp(attemptID: started.attemptID, kind: .hint, item: item) { _ in throw InjectedError() }
        )
        XCTAssertEqual(countRows("assistance_event", where: "attempt_id = '\(started.attemptID)'", in: f.engine), beforeHelpCount)
        XCTAssertEqual(f.progress.loadDraft(attemptID: started.attemptID)?.hintUsed, false)

        let helpOK = try f.progress.requestHelp(attemptID: started.attemptID, kind: .hint, item: item)
        XCTAssertTrue(helpOK, "未提交时可展示提示")
        XCTAssertEqual(f.progress.loadDraft(attemptID: started.attemptID)?.hintUsed, true)

        // 模拟提交中断：抛出回滚后草稿仍未提交、无 study_interval，重试成功一次
        XCTAssertThrowsError(
            try f.progress.submit(attemptID: started.attemptID, item: item, answer: correctAnswer(for: item), elapsedSeconds: 37) { _ in
                throw InjectedError()
            }
        )
        XCTAssertEqual(f.progress.loadDraft(attemptID: started.attemptID)?.isSubmitted, false)
        XCTAssertEqual(countRows("study_interval", where: "source = 'stage' AND ref_id = '\(started.attemptID)'", in: f.engine), 0)

        let r1 = try f.progress.submit(attemptID: started.attemptID, item: item, answer: correctAnswer(for: item), elapsedSeconds: 37)
        XCTAssertFalse(r1.alreadyExisted)
        XCTAssertFalse(r1.formal, "有提示且 practice 上下文不可作正式证据")
        XCTAssertEqual(r1.classification, .assisted)

        let intervalsAfterFirst = countRows("study_interval", where: "source = 'stage'", in: f.engine)
        let secondsAfterFirst = f.userDB.effectiveSeconds(day: day)
        XCTAssertEqual(secondsAfterFirst, 37)

        // 重复提交幂等：alreadyExisted、时长与复习不重复推进
        let r2 = try f.progress.submit(attemptID: started.attemptID, item: item, answer: correctAnswer(for: item), elapsedSeconds: 999)
        XCTAssertTrue(r2.alreadyExisted)
        XCTAssertEqual(countRows("study_interval", where: "source = 'stage'", in: f.engine), intervalsAfterFirst)
        XCTAssertEqual(f.userDB.effectiveSeconds(day: day), secondsAfterFirst)
        XCTAssertEqual(countRows("learning_record", where: "attempt_id = '\(started.attemptID)'", in: f.engine), 1)
        let stageIntervals = try f.userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT local_day, effective_seconds FROM study_interval WHERE source = 'stage'")
        }
        XCTAssertEqual(stageIntervals.count, 1)
        let intervalDay: String = stageIntervals[0]["local_day"]
        let intervalSec: Int = stageIntervals[0]["effective_seconds"]
        XCTAssertEqual(intervalDay, day)
        XCTAssertEqual(intervalSec, 37)
        XCTAssertGreaterThan(f.userDB.intPreference("day_budget_minutes", default: 60), 0)

        // 已提交后求助返回 false 且不新增事件
        let helpAfter = try f.progress.requestHelp(attemptID: started.attemptID, kind: .modelAnswer, item: item)
        XCTAssertFalse(helpAfter)
        let recBeforeRebuild = try f.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT effective_seconds FROM daily_statistics WHERE local_day = ?", arguments: [day])
        }
        f.userDB.rebuildDailyStatistics()
        let recAfterRebuild = try f.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT effective_seconds FROM daily_statistics WHERE local_day = ?", arguments: [day])
        }
        XCTAssertEqual(recBeforeRebuild, 37)
        XCTAssertEqual(recAfterRebuild, 37, "rebuildDailyStatistics 必须精确复现有效学习时长")

        // 换版：旧草稿只读保留，新版本换发新尝试号，旧尝试提交抛 staleItemVersion
        let unsubItem = sec.practice.dropFirst().first ?? item
        let unsub = try f.progress.startOrResumeAttempt(item: unsubItem, context: .practice, contextRef: sec.id)
        try f.progress.saveDraft(attemptID: unsub.attemptID, answer: StageAnswer(text: "old draft text keep me"))
        let f2 = try makeFixture(engine: f.engine, mutate: { doc in
            for gi in doc.gates.indices where doc.gates[gi].id == "G01" {
                for si in doc.gates[gi].sections.indices {
                    for ii in doc.gates[gi].sections[si].practice.indices where doc.gates[gi].sections[si].practice[ii].id == unsubItem.id {
                        doc.gates[gi].sections[si].practice[ii].prompt += "（已修订）"
                    }
                }
            }
        })
        let newItem = try XCTUnwrap(f2.catalog.item(id: unsubItem.id))
        XCTAssertNotEqual(f2.catalog.itemVersion(newItem), f.catalog.itemVersion(unsubItem))
        let switched = try f2.progress.startOrResumeAttempt(item: newItem, context: .practice, contextRef: sec.id)
        XCTAssertNotEqual(switched.attemptID, unsub.attemptID)
        XCTAssertEqual(switched.replacedReadOnlyAttemptID, unsub.attemptID)
        let oldDraftOnNewCatalog = try XCTUnwrap(f2.progress.loadDraft(attemptID: unsub.attemptID))
        XCTAssertTrue(oldDraftOnNewCatalog.isReadOnly)
        XCTAssertTrue(oldDraftOnNewCatalog.isVersionMismatch)
        XCTAssertEqual(f.progress.loadDraft(attemptID: unsub.attemptID)?.answer.text, "old draft text keep me", "旧版草稿原文保留不丢")
        XCTAssertThrowsError(try f2.progress.submit(attemptID: unsub.attemptID, item: newItem, answer: correctAnswer(for: newItem), elapsedSeconds: 10)) { err in
            guard case StageError.staleItemVersion = err else {
                return XCTFail("期望 staleItemVersion，实际 \(err)")
            }
        }

        // 绝不写 eos2_attempt_link，也不污染 namespace='eos2'
        XCTAssertEqual(countRows("eos2_attempt_link", where: "namespace != 'eos2' OR attempt_id NOT LIKE 'eos2.%'", in: f.engine), 0)
        XCTAssertEqual(linkSnapshot(), linkBefore)
        XCTAssertEqual(f.userDB.preference("v2_lesson"), "eos2.work.u02.l01")
    }

    // MARK: - SL-A07 长期掌握边界与 G30/G31 证据规则（Progress 层）

    func testSectionLearnedEvidenceLabelsAndGateNotMastery() throws {
        let f = try makeFixture()
        let sec = try XCTUnwrap(f.catalog.sections(gateID: "G01", requiredOnly: true).first)
        _ = try f.progress.completeTeaching(sectionID: sec.id, elapsedSeconds: 30)
        XCTAssertFalse(f.progress.sectionProgress(sectionID: sec.id)?.isLearned ?? true)

        // 全部练习只做一半 + 应用未做 → 未学
        for it in sec.practice.prefix(max(0, sec.practice.count - 1)) {
            let st = try f.progress.startOrResumeAttempt(item: it, context: .practice, contextRef: sec.id, resumeExisting: false)
            _ = try f.progress.submit(attemptID: st.attemptID, item: it, answer: practiceAnswer(for: it), elapsedSeconds: 10)
        }
        XCTAssertFalse(f.progress.sectionProgress(sectionID: sec.id)?.isLearned ?? true)

        try learnSection(sec, in: f)
        let sp = try XCTUnwrap(f.progress.sectionProgress(sectionID: sec.id))
        XCTAssertTrue(sp.isLearned)
        XCTAssertEqual(sp.practiceTotalCount, sec.practice.count)
        XCTAssertEqual(sp.practiceAnsweredCount, sp.practiceTotalCount)

        // 提示辅助也算已学，但单独标证据且非独立验证
        let item = sec.practice[0]
        let st = try f.progress.startOrResumeAttempt(item: item, context: .practice, contextRef: sec.id, resumeExisting: false)
        _ = try f.progress.requestHelp(attemptID: st.attemptID, kind: .hint)
        let helped = try f.progress.submit(attemptID: st.attemptID, item: item, answer: correctAnswer(for: item), elapsedSeconds: 10)
        XCTAssertEqual(helped.classification, .assisted)
        XCTAssertTrue(helped.countsForLearning)
        let sp2 = try XCTUnwrap(f.progress.sectionProgress(sectionID: sec.id))
        XCTAssertTrue(sp2.isLearned)
        XCTAssertTrue(sp2.hasAssistedEvidence)
        XCTAssertTrue(sp2.evidenceLabel.contains("辅助"))

        // 练习上下文即使全对已审题也非正式长期掌握证据
        let gp = try XCTUnwrap(f.progress.gateProgress(gateID: "G01"))
        XCTAssertEqual(gp.mastery.formalEvidenceCount, 0)
        XCTAssertEqual(gp.mastery.level, .unseen)
    }

    func testG30AudioUndeliveredAndTextAssistNeverCountsAsListening() throws {
        let f = try makeFixture(approvedCheckItems: true, mutate: { doc in
            for gi in doc.gates.indices where doc.gates[gi].id == "G30" {
                for si in doc.gates[gi].sections.indices {
                    for ii in doc.gates[gi].sections[si].practice.indices where doc.gates[gi].sections[si].practice[ii].requiresAudio {
                        doc.gates[gi].sections[si].practice[ii].reviewStatus = "approved"
                        doc.gates[gi].sections[si].practice[ii].formalEvidence = true
                    }
                }
            }
        })
        let audioItem = try XCTUnwrap(f.catalog.item(id: "foundation.G30.minimal-pairs.p01"))
        XCTAssertTrue(audioItem.requiresListeningEvidence)
        XCTAssertFalse(audioItem.isAudioDelivered, "内置 G30 音频未交付 audioId 为空")
        XCTAssertFalse(audioItem.audioScript.isEmpty)

        // 正式复习上下文 + 声称音频可用也不能让未交付音频形成正式听力证据
        let st = try f.progress.startOrResumeAttempt(item: audioItem, context: .review, contextRef: audioItem.sectionId, resumeExisting: false)
        XCTAssertEqual(f.progress.loadDraft(attemptID: st.attemptID)?.transcriptRevealed, false, "盲听默认隐藏原文")
        try f.progress.markAudioPlayed(attemptID: st.attemptID)
        let r = try f.progress.submit(attemptID: st.attemptID, item: audioItem, answer: correctAnswer(for: audioItem), elapsedSeconds: 12, audioAvailable: true)
        XCTAssertEqual(r.classification, .notEvaluated)
        XCTAssertFalse(r.formal)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G30")?.mastery.formalEvidenceCount, 0)

        // 查看原文后作答 → 辅助且明确非听辨证据
        let st2 = try f.progress.startOrResumeAttempt(item: audioItem, context: .practice, contextRef: audioItem.sectionId, resumeExisting: false)
        XCTAssertTrue(try f.progress.requestHelp(attemptID: st2.attemptID, kind: .originalText, item: audioItem))
        XCTAssertEqual(f.progress.loadDraft(attemptID: st2.attemptID)?.transcriptRevealed, true)
        let r2 = try f.progress.submit(attemptID: st2.attemptID, item: audioItem, answer: correctAnswer(for: audioItem), elapsedSeconds: 12, audioAvailable: true)
        XCTAssertEqual(r2.classification, .assisted)
        XCTAssertFalse(r2.formal)
        XCTAssertEqual(r2.evidenceLabel, "已看原文/文字辅助·非听辨独立证据")

        // 文字辅助练习显式标记非听辨独立证据
        let st3 = try f.progress.startOrResumeAttempt(item: audioItem, context: .practice, contextRef: audioItem.sectionId, resumeExisting: false)
        let r3 = try f.progress.submit(attemptID: st3.attemptID, item: audioItem, answer: correctAnswer(for: audioItem, textAssisted: true), elapsedSeconds: 10, audioAvailable: false)
        XCTAssertEqual(r3.classification, .assisted)
        XCTAssertFalse(r3.formal)
        XCTAssertEqual(r3.evidenceLabel, "已看原文/文字辅助·非听辨独立证据")
    }

    func testG31SelfAssessSpeakingPendingReviewAndNoPronunciationScore() throws {
        let f = try makeFixture()
        let item = try XCTUnwrap(f.catalog.gate(id: "G31")?.sections.flatMap(\.allItems).first { $0.type == "freeSentence" })
        let st = try f.progress.startOrResumeAttempt(item: item, context: .practice, contextRef: item.sectionId, resumeExisting: false)
        let r = try f.progress.submit(
            attemptID: st.attemptID, item: item,
            answer: StageAnswer(text: "Could you send me the update, please?", selfAssess: true, selfAssessPassed: true),
            elapsedSeconds: 25
        )
        XCTAssertTrue(r.selfAssess)
        XCTAssertEqual(r.classification, .notEvaluated)
        XCTAssertFalse(r.formal)
        XCTAssertTrue(r.evidenceLabel.contains("自评") || r.evidenceLabel.contains("对照"))
        XCTAssertFalse(r.feedback.body.contains("发音分数"), "不给发音分数")

        let gp = try XCTUnwrap(f.progress.gateProgress(gateID: "G31"))
        XCTAssertEqual(gp.mastery.formalEvidenceCount, 0)
        XCTAssertGreaterThan(gp.mastery.pendingReviewCount, 0)
        XCTAssertTrue(gp.mastery.label.contains("待评阅"))
    }

    // MARK: - SL-A08 统一笔记锚点、搜索与返回原关原小节

    func testUnifiedNotesStableAnchorsSearchAndClassicIsolation() throws {
        let f = try makeFixture()
        let sec1 = try XCTUnwrap(f.catalog.sections(gateID: "G01", requiredOnly: true).first)
        let sec2 = try XCTUnwrap(f.catalog.section(id: "foundation.G17.did-questions"))

        let n1 = try XCTUnwrap(try f.progress.saveSectionNote(sectionID: sec1.id, body: "case 变化口诀：主格动宾反身各归位"))
        XCTAssertEqual(n1.kind, NoteKind.stageSection.rawValue)
        XCTAssertEqual(n1.refID, sec1.id)
        XCTAssertTrue(n1.refID.hasPrefix("foundation.G01."))
        XCTAssertFalse(n1.refID.contains(DayClock.dayKey()), "锚点不含日期：\(n1.refID)")
        XCTAssertFalse(n1.refID.contains("sa."), "锚点不含尝试号：\(n1.refID)")

        // 同一小节再次保存是更新同一行，不重复堆叠
        _ = try f.progress.saveSectionNote(sectionID: sec1.id, body: "case 变化口诀（复习版）")
        XCTAssertEqual(f.progress.allSectionNotes().count, 1)
        XCTAssertEqual(f.progress.sectionNote(sectionID: sec1.id), "case 变化口诀（复习版）")

        _ = try f.progress.saveSectionNote(sectionID: sec2.id, body: "Did 后用原形 check，不看 logs 被 checked 干扰")
        let classic = try XCTUnwrap(try f.engine.notes.save(kind: .lesson, refID: "eos2.work.u02.l01", body: "经典课文 U02 笔记 checked"))

        let hits = f.engine.notes.search("Did 后用原形")
        XCTAssertEqual(hits.count, 1)
        XCTAssertEqual(hits.first?.kind, NoteKind.stageSection.rawValue)
        let foundSec = try XCTUnwrap(hits.first.flatMap { f.progress.sectionForNote($0) })
        XCTAssertEqual(foundSec.id, sec2.id)
        XCTAssertEqual(foundSec.gateId, "G17")

        // 经典笔记与阶段笔记各自独立；按类型行数检索也可命中阶段笔记
        XCTAssertEqual(f.progress.sectionForNote(classic), nil)
        let byKind = f.engine.notes.search(NoteKind.stageSection.title)
        XCTAssertEqual(byKind.filter { $0.kind == NoteKind.stageSection.rawValue }.count, 2)

        // 小节检查记录即使跨多次提交/跨日期，笔记锚点保持不变
        try learnSection(sec1, in: f)
        XCTAssertEqual(f.progress.allSectionNotes().first(where: { $0.refID == sec1.id })?.refID, sec1.id)
    }

    // MARK: - SL-A09 v5→v6 迁移与含阶段数据的备份恢复

    func testMigrationFromV5ToV6PreservesClassicData() throws {
        let root = makeTempRoot()
        let url = root.appendingPathComponent("database/english_user.db")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let queue = try DatabaseQueue(path: url.path)
        try UserDatabase.migrate(queue: queue, upTo: "v5_eos2_plan_and_evidence")
        let tablesAtV5 = try queue.read { db in
            try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type = 'table' AND name LIKE 'stage_%'")
        }
        XCTAssertTrue(tablesAtV5.isEmpty, "v5 库不应提前存在阶段表")
        try queue.write { db in
            try db.execute(sql: "INSERT INTO preference(key, value, updated_at) VALUES ('v2_lesson', 'eos2.work.u02.l01', 1)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('v2_lesson', 'eos2.work.u02.l01', '升级前笔记保留', 1, 1)")
        }
        try queue.close()

        let upgraded = try UserDatabase(url: url)
        XCTAssertEqual(upgraded.preference("v2_lesson"), "eos2.work.u02.l01")
        let schemaVersion = try upgraded.queue.read { db in
            try String.fetchOne(db, sql: "SELECT value FROM app_meta WHERE key = 'schema_version'")
        }
        XCTAssertEqual(schemaVersion, "6")
        let migrations = try upgraded.queue.read { db in
            try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations")
        }
        XCTAssertTrue(migrations.contains("v5_eos2_plan_and_evidence"))
        XCTAssertTrue(migrations.contains("v6_stage_learning"))
        let notes = try upgraded.queue.read { db in
            try String.fetchAll(db, sql: "SELECT body FROM note WHERE ref_kind = 'v2_lesson'")
        }
        XCTAssertEqual(notes, ["升级前笔记保留"])
        // 重复执行迁移幂等
        try UserDatabase.migrate(queue: upgraded.queue)
        XCTAssertEqual(try upgraded.queue.read { db in try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations") }.count, migrations.count)
        upgraded.close()
    }

    func testBackupExportAndRestoreRestoresStageProgressNotesAndClassicData() throws {
        let f = try makeFixture(installCoreAndPlus: true)
        let sec = try XCTUnwrap(f.catalog.sections(gateID: "G01", requiredOnly: true).first)
        _ = try f.progress.saveSectionNote(sectionID: sec.id, body: "备份前阶段笔记")
        _ = try f.engine.notes.save(kind: .lesson, refID: "eos2.work.u02.l01", body: "备份前经典笔记")
        try f.progress.setCurrentGate(gateID: "G03")
        let st = try f.progress.startOrResumeAttempt(item: sec.practice[0], context: .practice, contextRef: sec.id)
        _ = try f.progress.submit(attemptID: st.attemptID, item: sec.practice[0], answer: correctAnswer(for: sec.practice[0]), elapsedSeconds: 42)
        _ = try f.progress.addSectionReviewTask(sectionID: sec.id)

        let stageAttemptCountBefore = countRows("stage_attempt", in: f.engine)
        let lrCountBefore = countRows("learning_record", where: "submitted_at IS NOT NULL", in: f.engine)
        let reviewCountBefore = countRows("review_task", in: f.engine)
        XCTAssertGreaterThan(stageAttemptCountBefore, 0)

        let backup = try BackupService.exportBackup(userDB: f.engine.userDB, packs: f.engine.packs)
        XCTAssertEqual(backup.manifest.schemaVersion, 6)
        XCTAssertTrue(FileManager.default.fileExists(atPath: backup.url.path))

        // 破坏当前库中的阶段进度、笔记与经典笔记
        try f.userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM stage_attempt")
            try db.execute(sql: "DELETE FROM learning_record")
            try db.execute(sql: "DELETE FROM note WHERE ref_kind = 'v2_stage_section'")
            try db.execute(sql: "UPDATE note SET body = '被改坏' WHERE ref_kind = 'v2_lesson'")
            try db.execute(sql: "UPDATE stage_profile SET current_gate_id = 'G01'")
        }
        XCTAssertEqual(countRows("stage_attempt", in: f.engine), 0)
        XCTAssertEqual(f.progress.profile().currentGateID, "G01")

        let restored = try BackupService.restoreBackup(
            url: backup.url, sourceName: "stage-roundtrip",
            userDB: f.engine.userDB, packs: f.engine.packs, now: Date(), clearOnlineKey: {}
        )
        XCTAssertTrue(restored.success, restored.message)
        XCTAssertEqual(countRows("stage_attempt", in: f.engine), stageAttemptCountBefore)
        XCTAssertEqual(countRows("learning_record", where: "submitted_at IS NOT NULL", in: f.engine), lrCountBefore)
        XCTAssertEqual(countRows("review_task", in: f.engine), reviewCountBefore)
        XCTAssertEqual(f.progress.profile().currentGateID, "G03")
        XCTAssertEqual(f.progress.sectionNote(sectionID: sec.id), "备份前阶段笔记")
        XCTAssertEqual(f.progress.sectionForNote(f.progress.allSectionNotes()[0])?.id, sec.id)
        XCTAssertEqual(f.engine.notes.body(kind: .lesson, refID: "eos2.work.u02.l01"), "备份前经典笔记")
        XCTAssertEqual(f.progress.submitResult(attemptID: st.attemptID)?.effectiveSeconds, 42)
    }

    // MARK: - 离线词卡补全与先讲后练契约（2.1.0 改版）

    func testStarterOfflineLexiconCompleteForAll300AndRecallQuality() throws {
        let f = try makeFixture()
        let all = f.catalog.allStarterItems
        XCTAssertEqual(all.count, 300)
        XCTAssertEqual(all.filter(\.hasOfflineEntry).count, 300, "300 词全部内置离线词条")
        let sources = Dictionary(grouping: all, by: { $0.lexicon?.exampleSource ?? "" })
        XCTAssertEqual(sources["课包例句"]?.count, 241)
        XCTAssertEqual(sources["内置教学例句"]?.count, 59)
        XCTAssertEqual(Set(all.compactMap { $0.lexicon?.gloss }).count, 298)

        for st in all {
            let lex = try XCTUnwrap(st.lexicon, st.headword)
            XCTAssertFalse(lex.gloss.isEmpty || lex.gloss == st.headword, st.headword)
            XCTAssertFalse(lex.pos.isEmpty, st.headword)
            XCTAssertTrue(lex.ipaUs.hasPrefix("/") && lex.ipaUs.hasSuffix("/"), "\(st.headword) 音标格式：\(lex.ipaUs)")
            XCTAssertFalse(lex.exampleEn.isEmpty || lex.exampleZh.isEmpty, st.headword)
            XCTAssertFalse(lex.exampleEn.localizedCaseInsensitiveContains("TODO"), st.headword)
            XCTAssertEqual(f.progress.starterGloss(for: st), lex.gloss)

            let q = f.progress.starterRecallItem(for: st)
            XCTAssertEqual(q.type, "singleChoice")
            XCTAssertEqual(q.options.count, 4)
            XCTAssertEqual(Set(q.options.map(\.text)).count, 4, "\(st.headword) 四个选项释义互不重复：\(q.options.map(\.text))")
            XCTAssertFalse(q.options.contains { $0.text.contains("干扰项释义") || $0.text.isEmpty })
            XCTAssertEqual(q.correctOptionIds.count, 1)
            let correctOpt = q.options.first { q.correctOptionIds.contains($0.id) }
            XCTAssertEqual(correctOpt?.text, lex.gloss)
            XCTAssertFalse(q.formalEvidence, "起步回忆题属于练习，不冒充正式验证题")
        }
    }

    func testMissingPackWordsParticipateInSubBatchCompletionWithoutWordbookPollution() throws {
        let f = try makeFixture()
        let now = Date()
        XCTAssertFalse(f.progress.starterSnapshot().installedPackIDs.contains("B02"))

        // 选一个前 5 个位置同时含内置组与拓展组词的主题开启小批（起始游标从 position 最小处开始）。
        let targetBatch = try XCTUnwrap(f.catalog.starterBatchesSorted().first { b in
            let firstFive = b.items.sorted { $0.position < $1.position }.prefix(5)
            return firstFive.contains(where: { !$0.builtInGroup }) && firstFive.contains(where: { $0.builtInGroup })
        })
        try f.progress.selectStarterTheme(batchID: targetBatch.batchId, now: now)
        try f.progress.setStarterSubBatchSize(5, now: now)
        try f.progress.startSubBatchFromSelectedTheme(now: now)

        var snap = f.progress.starterSnapshot()
        let extensionInBatch = snap.words.filter { !$0.item.builtInGroup }
        let builtInInBatch = snap.words.filter { $0.item.builtInGroup }
        XCTAssertFalse(extensionInBatch.isEmpty, "当前小批包含拓展词表词，用于验证其参与完成判定")
        XCTAssertFalse(builtInInBatch.isEmpty, "当前小批同时包含内置组词，便于对比验证")
        XCTAssertTrue(snap.words.allSatisfy(\.canLearnOffline))

        let readyOnly = snap.filteredItems(filter: .readyOnly)
        XCTAssertEqual(readyOnly.count, 300, "全部 300 词离线可学")
        let missingFilter = snap.filteredItems(filter: .missingPack)
        XCTAssertEqual(missingFilter.count, 263, "仅装 B01 时 263 个词对应词包未激活，但全部离线可学")
        XCTAssertTrue(missingFilter.allSatisfy { $0.canLearnOffline })

        // 只标已学不做回忆：小批不完成。
        for w in snap.words {
            try f.progress.markStarterWordStudied(wordID: w.item.wordId, now: now)
        }
        XCTAssertFalse(f.progress.starterSnapshot().isCurrentSubBatchComplete, "仅标已学未回忆不算小批完成")

        // 只对核心内置组词做回忆正确：含拓展词的小批仍不完成。
        for w in snap.words where w.item.builtInGroup {
            let q = f.progress.starterRecallItem(for: w.item)
            let st = try f.progress.startOrResumeAttempt(item: q, context: .starter, contextRef: q.sectionId, resumeExisting: false, now: now)
            _ = try f.progress.submit(attemptID: st.attemptID, item: q, answer: correctAnswer(for: q), elapsedSeconds: 8, now: now)
        }
        XCTAssertFalse(f.progress.starterSnapshot().isCurrentSubBatchComplete, "拓展词未完成回忆前小批不能提前完成")

        // 对拓展词同样完成回忆正确：小批达成完成。
        for w in snap.words where !w.item.builtInGroup {
            let q = f.progress.starterRecallItem(for: w.item)
            let st = try f.progress.startOrResumeAttempt(item: q, context: .starter, contextRef: q.sectionId, resumeExisting: false, now: now)
            _ = try f.progress.submit(attemptID: st.attemptID, item: q, answer: correctAnswer(for: q), elapsedSeconds: 8, now: now)
        }
        snap = f.progress.starterSnapshot()
        XCTAssertTrue(snap.isCurrentSubBatchComplete, "含拓展词在内全部离线可学词回忆达标后小批完成")
        for wid in extensionInBatch.map(\.item.wordId) {
            let st = snap.allWords.first { $0.item.wordId == wid }
            XCTAssertEqual(st?.statusLabel, "回忆正确")
            XCTAssertEqual(st?.packReady, false, "回忆学习不改变词包安装事实")
        }

        XCTAssertEqual(countRows("user_word", in: f.engine), 0)
        XCTAssertEqual(countRows("vocabulary_plan_item", in: f.engine), 0)
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G04")?.isVerified, false)
    }

    func testStageLearningFlowTeachingFirstEntryTargets() {
        for completed in [false, true] {
            XCTAssertEqual(StageLearningFlow.initialTarget(context: .teaching, teachingCompleted: completed), .teaching)
            XCTAssertEqual(StageLearningFlow.initialTarget(context: .practice, teachingCompleted: completed), .teaching)
            XCTAssertEqual(StageLearningFlow.initialTarget(context: .plan, teachingCompleted: completed), .teaching)
            XCTAssertEqual(StageLearningFlow.initialTarget(context: .review, teachingCompleted: completed), .practice)
            XCTAssertEqual(StageLearningFlow.initialTarget(context: .quick, teachingCompleted: completed), .practice)
            XCTAssertEqual(StageLearningFlow.initialTarget(context: .check, teachingCompleted: completed), .practice)
            XCTAssertEqual(StageLearningFlow.initialTarget(context: .starter, teachingCompleted: completed), .practice)
        }
    }

    func testTeachingAttemptOnlyCompletesTeachingPlanStep() throws {
        let f = try makeFixture()
        _ = try f.adapter.activateFoundationMainline(minutes: 15)
        let plan15 = try XCTUnwrap(f.adapter.activeStagePlan())
        let pracStep = try XCTUnwrap(plan15.steps.first(where: { $0.sourceKind == "stage_practice" }))
        let pracSec = try XCTUnwrap(f.adapter.sectionForStep(pracStep))
        let tItem = StageProgressService.teachingItem(for: pracSec)

        // 即使历史或外部调用误把练习步骤 stepID 传给讲解尝试，提交讲解也不得完成练习步骤。
        let started = try f.progress.startOrResumeAttempt(item: tItem, context: .teaching, contextRef: pracSec.id, stepID: pracStep.stepID, resumeExisting: false)
        _ = try f.progress.submit(attemptID: started.attemptID, item: tItem, answer: StageAnswer(), elapsedSeconds: 12)
        XCTAssertEqual(f.adapter.step(stepID: pracStep.stepID)?.status, "ready", "讲解完成不能把练习计划步骤标为 done")
        XCTAssertEqual(f.progress.sectionProgress(sectionID: pracSec.id)?.teachingCompleted, true, "讲解本身仍正常记为教学完成")

        // 真正的讲解计划步骤传自身 stepID 时正常完成。
        _ = try f.adapter.activateFoundationMainline(minutes: 30)
        let plan30 = try XCTUnwrap(f.adapter.activeStagePlan())
        let teachStep = try XCTUnwrap(plan30.steps.first(where: { $0.sourceKind == "stage_teaching" }))
        let tSec = try XCTUnwrap(f.adapter.sectionForStep(teachStep))
        let tItem2 = StageProgressService.teachingItem(for: tSec)
        let st2 = try f.progress.startOrResumeAttempt(item: tItem2, context: .teaching, contextRef: tSec.id, stepID: teachStep.stepID, resumeExisting: false)
        _ = try f.progress.submit(attemptID: st2.attemptID, item: tItem2, answer: StageAnswer(), elapsedSeconds: 15)
        XCTAssertEqual(f.adapter.step(stepID: teachStep.stepID)?.status, "done", "讲解计划步骤传自身 stepID 时应正常标完成")
    }

    func testReplanPreservesTodayDoneStepsAndSummaryEvidence() throws {
        let f = try makeFixture()
        let plan1 = try f.adapter.activateFoundationMainline(minutes: 30)
        let pracSteps = Array(plan1.steps.filter { $0.sourceKind == "stage_practice" }.prefix(2))
        XCTAssertEqual(pracSteps.count, 2)
        var donePracticeAids: [String] = []
        for (idx, st) in pracSteps.enumerated() {
            let started = try f.adapter.startOrResumePlanStep(st)
            let item = try XCTUnwrap(f.catalog.item(id: st.sourceID))
            if idx == 1 {
                _ = try f.progress.requestHelp(attemptID: started.attemptID, kind: .hint)
            }
            _ = try f.progress.submit(attemptID: started.attemptID, item: item, answer: correctAnswer(for: item), elapsedSeconds: 10)
            XCTAssertEqual(f.adapter.step(stepID: st.stepID)?.status, "done")
            donePracticeAids.append(started.attemptID)
        }

        let teachStep = try XCTUnwrap(f.adapter.activeStagePlan()?.steps.first(where: { $0.sourceKind == "stage_teaching" }))
        let tSec = try XCTUnwrap(f.adapter.sectionForStep(teachStep))
        let tItem = StageProgressService.teachingItem(for: tSec)
        let tStarted = try f.progress.startOrResumeAttempt(item: tItem, context: .teaching, contextRef: tSec.id, stepID: teachStep.stepID, resumeExisting: false)
        _ = try f.progress.submit(attemptID: tStarted.attemptID, item: tItem, answer: StageAnswer(), elapsedSeconds: 15)
        XCTAssertEqual(f.adapter.step(stepID: teachStep.stepID)?.status, "done")
        let allDoneAids = Set(donePracticeAids + [tStarted.attemptID])

        let plan2 = try f.adapter.activateFoundationMainline(minutes: 15)
        XCTAssertNotEqual(plan2.planID, plan1.planID)
        XCTAssertEqual(f.adapter.activeStagePlan()?.planID, plan2.planID)
        XCTAssertEqual(plan2.minutes, 15)
        XCTAssertEqual(plan2.steps.count, Set(plan2.steps.map { "\($0.sourceKind)|\($0.sourceID)" }).count, "新计划内同来源步骤不得重复")
        let doneInPlan2 = plan2.steps.filter { $0.status == "done" }
        XCTAssertEqual(doneInPlan2.count, 3, "重排后今天已完成的 2 个练习步骤与 1 个讲解步骤都应保留为 done")
        XCTAssertEqual(Set(doneInPlan2.compactMap(\.attemptID)), allDoneAids, "继承步骤必须保留原 attemptID，今日小结才能读到原独立/辅助回执")
        for kept in doneInPlan2 where kept.sourceKind == "stage_practice" {
            XCTAssertFalse(plan2.steps.contains { $0.sourceKind == "stage_practice" && $0.sourceID == kept.sourceID && $0.status != "done" }, "已完成练习不得再以 ready 重复排入")
        }
        let firstAid = donePracticeAids[0]
        let secondAid = donePracticeAids[1]
        XCTAssertEqual(f.progress.submitResult(attemptID: firstAid)?.classification, .independent)
        XCTAssertEqual(f.progress.submitResult(attemptID: secondAid)?.classification, .assisted)
        XCTAssertEqual(f.adapter.step(stepID: teachStep.stepID)?.planID, plan1.planID, "旧计划及其步骤只归档不删除")

        // 模拟 setStageCurrentGate 等 minutes: nil 的重排入口：沿用最新 15 分钟预算且保留 done
        let plan3 = try f.adapter.activateFoundationMainline(minutes: nil)
        XCTAssertEqual(plan3.minutes, 15, "minutes 为 nil 的重排应沿用最新 v2_budget 偏好而非旧教材快照预算")
        XCTAssertEqual(plan3.steps.filter { $0.status == "done" }.count, 3)

        XCTAssertEqual(countRows("user_word", in: f.engine), 0)
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
    }

    func testPlanStepDraftResumeDoesNotHijackOtherPlanOrAdHocDrafts() throws {
        let f = try makeFixture()
        _ = try f.adapter.activateFoundationMainline(minutes: 30)
        let oldPlan = try XCTUnwrap(f.adapter.activeStagePlan())
        let oldPrac = try XCTUnwrap(oldPlan.steps.first(where: { $0.sourceKind == "stage_practice" }))
        let oldStarted = try f.adapter.startOrResumePlanStep(oldPrac)
        _ = try f.progress.saveDraft(attemptID: oldStarted.attemptID, answer: StageAnswer(text: "draft from old plan"))

        _ = try f.adapter.activateFoundationMainline(minutes: 30)
        let newPlan = try XCTUnwrap(f.adapter.activeStagePlan())
        XCTAssertNotEqual(newPlan.planID, oldPlan.planID)
        let newPrac = try XCTUnwrap(newPlan.steps.first(where: { $0.sourceKind == "stage_practice" && $0.sourceID == oldPrac.sourceID }))
        let item = try XCTUnwrap(f.catalog.item(id: newPrac.sourceID))

        let newStarted = try f.adapter.startOrResumePlanStep(newPrac)
        XCTAssertNotEqual(newStarted.attemptID, oldStarted.attemptID, "旧归档计划步骤的草稿不能被新计划同名练习步骤复用")
        XCTAssertFalse(newStarted.resumed)

        let newResumed = try f.adapter.startOrResumePlanStep(newPrac)
        XCTAssertEqual(newResumed.attemptID, newStarted.attemptID, "同一计划步骤自身的草稿应正常复用")
        XCTAssertTrue(newResumed.resumed)
        let entryTwo = try f.progress.startOrResumeAttempt(item: item, context: .plan, contextRef: item.sectionId)
        XCTAssertEqual(entryTwo.attemptID, newStarted.attemptID, "不传 stepID 的第二入口仍并入最新计划草稿并继承其步骤")

        _ = try f.progress.submit(attemptID: newStarted.attemptID, item: item, answer: correctAnswer(for: item), elapsedSeconds: 10)
        XCTAssertEqual(f.adapter.step(stepID: newPrac.stepID)?.status, "done", "提交后今日活动计划步骤必须标为 done")
        XCTAssertNotEqual(f.adapter.step(stepID: oldPrac.stepID)?.status, "done", "提交新计划尝试不得误改旧归档计划步骤状态")

        let adHoc1 = try f.progress.startOrResumeAttempt(item: item, context: .practice, contextRef: item.sectionId, stepID: nil, resumeExisting: true)
        let adHoc2 = try f.progress.startOrResumeAttempt(item: item, context: .practice, contextRef: item.sectionId, stepID: nil, resumeExisting: true)
        XCTAssertEqual(adHoc1.attemptID, adHoc2.attemptID, "无计划步骤的练习草稿仍按题正常复用")
        let teachingDraft = try f.progress.startOrResumeAttempt(item: item, context: .plan, contextRef: item.sectionId, stepID: newPrac.stepID, resumeExisting: true)
        XCTAssertNotEqual(teachingDraft.attemptID, adHoc1.attemptID, "自由练习草稿不应混入指定 stepID 的计划步骤")
    }

    // MARK: - SL-7 教材散文卫生与 startHere 新增略过差集回归

    func testStageProseHasNoInternalCodesFieldNamesOrStalePackAttribution() throws {
        let catalog = try StageCatalog.loadBundled()
        XCTAssertEqual(catalog.contentVersion, "2.1.0-stage.2")
        XCTAssertTrue(catalog.isEditorialPreview)
        XCTAssertEqual(catalog.gates.flatMap(\.checkItems).count, 503)
        XCTAssertEqual(catalog.gates.flatMap(\.sections).flatMap(\.allItems).count, 2253)
        XCTAssertEqual(catalog.gates.flatMap(\.checkItems).filter(\.isApprovedForFormalCheck).count, 0)

        let gCodeRegex = try NSRegularExpression(pattern: #"(?<![A-Za-z0-9])G[0-9]{2}(?![A-Za-z0-9])"#)
        let fCodeRegex = try NSRegularExpression(pattern: #"(?<![A-Za-z0-9])F[0-9]{2}(?![A-Za-z0-9])"#)
        let bPackRegex = try NSRegularExpression(pattern: #"(?<![A-Za-z0-9])B0[1-8](?![A-Za-z0-9])"#)
        let slugParens = [
            "（base-form）", "（past-tense）", "（past-participle）", "（third-person-form）",
            "（present-participle）", "（step-word）", "（step-phrase）", "（step-sentence）",
            "（step-tense）", "（step-pattern）", "（step-clause）"
        ]

        func matches(_ text: String, _ regex: NSRegularExpression) -> Bool {
            regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
        }
        func assertClean(_ text: String, _ label: String, gateID: String, isPrerequisite: Bool = false) {
            XCTAssertFalse(matches(text, gCodeRegex), "\(label) 散文泄露内部关卡代号: \(text)")
            XCTAssertFalse(text.contains("audioId") || text.contains("audioScript"), "\(label) 散文泄露 audioId/audioScript 字段名")
            if isPrerequisite {
                for sp in slugParens {
                    XCTAssertFalse(text.contains(sp), "\(label) 学前预备泄露内部 slug: \(sp)")
                }
            }
            if gateID == "G04" {
                XCTAssertFalse(matches(text, fCodeRegex) || matches(text, bPackRegex), "\(label) 泄露 F/B 批次包代号: \(text)")
                for kw in ["缺包", "扩展包", "内置包", "VOCAB-CORE", "VOCAB-PLUS"] {
                    XCTAssertFalse(text.contains(kw), "\(label) 残留过时包归属/缺包误导文案「\(kw)」: \(text)")
                }
            }
        }

        for gate in catalog.gates {
            assertClean(gate.prerequisiteText, "\(gate.id).prerequisiteText", gateID: gate.id)
            assertClean(gate.focusNote, "\(gate.id).focusNote", gateID: gate.id)
            for sec in gate.sections {
                assertClean(sec.objective, "\(sec.id).objective", gateID: gate.id)
                assertClean(sec.explanation, "\(sec.id).explanation", gateID: gate.id)
                assertClean(sec.why, "\(sec.id).why", gateID: gate.id)
                assertClean(sec.summary, "\(sec.id).summary", gateID: gate.id)
                assertClean(sec.reviewTip, "\(sec.id).reviewTip", gateID: gate.id)
                assertClean(sec.prerequisite, "\(sec.id).prerequisite", gateID: gate.id, isPrerequisite: true)
                for s in sec.scenarios { assertClean(s, "\(sec.id).scenarios", gateID: gate.id) }
                for r in sec.rules { assertClean(r, "\(sec.id).rules", gateID: gate.id) }
                for e in sec.examples { assertClean(e.note ?? "", "\(sec.id).examples.note", gateID: gate.id) }
                for c in sec.contrasts { assertClean(c.why, "\(sec.id).contrasts.why", gateID: gate.id) }
                for m in sec.mistakes {
                    assertClean(m.error, "\(sec.id).mistakes.error", gateID: gate.id)
                    assertClean(m.reason, "\(sec.id).mistakes.reason", gateID: gate.id)
                    assertClean(m.avoid, "\(sec.id).mistakes.avoid", gateID: gate.id)
                }
            }
            let items = gate.sections.flatMap(\.allItems) + gate.checkItems
            for it in items {
                assertClean(it.prompt, "\(it.id).prompt", gateID: gate.id)
                assertClean(it.explanation, "\(it.id).explanation", gateID: gate.id)
                assertClean(it.keyPoint, "\(it.id).keyPoint", gateID: gate.id)
                assertClean(it.hint, "\(it.id).hint", gateID: gate.id)
                assertClean(it.avoidTip, "\(it.id).avoidTip", gateID: gate.id)
                assertClean(it.sampleAnswer, "\(it.id).sampleAnswer", gateID: gate.id)
                for o in it.options { assertClean(o.text, "\(it.id).options.\(o.id)", gateID: gate.id) }
                XCTAssertEqual(it.reviewStatus, "editorial-preview")
                XCTAssertFalse(it.formalEvidence)
                if ["singleChoice", "multiChoice", "audioChoice"].contains(it.type) {
                    let optIDs = Set(it.options.map(\.id))
                    XCTAssertFalse(it.correctOptionIds.isEmpty)
                    XCTAssertTrue(Set(it.correctOptionIds).isSubset(of: optIDs), "\(it.id) correctOptionIds 越界")
                }
                if it.type == "singleChoice", let cid = it.correctOptionIds.first {
                    XCTAssertEqual(it.correctOptionIds.count, 1)
                    XCTAssertEqual(it.sampleAnswer, it.options.first(where: { $0.id == cid })?.text, "\(it.id) sampleAnswer 应与正确选项文本一致")
                }
            }
        }
    }

    func testStartHereNewlySkippedDeltaMatchesActualNewlySkippedGates() throws {
        let f1 = try makeFixture()
        let beforeG01 = f1.progress.skippedGateIDs()
        try f1.progress.startHere(gateID: "G01", reason: "从第 1 关开始")
        let afterG01 = f1.progress.skippedGateIDs()
        XCTAssertEqual(afterG01.subtracting(beforeG01).count, 0, "从第 1 关开始不新增任何略过关")
        XCTAssertTrue(afterG01.isEmpty)
        XCTAssertEqual(f1.progress.profile().currentGateID, "G01")

        let f2 = try makeFixture()
        for sec in f2.catalog.sections(gateID: "G02", requiredOnly: true) {
            try learnSection(sec, in: f2)
        }
        XCTAssertTrue(f2.progress.gateProgress(gateID: "G02")?.isLearned == true)
        try f2.progress.skipGate(gateID: "G03", reason: "已在前司学过")
        try f2.progress.skipGate(gateID: "G05", reason: "曾计划略过目标关")
        try f2.progress.skipGate(gateID: "G06", reason: "后面的关先略过")

        let before = f2.progress.skippedGateIDs()
        XCTAssertEqual(before, Set(["G03", "G05", "G06"]))
        let g03SkippedAtBefore = f2.progress.gateProgress(gateID: "G03")?.skippedAt

        try f2.progress.startHere(gateID: "G05", reason: "从这里开始")
        let after = f2.progress.skippedGateIDs()
        let newlySkipped = after.subtracting(before)

        XCTAssertEqual(newlySkipped, Set(["G01", "G04"]), "本次真正新增的略过只有 G01、G04（G03 原已略过、G02 已学）")
        XCTAssertEqual(newlySkipped.count, 2)
        XCTAssertEqual(after, Set(["G01", "G03", "G04", "G06"]))
        XCTAssertFalse(after.contains("G05"), "目标关自身的略过标记被清除")
        XCTAssertFalse(after.contains("G02"), "已学前关不被略过")
        XCTAssertEqual(f2.progress.gateProgress(gateID: "G03")?.skipReason, "已在前司学过", "原已略过关保留原因不被覆盖")
        XCTAssertEqual(f2.progress.gateProgress(gateID: "G03")?.skippedAt, g03SkippedAtBefore)
        XCTAssertEqual(f2.progress.gateProgress(gateID: "G05")?.startedHere, true)
        XCTAssertFalse(f2.progress.gateProgress(gateID: "G05")?.isLearned ?? true, "从这里开始不计已学会")
        XCTAssertEqual(f2.progress.profile().currentGateID, "G05")
    }
}
