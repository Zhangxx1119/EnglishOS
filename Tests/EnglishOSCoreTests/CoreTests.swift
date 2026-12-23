import XCTest
@testable import EnglishOSCore

final class CoreTests: XCTestCase {
    private var tempRoots: [URL] = []
    private let calendar = Calendar.current

    override func setUp() {
        super.setUp()
        KeychainStore.onlineAccount = "online_api_key_unit_tests"
    }

    override func tearDown() {
        for root in tempRoots { try? FileManager.default.removeItem(at: root) }
        tempRoots = []
        super.tearDown()
    }

    private var starterPackURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("App/Resources/StarterPack.eospack")
    }

    private func makeRoot() -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("eos-test-\(UUID().uuidString)")
        tempRoots.append(root)
        return root
    }

    private func makeEngine() throws -> EnglishOSEngine {
        try EnglishOSEngine(root: makeRoot(), builtinPackURL: starterPackURL)
    }

    private func date(dayOffset: Int, hour: Int = 10) -> Date {
        let base = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: hour, minute: 0))!
        return calendar.date(byAdding: .day, value: dayOffset, to: base)!
    }

    private func start(_ engine: EnglishOSEngine, _ qid: String, kind: SessionKind = .check, at when: Date) throws -> StartInfo {
        try engine.startAttempt(questionId: qid, sessionKind: kind, now: when).0
    }

    @discardableResult
    private func submitQuestion(_ engine: EnglishOSEngine, _ qid: String, answer: AttemptAnswer, kind: SessionKind = .check, help: [HelpKind] = [], at when: Date) throws -> AttemptReceipt {
        let (info, question) = try engine.startAttempt(questionId: qid, sessionKind: kind, now: when)
        for h in help {
            _ = engine.recordHelp(attemptId: info.started.attemptId, kind: h, ability: question.ability)
        }
        return try engine.submit(attemptId: info.started.attemptId, answer: answer, now: when)
    }

    // MARK: - Pack & catalog

    func testStarterPackInstallAndCatalog() throws {
        let engine = try makeEngine()
        XCTAssertTrue(engine.packs.startupWarnings.isEmpty, "启动警告：\(engine.packs.startupWarnings)")
        let courses = engine.catalog.courseList()
        XCTAssertEqual(courses.count, 28)
        let b01 = try XCTUnwrap(courses.first { $0.id == "B01" })
        XCTAssertTrue(b01.installed)
        XCTAssertEqual(b01.lessons.count, 7)
        XCTAssertEqual(b01.lessons.filter { $0.kind == "comprehensive" }.count, 1)
        let b02 = try XCTUnwrap(courses.first { $0.id == "B02" })
        XCTAssertFalse(b02.installed)
        XCTAssertEqual(b02.lessons.count, 7)

        let questions = engine.catalog.allQuestions()
        XCTAssertEqual(questions.count, 41)
        let speaking = try XCTUnwrap(engine.catalog.question(id: "q.b01_05.sp"))
        XCTAssertEqual(speaking.ability, .speaking)
        XCTAssertEqual(speaking.payload.board?.count, 2)
        XCTAssertNotNil(engine.catalog.mediaFileURL(id: try XCTUnwrap(speaking.payload.audioId)))
        XCTAssertFalse(engine.packs.activationRows(status: "active").isEmpty)
        XCTAssertEqual(engine.packs.activationRows(status: "active").first?.packVersion, "1.0.0")
    }

    func testOfflineReadiness() throws {
        let engine = try makeEngine()
        let readiness = engine.offlineReadiness()
        XCTAssertEqual(readiness.missingRequiredCount, 0)
        XCTAssertFalse(readiness.bannerIsWarning)
        XCTAssertEqual(readiness.installedTopicCount, 1)
        XCTAssertEqual(readiness.totalTopicCount, 28)
        let b01Item = try XCTUnwrap(readiness.items.first { $0.id == "course_B01" })
        XCTAssertEqual(b01Item.status, .ready)
        let b02Item = try XCTUnwrap(readiness.items.first { $0.id == "course_B02" })
        XCTAssertEqual(b02Item.status, .notInstalled)
        let reviewItem = try XCTUnwrap(readiness.items.first { $0.id == "reviews" })
        XCTAssertEqual(reviewItem.status, .ready)
    }

    // MARK: - Dictionary

    func testDictionaryLookupAndPending() throws {
        let engine = try makeEngine()
        let checked = engine.lookup("Checked")
        XCTAssertEqual(checked.entries.first?.lemma, "check")
        XCTAssertEqual(checked.formExplanation, "“checked” 是 check 的过去式或过去分词。")
        XCTAssertEqual(checked.entries.first?.meanings.first?.cn, "检查，核对")
        XCTAssertFalse(checked.entries.first?.phrases.isEmpty ?? true)

        let cn = engine.lookup("检查")
        XCTAssertTrue(cn.entries.contains { $0.lemma == "check" })

        let phrase = engine.lookup("check the logs")
        XCTAssertTrue(phrase.phrases.contains { $0.text == "check the logs" })
        XCTAssertTrue(phrase.entries.contains { $0.lemma == "check" })

        let missing = engine.lookup("qwertyuiop")
        XCTAssertTrue(missing.entries.isEmpty)
        XCTAssertTrue(missing.pendingAvailable)
        XCTAssertTrue(engine.learning.addPendingLookup("qwertyuiop"))
        XCTAssertFalse(engine.learning.addPendingLookup("qwertyuiop"))
        XCTAssertEqual(engine.learning.pendingLookups().count, 1)

        XCTAssertTrue(engine.learning.toggleFavorite(kind: "word", refId: "w.check", title: "check", subtitle: "检查，核对", sourceLesson: "B01-05"))
        XCTAssertTrue(engine.learning.isFavorite(kind: "word", refId: "w.check"))
        XCTAssertFalse(engine.learning.toggleFavorite(kind: "word", refId: "w.check", title: "check", subtitle: "检查，核对", sourceLesson: "B01-05"))
    }

    // MARK: - 扩展课程与旧版兼容

    func testJointTaskReadsBeforeWriting() throws {
        let engine = try makeEngine()
        let normal = engine.learning.remainingQuestions(lessonId: "B01-01", catalog: engine.catalog)
        XCTAssertEqual(normal.prefix(4).map { $0.kind }, [.listeningChoice, .speakingResponse, .writingPrompt, .readingChoice])
        let task = engine.learning.remainingQuestions(lessonId: "B01-X", catalog: engine.catalog)
        XCTAssertEqual(task.map { $0.kind }, [.listeningChoice, .speakingResponse, .readingChoice, .writingPrompt])
    }

    func testChoiceOrderSurvivesResumeAndUsesOriginalIndices() throws {
        let engine = try makeEngine()
        for id in ["q.b01_01.l1", "q.b01_05.rd"] {
            let q = try XCTUnwrap(engine.catalog.question(id: id))
            let count = try XCTUnwrap(q.payload.options?.count)
            let correct = try XCTUnwrap(q.payload.correctIndices?.first)
            var positions = Set<Int>()
            for i in 0..<32 {
                let key = "attempt-\(i)"
                let order = ChoiceOrder.indices(count: count, attemptID: key)
                XCTAssertEqual(order.sorted(), Array(0..<count))
                XCTAssertEqual(order, ChoiceOrder.indices(count: count, attemptID: key))
                let position = try XCTUnwrap(order.firstIndex(of: correct))
                positions.insert(position)
                let outcome = Evaluator.evaluateChoice(question: q, selected: [order[position]], helpKinds: [], firstAttempt: true)
                XCTAssertEqual(outcome.classification, .independent)
            }
            XCTAssertGreaterThan(positions.count, 1)
        }
        XCTAssertEqual(ChoiceOrder.indices(count: 0, attemptID: "none"), [])
    }

    func testDictionaryDoesNotExposeExamRows() throws {
        let engine = try makeEngine()
        for query in ["check", "report", "link", "still", "client", "ask", "minute", "fix"] {
            let result = engine.lookup(query)
            let examples = result.entries.flatMap { $0.examples } + result.sentenceMatches
            for example in examples {
                XCTAssertTrue(["teaching", "example"].contains(example.role))
                XCTAssertFalse(example.sentenceId.hasPrefix("s.ex.model"))
            }
        }
        XCTAssertFalse(engine.lookup("check").entries.flatMap { $0.examples }.isEmpty)
    }

    func testMissingReviewWordIsNotReadyOffline() throws {
        let engine = try makeEngine()
        let now = date(dayOffset: 0)
        _ = try XCTUnwrap(engine.learning.addManualWordReview(wordId: "check", title: "check", now: now))
        XCTAssertFalse(engine.offlineReadiness(now: now).bannerIsWarning)
        _ = try XCTUnwrap(engine.learning.addManualWordReview(wordId: "uninstalled.word", title: "absent", now: now))
        XCTAssertTrue(engine.offlineReadiness(now: now).bannerIsWarning)
    }

    func testBootstrapPrefersPreviousWhenOnlyActiveDatabaseIsMissing() throws {
        let engine = try makeEngine()
        let update = makeRoot()
        try writeStarterUpdate(engine, into: update)
        _ = try engine.packs.installPack(from: update)
        let row = try XCTUnwrap(engine.packs.activationRows(status: "active").first)
        try FileManager.default.removeItem(at: engine.root.appendingPathComponent(row.installPath).appendingPathComponent(PackFormat.databaseName))
        engine.packs.bootstrap(builtinZipURL: starterPackURL)
        XCTAssertEqual(engine.packs.activationRows(status: "active").first?.generation, 1)
        XCTAssertEqual(engine.catalog.allQuestions().count, 41)
    }

    func testManifestCannotOmitMediaOrRepeatPaths() throws {
        let engine = try makeEngine()
        let src = try XCTUnwrap(engine.catalog.packs.first?.database.mediaRoot)
        let temp = makeRoot()
        try FileManager.default.copyItem(at: src, to: temp)
        let url = temp.appendingPathComponent(PackFormat.manifestName)
        var m = try JSONDecoder().decode(PackManifest.self, from: Data(contentsOf: url))
        let original = m
        m.files.removeAll { $0.kind == "media" }
        try JSONCoding.encode(m).write(to: url)
        XCTAssertThrowsError(try engine.packs.installPack(from: temp)) { error in
            guard case PackError.invalidManifest = error else { return XCTFail("Expected missing manifest entry, got \(error)") }
        }
        m = original
        let duplicate = try XCTUnwrap(original.files.first)
        m.files.append(duplicate)
        try JSONCoding.encode(m).write(to: url)
        XCTAssertThrowsError(try engine.packs.installPack(from: temp))
        XCTAssertEqual(engine.packs.activationRows(status: "active").first?.generation, 1)
        XCTAssertEqual(engine.catalog.allQuestions().count, 41)
    }

    func testBrokenVocabularyAndRubricReferencesAreRejected() throws {
        let engine = try makeEngine()
        let dir = try XCTUnwrap(engine.catalog.packs.first?.database.mediaRoot)
        var content = try JSONDecoder().decode(PackContent.self, from: Data(contentsOf: dir.appendingPathComponent("content.json")))
        XCTAssertTrue(PackBuilder.validate(content).isEmpty)
        content.wordPhonetics[0].audioId = "absent"
        content.words[0].audioId = "absent"
        content.wordExamples[0].meaningId = "missing"
        content.answerVariants[0].questionId = "absent"
        content.sentences[0].sourceId = "absent"
        let index = try XCTUnwrap(content.questions.firstIndex { $0.ability == "speaking" })
        content.questions[index].payload.points = [InfoPointRule(id: "optional", label: "optional", required: false, anyOf: ["ok"])]
        XCTAssertGreaterThanOrEqual(PackBuilder.validate(content).count, 6)
        var q = try XCTUnwrap(engine.catalog.question(id: content.questions[index].id))
        q.payload = content.questions[index].payload
        XCTAssertEqual(Evaluator.evaluateText(question: q, text: "ok", helpKinds: [], firstAttempt: true).classification, .notEvaluated)
    }

    func testAdditionalPacksThroughProductionImporter() throws {
        guard let folder = ProcessInfo.processInfo.environment["ENGLISHOS_PACK_DIR"] else {
            throw XCTSkip("设置 ENGLISHOS_PACK_DIR 指向扩展课包目录，启用真实导入测试")
        }
        let engine = try makeEngine()
        try submitQuestion(engine, "q.b01_01.l1", answer: .choice([0]), at: date(dayOffset: 0))
        let dir = URL(fileURLWithPath: folder, isDirectory: true)
        let update = try engine.packs.installPack(from: dir.appendingPathComponent("B01-1.1.0.eospack"))
        XCTAssertEqual(update.packId, "B01")
        for term in ["before", "link", "new", "work", "report"] {
            let word = try XCTUnwrap(engine.catalog.wordEntry(id: term))
            XCTAssertTrue(word.examples.contains { $0.sentenceId == "s.dict.b01." + term })
        }
        let ids = ["B02","B03","B04","B05","B06","B07","B08","B15"]
        for id in ids {
            let url = dir.appendingPathComponent("\(id)-1.1.0.eospack")
            let result = try engine.packs.installPack(from: url)
            XCTAssertEqual(result.packId, id)
            let course = try XCTUnwrap(engine.catalog.course(id: id))
            XCTAssertEqual(course.lessons.filter { $0.installed }.count, 7)
            for lesson in course.lessons {
                let qs = engine.catalog.questions(lessonId: lesson.id)
                XCTAssertEqual(qs.count, lesson.isComprehensive ? 4 : 5)
                XCTAssertEqual(Set(qs.map { $0.ability.rawValue }), Set(["speaking", "writing", "listening", "reading"]))
                for q in qs {
                    guard let model = q.payload.modelAnswer else { continue }
                    for text in [model] + (q.payload.acceptedAnswers ?? []) {
                        let outcome = Evaluator.evaluateText(question: q, text: text, helpKinds: [], firstAttempt: true)
                        XCTAssertEqual(outcome.classification, .independent, "\(q.id) \(text)")
                    }
                }
            }
        }
        let q = try XCTUnwrap(engine.catalog.question(id: "q.b15_06.core.sp"))
        XCTAssertEqual(Evaluator.evaluateText(question: q, text: "I'll fix it by four.", helpKinds: [], firstAttempt: true).classification, .retry)
        XCTAssertEqual(engine.lookup("deployed").entries.first?.lemma, "deploy")
        XCTAssertTrue(engine.lookup("迁移").entries.contains { $0.lemma == "migration" })
        XCTAssertNotNil(engine.catalog.question(id: "q.b02_01.sp"))
        XCTAssertFalse(engine.catalog.questions(lessonId: "B02-01").contains { $0.id == "q.b02_01.sp" })
        XCTAssertEqual(engine.catalog.allQuestions().count, 313)
        XCTAssertEqual(engine.catalog.allMedia().count, 701)
        XCTAssertEqual(engine.offlineReadiness().installedTopicCount, 9)
        XCTAssertEqual(engine.offlineReadiness().missingRequiredCount, 0)
        XCTAssertEqual(engine.learning.formalRecords().count, 1)
    }

    // MARK: - Evaluator rules

    func testSpeakingT05FixedTrap() throws {
        let engine = try makeEngine()
        let q = try XCTUnwrap(engine.catalog.question(id: "q.b01_05.sp"))

        let trap = Evaluator.evaluate(question: q, answer: .text("I fixed it."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(trap.classification, .retry)
        XCTAssertEqual(trap.headline, "这句话的意思是「我已经修好了」。")
        XCTAssertEqual(trap.body, "先告诉对方还没有修好，再试着补充你在做什么。")

        let win = Evaluator.evaluate(question: q, answer: .text("Not yet. I'm checking it."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(win.classification, .independent)

        let synonym = Evaluator.evaluate(question: q, answer: .text("It's not fixed yet. I'm looking into it."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(synonym.classification, .independent)

        let partial = Evaluator.evaluate(question: q, answer: .text("Not yet."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(partial.classification, .retry)
        XCTAssertTrue(partial.points.contains { $0.id == "checking" && $0.status == "missing" })

        let helped = Evaluator.evaluate(question: q, answer: .text("Not yet. I'm checking it."), helpKinds: [.replay], firstAttempt: true)
        XCTAssertEqual(helped.classification, .assisted)

        let retried = Evaluator.evaluate(question: q, answer: .text("Not yet. I'm checking it."), helpKinds: [], firstAttempt: false)
        XCTAssertEqual(retried.classification, .assisted)
    }

    func testWritingT17CommitmentChange() throws {
        let engine = try makeEngine()
        let q = try XCTUnwrap(engine.catalog.question(id: "q.b01_05.wr"))

        let trap = Evaluator.evaluate(question: q, answer: .text("I'll fix it this afternoon."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(trap.classification, .retry)
        XCTAssertEqual(trap.tag, "意思有变化")
        XCTAssertEqual(trap.headline, "更新时间 ≠ 修复时间")
        XCTAssertEqual(trap.body, "你只知道下午能提供新进展，还不能确认何时修好。")
        XCTAssertTrue(trap.points.contains { $0.id == "trap_fix" && $0.status == "violated" })

        let win = Evaluator.evaluate(question: q, answer: .text("I'll give you an update this afternoon."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(win.classification, .independent)

        let alt = Evaluator.evaluate(question: q, answer: .text("I'll update you this afternoon."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(alt.classification, .independent)

        let missingTime = Evaluator.evaluate(question: q, answer: .text("I'll update you tomorrow."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(missingTime.classification, .retry)
        XCTAssertTrue(missingTime.points.contains { $0.id == "time" && $0.status == "missing" })

        let modelViewed = Evaluator.evaluate(question: q, answer: .text("I'll update you this afternoon."), helpKinds: [.modelAnswer], firstAttempt: true)
        XCTAssertEqual(modelViewed.classification, .assisted)
    }

    func testSynonymsT18AndCommitmentTrap() throws {
        let engine = try makeEngine()
        let q = try XCTUnwrap(engine.catalog.question(id: "q.b01_01.sp"))
        let a = Evaluator.evaluate(question: q, answer: .text("Let me check it now."), helpKinds: [], firstAttempt: true)
        let b = Evaluator.evaluate(question: q, answer: .text("I'll check it now."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(a.classification, .independent)
        XCTAssertEqual(b.classification, .independent)
        let later = Evaluator.evaluate(question: q, answer: .text("Sure, I'll check it later."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(later.classification, .retry)
        XCTAssertTrue(later.points.contains { $0.id == "trap_later" && $0.status == "violated" })
    }

    func testReadingPartialEvidenceT16() {
        let q = QuestionInfo(
            id: "q.t16", lessonId: "B01-16", knowledgePointId: "kp.t16", ability: .reading, kind: .readingChoice,
            difficulty: "basic", seq: 1, sourceFamily: "fam.t16", variantRole: "check", status: "published",
            stem: "这条通知里哪两项是对的？",
            payload: QuestionPayload(
                promptZh: "读通知，选出所有正确的说法。",
                options: [QuestionOption(text: "周五前发送报告"), QuestionOption(text: "需要包含测试结果"), QuestionOption(text: "不用包含测试结果")],
                correctIndices: [0, 2],
                optionFeedback: ["", "原文说 You don't need to include the test results：测试结果可以不写。", ""],
                explanationZh: "第一句说明截止时间是周五；第二句用 don't need to 表示测试结果可以不写。"
            ),
            rubricVersion: "r1"
        )
        let partial = Evaluator.evaluate(question: q, answer: .choice([0]), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(partial.classification, .retry)
        XCTAssertEqual(partial.points.first { $0.id == "opt_0" }?.status, "met")
        XCTAssertEqual(partial.points.first { $0.id == "opt_2" }?.status, "missing")
        XCTAssertEqual(partial.pointSummary, "信息点 1/2")

        let all = Evaluator.evaluate(question: q, answer: .choice([0, 2]), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(all.classification, .independent)
        let wrong = Evaluator.evaluate(question: q, answer: .choice([0, 1]), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(wrong.classification, .retry)
        XCTAssertTrue(wrong.points.contains { $0.id == "opt_1" && $0.status == "violated" })
    }

    // MARK: - Attempt lifecycle & idempotency

    func testAttemptIdempotencyRetryAndReceipt() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        let (info, _) = try engine.startAttempt(questionId: "q.b01_05.sp", sessionKind: .check, now: when)
        XCTAssertTrue(info.started.formal)
        let first = try engine.submit(attemptId: info.started.attemptId, answer: .text("I fixed it."), now: when)
        XCTAssertEqual(first.classification, .retry)
        XCTAssertFalse(first.alreadyExisted)

        // 重复提交同一作答返回原回执，不产生新修订
        let duplicate = try engine.submit(attemptId: info.started.attemptId, answer: .text("I fixed it."), now: when)
        XCTAssertTrue(duplicate.alreadyExisted)
        XCTAssertEqual(duplicate.classification, .retry)

        // 反馈后重说 → 记为辅助完成，首次结果保留
        let retry = try engine.submit(attemptId: info.started.attemptId, answer: .text("Not yet. I'm checking it."), asRevision: true, now: when)
        XCTAssertEqual(retry.classification, .assisted)
        XCTAssertEqual(retry.firstClassification, .retry)

        let record = try XCTUnwrap(engine.learning.attempt(attemptId: info.started.attemptId))
        XCTAssertEqual(record.classification, .assisted)
        XCTAssertEqual(record.firstClassification, .retry)
        XCTAssertEqual(record.firstAnswer, "I fixed it.")

        let revisions = try engine.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM record_revision WHERE attempt_id = ?", arguments: [info.started.attemptId]) ?? 0
        }
        XCTAssertEqual(revisions, 2)
        let activeEvaluations = try engine.userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM evaluation WHERE attempt_id = ? AND status = 'active'", arguments: [info.started.attemptId]) ?? 0
        }
        XCTAssertEqual(activeEvaluations, 1)

        // 同题再次进入 → 复练，不计入正式检查
        let second = try start(engine, "q.b01_05.sp", at: when)
        XCTAssertFalse(second.started.formal)
        let practice = try engine.submit(attemptId: second.started.attemptId, answer: .text("Not yet. I'm checking it."), now: when)
        XCTAssertFalse(practice.isFormal)

        let report = engine.report(days: 7, difficulty: "basic", now: when)
        let speaking = try XCTUnwrap(report.skills.first { $0.ability == .speaking })
        XCTAssertEqual(speaking.independent, 0)
        XCTAssertEqual(speaking.assisted, 1)
        XCTAssertEqual(speaking.retry, 0)
    }

    // MARK: - Review scheduling

    func testReviewProgressionAcrossDays() throws {
        let engine = try makeEngine()
        let d0 = date(dayOffset: 0)
        let d1 = date(dayOffset: 1)

        // 第 1 天：l1 独立 → 初步独立，间隔 3 天
        try submitQuestion(engine, "q.b01_05.l1", answer: .choice([0]), at: d0)
        var mastery = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.listening", ability: "listening"))
        XCTAssertEqual(mastery.level, .initialIndependent)
        XCTAssertEqual(mastery.intervalDays, 3)
        XCTAssertEqual(mastery.dueDay, DayClock.addDays(3, to: DayClock.dayKey(for: d0)))

        // 同一天再独立一次：不推进间隔
        try submitQuestion(engine, "q.b01_05.l2", answer: .choice([0]), at: d0)
        mastery = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.listening", ability: "listening"))
        XCTAssertEqual(mastery.intervalDays, 3)
        XCTAssertEqual(mastery.level, .initialIndependent)

        // 不同学习日且不同场景独立 → 可独立使用，7 天
        try submitQuestion(engine, "q.b01_05.l3", answer: .choice([0]), at: d1)
        mastery = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.listening", ability: "listening"))
        XCTAssertEqual(mastery.level, .independent)
        XCTAssertEqual(mastery.intervalDays, 7)
        XCTAssertEqual(mastery.dueDay, DayClock.addDays(7, to: DayClock.dayKey(for: d1)))
        XCTAssertEqual(mastery.independentCount, 3)

        // 其他能力保持原状
        XCTAssertNil(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.speaking", ability: "speaking"))

        // 用尽新材料后，复习任务给出复练，不伪造独立证据
        let tasks = engine.learning.activeReviewTasks().filter { $0.targetId == "kp.b01_05.listening" }
        XCTAssertEqual(tasks.count, 1)
        let dueTask = try XCTUnwrap(tasks.first)
        let resolved = try XCTUnwrap(engine.learning.resolveReviewTask(dueTask, today: DayClock.dayKey(for: d1), catalog: engine.catalog))
        XCTAssertTrue(resolved.isPracticeRefresher)
        XCTAssertEqual(resolved.sessionKind, .practice)
    }

    func testDisputeRollsBackOnFailureThenReplaysRemainingReviewEvidence() throws {
        let engine = try makeEngine()
        let d0 = date(dayOffset: 0)
        let d1 = date(dayOffset: 1)
        let target = "kp.b01_05.listening"
        let first = try submitQuestion(engine, "q.b01_05.l1", answer: .choice([0]), at: d0)
        let second = try submitQuestion(engine, "q.b01_05.l3", answer: .choice([0]), at: d1)
        let before = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: target, ability: "listening"))
        XCTAssertEqual(before.intervalDays, 7)
        let review = try XCTUnwrap(engine.learning.activeReviewTasks().first { $0.targetId == target })
        XCTAssertEqual(review.sourceAttemptId, second.attemptId)
        try engine.userDB.queue.write { db in
            try db.execute(sql: """
                CREATE TRIGGER fixture_reject_review BEFORE UPDATE ON review_task
                BEGIN SELECT RAISE(ABORT, 'fixture rejects review'); END
                """)
        }
        XCTAssertThrowsError(try engine.learning.dispute(attemptId: second.attemptId, reason: "测试异议", catalog: engine.catalog, now: d1)) {
            XCTAssertTrue(String(describing: $0).contains("fixture rejects review"))
        }
        XCTAssertEqual(engine.learning.attempt(attemptId: second.attemptId)?.effectiveClassification, .independent)
        XCTAssertEqual(engine.learning.masteryRow(targetKind: "intent", targetId: target, ability: "listening"), before)
        XCTAssertEqual(engine.learning.activeReviewTasks().first { $0.targetId == target }, review)
        XCTAssertEqual(try engine.userDB.queue.read { try Int.fetchOne($0, sql: "SELECT COUNT(*) FROM dispute") }, 0)

        try engine.userDB.queue.write { db in try db.execute(sql: "DROP TRIGGER fixture_reject_review") }
        try engine.learning.dispute(attemptId: second.attemptId, reason: "测试异议", catalog: engine.catalog, now: d1)
        let after = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: target, ability: "listening"))
        XCTAssertEqual(after.independentCount, 1)
        XCTAssertEqual(after.intervalDays, 3)
        XCTAssertEqual(after.dueDay, DayClock.addDays(3, to: DayClock.dayKey(for: d0)))
        let recomputed = try XCTUnwrap(engine.learning.activeReviewTasks().first { $0.targetId == target })
        XCTAssertEqual(recomputed.sourceAttemptId, first.attemptId)
        XCTAssertEqual(recomputed.dueDay, after.dueDay)
        XCTAssertEqual(engine.learning.attempt(attemptId: second.attemptId)?.classification, .independent)
        XCTAssertEqual(engine.learning.attempt(attemptId: second.attemptId)?.effectiveClassification, .notEvaluated)
    }

    func testNextInterval14And30() throws {
        let engine = try makeEngine()
        // 简化：直接验证 ReviewScheduler 的 3→7→14→30 推进
        let evidence = [
            EvidencePoint(classification: .independent, day: "2026-12-01", scenario: "f1"),
            EvidencePoint(classification: .independent, day: "2026-12-04", scenario: "f2"),
            EvidencePoint(classification: .independent, day: "2026-12-11", scenario: "f1"),
            EvidencePoint(classification: .independent, day: "2026-12-25", scenario: "f2"),
            EvidencePoint(classification: .independent, day: "2027-01-24", scenario: "f1"),
        ]
        let computed = ReviewScheduler.compute(evidence: evidence)
        XCTAssertEqual(computed.intervalDays, 30)
        XCTAssertEqual(computed.level, .independent)
        XCTAssertEqual(computed.dueDay, "2027-02-23")
        XCTAssertEqual(computed.independentDays.count, 5)
    }

    func testAssistedShortensAndNextDayReview() throws {
        let engine = try makeEngine()
        let d0 = date(dayOffset: 0)
        let d1 = date(dayOffset: 1)
        try submitQuestion(engine, "q.b01_04.l1", answer: .choice([0]), help: [.slow], at: d0)
        var mastery = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_04.listening", ability: "listening"))
        XCTAssertEqual(mastery.level, .needsHelp)
        XCTAssertEqual(mastery.intervalDays, 0)
        XCTAssertEqual(mastery.dueDay, DayClock.addDays(1, to: DayClock.dayKey(for: d0)))

        try submitQuestion(engine, "q.b01_04.l2", answer: .choice([0]), at: d1)
        mastery = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_04.listening", ability: "listening"))
        XCTAssertEqual(mastery.level, .initialIndependent)
        XCTAssertEqual(mastery.intervalDays, 3)
    }

    func testNotEvaluatedDoesNotCountOrAdvance() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        let selfReceipt = try submitQuestion(engine, "q.b01_05.sp", answer: .selfAssess(true), at: when)
        XCTAssertEqual(selfReceipt.classification, .notEvaluated)
        XCTAssertNil(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.speaking", ability: "speaking"))

        let device = try submitQuestion(engine, "q.b01_05.l1", answer: .deviceFailure, at: when)
        XCTAssertEqual(device.classification, .notEvaluated)
        XCTAssertNil(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.listening", ability: "listening"))

        let report = engine.report(days: 7, difficulty: "basic", now: when)
        XCTAssertEqual(report.totalValid, 0)
        let speaking = try XCTUnwrap(report.skills.first { $0.ability == .speaking })
        XCTAssertEqual(speaking.notEvaluated, 1)
        XCTAssertEqual(speaking.valid, 0)
        XCTAssertEqual(report.speakingFootnote, "有 1 次录音没有听清，未计入口语成绩。")
        XCTAssertEqual(report.totalNotEvaluated, 2)

        // 同一题跳过/设备失败后再做，不能作为新的正式检查
        let again = try start(engine, "q.b01_05.l1", at: when)
        XCTAssertFalse(again.started.formal)
    }

    // MARK: - Report T23 / dispute / delete

    func testReportT23CountsAndDenominator() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        try submitQuestion(engine, "q.b01_05.l1", answer: .choice([0]), at: when)
        try submitQuestion(engine, "q.b01_05.l2", answer: .choice([0]), at: when)
        try submitQuestion(engine, "q.b01_05.l3", answer: .choice([0]), help: [.slow], at: when)
        try submitQuestion(engine, "q.b01_05.rd", answer: .choice([0]), help: [.translation], at: when)
        try submitQuestion(engine, "q.b01_05.wr", answer: .text("I'll fix it this afternoon."), at: when)
        try submitQuestion(engine, "q.b01_05.sp", answer: .deviceFailure, at: when)

        let report = engine.report(days: 7, difficulty: "basic", now: when)
        let bySkill = Dictionary(uniqueKeysWithValues: report.skills.map { ($0.ability, $0) })
        XCTAssertEqual(bySkill[.listening]?.independent, 2)
        XCTAssertEqual(bySkill[.listening]?.assisted, 1)
        XCTAssertEqual(bySkill[.reading]?.assisted, 1)
        XCTAssertEqual(bySkill[.writing]?.retry, 1)
        XCTAssertEqual(bySkill[.speaking]?.notEvaluated, 1)
        XCTAssertEqual(report.totalValid, 5)
        XCTAssertEqual(report.totalNotEvaluated, 1)
        XCTAssertEqual(bySkill[.listening]?.valid, 3)
        XCTAssertEqual(report.speakingFootnote, "有 1 次录音没有听清，未计入口语成绩。")
        XCTAssertFalse(report.headline.isEmpty)
        XCTAssertEqual(report.evidences.count, 6)

        // 零样本 / 少于 5 个样本不计算比例
        let empty = engine.report(days: 7, difficulty: "basic", now: date(dayOffset: 30))
        XCTAssertEqual(empty.totalValid, 0)
        XCTAssertTrue(empty.headline.contains("还没有"))
        XCTAssertNil(bySkill[.listening]?.independenceRateText)

        // 写作和听说都是独立的题，题目重做不会增加分母
        let redo = try start(engine, "q.b01_05.wr", at: when)
        XCTAssertFalse(redo.started.formal)
    }

    func testDisputeAndDeleteEvidence() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        let receipt = try submitQuestion(engine, "q.b01_05.l1", answer: .choice([0]), at: when)
        var mastery = try XCTUnwrap(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.listening", ability: "listening"))
        XCTAssertEqual(mastery.level, .initialIndependent)

        try engine.learning.dispute(attemptId: receipt.attemptId, reason: "转写有误", catalog: engine.catalog, now: when)
        try engine.learning.dispute(attemptId: receipt.attemptId, reason: "重复提交", catalog: engine.catalog, now: when)
        XCTAssertEqual(try engine.userDB.queue.read { db in try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM dispute") }, 1)
        let marked = try XCTUnwrap(engine.learning.attempt(attemptId: receipt.attemptId))
        let preserved = engine.learning.receipt(for: marked, catalog: engine.catalog, alreadyExisted: true)
        XCTAssertEqual(preserved.classification, receipt.classification)
        XCTAssertEqual(preserved.feedbackBody, receipt.feedbackBody)
        XCTAssertEqual(preserved.effectiveClassification, .notEvaluated)
        XCTAssertNil(engine.learning.masteryRow(targetKind: "intent", targetId: "kp.b01_05.listening", ability: "listening"))
        XCTAssertTrue(engine.learning.activeReviewTasks().filter { $0.targetId == "kp.b01_05.listening" }.isEmpty)
        var report = engine.report(days: 7, difficulty: "basic", now: when)
        XCTAssertEqual(report.totalValid, 0)
        let listening = try XCTUnwrap(report.skills.first { $0.ability == .listening })
        XCTAssertEqual(listening.notEvaluated, 1)
        XCTAssertTrue(report.evidences.first?.disputed ?? false)

        try engine.learning.deleteRecord(attemptId: receipt.attemptId, catalog: engine.catalog, now: when)
        report = engine.report(days: 7, difficulty: "basic", now: when)
        XCTAssertEqual(report.totalNotEvaluated, 0)
        XCTAssertEqual(report.evidences.count, 0)
    }

    // MARK: - Plan

    func testTodayPlanAndConditions() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        var plan = engine.plan(availableMinutes: 5, now: when)
        XCTAssertEqual(plan.todaySeconds, 0)
        XCTAssertEqual(plan.dayBudgetMinutes, 60)
        let hero = try XCTUnwrap(plan.hero)
        XCTAssertEqual(hero.questionId, "q.b01_01.l1")
        XCTAssertEqual(hero.codeLabel, "B01-01 / 听清请求")
        XCTAssertEqual(hero.minutes, 5)
        XCTAssertEqual(plan.upcoming.count, 2)
        XCTAssertEqual(plan.dueReviewCount, 0)

        engine.setSessionConditions(cannotSpeak: true, cannotListen: false)
        plan = engine.plan(availableMinutes: 5, now: when)
        XCTAssertEqual(plan.hero?.questionId, "q.b01_01.l1")

        engine.setSessionConditions(cannotSpeak: false, cannotListen: true)
        plan = engine.plan(availableMinutes: 5, now: when)
        XCTAssertEqual(plan.hero?.questionId, "q.b01_01.sp")

        // 完成后推荐下一题
        engine.setSessionConditions(cannotSpeak: false, cannotListen: false)
        try submitQuestion(engine, "q.b01_01.l1", answer: .choice([0]), at: when)
        plan = engine.plan(availableMinutes: 5, now: when)
        XCTAssertEqual(plan.hero?.questionId, "q.b01_01.sp")
        XCTAssertEqual(plan.hero?.title, "答应现在就查")
    }

    func testBreakpointResumePriority() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        let (info, question) = try engine.startAttempt(questionId: "q.b01_01.l1", sessionKind: .check, now: when)
        _ = engine.recordHelp(attemptId: info.started.attemptId, kind: .replay, ability: question.ability)
        let bp = Breakpoint(attemptId: info.started.attemptId, questionId: "q.b01_01.l1", lessonId: "B01-01", kind: question.kind.rawValue, startedAt: when.timeIntervalSince1970, localDay: DayClock.dayKey(for: when), helpKinds: ["replay"], selected: [0], draftText: "", playCount: 2, sessionKind: SessionKind.check.rawValue, route: "listening", reviewTaskId: nil, hintLevel: 0, subtitleMode: "off")
        engine.learning.saveBreakpoint(bp)
        let plan = engine.plan(availableMinutes: 5, now: when)
        XCTAssertEqual(plan.hero?.kind, "continue")
        XCTAssertEqual(plan.hero?.questionId, "q.b01_01.l1")
        XCTAssertEqual(plan.hero?.reason, "上次停在这一题，已保留草稿和已用提示。")
    }

    func testDailyReviewCapT10() throws {
        let engine = try makeEngine()
        let d0 = date(dayOffset: 0)
        let d1 = date(dayOffset: 1)
        // 造 10 个到期复习任务：10 个不同知识点，各自带提示完成 → 下一学习日复习
        try submitQuestion(engine, "q.b01_01.l1", answer: .choice([0]), help: [.slow], at: d0)
        try submitQuestion(engine, "q.b01_02.l1", answer: .choice([0]), help: [.slow], at: d0)
        try submitQuestion(engine, "q.b01_03.l1", answer: .choice([0]), help: [.slow], at: d0)
        try submitQuestion(engine, "q.b01_04.l1", answer: .choice([0]), help: [.slow], at: d0)
        try submitQuestion(engine, "q.b01_05.l1", answer: .choice([0]), help: [.slow], at: d0)
        try submitQuestion(engine, "q.b01_01.sp", answer: .text("Sure, I'll check the file now."), help: [.hint], at: d0)
        try submitQuestion(engine, "q.b01_01.wr", answer: .text("Sure, I'll check the file now."), help: [.hint], at: d0)
        try submitQuestion(engine, "q.b01_01.rd", answer: .choice([0]), help: [.translation], at: d0)
        try submitQuestion(engine, "q.b01_02.sp", answer: .text("Sorry, could you say that again?"), help: [.modelAnswer], at: d0)
        try submitQuestion(engine, "q.b01_02.rd", answer: .choice([0]), help: [.translation], at: d0)

        let due = engine.learning.activeReviewTasks().filter { $0.dueDay <= DayClock.dayKey(for: d1) }
        XCTAssertEqual(due.count, 10)

        // 只有 5 分钟、10 项积压：仍只推荐一个约 5 分钟内能完成的小任务，不推送 15 分钟整课
        let plan = engine.plan(availableMinutes: 5, now: d1)
        let hero = try XCTUnwrap(plan.hero)
        XCTAssertTrue(hero.isReview)
        XCTAssertLessThanOrEqual(hero.minutes, 5)
        XCTAssertEqual(plan.dueReviewCount, 10)
        XCTAssertLessThanOrEqual(plan.upcoming.count, 2)

        // 60 分钟预算下，当日默认复习上限为 min(15, 30) 分钟：完成 5 项后不再安排自动复习
        for i in 0..<5 {
            let minute = 10 + i * 3
            let when = calendar.date(byAdding: .minute, value: minute, to: d1)!
            let tasks = engine.learning.activeReviewTasks().filter { $0.dueDay <= DayClock.dayKey(for: when) && $0.targetKind != "word" }
            if let task = tasks.first(where: { engine.learning.resolveReviewTask($0, today: DayClock.dayKey(for: when), catalog: engine.catalog) != nil }) {
                let resolved = engine.learning.resolveReviewTask(task, today: DayClock.dayKey(for: when), catalog: engine.catalog)!
                if let qid = resolved.questionId, let q = engine.catalog.question(id: qid) {
                    let kind: SessionKind = resolved.isPracticeRefresher ? .practice : .review
                    let answer: AttemptAnswer = (q.kind == .speakingResponse || q.kind == .writingPrompt) ? .text("Not sure yet.") : .choice([0])
                    try submitQuestion(engine, qid, answer: answer, kind: kind, help: [.hint], at: when)
                }
            }
        }
        let afterCap = engine.plan(availableMinutes: 30, now: d1.addingTimeInterval(3600))
        // 5 项有效复习已用满 15 分钟上限后，推荐回到新课时而不是继续推积压复习
        if let heroAfter = afterCap.hero {
            XCTAssertNotEqual(heroAfter.kind, "review")
        }
    }

    // MARK: - Backup & restore

    func testBackupPreviewRestoreRoundTrip() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        try submitQuestion(engine, "q.b01_05.l1", answer: .choice([0]), at: when)
        try submitQuestion(engine, "q.b01_05.sp", answer: .text("Not yet. I'm checking it."), at: when)
        _ = engine.learning.toggleFavorite(kind: "word", refId: "w.check", title: "check", subtitle: "检查，核对", sourceLesson: "B01-05")

        let summary = try engine.exportBackup(now: when)
        XCTAssertTrue(FileManager.default.fileExists(atPath: summary.url.path))
        XCTAssertEqual(summary.manifest.records, 2)
        XCTAssertEqual(summary.manifest.favoritesAndNotes, 1)
        XCTAssertFalse(summary.manifest.includesCredentials)
        XCTAssertEqual(summary.manifest.packs.first?.packId, "B01")

        // 备份后继续学习、取消收藏
        try submitQuestion(engine, "q.b01_05.l2", answer: .choice([0]), at: when)
        XCTAssertEqual(engine.learning.formalRecords().count, 3)
        _ = engine.learning.toggleFavorite(kind: "word", refId: "w.check", title: "check", subtitle: "检查，核对", sourceLesson: "B01-05")

        let preview = engine.previewBackup(url: summary.url)
        XCTAssertTrue(preview.valid)
        XCTAssertEqual(preview.manifest?.records, 2)
        XCTAssertTrue(preview.missingPacks.isEmpty)

        let result = try engine.restoreBackup(url: summary.url, now: when)
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.restoredRecords, 2)
        XCTAssertEqual(engine.learning.formalRecords().count, 2)
        XCTAssertTrue(engine.learning.isFavorite(kind: "word", refId: "w.check"))
        XCTAssertNotNil(result.rollbackBackupPath)
        XCTAssertTrue(FileManager.default.fileExists(atPath: try XCTUnwrap(result.rollbackBackupPath).path))
        XCTAssertEqual(engine.packs.activationRows(status: "active").first?.packId, "B01")

        // 损坏备份不动原数据
        let corruptURL = FileManager.default.temporaryDirectory.appendingPathComponent("corrupt-\(UUID().uuidString).englishbackup")
        try Data("not a zip".utf8).write(to: corruptURL)
        defer { try? FileManager.default.removeItem(at: corruptURL) }
        let badPreview = engine.previewBackup(url: corruptURL)
        XCTAssertFalse(badPreview.valid)
        XCTAssertThrowsError(try engine.restoreBackup(url: corruptURL, now: when))
        XCTAssertEqual(engine.learning.formalRecords().count, 2)
    }

    func testClearPersonalDataKeepsPacks() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        try submitQuestion(engine, "q.b01_01.l1", answer: .choice([0]), at: when)
        _ = engine.learning.toggleFavorite(kind: "word", refId: "w.check", title: "check", subtitle: "检查，核对", sourceLesson: "B01-05")
        try engine.clearPersonalData(now: when)
        XCTAssertTrue(engine.learning.formalRecords().isEmpty)
        XCTAssertTrue(engine.learning.favorites().isEmpty)
        XCTAssertEqual(engine.packs.activationRows(status: "active").count, 1)
        XCTAssertTrue(engine.catalog.courseList().contains { $0.id == "B01" && $0.installed })
    }

    // MARK: - Pack validation & rollback

    private func writeStarterUpdate(_ engine: EnglishOSEngine, into dir: URL) throws {
        let source = try XCTUnwrap(engine.catalog.packs.first?.database.mediaRoot)
        let name = PackFormat.manifestName
        var manifest = try JSONDecoder().decode(PackManifest.self, from: Data(contentsOf: source.appendingPathComponent(name)))
        manifest.packVersion = "1.0.1"
        manifest.contentVersionId = "cv.B01.1.0.1"
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for entry in [PackFormat.contentName, "audio"] {
            try FileManager.default.copyItem(at: source.appendingPathComponent(entry), to: dir.appendingPathComponent(entry))
        }
        try JSONCoding.encode(manifest).write(to: dir.appendingPathComponent(name))
    }

    func testEmptyTopicAndDuplicateImportDoNotDisplaceHistory() throws {
        let engine = try makeEngine()
        let empty = makeRoot(), update = makeRoot()
        try writePack(into: empty)
        XCTAssertThrowsError(try engine.packs.installPack(from: empty))
        try writeStarterUpdate(engine, into: update)
        _ = try engine.packs.installPack(from: update)
        let first = engine.packs.activationRows()
        let repeated = try engine.packs.installPack(from: update)
        XCTAssertEqual(repeated.generation, 2)
        XCTAssertEqual(engine.packs.activationRows(), first)
        let old = try XCTUnwrap(first.first { $0.status == "previous" })
        let media = try XCTUnwrap(engine.catalog.allMedia().first)
        let url = engine.root.appendingPathComponent(old.installPath).appendingPathComponent(media.relPath)
        try FileManager.default.removeItem(at: url)
        XCTAssertNil(engine.packs.rollbackLast(packId: "B01"))
        XCTAssertEqual(engine.packs.activationRows(), first)
    }

    private func writePack(into dir: URL, packId: String = "B01", version: String = "1.0.1", formatVersion: Int = 1, minClient: String = "1.0.0", extraFiles: [ManifestFile] = []) throws {
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let content = PackContent(catalogVersion: "1.0", courses: [], lessons: [], knowledgePoints: [], words: [], wordMeanings: [], wordForms: [], wordPhonetics: [], wordKeywords: [], phrases: [], sentences: [], wordExamples: [], questions: [], media: [], sources: [], answerVariants: [])
        let contentData = JSONCoding.encode(content)
        try contentData.write(to: dir.appendingPathComponent("content.json"))
        let files = [ManifestFile(path: "content.json", sha256: Hashing.sha256Hex(contentData), bytes: contentData.count, kind: "content")] + extraFiles
        let manifest = PackManifest(packId: packId, packVersion: version, formatVersion: formatVersion, minClientVersion: minClient, title: "测试包", summary: "测试", license: "test", attribution: "test", releasedAt: "2026-12-19", requiredPacks: [], contentVersionId: "cv.\(packId).\(version)", files: files)
        try JSONCoding.encode(manifest).write(to: dir.appendingPathComponent("pack.json"))
    }

    func testPackInstallRejectsBadPackages() throws {
        let engine = try makeEngine()
        let base = FileManager.default.temporaryDirectory.appendingPathComponent("badpack-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: base) }

        let missingDir = base.appendingPathComponent("missing")
        try writePack(into: missingDir, extraFiles: [ManifestFile(path: "audio/none.aiff", sha256: "deadbeef", bytes: 3, kind: "media")])
        XCTAssertThrowsError(try engine.packs.installPack(from: missingDir)) { error in
            guard case PackError.missingFile = error else { return XCTFail("expected missingFile, got \(error)") }
        }

        let mismatchDir = base.appendingPathComponent("mismatch")
        try writePack(into: mismatchDir)
        let audioDir = mismatchDir.appendingPathComponent("audio")
        try FileManager.default.createDirectory(at: audioDir, withIntermediateDirectories: true)
        try Data("abc".utf8).write(to: audioDir.appendingPathComponent("a.aiff"))
        let manifestURL = mismatchDir.appendingPathComponent("pack.json")
        var manifest = try XCTUnwrap(JSONCoding.decode(PackManifest.self, from: try Data(contentsOf: manifestURL)))
        manifest.files.append(ManifestFile(path: "audio/a.aiff", sha256: "0000", bytes: 3, kind: "media"))
        try JSONCoding.encode(manifest).write(to: manifestURL)
        XCTAssertThrowsError(try engine.packs.installPack(from: mismatchDir)) { error in
            guard case PackError.hashMismatch = error else { return XCTFail("expected hashMismatch, got \(error)") }
        }

        let formatDir = base.appendingPathComponent("format")
        try writePack(into: formatDir, formatVersion: 99)
        XCTAssertThrowsError(try engine.packs.installPack(from: formatDir)) { error in
            XCTAssertEqual(error as? PackError, .unsupportedFormat(99))
        }

        let clientDir = base.appendingPathComponent("client")
        try writePack(into: clientDir, minClient: "9.9.9")
        XCTAssertThrowsError(try engine.packs.installPack(from: clientDir)) { error in
            XCTAssertEqual(error as? PackError, .clientTooOld(required: "9.9.9"))
        }
        // 失败后仍保持原活动版本与用户数据
        XCTAssertEqual(engine.packs.activationRows(status: "active").first?.packVersion, "1.0.0")
    }

    func testPackUpdateAndRollbackKeepsUserData() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        try submitQuestion(engine, "q.b01_01.l1", answer: .choice([0]), at: when)
        let newPackDir = FileManager.default.temporaryDirectory.appendingPathComponent("update-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: newPackDir) }
        try writeStarterUpdate(engine, into: newPackDir)
        let result = try engine.packs.installPack(from: newPackDir)
        XCTAssertEqual(result.packVersion, "1.0.1")
        XCTAssertEqual(result.generation, 2)
        XCTAssertEqual(engine.packs.activationRows(status: "active").first?.packVersion, "1.0.1")
        XCTAssertEqual(engine.packs.activationRows(status: "previous").count, 1)

        let rollback = engine.packs.rollbackLast(packId: "B01")
        XCTAssertEqual(rollback?.packVersion, "1.0.0")
        XCTAssertEqual(engine.packs.activationRows(status: "active").first?.packVersion, "1.0.0")
        // 学习记录不随课包更新或回退丢失
        XCTAssertEqual(engine.learning.formalRecords().count, 1)
        XCTAssertTrue(engine.catalog.courseList().contains { $0.id == "B01" && $0.installed })
    }

    // MARK: - Network gate, budget, tutor validation

    func testNetworkGateAndBudget() throws {
        let engine = try makeEngine()
        let udb = engine.userDB
        let broker = engine.ai.broker
        XCTAssertTrue(broker.onlyLocal)
        let url = URL(string: "https://api.example.com/v1/chat/completions")!

        XCTAssertThrowsError(try broker.authorizeOnlineRequest(to: url, estimatedCost: 0.01)) { error in
            XCTAssertEqual(error as? NetworkGateError, .onlyLocalBlocked)
        }
        udb.setPreference("only_local", "0")
        udb.setPreference("mode", RunMode.onlineAI.rawValue)
        udb.setPreference("online_base_url", "https://api.example.com/v1")
        udb.setPreference("online_model", "test-model")
        udb.setPreference("online_input_price_per_1k", "1")
        udb.setPreference("online_output_price_per_1k", "2")
        udb.setPreference("budget_daily", "0.1")
        udb.setPreference("budget_monthly", "1")

        XCTAssertThrowsError(try broker.authorizeOnlineRequest(to: url, estimatedCost: 0.01)) { error in
            XCTAssertEqual(error as? NetworkGateError, .permissionDenied("文本发送"))
        }
        _ = udb.setPermission("ai.text", value: "1")
        XCTAssertNoThrow(try broker.authorizeOnlineRequest(to: url, estimatedCost: 0.01))
        XCTAssertThrowsError(try broker.authorizeOnlineRequest(to: url, estimatedCost: 0.2)) { error in
            guard case NetworkGateError.budgetExhausted = error else { return XCTFail("expected budgetExhausted") }
        }
        // 在途预留占用额度
        try broker.reserve(requestId: "req_test_1", service: "online_llm", task: "tutor", reservedCost: 0.05, generation: udb.currentPermissionGeneration())
        let status = broker.budgetStatus()
        XCTAssertEqual(status.reservedToday, 0.05, accuracy: 0.0001)
        XCTAssertThrowsError(try broker.authorizeOnlineRequest(to: url, estimatedCost: 0.06)) { error in
            guard case NetworkGateError.budgetExhausted = error else { return XCTFail("expected budgetExhausted") }
        }
        // 撤权后拒绝
        _ = udb.setPermission("ai.text", value: "0")
        XCTAssertThrowsError(try broker.authorizeOnlineRequest(to: url, estimatedCost: 0.01)) { error in
            XCTAssertEqual(error as? NetworkGateError, .permissionDenied("文本发送"))
        }
        // 仅本机优先级最高：即使本机模式与授权都在，仍阻止外部请求
        udb.setPreference("only_local", "1")
        _ = udb.setPermission("ai.text", value: "1")
        XCTAssertThrowsError(try broker.authorizeOnlineRequest(to: url, estimatedCost: 0.01)) { error in
            XCTAssertEqual(error as? NetworkGateError, .onlyLocalBlocked)
        }

        // 回环 Ollama：必须显式启用适配器且处于本机 AI 模式
        let loopback = URL(string: "http://127.0.0.1:11434/api/tags")!
        udb.setPreference("mode", RunMode.basic.rawValue)
        XCTAssertThrowsError(try broker.authorizeLoopbackRequest(to: loopback)) { error in
            XCTAssertEqual(error as? NetworkGateError, .modeBlocked)
        }
        udb.setPreference("mode", RunMode.localAI.rawValue)
        XCTAssertThrowsError(try broker.authorizeLoopbackRequest(to: loopback)) { error in
            XCTAssertEqual(error as? NetworkGateError, .loopbackNotEnabled)
        }
        udb.setPreference("ollama_enabled", "1")
        XCTAssertNoThrow(try broker.authorizeLoopbackRequest(to: loopback))
        XCTAssertThrowsError(try broker.authorizeLoopbackRequest(to: URL(string: "http://192.168.1.10:11434/api/tags")!))
    }

    func testTutorResponseValidator() {
        let ok = #"{"action":"simplify","feedback":"先说还没有修好，再说你在做什么。","example":"Not yet. I'm checking it.","needsConfirmation":false}"#
        let parsed = TutorResponseValidator.validate(ok)
        XCTAssertEqual(parsed?.action, "simplify")
        let fenced = "```json\n" + ok + "\n```"
        XCTAssertNotNil(TutorResponseValidator.validate(fenced))
        XCTAssertNil(TutorResponseValidator.validate(#"{"action":"change_budget","feedback":"x"}"#))
        XCTAssertNil(TutorResponseValidator.validate(#"{"action":"ask","feedback":""}"#))
        XCTAssertNil(TutorResponseValidator.validate("not json"))
        let tooLong = String(repeating: "长", count: 300)
        XCTAssertNil(TutorResponseValidator.validate(#"{"action":"ask","feedback":"\#(tooLong)"}"#))
    }

    func testPreferencesAndPermissionsGeneration() throws {
        let engine = try makeEngine()
        let udb = engine.userDB
        let g0 = udb.setPermission("ai.text", value: "1")
        let g1 = udb.setPermission("ai.text", value: "1")
        XCTAssertEqual(g0, g1)
        let g2 = udb.setPermission("ai.text", value: "0")
        XCTAssertEqual(g2, g1 + 1)
        udb.bumpAllPermissionGenerations()
        XCTAssertEqual(udb.permission("ai.text")?.generation, g2 + 1)
    }

    // MARK: - 回归：摘要、洞察一致性与恢复重置

    func testSummaryCountsOnlyRequiredPoints() throws {
        let engine = try makeEngine()
        let q02 = try XCTUnwrap(engine.catalog.question(id: "q.b01_02.sp"))
        let out02 = Evaluator.evaluate(question: q02, answer: .text("Sorry, could you say that again?"), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(out02.classification, .independent)
        XCTAssertEqual(out02.pointSummary, "信息点 1/1")

        let q01 = try XCTUnwrap(engine.catalog.question(id: "q.b01_01.sp"))
        let out01 = Evaluator.evaluate(question: q01, answer: .text("Sure, I'll check the file now."), helpKinds: [], firstAttempt: true)
        XCTAssertEqual(out01.pointSummary, "信息点 3/3")
    }

    func testReportInsightMatchesRecommendedTask() throws {
        let engine = try makeEngine()
        let d0 = date(dayOffset: 0)
        // 首次独立 + 同知识点换材料后需要提示：推荐应指向同知识点的未做新材料
        try submitQuestion(engine, "q.b01_01.l1", answer: .choice([0]), at: d0)
        try submitQuestion(engine, "q.b01_01.l2", answer: .choice([0]), help: [.slow], at: d0)
        let report = engine.report(days: 7, difficulty: "basic", now: d0)
        let kp = try XCTUnwrap(engine.catalog.knowledgePoint(id: "kp.b01_01.listening"))
        XCTAssertTrue(report.headline.contains("听清同事要做什么"), "headline=\(report.headline)")
        XCTAssertFalse(report.headline.contains("「听清「"))
        let action = try XCTUnwrap(report.nextAction)
        XCTAssertEqual(action.questionId, "q.b01_01.l3")
        XCTAssertFalse(action.isPracticeRefresher)
        XCTAssertTrue(report.body.contains("先练「\(kp.title)」"), "body=\(report.body)")

        // 同一知识点的听力变体全部用完：推荐落到下一课新知识点，文案不再声称换同知识点新材料
        try submitQuestion(engine, "q.b01_01.l3", answer: .choice([0]), help: [.slow], at: d0)
        let report2 = engine.report(days: 7, difficulty: "basic", now: d0)
        let action2 = try XCTUnwrap(report2.nextAction)
        XCTAssertEqual(action2.questionId, "q.b01_02.l1")
        XCTAssertFalse(report2.body.contains("先练「\(kp.title)」"), "body=\(report2.body)")
        XCTAssertTrue(report2.body.contains("听清见面的地点"), "body=\(report2.body)")
        XCTAssertFalse(report2.body.contains("。\n") )
        XCTAssertFalse(report2.body.hasSuffix("。。"))
    }

    func testRestoreResetsExternalStateAndKeepsSourceName() throws {
        let engine = try makeEngine()
        let when = date(dayOffset: 0)
        let udb = engine.userDB
        try submitQuestion(engine, "q.b01_01.l1", answer: .choice([0]), at: when)
        udb.setPreference("only_local", "0")
        udb.setPreference("mode", RunMode.onlineAI.rawValue)
        udb.setPreference("ollama_enabled", "1")
        udb.setPreference("online_base_url", "https://api.example.com/v1")
        udb.setPreference("online_key_present", "1")
        _ = udb.setPermission("ai.text", value: "1")
        let summary = try engine.exportBackup(now: when)

        // 备份后把本机改回仅本机基础离线；恢复后应沿用备份里的个人数据，但外部服务状态必须重置
        udb.setPreference("only_local", "1")
        udb.setPreference("mode", RunMode.basic.rawValue)
        let result = try engine.restoreBackup(url: summary.url, sourceName: summary.fileName, now: when)
        XCTAssertTrue(result.success)
        XCTAssertTrue(udb.boolPreference("only_local", default: false))
        XCTAssertEqual(udb.preference("mode"), "basic")
        XCTAssertFalse(udb.boolPreference("ollama_enabled", default: false))
        XCTAssertNil(udb.preference("ollama_last_probe"))
        XCTAssertFalse(udb.boolPreference("online_key_present", default: false))
        XCTAssertEqual(udb.permission("ai.text")?.value, "0")
        XCTAssertTrue(engine.backupHistory().first?.path == summary.fileName)

        // 清空个人数据会移除设置与功能开关，保留课包
        udb.setPreference("ollama_enabled", "1")
        try engine.clearPersonalData(now: when)
        XCTAssertNil(udb.preference("ollama_enabled"))
        XCTAssertNil(udb.preference("mode"))
        XCTAssertTrue(engine.learning.formalRecords().isEmpty)
        XCTAssertTrue(engine.packs.activationRows(status: "active").contains { $0.packId == "B01" })
    }

    // MARK: - 记单词与个人词书

    func testWordbookImportPreviewAndCommit() throws {
        let engine = try makeEngine()
        let now = date(dayOffset: 0)
        let csv = """
        word,phonetic,meaning,example,translation,pos
        resilient,/rɪˈzɪliənt/,有韧性的,"She is resilient, even after setbacks.",她很有韧性，经历挫折也不放弃。,adj
        check,/tʃek/,检查,,,v
        resilient,,重复释义,,,adj
        ,,,,,
        broken,/x/,,,,
        """
        let preview = engine.wordbook.previewImport(text: csv, catalog: engine.catalog)
        XCTAssertEqual(preview.totalRows, 4)
        XCTAssertEqual(preview.newCount, 1)
        XCTAssertEqual(preview.duplicateCount, 2)
        XCTAssertEqual(preview.invalidCount, 1)
        let newRow = try XCTUnwrap(preview.rows.first { $0.status == .new })
        XCTAssertEqual(newRow.lemma, "resilient")
        XCTAssertEqual(newRow.example, "She is resilient, even after setbacks.")
        XCTAssertEqual(newRow.exampleZh, "她很有韧性，经历挫折也不放弃。")
        XCTAssertEqual(newRow.pos, "adj")
        XCTAssertTrue(preview.rows.contains { $0.lemma == "check" && $0.status == .duplicateBuiltin })
        XCTAssertTrue(preview.rows.contains { $0.lemma == "resilient" && $0.status == .duplicateInFile })
        XCTAssertTrue(preview.rows.contains { $0.status == .invalid && $0.note == "缺少中文释义" })

        let inserted = engine.wordbook.commitImport(preview, catalog: engine.catalog, now: now)
        XCTAssertEqual(inserted, 1)
        XCTAssertEqual(engine.wordbook.commitImport(preview, catalog: engine.catalog, now: now), 0)
        let saved = try XCTUnwrap(engine.wordbook.userWords().first)
        XCTAssertEqual(saved.lemma, "resilient")
        XCTAssertEqual(saved.meaning, "有韧性的")
        XCTAssertTrue(saved.wordId.hasPrefix("uw."))
        XCTAssertEqual(saved.source, "import")

        let previewAgain = engine.wordbook.previewImport(text: csv, catalog: engine.catalog)
        XCTAssertEqual(previewAgain.newCount, 0)
        XCTAssertEqual(previewAgain.duplicateCount, 3)
        XCTAssertEqual(previewAgain.invalidCount, 1)

        let exact = engine.lookup("resilient")
        XCTAssertEqual(exact.entries.first?.lemma, "resilient")
        XCTAssertEqual(exact.entries.first?.meanings.first?.cn, "有韧性的")
        XCTAssertFalse(engine.lookup("resil").entries.isEmpty)
        XCTAssertTrue(engine.lookup("韧性").entries.contains { $0.lemma == "resilient" })
        XCTAssertEqual(engine.lookup("检查").entries.first?.lemma, "check")

        XCTAssertThrowsError(try engine.wordbook.addUserWord(lemma: "resilient", meaning: "再来一次", catalog: engine.catalog, now: now)) { error in
            XCTAssertEqual(error as? WordbookError, .duplicateUserWord)
        }
        XCTAssertThrowsError(try engine.wordbook.addUserWord(lemma: "check", meaning: "检查", catalog: engine.catalog, now: now)) { error in
            XCTAssertEqual(error as? WordbookError, .duplicateBuiltinWord)
        }
        XCTAssertThrowsError(try engine.wordbook.addUserWord(lemma: "x", meaning: "  ", catalog: engine.catalog, now: now)) { error in
            XCTAssertEqual(error as? WordbookError, .emptyMeaning)
        }
        let manual = try engine.wordbook.addUserWord(lemma: "Serendipity", phonetic: "/ˌserənˈdɪpəti/", meaning: "意外发现珍奇事物的运气", example: "It was pure serendipity.", exampleZh: "这纯属意外的好运。", catalog: engine.catalog, now: now)
        XCTAssertEqual(engine.wordbook.userWords().count, 2)
        XCTAssertEqual(manual.lemma, "Serendipity")
        let tsv = "alpha\t阿尔法\nbeta\t贝塔\nbad-only"
        let tsvPreview = engine.wordbook.previewImport(text: tsv, catalog: engine.catalog)
        XCTAssertEqual(tsvPreview.newCount, 2)
        XCTAssertEqual(tsvPreview.invalidCount, 1)
    }

    func testWordStudyRecognitionSpellingSchedule() throws {
        let engine = try makeEngine()
        let d0 = date(dayOffset: 0)
        let d1 = date(dayOffset: 1)
        let d3 = date(dayOffset: 3)
        let d4 = date(dayOffset: 4)
        let d10 = date(dayOffset: 10)
        let csv = """
        wander,/ˈwɑːndər/,漫步，闲逛,We wander in the park.,我们在公园里漫步。
        glimpse,/ɡlɪmps/,一瞥,She caught a glimpse of the sea.,她瞥见了大海。
        """
        let preview = engine.wordbook.previewImport(text: csv, catalog: engine.catalog)
        XCTAssertEqual(engine.wordbook.commitImport(preview, catalog: engine.catalog, now: d0), 2)
        let wanderId = try XCTUnwrap(engine.wordbook.userWords().first { $0.lemma == "wander" }?.wordId)
        let glimpseId = try XCTUnwrap(engine.wordbook.userWords().first { $0.lemma == "glimpse" }?.wordId)

        var overview = engine.wordbook.overview(catalog: engine.catalog, now: d0)
        XCTAssertEqual(overview.newCards.map { $0.lemma }, ["wander", "glimpse"])
        XCTAssertEqual(overview.dueCount, 0)
        XCTAssertEqual(overview.newLearnedToday, 0)
        XCTAssertEqual(overview.dailyNewLimit, 10)
        var plan = engine.plan(availableMinutes: 5, now: d0)
        XCTAssertEqual(plan.newWordCount, 2)
        XCTAssertEqual(plan.dueWordCount, 0)

        // 新词第一次：看词选义
        let start = try engine.wordbook.startAttempt(wordId: wanderId, catalog: engine.catalog, now: d0)
        XCTAssertEqual(start.mode, .recognition)
        XCTAssertTrue(start.isNew)
        XCTAssertFalse(start.isReview)
        XCTAssertEqual(start.options.count, 4)
        let correctIndex = try XCTUnwrap(start.correctIndex)
        XCTAssertEqual(start.options[correctIndex], "漫步，闲逛")
        XCTAssertEqual(Set(start.options).count, 4)
        let outcome0 = try engine.wordbook.submitAttempt(attemptId: start.attemptId, selfRating: "know", answer: start.options[correctIndex], catalog: engine.catalog, now: d0)
        XCTAssertEqual(outcome0.classification, .independent)
        XCTAssertEqual(outcome0.correct, true)
        XCTAssertEqual(outcome0.intervalDays, 3)
        XCTAssertEqual(outcome0.nextDueDay, DayClock.dayKey(for: d3))
        XCTAssertThrowsError(try engine.wordbook.submitAttempt(attemptId: start.attemptId, selfRating: "know", answer: "x", catalog: engine.catalog, now: d0)) { error in
            XCTAssertEqual(error as? WordbookError, .alreadySubmitted)
        }
        let mastery0 = try XCTUnwrap(engine.learning.masteryForWord(wordId: wanderId)[.reading])
        XCTAssertEqual(mastery0.level, .initialIndependent)
        XCTAssertEqual(mastery0.intervalDays, 3)

        // 模糊：直接记待复练，下一学习日到期
        let start1 = try engine.wordbook.startAttempt(wordId: glimpseId, catalog: engine.catalog, now: d0)
        XCTAssertEqual(start1.mode, .recognition)
        let outcome1 = try engine.wordbook.submitAttempt(attemptId: start1.attemptId, selfRating: "fuzzy", answer: nil, catalog: engine.catalog, now: d0)
        XCTAssertEqual(outcome1.classification, .retry)
        XCTAssertNil(outcome1.correct)
        XCTAssertEqual(outcome1.intervalDays, 0)
        XCTAssertEqual(outcome1.nextDueDay, DayClock.dayKey(for: d1))
        let mastery1 = try XCTUnwrap(engine.learning.masteryForWord(wordId: glimpseId)[.reading])
        XCTAssertEqual(mastery1.level, .needsRetrain)
        XCTAssertEqual(mastery1.retryCount, 1)
        let activeTask1 = try XCTUnwrap(engine.learning.activeReviewTasks().first { $0.targetKind == "word" && $0.targetId == glimpseId })
        XCTAssertEqual(activeTask1.dueDay, DayClock.dayKey(for: d1))
        XCTAssertEqual(activeTask1.ability, "reading")
        XCTAssertEqual(activeTask1.origin, .auto)
        XCTAssertTrue((activeTask1.questionHint ?? "").contains("glimpse"))

        overview = engine.wordbook.overview(catalog: engine.catalog, now: d0)
        XCTAssertTrue(overview.newCards.isEmpty)
        XCTAssertEqual(overview.newLearnedToday, 2)
        XCTAssertEqual(overview.totalNewWords, 0)
        plan = engine.plan(availableMinutes: 5, now: d0)
        XCTAssertEqual(plan.newWordCount, 0)
        XCTAssertEqual(plan.dueWordCount, 0)

        // 第 1 天：上一轮待复练到期，仍用看词选义；认对后重新按 3 天安排
        overview = engine.wordbook.overview(catalog: engine.catalog, now: d1)
        XCTAssertEqual(overview.dueEntries.map { $0.card.lemma }, ["glimpse"])
        XCTAssertEqual(overview.dueEntries.first?.task.id, activeTask1.id)
        plan = engine.plan(availableMinutes: 5, now: d1)
        XCTAssertEqual(plan.dueWordCount, 1)
        XCTAssertEqual(plan.newWordCount, 0)
        let start2 = try engine.wordbook.startAttempt(wordId: glimpseId, catalog: engine.catalog, now: d1)
        XCTAssertEqual(start2.mode, .recognition)
        XCTAssertFalse(start2.isNew)
        let correctIndex2 = try XCTUnwrap(start2.correctIndex)
        let outcome2 = try engine.wordbook.submitAttempt(attemptId: start2.attemptId, selfRating: "know", answer: start2.options[correctIndex2], catalog: engine.catalog, now: d1)
        XCTAssertEqual(outcome2.classification, .independent)
        XCTAssertEqual(outcome2.nextDueDay, DayClock.dayKey(for: d4))
        XCTAssertEqual(outcome2.intervalDays, 3)

        // 第 3 天：首轮认对到期，换拼写场景；正确后间隔 3 → 7 天
        overview = engine.wordbook.overview(catalog: engine.catalog, now: d3)
        XCTAssertEqual(overview.dueEntries.map { $0.card.lemma }, ["wander"])
        let start3 = try engine.wordbook.startAttempt(wordId: wanderId, catalog: engine.catalog, now: d3)
        XCTAssertEqual(start3.mode, .spelling)
        XCTAssertTrue(start3.options.isEmpty)
        XCTAssertNil(start3.correctIndex)
        let wrongSpell = try engine.wordbook.submitAttempt(attemptId: start3.attemptId, selfRating: "know", answer: "wonder", catalog: engine.catalog, now: d3)
        XCTAssertEqual(wrongSpell.classification, .retry)
        XCTAssertEqual(wrongSpell.correct, false)

        // 拼写错误后第二天回到看词选义；重新认对恢复 3 天
        let d4Overview = engine.wordbook.overview(catalog: engine.catalog, now: d4)
        XCTAssertEqual(Set(d4Overview.dueEntries.map { $0.card.lemma }), Set(["wander", "glimpse"]))
        // 用另一个新词走完整拼写升级路径
        let csv2 = "serene,/səˈriːn/,宁静的,The lake is serene in the morning.,清晨的湖面很宁静。"
        let preview2 = engine.wordbook.previewImport(text: csv2, catalog: engine.catalog)
        XCTAssertEqual(engine.wordbook.commitImport(preview2, catalog: engine.catalog, now: d0), 1)
        let sereneId = try XCTUnwrap(engine.wordbook.userWords().first { $0.lemma == "serene" }?.wordId)
        let sereneStart = try engine.wordbook.startAttempt(wordId: sereneId, catalog: engine.catalog, now: d0)
        XCTAssertEqual(sereneStart.mode, .recognition)
        let sereneOutcome0 = try engine.wordbook.submitAttempt(attemptId: sereneStart.attemptId, selfRating: "know", answer: "宁静的", catalog: engine.catalog, now: d0)
        XCTAssertEqual(sereneOutcome0.classification, .independent)
        let sereneStart3 = try engine.wordbook.startAttempt(wordId: sereneId, catalog: engine.catalog, now: d3)
        XCTAssertEqual(sereneStart3.mode, .spelling)
        let sereneOutcome3 = try engine.wordbook.submitAttempt(attemptId: sereneStart3.attemptId, selfRating: "know", answer: "  SERENE ", catalog: engine.catalog, now: d3)
        XCTAssertEqual(sereneOutcome3.classification, .independent)
        XCTAssertEqual(sereneOutcome3.correct, true)
        XCTAssertEqual(sereneOutcome3.intervalDays, 7)
        XCTAssertEqual(sereneOutcome3.nextDueDay, DayClock.dayKey(for: d10))
        let sereneMastery = try XCTUnwrap(engine.learning.masteryForWord(wordId: sereneId)[.reading])
        XCTAssertEqual(sereneMastery.level, .independent)
        XCTAssertEqual(sereneMastery.intervalDays, 7)
        XCTAssertEqual(sereneMastery.independentCount, 2)

        let stats = engine.wordbook.weeklyStats(days: 30, now: d3)
        XCTAssertGreaterThanOrEqual(stats.attempts, 4)
        XCTAssertGreaterThanOrEqual(stats.independent, 3)
        XCTAssertGreaterThanOrEqual(stats.retry, 1)
        XCTAssertEqual(stats.masteredWords, 2)
        XCTAssertEqual(stats.learningWords, 3)
    }

    func testWordbookBuiltinManualReviewOfflineAndRemoval() throws {
        let engine = try makeEngine()
        let now = date(dayOffset: 0)
        let taskID = try XCTUnwrap(engine.learning.addManualWordReview(wordId: "check", title: "check 检查，核对", now: now))
        var overview = engine.wordbook.overview(catalog: engine.catalog, now: now)
        XCTAssertEqual(overview.dueEntries.count, 1)
        XCTAssertEqual(overview.dueEntries.first?.card.lemma, "check")
        XCTAssertEqual(overview.dueEntries.first?.card.source, "course")
        XCTAssertNotNil(overview.dueEntries.first?.card.audioId)
        XCTAssertTrue(overview.newCards.isEmpty)
        let plan = engine.plan(availableMinutes: 5, now: now)
        XCTAssertEqual(plan.dueWordCount, 1)
        XCTAssertFalse(engine.offlineReadiness(now: now).bannerIsWarning)

        let start = try engine.wordbook.startAttempt(wordId: "check", catalog: engine.catalog, now: now)
        XCTAssertEqual(start.mode, .recognition)
        XCTAssertFalse(start.isNew)
        let correctIndex = try XCTUnwrap(start.correctIndex)
        XCTAssertEqual(start.options[correctIndex], "检查，核对")
        let outcome = try engine.wordbook.submitAttempt(attemptId: start.attemptId, selfRating: "know", answer: "检查，核对", catalog: engine.catalog, now: now)
        XCTAssertEqual(outcome.classification, .independent)
        XCTAssertEqual(outcome.intervalDays, 3)
        let task = try XCTUnwrap(engine.learning.activeReviewTasks().first { $0.id == taskID })
        XCTAssertEqual(task.origin, .manual)
        XCTAssertEqual(task.ability, "reading")
        XCTAssertEqual(task.dueDay, DayClock.dayKey(for: date(dayOffset: 3)))
        XCTAssertEqual(engine.learning.masteryForWord(wordId: "check")[.reading]?.level, .initialIndependent)
        // 手动加入的单词任务在作答后仍可移出复习
        engine.learning.removeReviewTask(id: taskID)
        XCTAssertNil(engine.learning.activeReviewTasks().first { $0.id == taskID })

        // 自定义词加入复习：离线检查就绪；删除词条后清理任务、掌握度与查词结果
        let row = try engine.wordbook.addUserWord(lemma: "wander", phonetic: "/ˈwɑːndər/", meaning: "漫步，闲逛", catalog: engine.catalog, now: now)
        let customTask = try XCTUnwrap(engine.learning.addManualWordReview(wordId: row.wordId, title: "wander 漫步，闲逛", now: now))
        XCTAssertFalse(engine.offlineReadiness(now: now).bannerIsWarning)
        overview = engine.wordbook.overview(catalog: engine.catalog, now: now)
        XCTAssertEqual(overview.dueEntries.first?.task.id, customTask)
        XCTAssertTrue(overview.dueEntries.first?.card.isUserWord ?? false)
        XCTAssertEqual(overview.totalUserWords, 1)
        engine.wordbook.removeUserWord(wordId: row.wordId)
        XCTAssertTrue(engine.wordbook.userWords().isEmpty)
        XCTAssertNil(engine.wordbook.wordCard(for: row.wordId, catalog: engine.catalog))
        XCTAssertNil(engine.learning.activeReviewTasks().first { $0.id == customTask })
        XCTAssertTrue(engine.lookup("wander").entries.isEmpty)
        XCTAssertFalse(engine.offlineReadiness(now: now).bannerIsWarning)
    }

    func testWordbookBackupRestoreAndClear() throws {
        let engine = try makeEngine()
        let now = date(dayOffset: 0)
        let row = try engine.wordbook.addUserWord(lemma: "serene", phonetic: "/səˈriːn/", meaning: "宁静的", example: "The lake is serene.", exampleZh: "湖面很宁静。", catalog: engine.catalog, now: now)
        let start = try engine.wordbook.startAttempt(wordId: row.wordId, catalog: engine.catalog, now: now)
        let correctIndex = try XCTUnwrap(start.correctIndex)
        _ = try engine.wordbook.submitAttempt(attemptId: start.attemptId, selfRating: "know", answer: start.options[correctIndex], catalog: engine.catalog, now: now)
        let summary = try engine.exportBackup(now: now)
        XCTAssertEqual(summary.manifest.schemaVersion, UserDatabase.currentSchemaVersion)
        XCTAssertEqual(summary.manifest.schemaVersion, 5)

        try engine.wordbook.addUserWord(lemma: "pragmatic", meaning: "务实的", catalog: engine.catalog, now: now)
        XCTAssertEqual(engine.wordbook.userWords().count, 2)
        let result = try engine.restoreBackup(url: summary.url, sourceName: summary.fileName, now: now)
        XCTAssertTrue(result.success)
        XCTAssertEqual(engine.wordbook.userWords().map { $0.lemma }, ["serene"])
        XCTAssertEqual(engine.wordbook.weeklyStats(days: 7, now: now).attempts, 1)
        XCTAssertEqual(engine.learning.masteryForWord(wordId: row.wordId)[.reading]?.level, .initialIndependent)
        XCTAssertNotNil(engine.learning.activeReviewTasks().first { $0.targetKind == "word" && $0.targetId == row.wordId })

        try engine.clearPersonalData(now: now)
        XCTAssertTrue(engine.wordbook.userWords().isEmpty)
        XCTAssertEqual(engine.wordbook.weeklyStats(days: 7, now: now).attempts, 0)
        XCTAssertTrue(engine.learning.activeReviewTasks().filter { $0.targetKind == "word" }.isEmpty)
        XCTAssertTrue(engine.learning.masteryForWord(wordId: row.wordId).isEmpty)
        XCTAssertTrue(engine.packs.activationRows(status: "active").contains { $0.packId == "B01" })
    }
}
