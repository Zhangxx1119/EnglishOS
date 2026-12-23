import XCTest
import GRDB
@testable import EnglishOSCore

final class StagePlanAndCheckTests: StageTestCase {

    private struct InjectedError: Error {}

    // MARK: - 辅助方法（全部走公开服务接口，仅断言时读取 SQL）

    private func activePlanCount(day: String, in engine: EnglishOSEngine) -> Int {
        (try? engine.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM eos2_plan WHERE day_key = ? AND status = 'active'", arguments: [day]) ?? -1
        }) ?? -1
    }

    private func planStatus(_ planID: String, in engine: EnglishOSEngine) -> String? {
        try? engine.userDB.queue.read { db in
            try String.fetchOne(db, sql: "SELECT status FROM eos2_plan WHERE plan_id = ?", arguments: [planID])
        } ?? nil
    }

    private func studyIntervalCount(attemptID: String, in engine: EnglishOSEngine) -> Int {
        countRows("study_interval", where: "source = 'stage' AND ref_id = '\(attemptID)'", in: engine)
    }

    private func studyIntervalSeconds(source: String = "stage", in engine: EnglishOSEngine) -> Int {
        (try? engine.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COALESCE(SUM(effective_seconds), 0) FROM study_interval WHERE source = ?", arguments: [source]) ?? 0
        }) ?? 0
    }

    private func autoReviewTaskCount(in engine: EnglishOSEngine) -> Int {
        countRows("review_task", where: "origin = 'auto'", in: engine)
    }

    private func allCheckItemIDs(in catalog: StageCatalog) -> Set<String> {
        Set(catalog.gates.flatMap { $0.checkItems.map(\.id) })
    }

    @discardableResult
    private func answerSlotsCorrect(
        _ f: StageFixture, sessionID: String, slots: [Int]? = nil, now: Date = Date(), elapsedSeconds: Int = 20
    ) throws -> [StageSubmitResult] {
        let info = try XCTUnwrap(f.checks.loadSession(sessionID: sessionID))
        let targetSlots = slots ?? Array(0..<info.requiredTotal).filter { info.itemID(at: $0) != nil }
        var out: [StageSubmitResult] = []
        for slot in targetSlots {
            out.append(try answerCheckSlot(f, sessionID: sessionID, slot: slot, correct: true, now: now))
        }
        return out
    }

    private func seedClassicPlanAndReviews(in f: StageFixture, day: String) throws {
        try f.userDB.queue.write { db in
            try db.execute(
                sql: "INSERT INTO eos2_plan(plan_id, day_key, revision, minutes, quiet, status, rules_version, created_at) VALUES ('eos2.classic.p1', ?, 1, 15, 1, 'active', 'eos2.plan/2', 1)",
                arguments: [day]
            )
            let baseCols = "(step_id, plan_id, position, objective_id, ability, source_kind, source_id, source_version, family, variant_group, expected_seconds, status, substitute_for, attempt_ns, attempt_id, updated_at)"
            try db.execute(
                sql: "INSERT INTO eos2_step \(baseCols) VALUES ('eos2.step.done', 'eos2.classic.p1', 0, 'obj.1', 'reading', 'lesson_step', 'src.done', 'v1', 'fam.a', 'vg.a', 120, 'done', NULL, 'eos2', 'eos2.old.att.done', 1)"
            )
            try db.execute(
                sql: "INSERT INTO eos2_step \(baseCols) VALUES ('eos2.step.ready', 'eos2.classic.p1', 1, 'obj.2', 'listening', 'lesson_step', 'src.ready', 'v1', 'fam.b', 'vg.b', 120, 'ready', NULL, NULL, NULL, 1)"
            )
            let rtCols = "(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, created_at, updated_at)"
            try db.execute(
                sql: "INSERT INTO review_task \(rtCols) VALUES ('question', 'q.listen.due', 'listening', '1', ?, 3, 'active', 'auto', '到期听力', 1, 1)",
                arguments: [day]
            )
            try db.execute(
                sql: "INSERT INTO review_task \(rtCols) VALUES ('question', 'q.speak.due', 'speaking', '1', ?, 3, 'active', 'auto', '到期口语', 1, 1)",
                arguments: [day]
            )
            try db.execute(
                sql: "INSERT INTO review_task \(rtCols) VALUES ('question', 'q.listen.future', 'listening', '1', ?, 3, 'active', 'auto', '未来听力', 1, 1)",
                arguments: [DayClock.addDays(3, to: day)]
            )
            try db.execute(
                sql: """
                INSERT INTO learning_record(attempt_id, question_id, question_version, content_version, lesson_id, knowledge_point_id, ability, difficulty, session_kind, source_family, source_valid, formal, started_at, local_day)
                VALUES ('eos2.old.draft.att', 'q.old.draft', 'v1', 'c1', 'eos2.work.u02.l01', 'kp.old', 'reading', '1', 'lesson', 'classic.seed', 1, 0, 1, ?)
                """,
                arguments: [day]
            )
        }
    }

    private func reviewTaskSnapshot(in engine: EnglishOSEngine) -> [String] {
        (try? engine.userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM review_task ORDER BY id").map { r in
                "\(r["target_id"] as String)|\(r["due_day"] as String)|\(r["state"] as String)|\(r["origin"] as String)|\(r["ability"] as String)"
            }
        }) ?? []
    }

    // MARK: - SL-A11 四档预算拆分、计划组成边界与快练隔离

    func testFourBudgetsExactSplitAndPlanExcludesCheckAndFoundationBoundary() throws {
        let expected: [(Int, [Int])] = [
            (5, [0, 0, 1, 3, 1]),
            (15, [2, 3, 4, 5, 1]),
            (30, [5, 5, 9, 8, 3]),
            (60, [10, 15, 20, 10, 5])
        ]
        let checkIDsProbe = try makeFixture()
        let checkItemIDs = allCheckItemIDs(in: checkIDsProbe.catalog)

        for (minutes, parts) in expected {
            let f = try makeFixture()
            f.userDB.setPreference("v2_lesson", "eos2.work.u02.l01")
            let b = f.catalog.budget(minutes: minutes)
            XCTAssertEqual([b.review, b.vocab, b.teaching, b.practice, b.wrapUp], parts, "预算拆分 \(minutes) 分钟")
            XCTAssertEqual(b.review + b.vocab + b.teaching + b.practice + b.wrapUp, minutes)

            let plan = try f.adapter.activateFoundationMainline(minutes: minutes)
            XCTAssertEqual(plan.minutes, minutes)
            XCTAssertEqual(plan.totalSeconds, minutes * 60)
            XCTAssertTrue(plan.steps.allSatisfy { $0.status == "ready" })
            XCTAssertTrue(Set(plan.steps.map(\.sourceKind)).isSubset(of: StagePlanAdapter.stageSourceKinds))

            let expectedSecondsByKind: [String: Int] = [
                "stage_review": b.review * 60,
                "stage_vocab": b.vocab * 60,
                "stage_teaching": b.teaching * 60,
                "stage_practice": b.practice * 60,
                "stage_wrapup": b.wrapUp * 60
            ]
            for (kind, sec) in expectedSecondsByKind {
                let actual = plan.steps.filter { $0.sourceKind == kind }.reduce(0) { $0 + $1.expectedSeconds }
                XCTAssertEqual(actual, sec, "\(minutes) 分钟档 \(kind) 秒数")
                if b.review == 0 && kind == "stage_review" { XCTAssertFalse(plan.steps.contains { $0.sourceKind == kind }) }
                if b.vocab == 0 && kind == "stage_vocab" { XCTAssertFalse(plan.steps.contains { $0.sourceKind == kind }) }
            }

            for step in plan.steps {
                XCTAssertFalse(checkItemIDs.contains(step.sourceID), "计划步骤绝不排入 checkItems：\(step.sourceID)")
                if let item = f.catalog.item(id: step.sourceID) {
                    XCTAssertNotEqual(item.type, "freeSentence")
                    XCTAssertFalse(StageFoundationRules.violatesFoundationBoundary(item), "G01–G28 计划不得含听力/篇章/听说指令任务：\(item.id)")
                }
            }
            XCTAssertEqual(activePlanCount(day: DayClock.dayKey(), in: f.engine), 1, "同一天只有 1 个 active 计划")
            XCTAssertTrue(f.adapter.activePlanIsStage())
            XCTAssertEqual(f.progress.profile().activeSource, "foundation")
            XCTAssertEqual(f.userDB.preference("v2_lesson"), "eos2.work.u02.l01", "排课绝不写 Gxx 到 v2_lesson")
        }
    }

    func testFoundationBoundarySyntheticItemsExcludedFromQuickPracticeAndPlan() throws {
        let f = try makeFixture()
        let base = try XCTUnwrap(f.catalog.sections(gateID: "G01", requiredOnly: true).flatMap(\.practice).first {
            $0.type != "freeSentence" && !StageFoundationRules.violatesFoundationBoundary($0)
        })
        XCTAssertFalse(StageFoundationRules.violatesFoundationBoundary(base))

        var audioItem = base
        audioItem.requiresAudio = true
        XCTAssertTrue(StageFoundationRules.violatesFoundationBoundary(audioItem))

        var passageItem = base
        passageItem.passage = "Read the passage and answer."
        XCTAssertTrue(StageFoundationRules.violatesFoundationBoundary(passageItem))

        for kw in StageFoundationRules.forbiddenPromptKeywords {
            var kwItem = base
            kwItem.prompt = "\(kw)：选择正确答案"
            XCTAssertTrue(StageFoundationRules.violatesFoundationBoundary(kwItem), "关键词 \(kw) 应触发基础阶段禁区")
        }

        // 通过目录变更把 G01 中除 2 题外全部练习加进 passage 禁区，验证计划与快练同步排除
        let catalog = try makeCatalog(mutate: { doc in
            for gi in doc.gates.indices where doc.gates[gi].id == "G01" {
                for si in doc.gates[gi].sections.indices {
                    var keepCount = 0
                    for ii in doc.gates[gi].sections[si].practice.indices {
                        if keepCount < 1 {
                            keepCount += 1
                        } else {
                            doc.gates[gi].sections[si].practice[ii].passage = "Synthetic passage block for boundary test."
                        }
                    }
                    for ii in doc.gates[gi].sections[si].transfer.indices {
                        doc.gates[gi].sections[si].transfer[ii].passage = "Synthetic passage block for boundary test."
                    }
                }
            }
        })
        let f2 = makeFixture(engine: try makeEngine(), catalog: catalog)
        let plan = try f2.adapter.activateFoundationMainline(minutes: 15)
        let pracSteps = plan.steps.filter { $0.sourceKind == "stage_practice" }
        XCTAssertFalse(pracSteps.isEmpty)
        for s in pracSteps {
            let item = try XCTUnwrap(f2.catalog.item(id: s.sourceID))
            XCTAssertFalse(StageFoundationRules.violatesFoundationBoundary(item))
        }
        let batch = f2.adapter.quickPracticeBatch(gateID: "G01", minutes: 5, count: 5)
        XCTAssertFalse(batch.items.isEmpty)
        for item in batch.items {
            XCTAssertFalse(StageFoundationRules.violatesFoundationBoundary(item))
        }
        _ = f
    }

    func testQuickPracticeNewAttemptsIndependentTimeAndNeverMarksPlanDone() throws {
        let f = try makeFixture()
        let plan = try f.adapter.activateFoundationMainline(minutes: 15)
        let doneBefore = countRows("eos2_step", where: "plan_id = '\(plan.planID)' AND status = 'done'", in: f.engine)
        let autoReviewBefore = autoReviewTaskCount(in: f.engine)

        let batch = f.adapter.quickPracticeBatch(gateID: "G01", minutes: 5, count: 3)
        XCTAssertEqual(batch.items.count, 3)
        XCTAssertEqual(batch.gateID, "G01")
        XCTAssertTrue(batch.quickSessionID.hasPrefix("sq."))

        let item = batch.items[0]
        let q1 = try f.adapter.startQuickAttempt(item: item, batch: batch)
        let q2 = try f.adapter.startQuickAttempt(item: item, batch: batch)
        XCTAssertNotEqual(q1.attemptID, q2.attemptID, "快练每次必须发新尝试号")
        XCTAssertEqual(q1.context, StageContext.quick.rawValue)
        XCTAssertEqual(q1.contextRef, batch.quickSessionID)

        let r = try f.progress.submit(attemptID: q1.attemptID, item: item, answer: practiceAnswer(for: item), elapsedSeconds: 30)
        XCTAssertEqual(r.effectiveSeconds, 30)
        XCTAssertEqual(studyIntervalCount(attemptID: q1.attemptID, in: f.engine), 1)
        XCTAssertEqual(studyIntervalCount(attemptID: q2.attemptID, in: f.engine), 0, "未提交尝试不计时长")

        let linkedDone = countRows("eos2_step", where: "attempt_id IN ('\(q1.attemptID)', '\(q2.attemptID)')", in: f.engine)
        XCTAssertEqual(linkedDone, 0, "快练绝不标记任何计划步骤为已完成")
        XCTAssertEqual(countRows("eos2_step", where: "plan_id = '\(plan.planID)' AND status = 'done'", in: f.engine), doneBefore)
        XCTAssertEqual(autoReviewTaskCount(in: f.engine), autoReviewBefore)
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
        XCTAssertEqual(f.userDB.effectiveSeconds(day: DayClock.dayKey()), 30)
    }

    // MARK: - SL-A10/A11 主线切换预览、旧进度保留、切回恢复与事务回滚

    func testMainlineSwitchPreviewDeferralSwitchBackAndAtomicRollback() throws {
        let f = try makeFixture()
        let day = DayClock.dayKey()
        f.userDB.setPreference("v2_lesson", "eos2.work.u02.l01")
        f.userDB.setPreference("v2_budget", "15")
        f.userDB.setPreference("v2_quiet", "1")
        f.userDB.setPreference("day_budget_minutes", "15")
        f.userDB.setPreference("session_minutes", "20")
        f.userDB.setPreference("breakpoint", "keep.breakpoint.token")
        try seedClassicPlanAndReviews(in: f, day: day)
        f.userDB.setPreference("v2_quiet", "1")
        try f.userDB.queue.write { db in
            try db.execute(sql: "UPDATE eos2_plan SET quiet = 1 WHERE plan_id = 'eos2.classic.p1'")
        }

        XCTAssertEqual(f.progress.profile().activeSource, "textbook")
        XCTAssertTrue(f.progress.profile().suggestsFoundation, "老用户首次进入阶段学习可见建议")

        let rtBefore = reviewTaskSnapshot(in: f.engine)
        let planCountBefore = countRows("eos2_plan", in: f.engine)
        let preview = f.adapter.previewSwitchToFoundation(day: day)
        XCTAssertEqual(preview.preservedV2Lesson, "eos2.work.u02.l01")
        XCTAssertEqual(preview.preservedBudget, 15)
        XCTAssertTrue(preview.preservedQuiet)
        XCTAssertEqual(preview.preservedDayBudget, 15)
        XCTAssertEqual(preview.preservedCompleted.map(\.stepID), ["eos2.step.done"])
        XCTAssertEqual(preview.deferredUnfinished.map(\.stepID), ["eos2.step.ready"])
        XCTAssertEqual(preview.continuableDraftCount, 1)
        XCTAssertEqual(preview.deferredListeningReviewCount, 1, "只统计今日已到期且 active 的听力复习")
        XCTAssertEqual(preview.deferredSpeakingReviewCount, 1)
        XCTAssertEqual(preview.activeListeningReviewCount, 2, "全部 active 听力复习（含未来到期）原样保留")
        XCTAssertEqual(reviewTaskSnapshot(in: f.engine), rtBefore, "预览是只读的，不改复习日期或状态")
        XCTAssertEqual(countRows("eos2_plan", in: f.engine), planCountBefore)

        // 故障注入：activate 事务回滚后旧来源、旧 active 计划与快照均不变
        XCTAssertThrowsError(
            try f.adapter.activateFoundationMainline(minutes: 15, day: day) { _ in throw InjectedError() }
        )
        XCTAssertEqual(f.progress.profile().activeSource, "textbook")
        XCTAssertNil(f.progress.profile().textbookSnapshot)
        XCTAssertEqual(planStatus("eos2.classic.p1", in: f.engine), "active")
        XCTAssertFalse(f.adapter.activePlanIsStage(day: day))
        XCTAssertEqual(countRows("eos2_plan", in: f.engine), planCountBefore)

        // 确认「设为今日主线」
        let stagePlan = try f.adapter.activateFoundationMainline(minutes: 15, day: day)
        XCTAssertEqual(f.progress.profile().activeSource, "foundation")
        XCTAssertTrue(f.progress.profile().isFoundationMainline)
        XCTAssertFalse(f.progress.profile().suggestsFoundation)
        XCTAssertEqual(planStatus("eos2.classic.p1", in: f.engine), "archived")
        XCTAssertEqual(activePlanCount(day: day, in: f.engine), 1)
        XCTAssertEqual(f.adapter.activePlan(day: day)?.planID, stagePlan.planID)
        XCTAssertEqual(f.adapter.activePlanIsStage(day: day), true)
        XCTAssertEqual(f.userDB.preference("v2_lesson"), "eos2.work.u02.l01", "阶段主线期间也绝不把 Gxx 写进 v2_lesson")
        XCTAssertEqual(f.userDB.preference("breakpoint"), "keep.breakpoint.token")
        XCTAssertEqual(reviewTaskSnapshot(in: f.engine), rtBefore, "切换主线不改 review_task 的 due_day/state/origin")
        XCTAssertEqual(countRows("learning_record", where: "attempt_id = 'eos2.old.draft.att' AND submitted_at IS NULL", in: f.engine), 1, "旧教材草稿保留可续")

        // 故障注入：切回教材主线事务回滚后仍停留在阶段主线且阶段计划 active
        XCTAssertThrowsError(
            try f.adapter.switchBackToTextbook(day: day) { _ in throw InjectedError() }
        )
        XCTAssertEqual(f.progress.profile().activeSource, "foundation")
        XCTAssertTrue(f.adapter.activePlanIsStage(day: day))
        XCTAssertEqual(planStatus(stagePlan.planID, in: f.engine), "active")
        XCTAssertEqual(planStatus("eos2.classic.p1", in: f.engine), "archived")

        // 切回教材主线：恢复偏好、恢复旧 active 计划、阶段计划归档而非删除
        try f.adapter.switchBackToTextbook(day: day)
        XCTAssertEqual(f.progress.profile().activeSource, "textbook")
        XCTAssertFalse(f.progress.profile().isFoundationMainline)
        XCTAssertFalse(f.progress.profile().suggestsFoundation, "已经体验并切回的用户不再重复首次建议")
        XCTAssertEqual(f.userDB.preference("v2_lesson"), "eos2.work.u02.l01")
        XCTAssertEqual(f.userDB.preference("v2_budget"), "15")
        XCTAssertEqual(f.userDB.boolPreference("v2_quiet", default: false), true)
        XCTAssertEqual(f.userDB.intPreference("day_budget_minutes", default: 0), 15)
        XCTAssertEqual(f.userDB.intPreference("session_minutes", default: 0), 20)
        XCTAssertEqual(f.userDB.preference("breakpoint"), "keep.breakpoint.token")
        XCTAssertEqual(planStatus("eos2.classic.p1", in: f.engine), "active")
        XCTAssertEqual(planStatus(stagePlan.planID, in: f.engine), "archived")
        XCTAssertEqual(activePlanCount(day: day, in: f.engine), 1)
        XCTAssertEqual(f.adapter.activePlan(day: day)?.planID, "eos2.classic.p1")
        XCTAssertEqual(countRows("eos2_plan", in: f.engine), planCountBefore + 1, "计划只归档不删除")
        XCTAssertEqual(reviewTaskSnapshot(in: f.engine), rtBefore)
        XCTAssertEqual(countRows("learning_record", where: "attempt_id = 'eos2.old.draft.att' AND submitted_at IS NULL", in: f.engine), 1)
    }

    func testTwoEntryResumeSameAttemptDoneStepInheritanceAndNoDoubleTime() throws {
        let f = try makeFixture()
        let day = DayClock.dayKey()
        let plan = try f.adapter.activateFoundationMainline(minutes: 15, day: day)

        let pracStep = try XCTUnwrap(plan.steps.first { $0.sourceKind == "stage_practice" })
        let item = try XCTUnwrap(f.adapter.planItemForStep(pracStep))

        // 入口 1：今日计划步骤
        let fromPlan = try f.adapter.startOrResumePlanStep(pracStep)
        try f.progress.saveDraft(attemptID: fromPlan.attemptID, answer: StageAnswer(text: "draft from today entry"))
        // 入口 2：阶段小节练习入口（同 context=.plan、同 contextRef=item.sectionId）
        let fromSection = try f.progress.startOrResumeAttempt(item: item, context: .plan, contextRef: item.sectionId)
        XCTAssertEqual(fromPlan.attemptID, fromSection.attemptID, "两个入口恢复同一个未提交 attemptID")
        XCTAssertTrue(fromSection.resumed)
        XCTAssertEqual(f.progress.loadDraft(attemptID: fromSection.attemptID)?.answer.text, "draft from today entry")

        // 未完成时步骤为 started 而非 done
        XCTAssertEqual(f.adapter.step(stepID: pracStep.stepID)?.status, "started")
        let rPrac = try f.progress.submit(
            attemptID: fromPlan.attemptID, item: item,
            answer: practiceAnswer(for: item), elapsedSeconds: 25
        )
        XCTAssertEqual(rPrac.effectiveSeconds, 25)
        let doneStep = try XCTUnwrap(f.adapter.step(stepID: pracStep.stepID))
        XCTAssertEqual(doneStep.status, "done")
        XCTAssertEqual(doneStep.attemptNamespace, "stage")
        XCTAssertEqual(doneStep.attemptID, fromPlan.attemptID)
        XCTAssertEqual(studyIntervalCount(attemptID: fromPlan.attemptID, in: f.engine), 1)

        // 完成一个固定的 stage_wrapup 步骤（重排后仍固定存在，验证继承）
        let wrapStep = try XCTUnwrap(plan.steps.first { $0.sourceKind == "stage_wrapup" })
        let wrapAttempt = try f.adapter.startOrResumePlanStep(wrapStep)
        let wrapItem = try XCTUnwrap(f.catalog.item(id: wrapAttempt.itemID))
        _ = try f.progress.submit(
            attemptID: wrapAttempt.attemptID, item: wrapItem,
            answer: practiceAnswer(for: wrapItem), elapsedSeconds: 40
        )
        XCTAssertEqual(f.adapter.step(stepID: wrapStep.stepID)?.status, "done")
        XCTAssertEqual(studyIntervalCount(attemptID: wrapAttempt.attemptID, in: f.engine), 1)

        // 再次确认主线（改 30 分钟档）：旧计划归档不删除，已完成步骤按来源继承且不重复计时长
        let plan2 = try f.adapter.activateFoundationMainline(minutes: 30, day: day)
        XCTAssertNotEqual(plan2.planID, plan.planID)
        XCTAssertEqual(plan2.revision, plan.revision + 1)
        XCTAssertEqual(plan2.minutes, 30)
        XCTAssertEqual(planStatus(plan.planID, in: f.engine), "archived")
        XCTAssertEqual(planStatus(plan2.planID, in: f.engine), "active")
        XCTAssertEqual(activePlanCount(day: day, in: f.engine), 1)
        XCTAssertEqual(countRows("eos2_plan", where: "day_key = '\(day)'", in: f.engine), 2, "新旧计划均保留不删除")

        let inheritedWrap = try XCTUnwrap(plan2.steps.first { $0.sourceKind == "stage_wrapup" && $0.sourceID == wrapStep.sourceID })
        XCTAssertEqual(inheritedWrap.status, "done")
        XCTAssertEqual(inheritedWrap.attemptNamespace, "stage")
        XCTAssertEqual(inheritedWrap.attemptID, wrapAttempt.attemptID)

        XCTAssertEqual(studyIntervalCount(attemptID: wrapAttempt.attemptID, in: f.engine), 1)
        XCTAssertEqual(studyIntervalCount(attemptID: fromPlan.attemptID, in: f.engine), 1)
        XCTAssertEqual(countRows("learning_record", where: "attempt_id = '\(wrapAttempt.attemptID)'", in: f.engine), 1)
        XCTAssertEqual(f.userDB.effectiveSeconds(day: day), 25 + 40, "继承与重排后真实有效时长不翻倍")
        f.userDB.rebuildDailyStatistics()
        XCTAssertEqual(f.userDB.effectiveSeconds(day: day), 65)

        // 提交阶段计划步骤也不写 namespace='eos2' 的 eos2_attempt_link、不生成 auto 复习任务、不写 knowledge_mastery
        XCTAssertEqual(countRows("eos2_attempt_link", in: f.engine), 0)
        XCTAssertEqual(autoReviewTaskCount(in: f.engine), 0)
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
    }

    // MARK: - SL-A12 关卡验证与阶段检查：正式/预览、未见题、辅助与自评、缺题不降息

    func testBundledEditorialFormalShortageAndPreviewLabels() throws {
        let f = try makeFixture() // 默认 editorial-preview 未审校
        XCTAssertEqual(countRows("stage_check_session", in: f.engine), 0)

        // 正式检查：无已审题目 → 5 个槽位全缺题，分母保持 5，保存未评估
        let formalInfo = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
        XCTAssertEqual(formalInfo.itemIDs.count, 0)
        XCTAssertEqual(formalInfo.shortage, 5)
        XCTAssertEqual(formalInfo.requiredTotal, 5)
        XCTAssertEqual(formalInfo.requiredCorrect, 4)
        let formalRes = try f.checks.finalize(sessionID: formalInfo.sessionID)
        XCTAssertEqual(formalRes.status, StageCheckStatus.notEvaluated.rawValue)
        XCTAssertEqual(formalRes.statusValue, .notEvaluated)
        XCTAssertFalse(formalRes.passed)
        XCTAssertEqual(formalRes.requiredTotal, 5)
        XCTAssertEqual(formalRes.notEvaluatedCount, 5)
        XCTAssertEqual(formalRes.evidenceLabel, "题不足或未评估·暂不能验证")
        XCTAssertTrue(formalRes.reasonSummary.contains("合格题缺 5 道"))
        XCTAssertTrue(formalRes.reasonSummary.contains("5 题未评估（分母未降低）"))
        XCTAssertNotNil(f.checks.loadResult(sessionID: formalInfo.sessionID), "未评估原因可回看")
        XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, false)

        // 预览自测：达标仅标非正式证据，不授予正式验证
        let previewInfo = try f.checks.start(scope: .gate, mode: .preview, scopeID: "G01")
        XCTAssertEqual(previewInfo.itemIDs.count, 5)
        let previewResults = try answerSlotsCorrect(f, sessionID: previewInfo.sessionID)
        XCTAssertTrue(previewResults.allSatisfy { $0.classification == .independent && !$0.formal })
        let previewRes = try f.checks.finalize(sessionID: previewInfo.sessionID)
        XCTAssertEqual(previewRes.status, "completed")
        XCTAssertTrue(previewRes.previewScoreMet)
        XCTAssertFalse(previewRes.passed, "预览自测 passed 永远为 false")
        XCTAssertEqual(previewRes.evidenceLabel, "预览自测达标（非正式证据）")
        let gp = try XCTUnwrap(f.progress.gateProgress(gateID: "G01"))
        XCTAssertFalse(gp.isVerified)
        XCTAssertTrue(gp.previewCheckPassed)
        XCTAssertEqual(gp.verificationBadgeText, "预览达标·非正式")
        XCTAssertEqual(gp.mastery.formalEvidenceCount, 0)
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
        XCTAssertEqual(countRows("eos2_attempt_link", in: f.engine), 0)

        // 未达标预览标签
        let f2 = try makeFixture()
        let p2 = try f2.checks.start(scope: .gate, mode: .preview, scopeID: "G01")
        for slot in 0..<p2.requiredTotal {
            _ = try answerCheckSlot(f2, sessionID: p2.sessionID, slot: slot, correct: false)
        }
        let r2 = try f2.checks.finalize(sessionID: p2.sessionID)
        XCTAssertFalse(r2.previewScoreMet)
        XCTAssertFalse(r2.passed)
        XCTAssertEqual(r2.evidenceLabel, "预览自测（非正式证据）")
    }

    func testFormalGatePassThresholdsAndKeyApplicationRule() throws {
        // 5/5 通过
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            XCTAssertEqual(info.itemIDs.count, 5)
            XCTAssertEqual(info.requiredTotal, 5)
            XCTAssertEqual(info.requiredCorrect, 4)
            XCTAssertFalse(info.keyItemIDs.isEmpty)
            let results = try answerSlotsCorrect(f, sessionID: info.sessionID)
            XCTAssertTrue(results.allSatisfy { $0.formal && $0.classification == .independent })
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertTrue(res.passed)
            XCTAssertEqual(res.status, "completed")
            XCTAssertEqual(res.correctCount, 5)
            XCTAssertTrue(res.keyItemsAllCorrect)
            XCTAssertTrue(res.coverageOK)
            XCTAssertEqual(res.evidenceLabel, "正式验证通过")
            XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, true)
            XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
            XCTAssertEqual(autoReviewTaskCount(in: f.engine), 0)
            XCTAssertEqual(countRows("eos2_attempt_link", in: f.engine), 0)
        }

        // 4/5 非关键项错 1 题 → 通过（≥4 独立正确且关键项全对）
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            let nonKeySlots = (0..<info.requiredTotal).filter { slot in
                guard let id = info.itemID(at: slot) else { return false }
                return !info.keyItemIDs.contains(id)
            }
            let wrongSlot = try XCTUnwrap(nonKeySlots.first)
            for slot in 0..<info.requiredTotal where slot != wrongSlot {
                _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: slot, correct: true)
            }
            _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: wrongSlot, correct: false)
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.correctCount, 4)
            XCTAssertTrue(res.keyItemsAllCorrect)
            XCTAssertEqual(res.status, "completed")
            XCTAssertTrue(res.passed)
            XCTAssertTrue(res.weakSectionIDs.contains(res.slots[wrongSlot].sectionID))
            XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, true)
        }

        // 3/5 → 不通过但可继续学习
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            for slot in 0..<3 {
                _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: slot, correct: true)
            }
            for slot in 3..<5 {
                _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: slot, correct: false)
            }
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.correctCount, 3)
            XCTAssertEqual(res.status, "completed")
            XCTAssertFalse(res.passed)
            XCTAssertEqual(res.evidenceLabel, "未通过·可继续学习并补弱")
            XCTAssertFalse(res.weakSectionIDs.isEmpty)
            XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, false)
        }

        // 关键应用项错 → 即使总对 4/5 也不通过
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            let keySlot = try XCTUnwrap(info.itemIDs.firstIndex(where: { info.keyItemIDs.contains($0) }))
            for slot in 0..<info.requiredTotal {
                _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: slot, correct: slot != keySlot)
            }
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.correctCount, 4)
            XCTAssertFalse(res.keyItemsAllCorrect)
            XCTAssertFalse(res.passed)
            XCTAssertEqual(res.status, "completed")
            XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, false)
        }
    }

    func testFormalCheckHelpSelfAssessDictionaryAndPriorAttemptRules() throws {
        // A. 非关键槽位使用提示后答对：该槽 assisted 不计独立正确；其余 4 题独立答对且关键项全对 → ≥4 仍可通过
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            let nonKeySlots = (0..<info.requiredTotal).filter { slot in
                guard let id = info.itemID(at: slot) else { return false }
                return !info.keyItemIDs.contains(id)
            }
            let hintSlot = try XCTUnwrap(nonKeySlots.first)
            let hintItem = try XCTUnwrap(f.catalog.item(id: info.itemID(at: hintSlot)!))
            let aid = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: hintSlot)
            XCTAssertTrue(try f.progress.requestHelp(attemptID: aid, kind: .hint, item: hintItem))
            let rHint = try f.progress.submit(attemptID: aid, item: hintItem, answer: correctAnswer(for: hintItem), elapsedSeconds: 20)
            XCTAssertEqual(rHint.classification, .assisted)
            try answerSlotsCorrect(f, sessionID: info.sessionID, slots: (0..<info.requiredTotal).filter { $0 != hintSlot })
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.slots[hintSlot].outcome, "assisted")
            XCTAssertFalse(res.slots[hintSlot].countsAsCorrect)
            XCTAssertEqual(res.slots[hintSlot].itemID, hintItem.id, "辅助题不在 finalize 中自动换题")
            XCTAssertEqual(res.notEvaluatedCount, 0)
            XCTAssertEqual(res.status, "completed")
            XCTAssertEqual(res.correctCount, 4)
            XCTAssertTrue(res.passed)
        }

        // B. 关键槽位使用提示 → 关键项未全部独立正确 → completed 但不通过，不改分母
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            let keySlot = try XCTUnwrap(info.itemIDs.firstIndex(where: { info.keyItemIDs.contains($0) }))
            let keyItem = try XCTUnwrap(f.catalog.item(id: info.itemID(at: keySlot)!))
            let aid = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: keySlot)
            XCTAssertTrue(try f.progress.requestHelp(attemptID: aid, kind: .hint, item: keyItem))
            _ = try f.progress.submit(attemptID: aid, item: keyItem, answer: correctAnswer(for: keyItem), elapsedSeconds: 20)
            try answerSlotsCorrect(f, sessionID: info.sessionID, slots: (0..<info.requiredTotal).filter { $0 != keySlot })
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.slots[keySlot].outcome, "assisted")
            XCTAssertEqual(res.slots[keySlot].itemID, keyItem.id)
            XCTAssertEqual(res.correctCount, 4)
            XCTAssertFalse(res.keyItemsAllCorrect)
            XCTAssertEqual(res.status, "completed")
            XCTAssertFalse(res.passed)
            XCTAssertEqual(res.evidenceLabel, "未通过·可继续学习并补弱")
            XCTAssertEqual(res.requiredTotal, 5)
            XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, false)
        }

        // C. 1 槽查词典 → assisted 分支（字典求助计入 helped）
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            let slot0Item = try XCTUnwrap(f.catalog.item(id: info.itemID(at: 0)!))
            let aid = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: 0)
            XCTAssertTrue(try f.progress.requestHelp(attemptID: aid, kind: .dictionary, item: slot0Item))
            _ = try f.progress.submit(attemptID: aid, item: slot0Item, answer: correctAnswer(for: slot0Item), elapsedSeconds: 20)
            try answerSlotsCorrect(f, sessionID: info.sessionID, slots: [1, 2, 3, 4])
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.slots[0].outcome, "assisted")
            XCTAssertFalse(res.slots[0].countsAsCorrect)
        }

        // D. 正式检查中自评 → 槽位 notEvaluated → 整卷保存为未评估（非「未通过」），分母保持 5
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            let slot0Item = try XCTUnwrap(f.catalog.item(id: info.itemID(at: 0)!))
            let aid = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: 0)
            let rSa = try f.progress.submit(
                attemptID: aid, item: slot0Item,
                answer: StageAnswer(text: slot0Item.acceptedAnswers.first ?? "", selfAssess: true, selfAssessPassed: true),
                elapsedSeconds: 15
            )
            XCTAssertTrue(rSa.selfAssess)
            XCTAssertEqual(rSa.classification, .notEvaluated)
            XCTAssertFalse(rSa.formal)
            try answerSlotsCorrect(f, sessionID: info.sessionID, slots: [1, 2, 3, 4])
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.slots[0].outcome, "notEvaluated")
            XCTAssertEqual(res.notEvaluatedCount, 1)
            XCTAssertEqual(res.status, "notEvaluated")
            XCTAssertEqual(res.statusValue, .notEvaluated)
            XCTAssertFalse(res.passed)
            XCTAssertEqual(res.requiredTotal, 5)
            XCTAssertEqual(res.evidenceLabel, "题不足或未评估·暂不能验证")
            XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, false)
            XCTAssertNotNil(f.checks.loadResult(sessionID: info.sessionID))
        }

        // E. 同一检查槽位重复作答（新尝试号）→ priorSubmittedOnItem>0 → assisted
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
            let slot0Item = try XCTUnwrap(f.catalog.item(id: info.itemID(at: 0)!))
            let aid1 = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: 0)
            _ = try f.progress.submit(attemptID: aid1, item: slot0Item, answer: correctAnswer(for: slot0Item), elapsedSeconds: 15)
            let aid2 = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: 0, createNew: true)
            XCTAssertNotEqual(aid1, aid2)
            let r2 = try f.progress.submit(attemptID: aid2, item: slot0Item, answer: correctAnswer(for: slot0Item), elapsedSeconds: 15)
            XCTAssertEqual(r2.classification, .assisted)
            try answerSlotsCorrect(f, sessionID: info.sessionID, slots: [1, 2, 3, 4])
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.slots[0].attemptID, aid2)
            XCTAssertEqual(res.slots[0].outcome, "assisted")
            XCTAssertFalse(res.slots[0].countsAsCorrect)
            XCTAssertTrue(res.slots[0].reason.contains("不计独立正确"))
        }
    }

    func testEvaluatorEvidenceBranchMatrixDirectly() throws {
        let approvedCat = try makeCatalog(approvedCheckItems: true)
        let unapprovedCat = try makeCatalog()
        let reqSections = Set(approvedCat.sections(gateID: "G01", requiredOnly: true).map(\.id))

        func pickItems(from cat: StageCatalog) -> [StageItem] {
            Array(cat.gate(id: "G01")!.checkItems.filter {
                reqSections.contains($0.sectionId) && $0.type != "freeSentence" && $0.gradingMode == "objective" && !$0.requiresListeningEvidence
            }.prefix(5))
        }
        let approvedItems = pickItems(from: approvedCat)
        XCTAssertEqual(approvedItems.count, 5)
        let unapprovedItems = pickItems(from: unapprovedCat)
        XCTAssertEqual(unapprovedItems.count, 5)

        func makePlan(mode: StageCheckMode, items: [StageItem], allowed: Set<String>? = nil) -> StageCheckPlan {
            StageCheckPlan(
                scope: .gate, mode: mode, scopeID: "G01", isSkipLevel: false,
                targetGateIDs: ["G01"], requiredGateIDs: ["G01"],
                allowedSectionIDs: allowed ?? Set(items.map(\.sectionId)),
                itemIDs: items.map(\.id), keyItemIDs: [],
                requiredTotal: items.count, requiredCorrect: max(1, items.count - 1), notes: []
            )
        }

        func baseEvidence(_ item: StageItem, in cat: StageCatalog, index: Int) -> StageCheckSlotEvidence {
            StageCheckSlotEvidence(
                attemptID: "unit.att.\(index)", itemVersion: cat.itemVersion(cat.item(id: item.id)!),
                submittedAt: 100, isCorrect: true, classification: .independent,
                formalRecordValid: true, audioAvailable: true
            )
        }

        // 基线 5 题全独立正确
        let basePlan = makePlan(mode: .formal, items: approvedItems)
        var baseMap: [Int: StageCheckSlotEvidence] = [:]
        for (i, it) in approvedItems.enumerated() { baseMap[i] = baseEvidence(it, in: approvedCat, index: i) }
        let baseline = StageCheckEvaluator.evaluate(plan: basePlan, catalog: approvedCat, evidenceBySlot: baseMap)
        XCTAssertTrue(baseline.passed)
        XCTAssertTrue(baseline.slots.allSatisfy { $0.outcome == "independentCorrect" })

        func slot0Outcome(mutate: (inout StageCheckSlotEvidence) -> Void, mode: StageCheckMode = .formal) -> StageCheckSlotOutcome {
            var ev = baseEvidence(approvedItems[0], in: approvedCat, index: 0)
            mutate(&ev)
            var map = baseMap
            map[0] = ev
            return StageCheckEvaluator.evaluate(plan: makePlan(mode: mode, items: approvedItems), catalog: approvedCat, evidenceBySlot: map).slots[0]
        }

        XCTAssertEqual(slot0Outcome(mutate: { $0.formalRecordValid = false }).outcome, "notEvaluated")
        XCTAssertEqual(slot0Outcome(mutate: { $0.formalRecordValid = false }, mode: .preview).outcome, "independentCorrect")
        XCTAssertEqual(slot0Outcome(mutate: { $0.itemVersion = "old.version" }).outcome, "notEvaluated")
        XCTAssertTrue(slot0Outcome(mutate: { $0.itemVersion = "old.version" }).reason.contains("换版"))
        XCTAssertEqual(slot0Outcome(mutate: { $0.disputed = true }).outcome, "notEvaluated")
        XCTAssertEqual(slot0Outcome(mutate: { $0.deviceFailure = true }).outcome, "notEvaluated")
        XCTAssertEqual(slot0Outcome(mutate: { $0.mediaFailed = true }).outcome, "notEvaluated")
        XCTAssertEqual(slot0Outcome(mutate: { $0.skipped = true }).outcome, "notEvaluated")
        XCTAssertEqual(slot0Outcome(mutate: {
            $0.selfAssess = true; $0.classification = .notEvaluated; $0.isCorrect = nil
        }).outcome, "notEvaluated")

        let helpHint = slot0Outcome(mutate: { $0.hintUsed = true; $0.classification = .assisted })
        XCTAssertEqual(helpHint.outcome, "assisted")
        XCTAssertFalse(helpHint.countsAsCorrect)
        XCTAssertTrue(helpHint.reason.contains("提示/查词"))
        XCTAssertEqual(slot0Outcome(mutate: { $0.dictionaryUsed = true }).outcome, "assisted")
        let helpAns = slot0Outcome(mutate: { $0.answerRevealed = true })
        XCTAssertEqual(helpAns.outcome, "assisted")
        XCTAssertTrue(helpAns.reason.contains("查看过答案"))
        let helpTrans = slot0Outcome(mutate: { $0.transcriptRevealed = true })
        XCTAssertEqual(helpTrans.outcome, "assisted")
        XCTAssertTrue(helpTrans.reason.contains("原文/字幕"))
        XCTAssertEqual(slot0Outcome(mutate: { $0.priorSubmittedOnItem = 1 }).outcome, "assisted")
        XCTAssertEqual(slot0Outcome(mutate: { $0.classification = .assisted }).outcome, "assisted")

        let wrong = slot0Outcome(mutate: { $0.isCorrect = false; $0.classification = .retry })
        XCTAssertEqual(wrong.outcome, "incorrect")
        XCTAssertTrue(wrong.reason.contains("原题复习"))

        // 未作答（无提交时间）→ unanswered
        var unansweredMap = baseMap
        unansweredMap[0] = StageCheckSlotEvidence(attemptID: "unit.unsub", itemVersion: approvedCat.itemVersion(approvedItems[0]), submittedAt: nil)
        let unansweredRes = StageCheckEvaluator.evaluate(plan: basePlan, catalog: approvedCat, evidenceBySlot: unansweredMap)
        XCTAssertEqual(unansweredRes.slots[0].outcome, "unanswered")
        XCTAssertEqual(unansweredRes.unansweredCount, 1)

        // 超出必修范围 → notEvaluated
        var wrongScopePlan = makePlan(mode: .formal, items: approvedItems)
        wrongScopePlan.allowedSectionIDs.remove(approvedItems[0].sectionId)
        let wrongScopeRes = StageCheckEvaluator.evaluate(plan: wrongScopePlan, catalog: approvedCat, evidenceBySlot: baseMap)
        XCTAssertEqual(wrongScopeRes.slots[0].outcome, "notEvaluated")
        XCTAssertTrue(wrongScopeRes.slots[0].reason.contains("不属于本范围必修小节"))

        // 排除项（excludedItemIDs）→ 缺题 notEvaluated 且分母不变
        let excludedRes = StageCheckEvaluator.evaluate(plan: basePlan, catalog: approvedCat, evidenceBySlot: baseMap, excludedItemIDs: [approvedItems[0].id])
        XCTAssertEqual(excludedRes.slots[0].outcome, "notEvaluated")
        XCTAssertTrue(excludedRes.slots[0].reason.contains("缺题"))
        XCTAssertEqual(excludedRes.requiredTotal, 5)
        XCTAssertEqual(excludedRes.notEvaluatedCount, 1)

        // 未审材料：formal 下即使 formalRecordValid=true 也 notEvaluated；preview 下可作自测
        let unapprovedPlanFormal = makePlan(mode: .formal, items: unapprovedItems)
        var unMap: [Int: StageCheckSlotEvidence] = [:]
        for (i, it) in unapprovedItems.enumerated() { unMap[i] = baseEvidence(it, in: unapprovedCat, index: i) }
        let unFormal = StageCheckEvaluator.evaluate(plan: unapprovedPlanFormal, catalog: unapprovedCat, evidenceBySlot: unMap)
        XCTAssertTrue(unFormal.slots.allSatisfy { $0.outcome == "notEvaluated" })
        XCTAssertEqual(unFormal.status, "notEvaluated")
        let unPreview = StageCheckEvaluator.evaluate(plan: makePlan(mode: .preview, items: unapprovedItems), catalog: unapprovedCat, evidenceBySlot: unMap)
        XCTAssertTrue(unPreview.slots.allSatisfy { $0.outcome == "independentCorrect" })
        XCTAssertFalse(unPreview.passed)
    }

    func testPreviewPrioritizesUnseenThenBackfillsWithExplicitNote() throws {
        let f = try makeFixture()
        let g01 = try XCTUnwrap(f.catalog.gate(id: "G01"))
        let reqSections = Set(g01.sections.filter(\.isRequired).map(\.id))
        let conditions = f.checks.defaultConditions(audioAvailable: false)
        let deliverableCount = g01.checkItems.filter {
            StageCheckEvaluator.isDeliverable($0, scope: .gate, conditions: conditions, allowedSectionIDs: reqSections)
        }.count
        XCTAssertGreaterThanOrEqual(deliverableCount, 15, "G01 可交付预览题池应至少 15 道以支撑两轮全新预览")

        let s1 = try f.checks.start(scope: .gate, mode: .preview, scopeID: "G01")
        XCTAssertEqual(s1.itemIDs.count, 5)
        _ = try answerSlotsCorrect(f, sessionID: s1.sessionID)

        let s2 = try f.checks.start(scope: .gate, mode: .preview, scopeID: "G01")
        XCTAssertEqual(s2.itemIDs.count, 5)
        XCTAssertTrue(Set(s1.itemIDs).isDisjoint(with: Set(s2.itemIDs)), "未见题充足时预览第二次必须优先抽未见题，不重复抽原 5 题")
        XCTAssertFalse(s2.notes.contains { $0.contains("预览自测含") })

        for slot in 0..<s2.requiredTotal {
            _ = try f.checks.attemptForSlot(sessionID: s2.sessionID, slot: slot)
        }
        let retry = try f.checks.startRetrySession(from: s2.sessionID)
        XCTAssertEqual(retry.itemIDs.count, 5)
        let usedFirstTwo = Set(s1.itemIDs + s2.itemIDs)
        XCTAssertTrue(usedFirstTwo.isDisjoint(with: Set(retry.itemIDs)), "前两轮已发放 10 题后仍剩至少 5 道未见题，重测新会话不得复用已练题")

        for slot in 0..<retry.requiredTotal {
            _ = try f.checks.attemptForSlot(sessionID: retry.sessionID, slot: slot)
        }
        var backfillSession: StageCheckSessionInfo?
        for _ in 0..<10 {
            let cur = try f.checks.start(scope: .gate, mode: .preview, scopeID: "G01")
            if cur.notes.contains(where: { $0.contains("预览自测含") }) {
                backfillSession = cur
                break
            }
            for slot in 0..<cur.requiredTotal {
                _ = try f.checks.attemptForSlot(sessionID: cur.sessionID, slot: slot)
            }
        }
        let allRemainingSeen = try XCTUnwrap(backfillSession, "持续曝光直至题池耗尽后应进入已练题补位")
        XCTAssertEqual(allRemainingSeen.itemIDs.count, 5, "全部可交付题均已曝光后预览仍按固定分母 5 补齐")
        XCTAssertTrue(allRemainingSeen.notes.contains { $0.contains("预览自测含") && $0.contains("道此前已练题目") }, "预览补入已练题时必须显式标注非正式复用")
        XCTAssertFalse(try f.checks.finalize(sessionID: allRemainingSeen.sessionID).passed)
    }

    func testFormalUnseenExcludesPreviouslyStartedItems() throws {
        let f = try makeFixture(approvedCheckItems: true)
        let s1 = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
        XCTAssertEqual(s1.itemIDs.count, 5)
        // 仅发放尝试（甚至未提交）也记入已接触题目，下一正式会话不再出现
        for slot in 0..<5 {
            _ = try f.checks.attemptForSlot(sessionID: s1.sessionID, slot: slot)
        }
        let s2 = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
        XCTAssertEqual(s2.itemIDs.count, 5)
        XCTAssertTrue(Set(s1.itemIDs).isDisjoint(with: Set(s2.itemIDs)), "正式新会话必须排除已发放过的题目")
    }

    func testShortageKeepsDenominatorManualReplaceFalseAndResultIdempotent() throws {
        let f = try makeFixture(approvedCheckItems: true, mutate: { doc in
            for gi in doc.gates.indices where doc.gates[gi].id == "G01" {
                let reqSections = Set(doc.gates[gi].sections.filter { $0.isRequired }.map(\.id))
                let kept = doc.gates[gi].checkItems.filter {
                    reqSections.contains($0.sectionId) && $0.type != "freeSentence" && $0.gradingMode == "objective" && !$0.requiresListeningEvidence
                }.prefix(2)
                let keptIDs = Set(kept.map(\.id))
                doc.gates[gi].checkItems = doc.gates[gi].checkItems.filter { keptIDs.contains($0.id) }
            }
        })
        let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
        XCTAssertEqual(info.itemIDs.count, 2)
        XCTAssertEqual(info.shortage, 3)
        XCTAssertEqual(info.requiredTotal, 5)
        XCTAssertEqual(info.requiredCorrect, 4)

        try answerSlotsCorrect(f, sessionID: info.sessionID, slots: [0, 1])

        // 题库无合格新题可换：replaceSlotItem 返回 false 且会话仍在进行、分母不变
        let replaced = try f.checks.replaceSlotItem(sessionID: info.sessionID, slot: 2, reason: "设备异常换题")
        XCTAssertFalse(replaced)
        let stillInProgress = try XCTUnwrap(f.checks.loadSession(sessionID: info.sessionID))
        XCTAssertEqual(stillInProgress.status, .inProgress)
        XCTAssertEqual(stillInProgress.requiredTotal, 5)
        XCTAssertTrue(stillInProgress.notes.contains { $0.contains("题库暂无合格新题") && $0.contains("分母保持 5 不变") })

        let res = try f.checks.finalize(sessionID: info.sessionID)
        XCTAssertEqual(res.status, "notEvaluated")
        XCTAssertEqual(res.statusValue, .notEvaluated)
        XCTAssertFalse(res.passed)
        XCTAssertEqual(res.requiredTotal, 5)
        XCTAssertEqual(res.requiredCorrect, 4)
        XCTAssertEqual(res.correctCount, 2)
        XCTAssertEqual(res.notEvaluatedCount, 3)
        XCTAssertEqual(res.unansweredCount, 0)
        XCTAssertEqual(res.slots[0].outcome, "independentCorrect")
        XCTAssertEqual(res.slots[1].outcome, "independentCorrect")
        for slot in 2..<5 {
            XCTAssertEqual(res.slots[slot].outcome, "notEvaluated")
            XCTAssertTrue(res.slots[slot].reason.contains("缺题"))
        }
        XCTAssertTrue(res.reasonSummary.contains("合格题缺 3 道"))
        XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, false)
        XCTAssertNotNil(f.checks.loadResult(sessionID: info.sessionID))

        let dbTotal = try f.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT required_total FROM stage_check_session WHERE session_id = ?", arguments: [info.sessionID])
        }
        XCTAssertEqual(dbTotal, 5)

        // 已结算后不允许再领取作答；重复 finalize 返回完全相同结果且零写入
        XCTAssertThrowsError(try f.checks.attemptForSlot(sessionID: info.sessionID, slot: 0)) { err in
            guard case StageError.invalidState = err else {
                return XCTFail("已结算会话应抛 invalidState，实际 \(err)")
            }
        }
        let lrCountBefore = countRows("learning_record", where: "submitted_at IS NOT NULL", in: f.engine)
        let resAgain = try f.checks.finalize(sessionID: info.sessionID)
        XCTAssertEqual(resAgain, res)
        XCTAssertEqual(countRows("learning_record", where: "submitted_at IS NOT NULL", in: f.engine), lrCountBefore)
    }

    func testManualReplaceBeforeFinalizeKeepsKeyAndNewAttemptThenPasses() throws {
        let f = try makeFixture(approvedCheckItems: true)
        let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
        let nonKeySlot = try XCTUnwrap((0..<info.requiredTotal).first { slot in
            guard let id = info.itemID(at: slot) else { return false }
            return !info.keyItemIDs.contains(id)
        })
        let oldItemID = try XCTUnwrap(info.itemID(at: nonKeySlot))
        let oldAttemptID = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: nonKeySlot)

        XCTAssertTrue(try f.checks.replaceSlotItem(sessionID: info.sessionID, slot: nonKeySlot, reason: "题目存在歧义"))
        let after = try XCTUnwrap(f.checks.loadSession(sessionID: info.sessionID))
        XCTAssertEqual(after.status, .inProgress)
        XCTAssertFalse(after.isFinalized)
        XCTAssertEqual(after.requiredTotal, 5)
        XCTAssertNotEqual(after.itemID(at: nonKeySlot), oldItemID)
        XCTAssertNotNil(after.itemID(at: nonKeySlot))
        XCTAssertNotEqual(after.attemptID(at: nonKeySlot), oldAttemptID)
        XCTAssertEqual(Set(after.keyItemIDs), Set(info.keyItemIDs), "替换非关键槽位不改变关键项集合")
        for slot in 0..<info.requiredTotal where slot != nonKeySlot {
            XCTAssertEqual(after.itemID(at: slot), info.itemID(at: slot))
        }
        XCTAssertTrue(after.notes.contains { $0.contains("换为合格新题") && $0.contains("分母保持 5 不变") })

        // 已替换的新题正式作答后通过
        let item = try XCTUnwrap(f.catalog.item(id: oldItemID))
        _ = item
        try answerSlotsCorrect(f, sessionID: info.sessionID)
        let res = try f.checks.finalize(sessionID: info.sessionID)
        XCTAssertTrue(res.passed)
        XCTAssertEqual(res.status, "completed")
        XCTAssertEqual(res.requiredTotal, 5)
        XCTAssertFalse(res.slots.contains { $0.itemID == oldItemID })
        // 旧尝试号未提交，不产生学习时长
        XCTAssertEqual(studyIntervalCount(attemptID: oldAttemptID, in: f.engine), 0)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, true)
    }

    func testDeviceFailureAutoReplacementOnFinalizeOneShotAndRetrySession() throws {
        let f = try makeFixture(approvedCheckItems: true)
        let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01")
        let failedItemID = try XCTUnwrap(info.itemID(at: 0))

        let aid0 = try f.checks.attemptForSlot(sessionID: info.sessionID, slot: 0)
        let item0 = try XCTUnwrap(f.catalog.item(id: failedItemID))
        let rFail = try f.progress.submit(
            attemptID: aid0, item: item0, answer: StageAnswer(deviceFailure: true), elapsedSeconds: 8
        )
        XCTAssertTrue(rFail.deviceFailure)
        XCTAssertEqual(rFail.classification, .notEvaluated)

        try answerSlotsCorrect(f, sessionID: info.sessionID, slots: [1, 2, 3, 4])
        let res = try f.checks.finalize(sessionID: info.sessionID)
        XCTAssertEqual(res.status, "notEvaluated")
        XCTAssertFalse(res.passed)
        XCTAssertEqual(res.requiredTotal, 5)
        XCTAssertEqual(res.unansweredCount, 1)
        XCTAssertEqual(res.notEvaluatedCount, 0)
        XCTAssertEqual(res.correctCount, 4)
        XCTAssertEqual(res.slots[0].outcome, "unanswered")
        XCTAssertNotEqual(res.slots[0].itemID, failedItemID, "设备异常槽位在结算前自动换为合格新题")
        XCTAssertNotNil(res.slots[0].attemptID)
        XCTAssertNotEqual(res.slots[0].attemptID, aid0)
        XCTAssertTrue(res.reasonSummary.contains("1 题未作答"))
        XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.isVerified, false)

        let intervalCountAfterFinalize = countRows("study_interval", in: f.engine)
        let lrCountAfterFinalize = countRows("learning_record", in: f.engine)
        let res2 = try f.checks.finalize(sessionID: info.sessionID)
        XCTAssertEqual(res2, res)
        XCTAssertEqual(countRows("study_interval", in: f.engine), intervalCountAfterFinalize)
        XCTAssertEqual(countRows("learning_record", in: f.engine), lrCountAfterFinalize)

        let reloaded = try XCTUnwrap(f.checks.loadSession(sessionID: info.sessionID))
        XCTAssertTrue(reloaded.isFinalized)
        XCTAssertEqual(reloaded.itemID(at: 0), res.slots[0].itemID)

        // 换题验证：开启新会话、题目与原已接触题不重叠、新尝试号
        let retry = try f.checks.startRetrySession(from: info.sessionID)
        XCTAssertNotEqual(retry.sessionID, info.sessionID)
        XCTAssertEqual(retry.mode, .formal)
        XCTAssertEqual(retry.status, .inProgress)
        XCTAssertEqual(retry.requiredTotal, 5)
        XCTAssertEqual(retry.itemIDs.count, 5, "G01 已审池足够支撑换新题验证")
        XCTAssertTrue(Set(retry.itemIDs).isDisjoint(with: Set(reloaded.itemIDs)))
        XCTAssertFalse(retry.itemIDs.contains(failedItemID))
        let retryAid0 = try f.checks.attemptForSlot(sessionID: retry.sessionID, slot: 0)
        XCTAssertNotEqual(retryAid0, aid0)
        XCTAssertNotEqual(retryAid0, res.slots[0].attemptID)
    }

    func testStageCheckTenItemsCoverageAndSkippedGateExclusion() throws {
        let f = try makeFixture(approvedCheckItems: true)
        try f.progress.skipGate(gateID: "G02", reason: "已在基础班学过")
        let info = try f.checks.start(scope: .stage, mode: .formal, scopeID: "S01")
        XCTAssertEqual(info.scope, .stage)
        XCTAssertEqual(info.requiredTotal, 10)
        XCTAssertEqual(info.requiredCorrect, 8)
        XCTAssertEqual(info.itemIDs.count, 10)
        XCTAssertEqual(Set(info.targetGateIDs), Set(["G01", "G02", "G03"]))
        XCTAssertEqual(Set(info.requiredGateIDs), Set(["G01", "G03"]))
        XCTAssertTrue(info.notes.contains { $0.contains("跳过") })
        for id in info.itemIDs {
            let item = try XCTUnwrap(f.catalog.item(id: id))
            let section = try XCTUnwrap(f.catalog.section(id: item.sectionId))
            XCTAssertNotEqual(section.gateId, "G02", "已跳过关卡不进入阶段检查出题池")
        }
        try answerSlotsCorrect(f, sessionID: info.sessionID)
        let res = try f.checks.finalize(sessionID: info.sessionID)
        XCTAssertTrue(res.coverageOK)
        XCTAssertTrue(res.keyItemsAllCorrect)
        XCTAssertEqual(res.correctCount, 10)
        XCTAssertTrue(res.passed)
        XCTAssertEqual(res.status, "completed")

        let gpSkipped = try XCTUnwrap(f.progress.gateProgress(gateID: "G02"))
        XCTAssertTrue(gpSkipped.isSkipped)
        XCTAssertFalse(gpSkipped.isVerified, "已跳过关卡绝不因阶段检查通过而标已验证")
        XCTAssertEqual(gpSkipped.mastery.label, "已跳过·不授予掌握")
        XCTAssertFalse(f.progress.gateProgress(gateID: "G01")?.isVerified ?? true, "阶段检查通过不替代各关自身的正式关卡验证")
        XCTAssertEqual(f.checks.stageHistory(stageID: "S01").count, 1)
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
    }

    func testStageCheckEightOfTenThresholdAndKeyRuleFixtures() throws {
        // 8/10 且非关键项错 2 题：满足 ≥8、关键项全对、范围覆盖 → 通过，但不直接写长期掌握表
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .stage, mode: .formal, scopeID: "S01")
            XCTAssertEqual(info.requiredTotal, 10)
            XCTAssertEqual(info.requiredCorrect, 8)
            XCTAssertFalse(info.keyItemIDs.isEmpty)
            XCTAssertEqual(info.keyItemIDs.count, 3, "阶段检查必测关键项配额固定为 3，通用补位不把所有关键标记题收进必测集")
            let nonKeySlots = (0..<info.requiredTotal).filter { slot in
                guard let id = info.itemID(at: slot) else { return false }
                return !info.keyItemIDs.contains(id)
            }
            XCTAssertGreaterThanOrEqual(nonKeySlots.count, 3)
            let wrongSlots = Set(nonKeySlots.prefix(2))
            for slot in 0..<info.requiredTotal {
                _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: slot, correct: !wrongSlots.contains(slot))
            }
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.correctCount, 8)
            XCTAssertEqual(res.requiredTotal, 10)
            XCTAssertTrue(res.keyItemsAllCorrect)
            XCTAssertTrue(res.coverageOK)
            XCTAssertEqual(res.status, "completed")
            XCTAssertTrue(res.passed)
            XCTAssertEqual(res.evidenceLabel, "正式验证通过")
            XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
            XCTAssertEqual(autoReviewTaskCount(in: f.engine), 0)
        }

        // 7/10 且关键项全对：低于 8 题门槛 → 不通过但可继续学习
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .stage, mode: .formal, scopeID: "S01")
            let nonKeySlots = (0..<info.requiredTotal).filter { slot in
                guard let id = info.itemID(at: slot) else { return false }
                return !info.keyItemIDs.contains(id)
            }
            let wrongSlots = Set(nonKeySlots.prefix(3))
            for slot in 0..<info.requiredTotal {
                _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: slot, correct: !wrongSlots.contains(slot))
            }
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.correctCount, 7)
            XCTAssertTrue(res.keyItemsAllCorrect)
            XCTAssertEqual(res.status, "completed")
            XCTAssertFalse(res.passed)
            XCTAssertEqual(res.evidenceLabel, "未通过·可继续学习并补弱")
            XCTAssertFalse(res.weakSectionIDs.isEmpty)
        }

        // 8/10 但关键应用项错 1 题 → 不通过
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .stage, mode: .formal, scopeID: "S01")
            let keySlot = try XCTUnwrap(info.itemIDs.firstIndex(where: { info.keyItemIDs.contains($0) }))
            let nonKeySlots = (0..<info.requiredTotal).filter { slot in
                guard let id = info.itemID(at: slot) else { return false }
                return !info.keyItemIDs.contains(id)
            }
            let nonKeyWrong = nonKeySlots.first
            for slot in 0..<info.requiredTotal {
                _ = try answerCheckSlot(f, sessionID: info.sessionID, slot: slot, correct: slot != keySlot && slot != nonKeyWrong)
            }
            let res = try f.checks.finalize(sessionID: info.sessionID)
            XCTAssertEqual(res.correctCount, 8)
            XCTAssertFalse(res.keyItemsAllCorrect)
            XCTAssertEqual(res.status, "completed")
            XCTAssertFalse(res.passed)
        }

        // 替换关键槽位仍换入关键题且关键项配额不变；关键槽无可用关键题时不降级为非关键题
        do {
            let f = try makeFixture(approvedCheckItems: true)
            let info = try f.checks.start(scope: .stage, mode: .formal, scopeID: "S01")
            let keySlot = try XCTUnwrap(info.itemIDs.firstIndex(where: { info.keyItemIDs.contains($0) }))
            let oldKeyID = try XCTUnwrap(info.itemID(at: keySlot))
            XCTAssertTrue(try f.checks.replaceSlotItem(sessionID: info.sessionID, slot: keySlot, reason: "用户换题"))
            let after = try f.checks.loadSession(sessionID: info.sessionID)
            let afterUnwrap = try XCTUnwrap(after)
            XCTAssertEqual(afterUnwrap.keyItemIDs.count, 3)
            XCTAssertEqual(afterUnwrap.requiredTotal, 10)
            let newKeyID = try XCTUnwrap(afterUnwrap.itemID(at: keySlot))
            XCTAssertNotEqual(newKeyID, oldKeyID)
            XCTAssertTrue(afterUnwrap.keyItemIDs.contains(newKeyID))
        }
    }

    func testSkipLevelFormalCheckGrantsVerificationWithoutFakeStudyTime() throws {
        let f = try makeFixture(approvedCheckItems: true)
        let info = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G17", isSkipLevel: true)
        XCTAssertTrue(info.isSkipLevel)
        XCTAssertEqual(info.itemIDs.count, 5)

        let results = try answerSlotsCorrect(f, sessionID: info.sessionID, elapsedSeconds: 20)
        XCTAssertTrue(results.allSatisfy { $0.formal })
        let res = try f.checks.finalize(sessionID: info.sessionID)
        XCTAssertTrue(res.passed)
        XCTAssertTrue(res.isSkipLevel)
        XCTAssertEqual(res.status, "completed")
        XCTAssertEqual(res.evidenceLabel, "正式验证通过·验证跳级")
        XCTAssertTrue(res.reasonSummary.contains("不补学习时长"))

        let gp = try XCTUnwrap(f.progress.gateProgress(gateID: "G17"))
        XCTAssertTrue(gp.isVerified)
        XCTAssertFalse(gp.isLearned, "验证跳级只授予验证，不伪造已学")
        XCTAssertFalse(gp.isSkipped)

        // 只有 5 次真实作答各 20 秒的区间，绝无补造讲解/练习时长
        XCTAssertEqual(countRows("study_interval", where: "source = 'stage'", in: f.engine), 5)
        XCTAssertEqual(studyIntervalSeconds(in: f.engine), 100)
        XCTAssertEqual(f.userDB.effectiveSeconds(day: DayClock.dayKey()), 100)
        f.userDB.rebuildDailyStatistics()
        XCTAssertEqual(f.userDB.effectiveSeconds(day: DayClock.dayKey()), 100)
        XCTAssertEqual(countRows("learning_record", where: "session_kind = 'teaching'", in: f.engine), 0)
    }

    func testG30CheckExcludesUndeliveredAudioAndG32PendingReview() throws {
        let f = try makeFixture(approvedCheckItems: true)
        for mode in [StageCheckMode.formal, StageCheckMode.preview] {
            let info = try f.checks.start(scope: .gate, mode: mode, scopeID: "G30")
            XCTAssertFalse(info.itemIDs.isEmpty)
            for id in info.itemIDs {
                let item = try XCTUnwrap(f.catalog.item(id: id))
                XCTAssertFalse(item.requiresListeningEvidence, "G30 检查不得排入听力证据题：\(id)")
                XCTAssertFalse(item.type == "audioChoice")
            }
        }

        let f32 = try makeFixture()
        let freeItem = try XCTUnwrap(f32.catalog.gate(id: "G32")?.sections.flatMap(\.allItems).first { $0.type == "freeSentence" })
        XCTAssertFalse(freeItem.prompt.isEmpty)
        let st = try f32.progress.startOrResumeAttempt(item: freeItem, context: .practice, contextRef: freeItem.sectionId, resumeExisting: false)
        let r = try f32.progress.submit(
            attemptID: st.attemptID, item: freeItem,
            answer: StageAnswer(text: freeItem.sampleAnswer, selfAssess: true, selfAssessPassed: true), elapsedSeconds: 30
        )
        XCTAssertEqual(r.classification, .notEvaluated)
        XCTAssertFalse(r.formal)
        let gp = try XCTUnwrap(f32.progress.gateProgress(gateID: "G32"))
        XCTAssertGreaterThan(gp.mastery.pendingReviewCount, 0)
        XCTAssertEqual(gp.mastery.formalEvidenceCount, 0)
        XCTAssertEqual(gp.mastery.level, .unseen)
    }

    // MARK: - SL-A13 长期掌握：仅正式回执、跨日+跨场景推进，过关≠掌握

    func testLongTermMasteryRequiresCrossDayAndCrossScenarioFormalReceipts() throws {
        let f = try makeFixture(approveAllItems: true)
        let pool = f.catalog.sections(gateID: "G01", requiredOnly: true).flatMap(\.practice).filter { it in
            !it.requiresListeningEvidence && it.type != "freeSentence" && it.gradingMode == "objective"
                && StageProgressService.ability(for: it, gateID: "G01") != .speaking
                && StageProgressService.ability(for: it, gateID: "G01") != .pronunciation
        }
        XCTAssertGreaterThanOrEqual(pool.count, 4)
        let itA = pool[0], itB = pool[1], itC = pool[2], itP = pool[3]

        let base = Calendar.current.startOfDay(for: Date())
        let d1 = Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: base)!
        let d1b = d1.addingTimeInterval(3600)
        let d2 = d1.addingTimeInterval(86400)
        let day1 = DayClock.dayKey(for: d1)
        let day2 = DayClock.dayKey(for: d2)
        XCTAssertEqual(DayClock.addDays(1, to: day1), day2)

        // 练习上下文即便全对也不进正式长期掌握证据（用独立题避免同题 priorCount 降级干扰）
        let p0 = try f.progress.startOrResumeAttempt(item: itP, context: .practice, contextRef: itP.sectionId, resumeExisting: false, now: d1)
        let rp0 = try f.progress.submit(attemptID: p0.attemptID, item: itP, answer: correctAnswer(for: itP), elapsedSeconds: 15, now: d1)
        XCTAssertEqual(rp0.classification, .independent)
        XCTAssertFalse(rp0.formal)
        XCTAssertEqual(f.progress.gateProgress(gateID: "G01")?.mastery.formalEvidenceCount, 0)

        // Day1 正式复习独立正确 → initialIndependent，间隔 3
        let a1 = try f.progress.startOrResumeAttempt(item: itA, context: .review, contextRef: itA.sectionId, resumeExisting: false, now: d1)
        let r1 = try f.progress.submit(attemptID: a1.attemptID, item: itA, answer: correctAnswer(for: itA), elapsedSeconds: 20, now: d1)
        XCTAssertTrue(r1.formal)
        XCTAssertEqual(r1.classification, .independent)
        var m = try XCTUnwrap(f.progress.gateProgress(gateID: "G01")?.mastery)
        XCTAssertEqual(m.level, .initialIndependent)
        XCTAssertEqual(m.intervalDays, 3)
        XCTAssertEqual(m.dueDay, DayClock.addDays(3, to: day1))
        XCTAssertEqual(m.formalEvidenceCount, 1)

        // 同日第二次独立正确 → 同日最多推进一次
        let a1b = try f.progress.startOrResumeAttempt(item: itB, context: .review, contextRef: itB.sectionId, resumeExisting: false, now: d1b)
        _ = try f.progress.submit(attemptID: a1b.attemptID, item: itB, answer: correctAnswer(for: itB), elapsedSeconds: 20, now: d1b)
        m = try XCTUnwrap(f.progress.gateProgress(gateID: "G01")?.mastery)
        XCTAssertEqual(m.level, .initialIndependent)
        XCTAssertEqual(m.intervalDays, 3)

        // 跨日但同一场景（仍是 stage.review）→ 仍不到 .independent
        let a2 = try f.progress.startOrResumeAttempt(item: itC, context: .review, contextRef: itC.sectionId, resumeExisting: false, now: d2)
        _ = try f.progress.submit(attemptID: a2.attemptID, item: itC, answer: correctAnswer(for: itC), elapsedSeconds: 20, now: d2)
        m = try XCTUnwrap(f.progress.gateProgress(gateID: "G01")?.mastery)
        XCTAssertEqual(m.level, .initialIndependent)
        XCTAssertEqual(m.intervalDays, 3)

        // Day2 换场景（正式关卡检查 stage.check）全独立正确 → 跨日+跨场景 → .independent 间隔 7
        let check = try f.checks.start(scope: .gate, mode: .formal, scopeID: "G01", now: d2)
        let checkResults = try answerSlotsCorrect(f, sessionID: check.sessionID, now: d2, elapsedSeconds: 20)
        XCTAssertTrue(checkResults.allSatisfy { $0.formal && $0.classification == .independent && $0.localDay == day2 })
        let checkRes = try f.checks.finalize(sessionID: check.sessionID, now: d2)
        XCTAssertTrue(checkRes.passed)
        let gp = try XCTUnwrap(f.progress.gateProgress(gateID: "G01"))
        XCTAssertTrue(gp.isVerified)
        XCTAssertEqual(gp.mastery.level, .independent)
        XCTAssertEqual(gp.mastery.intervalDays, 7)
        XCTAssertEqual(gp.mastery.dueDay, DayClock.addDays(7, to: day2))
        XCTAssertTrue(gp.mastery.label.contains("（仅正式回执）"))

        // 全程只读 ReviewScheduler 计算，绝不写 knowledge_mastery 或 review_task(origin='auto')
        XCTAssertEqual(countRows("knowledge_mastery", in: f.engine), 0)
        XCTAssertEqual(autoReviewTaskCount(in: f.engine), 0)

        // 对照：单日仅通过一次正式关卡检查 → isVerified=true，但长期掌握只到 initialIndependent
        let fGateOnly = try makeFixture(approvedCheckItems: true)
        let cOnly = try fGateOnly.checks.start(scope: .gate, mode: .formal, scopeID: "G01", now: d1)
        try answerSlotsCorrect(fGateOnly, sessionID: cOnly.sessionID, now: d1)
        XCTAssertTrue(try fGateOnly.checks.finalize(sessionID: cOnly.sessionID, now: d1).passed)
        let gpOnly = try XCTUnwrap(fGateOnly.progress.gateProgress(gateID: "G01"))
        XCTAssertTrue(gpOnly.isVerified)
        XCTAssertEqual(gpOnly.mastery.level, .initialIndependent)
        XCTAssertEqual(gpOnly.mastery.intervalDays, 3)
        XCTAssertNotEqual(gpOnly.mastery.level, .independent)
        XCTAssertEqual(countRows("knowledge_mastery", in: fGateOnly.engine), 0)
    }
}
