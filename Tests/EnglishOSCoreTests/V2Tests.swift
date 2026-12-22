import XCTest
import GRDB
@testable import EnglishOSCore

final class V2Tests: XCTestCase {
    private var tempRoots: [URL] = []
    private let calendar = Calendar.current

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
    private var previewPackURL: URL { repoRoot.appendingPathComponent("App/Resources/V2Preview.eospack") }
    private var manifestURL: URL { repoRoot.appendingPathComponent("App/Resources/v2_preview_manifest.json") }
    private var mapURL: URL { repoRoot.appendingPathComponent("App/Resources/knowledge_map_v2.json") }

    private func makeRoot() -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("eos-v2-\(UUID().uuidString)")
        tempRoots.append(root)
        return root
    }

    private func date(dayOffset: Int = 0, hour: Int = 10) -> Date {
        let base = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: hour, minute: 0))!
        return calendar.date(byAdding: .day, value: dayOffset, to: base)!
    }

    private struct Fixture {
        let engine: EnglishOSEngine
        let curriculum: V2Curriculum
        let graph: V2SkillGraph
        let planner: V2Planner
        let session: V2Session
        let day: String
    }

    private func makeFixture() throws -> Fixture {
        let engine = try EnglishOSEngine(root: makeRoot(), builtinPackURL: starterPackURL)
        _ = try engine.packs.installPack(from: previewPackURL)
        let curriculum = try V2Curriculum(manifestURL: manifestURL)
        let graph = try LearningMapRepository(manifestURL: mapURL).graph()
        let planner = V2Planner(userDB: engine.userDB, learning: engine.learning, curriculum: curriculum)
        let session = V2Session(userDB: engine.userDB, learning: engine.learning, planner: planner, curriculum: curriculum)
        return Fixture(engine: engine, curriculum: curriculum, graph: graph, planner: planner, session: session, day: DayClock.dayKey(for: date()))
    }

    private func step(_ fixture: Fixture, key: String, in plan: V2Plan) throws -> V2PlanStep {
        try XCTUnwrap(plan.steps.first { $0.stepKey == key })
    }

    // MARK: - 清单与知识地图

    func testCurriculumValidatesAndResolvesAgainstInstalledCatalog() throws {
        let fixture = try makeFixture()
        XCTAssertEqual(fixture.curriculum.allSteps.count, 15)
        XCTAssertEqual(fixture.curriculum.supportedBudgets, [5, 15, 30, 60])
        XCTAssertEqual(fixture.curriculum.lessonSteps.count, 9)
        XCTAssertEqual(fixture.curriculum.supplementarySteps.count, 5)
        XCTAssertEqual(fixture.curriculum.placementSteps.count, 3)
        XCTAssertFalse(fixture.curriculum.isReviewed, "未审校内容不得按已审校处理")
        XCTAssertTrue(fixture.curriculum.allSteps.allSatisfy { $0.isTeachingOnly })
        let issues = fixture.curriculum.issues(catalog: fixture.engine.catalog, graph: fixture.graph)
        XCTAssertTrue(issues.isEmpty, "清单与已安装课包不一致：\(issues)")
        XCTAssertEqual(fixture.graph.moduleCount, 11)
        XCTAssertEqual(fixture.graph.specialtyModules.count, 8)
        for step in fixture.curriculum.allSteps {
            XCTAssertNotNil(fixture.engine.catalog.question(id: step.questionID), "题目未安装：\(step.questionID)")
        }
    }

    func testKnowledgeMapStructureAndSearch() throws {
        let graph = try LearningMapRepository(manifestURL: mapURL).graph()
        XCTAssertEqual(graph.levels, ["L0", "A1", "A2", "B1", "B2", "C1", "C2"])
        XCTAssertEqual(graph.modules(kind: "assessment").count, 1)
        XCTAssertEqual(graph.modules(kind: "teacher").count, 1)
        XCTAssertNotNil(graph.submodule(id: "K09.42"))
        XCTAssertNotNil(graph.module(ofTopic: "K05.22.01"))
        XCTAssertFalse(graph.search("会议").isEmpty)
        XCTAssertTrue(graph.search(" ").isEmpty)
    }

    // MARK: - 排课

    func testPlannerBudgetsQuietSubstitutionAndVariant() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan5 = try fixture.planner.plan(day: fixture.day, minutes: 5, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        XCTAssertEqual(plan5.queue.compactMap { $0.stepKey }, ["u02.s02"])

        let plan15 = try fixture.planner.plan(day: fixture.day, minutes: 15, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        XCTAssertEqual(plan15.queue.compactMap { $0.stepKey }, ["u02.s01", "u02.s03"])

        let plan30 = try fixture.planner.plan(day: fixture.day, minutes: 30, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        XCTAssertEqual(plan30.queue.compactMap { $0.stepKey }, ["u02.s01", "u02.s04", "u02.s06", "u02.s08"])

        // 静默：口语步骤改用书面替代，原步骤保留为待补且不进入队列。
        let quiet = try fixture.planner.plan(day: fixture.day, minutes: 30, quiet: true, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        XCTAssertTrue(quiet.queue.contains { $0.stepKey == "u02.r01" && $0.sourceKind == "silent" })
        XCTAssertFalse(quiet.queue.contains { $0.stepKey == "u02.s06" })
        let deferred = try XCTUnwrap(quiet.steps.first { $0.stepKey == "u02.s06" })
        XCTAssertEqual(deferred.status, "deferred")
        XCTAssertEqual(quiet.revision, plan30.revision + 1)

        // 相同档位与设置直接复用既有计划，不重复写入。
        let again = try fixture.planner.plan(day: fixture.day, minutes: 30, quiet: true, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        XCTAssertEqual(again.planID, quiet.planID)

        // 答案已暴露：原题换成同族未见换题。
        let original = try XCTUnwrap(fixture.curriculum.step("u02.s01"))
        fixture.planner.recordExposure(family: original.family, variantGroup: original.variantGroup, eventKind: "answer", origin: "test", now: date())
        let afterExposure = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        XCTAssertFalse(afterExposure.queue.contains { $0.stepKey == "u02.s01" })
        let variant = try XCTUnwrap(afterExposure.queue.first { $0.sourceKind == "variant" })
        XCTAssertEqual(variant.stepKey, "u02.x04")
    }

    func testPlannerNeverSchedulesSameSourceTwiceInOnePlan() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        // 课内步骤答案全部暴露：只有带换题的两步能进队列，其余时间由补充练习补足。
        for step in fixture.curriculum.lessonSteps {
            fixture.planner.recordExposure(family: step.family, variantGroup: step.variantGroup, eventKind: "answer", origin: "test", now: date())
        }
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())

        XCTAssertTrue(plan.queue.contains { $0.sourceKind == "variant" }, "换题应当出现在队列里")
        XCTAssertTrue(plan.queue.contains { $0.sourceKind == "supplement" }, "剩余时间应当由补充练习补足")
        let sourceIDs = plan.steps.map(\.sourceID)
        XCTAssertEqual(Set(sourceIDs).count, sourceIDs.count, "同一份计划里同一来源重复出现：\(sourceIDs)")
        for key in ["u02.x04", "u02.x05"] {
            XCTAssertEqual(plan.steps.filter { $0.sourceID == key }.count, 1, "换题与补充练习不得重复排同一道题：\(key)")
        }
    }

    func testPlannerRejectsUnsupportedBudgetAndInheritsStartedStep() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        XCTAssertThrowsError(try fixture.planner.plan(day: fixture.day, minutes: 20, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date()))

        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let first = try XCTUnwrap(plan.nextStep())
        let started = try fixture.session.start(step: first, catalog: catalog, now: date())
        fixture.planner.updateStatus(stepID: first.stepID, status: "started", attemptNamespace: V2Planner.namespace, attemptID: started.attemptID, now: date())

        // 换档位重排：已开始的步骤必须原样继承，不被过滤或拆分。
        let replanned = try fixture.planner.plan(day: fixture.day, minutes: 5, quiet: true, cannotSpeak: true, cannotListen: false, catalog: catalog, now: date())
        let inherited = try XCTUnwrap(replanned.steps.first { $0.stepKey == first.stepKey })
        XCTAssertEqual(inherited.status, "started")
        XCTAssertEqual(inherited.attemptID, started.attemptID)
    }

    func testStandalonePracticeDoesNotChangeDailyPlan() throws {
        let fixture = try makeFixture()
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: fixture.engine.catalog, now: date())
        let dailyStep = try XCTUnwrap(plan.nextStep())
        let daily = try fixture.session.start(step: dailyStep, catalog: fixture.engine.catalog, now: date())
        fixture.session.saveDraft(question: daily.question, sessionKind: daily.sessionKind, attemptID: daily.attemptID, draft: V2Draft(selected: [1]), now: date())
        let beforePractice = fixture.planner.activePlan(day: fixture.day)?.steps
        let practice = try fixture.planner.practiceStep(key: try XCTUnwrap(dailyStep.stepKey), now: date())
        let start = try fixture.session.start(step: practice, catalog: fixture.engine.catalog, now: date())
        XCTAssertNotEqual(start.attemptID, daily.attemptID)
        _ = try fixture.session.submit(step: practice, attemptID: start.attemptID, answer: .choice(start.question.payload.correctIndices ?? []), audioHeard: true, catalog: fixture.engine.catalog, now: date())
        XCTAssertEqual(fixture.planner.activePlan(day: fixture.day)?.steps, beforePractice)
        let resumed = try fixture.session.start(step: dailyStep, catalog: fixture.engine.catalog, now: date())
        XCTAssertEqual(resumed.attemptID, daily.attemptID)
        XCTAssertEqual(resumed.draft?.selected, [1])
        XCTAssertFalse(start.formal)
        XCTAssertEqual(fixture.session.attemptLinks().count, 1)
        let retry = try fixture.session.start(step: practice, catalog: fixture.engine.catalog, now: date())
        XCTAssertTrue(retry.helpKinds.contains(.priorAnswer), "已看过答案的原题不能再按未见作答")
        let retryReceipt = try fixture.session.submit(step: practice, attemptID: retry.attemptID, answer: .choice(retry.question.payload.correctIndices ?? []), audioHeard: true, catalog: fixture.engine.catalog, now: date())
        XCTAssertEqual(retryReceipt.receipt.classification, .assisted)
    }

    func testPlanChangesAtSameBudgetWhenDeviceConditionsChange() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let original = try fixture.planner.plan(day: fixture.day, minutes: 30, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let muted = try fixture.planner.plan(day: fixture.day, minutes: 30, quiet: false, cannotSpeak: true, cannotListen: true, catalog: catalog, now: date())
        XCTAssertGreaterThan(muted.revision, original.revision)
        XCTAssertFalse(muted.queue.contains { $0.ability == Ability.listening.rawValue || $0.ability == Ability.speaking.rawValue })
        XCTAssertTrue(muted.queue.contains { $0.sourceKind == "silent" })
    }

    func testAssemblyOrderAndFinishedAudioSurviveResume() throws {
        let fixture = try makeFixture()
        let step = try fixture.planner.practiceStep(key: "u02.s05", now: date())
        let start = try fixture.session.start(step: step, catalog: fixture.engine.catalog, now: date())
        let draft = V2Draft(playCount: 1, assembly: [3, 0, 2], audioHeard: false)
        fixture.session.saveDraft(question: start.question, sessionKind: start.sessionKind, attemptID: start.attemptID, draft: draft, now: date())
        let resumed = try fixture.session.start(step: step, catalog: fixture.engine.catalog, now: date())
        XCTAssertEqual(resumed.draft?.assembly, [3, 0, 2])
        XCTAssertEqual(resumed.draft?.audioHeard, false, "开始播放不能冒充听完")
        XCTAssertEqual(resumed.attemptID, start.attemptID)
    }

    func testWrongSceneResponseDoesNotAdvanceRound() throws {
        let fixture = try makeFixture()
        let scenes = V2Scenes(userDB: fixture.engine.userDB, curriculum: fixture.curriculum)
        let scene = try XCTUnwrap(scenes.scenes.first)
        _ = try scenes.start(sceneID: scene.id, now: date())
        let wrong = (scene.rounds[0].correct + 1) % scene.rounds[0].options.count
        let result = try scenes.answer(sceneID: scene.id, round: 0, choice: wrong, now: date())
        XCTAssertFalse(result.correct)
        XCTAssertEqual(scenes.progress(sceneID: scene.id)?.roundIndex, 0)
        XCTAssertEqual(scenes.progress(sceneID: scene.id)?.answers, [])
        _ = try scenes.answer(sceneID: scene.id, round: 0, choice: scene.rounds[0].correct, now: date())
        XCTAssertEqual(scenes.progress(sceneID: scene.id)?.roundIndex, 1)
    }

    // MARK: - 作答协调

    func testStartReusesOpenAttemptAndKeepsDraft() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let step = try XCTUnwrap(plan.nextStep())
        let first = try fixture.session.start(step: step, catalog: catalog, now: date())
        XCTAssertFalse(first.resumed)
        XCTAssertFalse(first.formal, "未审校内容不得计入正式成绩")
        XCTAssertNotNil(first.practiceReason)
        fixture.session.saveDraft(question: first.question, sessionKind: first.sessionKind, attemptID: first.attemptID, draft: V2Draft(selected: [1], text: "", playCount: 2), now: date())

        let second = try fixture.session.start(step: step, catalog: catalog, now: date())
        XCTAssertTrue(second.resumed)
        XCTAssertEqual(second.attemptID, first.attemptID)
        XCTAssertEqual(second.draft?.selected, [1])
        XCTAssertEqual(second.draft?.playCount, 2)
        XCTAssertTrue(fixture.planner.isExposed(family: step.family, variantGroup: step.variantGroup, eventKind: "served"))
    }

    func testHelpPersistsBeforeRevealAndMarksExposure() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let step = try XCTUnwrap(plan.nextStep())
        let started = try fixture.session.start(step: step, catalog: catalog, now: date())
        XCTAssertTrue(started.helpKinds.isEmpty)

        let payload = try fixture.session.help(step: step, attemptID: started.attemptID, kind: .originalText, catalog: catalog, now: date())
        XCTAssertEqual(payload.kind, .originalText)
        XCTAssertNotNil(payload.audioText)
        XCTAssertTrue(fixture.engine.learning.helpEvents(attemptId: started.attemptID).contains(.originalText))
        XCTAssertTrue(fixture.planner.isExposed(family: step.family, variantGroup: step.variantGroup, eventKind: "answer"))

        // 提交后不得再记录帮助。
        _ = try fixture.session.submit(step: step, attemptID: started.attemptID, answer: .choice(started.question.payload.correctIndices ?? []), audioHeard: true, catalog: catalog, now: date())
        XCTAssertThrowsError(try fixture.session.help(step: step, attemptID: started.attemptID, kind: .translation, catalog: catalog, now: date()))
    }

    func testSubmitIsIdempotentAndConflictsPreserveExistingResult() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let step = try XCTUnwrap(plan.nextStep())
        let started = try fixture.session.start(step: step, catalog: catalog, now: date())
        let correct = started.question.payload.correctIndices ?? []
        let answer = AttemptAnswer.choice(correct)

        let first = try fixture.session.submit(step: step, attemptID: started.attemptID, answer: answer, audioHeard: true, catalog: catalog, now: date())
        XCTAssertFalse(first.idempotent)
        XCTAssertFalse(first.conflict)
        XCTAssertEqual(first.stepStatus, "done")
        XCTAssertEqual(fixture.session.attemptLinks().count, 1)
        XCTAssertEqual(fixture.planner.step(stepID: step.stepID)?.status, "done")
        XCTAssertTrue(fixture.planner.isExposed(family: step.family, variantGroup: step.variantGroup, eventKind: "answer"))
        XCTAssertNil(fixture.session.resume(planID: plan.planID, catalog: catalog))

        let repeatSame = try fixture.session.submit(step: step, attemptID: started.attemptID, answer: answer, audioHeard: true, catalog: catalog, now: date())
        XCTAssertTrue(repeatSame.idempotent)
        XCTAssertFalse(repeatSame.conflict)
        XCTAssertEqual(repeatSame.receipt.classification, first.receipt.classification)

        let wrong = AttemptAnswer.choice([((correct.first ?? 0) + 1) % max(1, started.question.payload.options?.count ?? 2)])
        let conflict = try fixture.session.submit(step: step, attemptID: started.attemptID, answer: wrong, audioHeard: true, catalog: catalog, now: date())
        XCTAssertTrue(conflict.conflict)
        XCTAssertFalse(conflict.idempotent)
        XCTAssertEqual(conflict.receipt.classification, first.receipt.classification)
        XCTAssertEqual(fixture.session.attemptLinks().count, 1, "冲突提交不得新增成绩索引")

        let record = try XCTUnwrap(fixture.engine.learning.attempt(attemptId: started.attemptID))
        XCTAssertEqual(record.firstAnswer, answer.storedText)
    }

    func testSelfCheckAndAudioGating() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())

        // 听辨步骤：未听音频且无帮助时不得提交。
        let listening = try step(fixture, key: "u02.s01", in: plan)
        let listeningStart = try fixture.session.start(step: listening, catalog: catalog, now: date())
        XCTAssertThrowsError(try fixture.session.submit(step: listening, attemptID: listeningStart.attemptID, answer: .choice(listeningStart.question.payload.correctIndices ?? []), audioHeard: false, catalog: catalog, now: date())) { error in
            guard case V2SessionError.audioNotHeard = error else { return XCTFail("应当拒绝未听音频的提交，实际：\(error)") }
        }

        // 自评步骤：只接受自评结果，且不得产生独立掌握。
        let oral = try step(fixture, key: "u02.s06", in: plan)
        let oralStart = try fixture.session.start(step: oral, catalog: catalog, now: date())
        XCTAssertEqual(oralStart.sessionKind, .practice)
        XCTAssertThrowsError(try fixture.session.submit(step: oral, attemptID: oralStart.attemptID, answer: .text("Could you confirm the meeting time?"), audioHeard: true, catalog: catalog, now: date()))
        let selfChecked = try fixture.session.submit(step: oral, attemptID: oralStart.attemptID, answer: .selfAssess(true), audioHeard: true, catalog: catalog, now: date())
        XCTAssertTrue(selfChecked.selfAssessmentOnly)
        XCTAssertEqual(selfChecked.receipt.classification, .notEvaluated)
        XCTAssertFalse(selfChecked.receipt.isFormal)
        XCTAssertFalse(fixture.session.checklist(step: oral).isEmpty)

        // 非自评步骤拒绝自评。
        let reading = try step(fixture, key: "u02.s03", in: plan)
        let readingStart = try fixture.session.start(step: reading, catalog: catalog, now: date())
        XCTAssertThrowsError(try fixture.session.submit(step: reading, attemptID: readingStart.attemptID, answer: .selfAssess(true), audioHeard: true, catalog: catalog, now: date()))
    }

    func testResumeDetectsContentGenerationChange() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let step = try XCTUnwrap(plan.nextStep())
        let started = try fixture.session.start(step: step, catalog: catalog, now: date())
        fixture.session.saveDraft(question: started.question, sessionKind: started.sessionKind, attemptID: started.attemptID, draft: V2Draft(text: "draft"), now: date())

        let resume = try XCTUnwrap(fixture.session.resume(planID: plan.planID, catalog: catalog))
        XCTAssertEqual(resume.stepID, step.stepID)
        XCTAssertEqual(resume.attemptID, started.attemptID)
        XCTAssertFalse(resume.contentChanged)
        XCTAssertEqual(resume.draft?.text, "draft")

        try fixture.engine.userDB.queue.write { db in
            try db.execute(sql: "UPDATE eos2_resume SET source_version = 'cv.old' WHERE session_id = ?", arguments: [plan.planID])
        }
        let stale = try XCTUnwrap(fixture.session.resume(planID: plan.planID, catalog: catalog))
        XCTAssertTrue(stale.contentChanged)
        XCTAssertEqual(stale.draft?.text, "draft", "内容代变化时旧草稿仍保留为只读")
    }

    // MARK: - 教师

    func testTeacherFallsBackToOfflineContent() async throws {
        let fixture = try makeFixture()
        let teacher = V2Teacher(userDB: fixture.engine.userDB, curriculum: fixture.curriculum, catalog: fixture.engine.catalog, graph: fixture.graph, coordinator: fixture.engine.ai)
        XCTAssertFalse(teacher.aiEnabled, "AI 讲解默认关闭")

        let reply = await teacher.explain(V2TeacherRequest(question: "这一步要练什么？", stepKey: "u02.s06", questionID: "q.eos2.u02.s06"))
        XCTAssertEqual(reply.source, "offline")
        XCTAssertFalse(reply.usedModel)
        XCTAssertFalse(reply.text.isEmpty)
        let answer = try XCTUnwrap(fixture.engine.catalog.question(id: "q.eos2.u02.s06")?.payload.modelAnswer)
        XCTAssertFalse(WordNormalizer.normalize(reply.text).contains(WordNormalizer.normalize(answer)), "离线讲解不得包含答案")

        teacher.setAIEnabled(true)
        XCTAssertTrue(teacher.aiEnabled)
        let stillOffline = await teacher.explain(V2TeacherRequest(question: "再讲一遍", stepKey: "u02.s06"))
        XCTAssertEqual(stillOffline.source, "offline", "模型不可用时必须回退本地教学资源")
        XCTAssertFalse(stillOffline.usedModel)
        XCTAssertFalse(teacher.sendsLearnerText)
    }

    // MARK: - 场景

    func testScenesPersistProgressWithoutLearningRecords() throws {
        let fixture = try makeFixture()
        let scenes = V2Scenes(userDB: fixture.engine.userDB, curriculum: fixture.curriculum)
        XCTAssertEqual(scenes.scenes.count, 3)
        let scene = try XCTUnwrap(scenes.scene(id: "scene.eos2.meeting"))
        XCTAssertEqual(scene.rounds.count, 2)

        let progress = try scenes.start(sceneID: scene.id, now: date())
        XCTAssertEqual(progress.roundIndex, 0)
        XCTAssertFalse(progress.finished)

        let first = try scenes.answer(sceneID: scene.id, round: 0, choice: scene.rounds[0].correct, now: date())
        XCTAssertTrue(first.correct)
        XCTAssertEqual(first.nextRoundIndex, 1)
        let second = try scenes.answer(sceneID: scene.id, round: 1, choice: scene.rounds[1].correct, now: date())
        XCTAssertTrue(second.finished)
        XCTAssertNil(second.nextRoundIndex)

        let stored = try XCTUnwrap(scenes.progress(sceneID: scene.id))
        XCTAssertTrue(stored.finished)
        XCTAssertEqual(stored.answers.count, 2)
        XCTAssertThrowsError(try scenes.answer(sceneID: scene.id, round: 1, choice: 0, now: date()))
        XCTAssertThrowsError(try scenes.answer(sceneID: scene.id, round: 0, choice: 9, now: date()))

        // 场景是意图理解练习，不产生任何作答记录与成绩。
        XCTAssertTrue(fixture.engine.learning.allRecords().isEmpty)
        XCTAssertEqual(fixture.session.attemptLinks().count, 0)
    }

    // MARK: - 投影与迁移

    func testProgressProjectionAlignsWithExistingScores() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let step = try XCTUnwrap(plan.nextStep())
        let started = try fixture.session.start(step: step, catalog: catalog, now: date())
        _ = try fixture.session.submit(step: step, attemptID: started.attemptID, answer: .choice(started.question.payload.correctIndices ?? []), audioHeard: true, catalog: catalog, now: date())

        let progress = V2Progress(userDB: fixture.engine.userDB)
        XCTAssertEqual(progress.linkedAttemptCount(), 1)
        let rows = progress.objectiveProgress()
        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows.first?.objectiveID, step.objectiveID)
        XCTAssertEqual(rows.first?.attempts, 1)
        XCTAssertEqual(progress.answerExposures().count, 1)
    }

    func testBackupRoundTripKeepsEos2PlanAndEvidence() throws {
        let fixture = try makeFixture()
        let catalog = fixture.engine.catalog
        let plan = try fixture.planner.plan(day: fixture.day, minutes: 60, quiet: false, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        let step = try XCTUnwrap(plan.nextStep())
        let started = try fixture.session.start(step: step, catalog: catalog, now: date())
        _ = try fixture.session.help(step: step, attemptID: started.attemptID, kind: .originalText, catalog: catalog, now: date())
        _ = try fixture.session.submit(step: step, attemptID: started.attemptID, answer: .choice(started.question.payload.correctIndices ?? []), audioHeard: true, catalog: catalog, now: date())
        let exposures = fixture.planner.exposureRows().count
        XCTAssertGreaterThan(exposures, 0)

        let summary = try fixture.engine.exportBackup(now: date())

        // 备份后重排到另一档位，恢复必须带回原来的计划、完成状态与暴露记录。
        _ = try fixture.planner.plan(day: fixture.day, minutes: 30, quiet: true, cannotSpeak: false, cannotListen: false, catalog: catalog, now: date())
        XCTAssertEqual(fixture.planner.activePlan(day: fixture.day)?.minutes, 30)

        let result = try fixture.engine.restoreBackup(url: summary.url, now: date())
        XCTAssertTrue(result.success)
        let restored = try XCTUnwrap(fixture.planner.activePlan(day: fixture.day))
        XCTAssertEqual(restored.planID, plan.planID)
        XCTAssertEqual(restored.minutes, 60)
        XCTAssertEqual(restored.queue.first?.status, "done")
        XCTAssertEqual(fixture.planner.exposureRows().count, exposures)
    }

    func testUserDatabaseUpgradesFromV4KeepingPersonalData() throws {
        let root = makeRoot()
        let url = root.appendingPathComponent("database/english_user.db")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let queue = try DatabaseQueue(path: url.path)
        try UserDatabase.migrate(queue: queue, upTo: "v4_week1_and_attempt_drafts")
        try queue.write { db in
            try db.execute(sql: "INSERT INTO favorite(kind, ref_id, title, created_at) VALUES ('word','w.check','check',1)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word','w.check','笔记',1,1)")
        }
        try queue.close()

        let upgraded = try UserDatabase(url: url)
        let tables = try upgraded.queue.read { db in try String.fetchAll(db, sql: "SELECT name FROM sqlite_master WHERE type = 'table' AND name LIKE 'eos2_%'") }
        XCTAssertEqual(Set(tables), ["eos2_plan", "eos2_step", "eos2_attempt_link", "eos2_exposure", "eos2_resume"])
        let favorites = try upgraded.queue.read { db in try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM favorite") ?? 0 }
        let notes = try upgraded.queue.read { db in try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM note") ?? 0 }
        XCTAssertEqual(favorites, 1)
        XCTAssertEqual(notes, 1)
        let variantGroup = try upgraded.queue.read { db in try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM pragma_table_info('eos2_step') WHERE name = 'variant_group'") ?? 0 }
        XCTAssertEqual(variantGroup, 1)

        // 重复打开不重复迁移，也不破坏既有数据。
        let reopened = try UserDatabase(url: url)
        XCTAssertEqual(try reopened.queue.read { db in try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM favorite") ?? 0 }, 1)
    }
}
