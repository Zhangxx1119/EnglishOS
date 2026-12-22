import XCTest
import Foundation
import GRDB
@testable import EnglishOSCore

final class Week1V122Tests: XCTestCase {
    private var roots: [URL] = []

    override func tearDown() {
        for root in roots { try? FileManager.default.removeItem(at: root) }
        roots = []
        super.tearDown()
    }

    private func engine() throws -> EnglishOSEngine {
        let eng = try VocabTestSupport.makeEngine(includeWeek1: true)
        roots.append(eng.root)
        return eng
    }

    private func unlockDays(_ eng: EnglishOSEngine, _ days: ClosedRange<Int> = 1...6) {
        for day in days {
            for item in eng.week1.listeningItems(forDay: day, catalog: eng.catalog) {
                eng.week1.skipListening(day: day, family: item.family, now: VocabTestSupport.date(day - 1))
            }
        }
    }

    private func scalar(_ eng: EnglishOSEngine, _ sql: String) -> Int {
        (try? eng.userDB.queue.read { db in try Int.fetchOne(db, sql: sql) ?? 0 }) ?? 0
    }

    // MARK: R1 — 24 cases fixture

    func testR1D7CasesFixture24() throws {
        let eng = try engine()
        let fixture = VocabTestSupport.projectRoot.appendingPathComponent("Docs/v1.2.2/Vocabulary/d7-cases.json")
        let data = try Data(contentsOf: fixture)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let scenarios = try XCTUnwrap(json["scenarios"] as? [[String: Any]])
        let records = eng.week1.transferRecords(catalog: eng.catalog)
        var failures: [String] = []
        var count = 0
        for scenario in scenarios {
            let family = try XCTUnwrap(scenario["family"] as? String)
            let fact = (scenario["fact"] as? String) ?? ""
            let record = try XCTUnwrap(records.first { $0.family == family }, family)
            let cases = try XCTUnwrap(scenario["cases"] as? [[String: String]])
            for item in cases {
                let input = try XCTUnwrap(item["input"])
                let expected = Week1Evaluation(rawValue: try XCTUnwrap(item["expected"]))!
                let actual = Week1Service.evaluateMessage(text: input, record: record)
                count += 1
                if actual != expected {
                    failures.append("\(family)[\(fact)] expected=\(expected.rawValue) actual=\(actual.rawValue): \(input)")
                }
            }
        }
        XCTAssertEqual(count, 24)
        XCTAssertTrue(failures.isEmpty, failures.joined(separator: "\n"))
    }

    // MARK: R2 — recording presence must not become oral pass

    func testR2RecordingPresenceAndTypedTextNeverGrantOralPass() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        unlockDays(eng)
        let session = try eng.week1.startTransferSession(catalog: eng.catalog, now: d0)
        XCTAssertTrue(session.isFormal)
        let family = session.families[0]
        let record = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == family })
        let start = try eng.week1.startTransfer(family: family, sessionId: session.sessionId, catalog: eng.catalog, now: d0)
        eng.week1.markTransferAudioPlayed(attemptId: start.attemptId, now: d0)
        let result = try eng.week1.submitTransfer(
            attemptId: start.attemptId,
            oralText: record.oral[0],
            messageText: record.message,
            recordingAvailable: true,
            catalog: eng.catalog,
            now: d0
        )
        XCTAssertEqual(result.oralMatchStatus, .accepted)
        XCTAssertEqual(result.messageStatus, .accepted)
        XCTAssertEqual(result.oralStatus, .notEvaluated, "仅有录音文件、无可靠识别或人工核听时口语必须未评估")
        XCTAssertEqual(result.classification, .notEvaluated, "不能把口语或整体显示为通过")
    }

    // MARK: R4 — progress write failure must not leave half success

    func testR4ListeningSubmitAtomicWithProgress() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let family = "w1.v0001.a"
        let record = try XCTUnwrap(eng.week1.listeningRecord(family: family, catalog: eng.catalog))
        let start = try eng.week1.startListeningAttempt(family: family, day: 1, catalog: eng.catalog, now: d0)
        eng.week1.markListeningAudioPlayed(attemptId: start.attemptId, now: d0)
        try eng.userDB.queue.write { db in
            try db.execute(sql: "CREATE TRIGGER block_progress BEFORE INSERT ON week1_progress WHEN NEW.item_kind = 'listening' AND NEW.state = 'done' BEGIN SELECT RAISE(ABORT, 'injected progress failure'); END")
        }
        XCTAssertThrowsError(try eng.week1.submitListeningAttempt(attemptId: start.attemptId, family: family, day: 1, answer: record.correctZh, catalog: eng.catalog, now: d0), "进度写入失败时必须让整个提交失败")
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE attempt_id = '\(start.attemptId)' AND submitted_at IS NULL"), 1, "作答必须回滚")
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM daily_statistics"), 0, "统计必须回滚")
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM knowledge_mastery"), 0, "掌握度必须回滚")
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM review_task"), 0, "复习任务必须回滚")
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM week1_progress WHERE item_kind = 'listening' AND state = 'done'"), 0, "进度必须回滚")
        try eng.userDB.queue.write { db in try db.execute(sql: "DROP TRIGGER block_progress") }
        let outcome = try eng.week1.submitListeningAttempt(attemptId: start.attemptId, family: family, day: 1, answer: record.correctZh, catalog: eng.catalog, now: d0)
        XCTAssertEqual(outcome.classification, .independent)
        XCTAssertEqual(eng.week1.listeningState(day: 1, family: family), "done")
        let again = try eng.week1.submitListeningAttempt(attemptId: start.attemptId, family: family, day: 1, answer: record.correctZh, catalog: eng.catalog, now: d0)
        XCTAssertTrue(again.alreadyExisted)
        XCTAssertEqual(scalar(eng, "SELECT attempts_count FROM daily_statistics WHERE local_day = '\(DayClock.dayKey(for: d0))'"), 1)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM review_task"), 1)
        // 异日序 / 异 family 拒绝
        let other = "w1.v0001.b"
        let start2 = try eng.week1.startListeningAttempt(family: other, day: 1, catalog: eng.catalog, now: d0)
        eng.week1.markListeningAudioPlayed(attemptId: start2.attemptId, now: d0)
        XCTAssertThrowsError(try eng.week1.submitListeningAttempt(attemptId: start2.attemptId, family: family, day: 1, answer: record.correctZh, catalog: eng.catalog, now: d0))
        XCTAssertThrowsError(try eng.week1.submitListeningAttempt(attemptId: start2.attemptId, family: other, day: 2, answer: record.correctZh, catalog: eng.catalog, now: d0))
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM vocabulary_attempt WHERE attempt_id = '\(start2.attemptId)' AND submitted_at IS NULL"), 1)
    }
    func testR1StructuredFactsConflictsAndOralFeedback() throws {
        let eng = try engine()
        let records = Dictionary(uniqueKeysWithValues: eng.week1.transferRecords(catalog: eng.catalog).map { ($0.family, $0) })
        let wrongCases: [(String, String, String)] = [
            ("w1.transfer.1", "I'll book room fifteen for the team.", "room"),
            ("w1.transfer.2", "I'll send the returns list by Friday, without damaged items or the optional photos.", "deadline"),
            ("w1.transfer.3", "The data check is still running. I'll send an update by twelve.", "deadline"),
            ("w1.transfer.4", "Since Tuesday, only new users have reported an error when uploading photos.", "since"),
            ("w1.transfer.5", "Use the backup printer and monitor the main one for ten minutes before switching back.", "duration"),
            ("w1.transfer.6", "Hi Jo, now that the demo is over, I've attached the latest price list. Please confirm you received it.", "recipient")
        ]
        for (family, input, field) in wrongCases {
            let detail = Week1Service.evaluateMessageDetailed(text: input, record: try XCTUnwrap(records[family]))
            XCTAssertEqual(detail.evaluation, .incorrect, "\(family): \(input)")
            XCTAssertTrue(detail.conflicts.contains(field), "\(family) conflicts=\(detail.conflicts) explanation=\(detail.explanation)")
            XCTAssertTrue(detail.explanation.contains(field), detail.explanation)
        }
        // 承诺汇报变成保证修好
        for text in [
            "The data check is still running. I'll make sure it is fixed by eleven.",
            "The data check is still running. I'll guarantee it's fixed by eleven.",
            "The data check is still running. I'll finish the check by eleven."
        ] {
            let detail = Week1Service.evaluateMessageDetailed(text: text, record: try XCTUnwrap(records["w1.transfer.3"]))
            XCTAssertEqual(detail.evaluation, .incorrect, text)
            XCTAssertTrue(detail.conflicts.contains("commitment"), "\(text) \(detail.conflicts)")
        }
        // 双重否定不误判
        XCTAssertEqual(Week1Service.evaluateMessage(text: "I won't forget to send the returns list by Thursday, without damaged items or optional photos.", record: try XCTUnwrap(records["w1.transfer.2"])), .accepted)
        XCTAssertEqual(Week1Service.evaluateMessage(text: "Not all users, only new users have had trouble uploading photos since Monday.", record: try XCTUnwrap(records["w1.transfer.4"])), .accepted)
        // 数字同义写法与 by/after
        XCTAssertEqual(Week1Service.evaluateMessage(text: "I'll book room one four for our team.", record: try XCTUnwrap(records["w1.transfer.1"])), .accepted)
        XCTAssertEqual(Week1Service.evaluateMessage(text: "The data check is still running. I'll send a progress update by 11.", record: try XCTUnwrap(records["w1.transfer.3"])), .accepted)
        XCTAssertEqual(Week1Service.evaluateMessage(text: "Use the backup printer and monitor the main one for 20 minutes before switching back.", record: try XCTUnwrap(records["w1.transfer.5"])), .accepted)
        let afterDetail = Week1Service.evaluateMessageDetailed(text: "I'll send the returns list after Thursday, without damaged items or the optional photos.", record: try XCTUnwrap(records["w1.transfer.2"]))
        XCTAssertEqual(afterDetail.evaluation, .incorrect)
        XCTAssertTrue(afterDetail.conflicts.contains("deadline"), "\(afterDetail.conflicts)")
        // 口头文字反馈：参考表达通过，改错事实不通过，缺事实待确认
        for record in records.values {
            for sample in record.oral {
                XCTAssertEqual(Week1Service.evaluateOral(text: sample, record: record), .accepted, "\(record.family): \(sample)")
            }
        }
        let oralWrongRoom = Week1Service.evaluateOralDetailed(text: "Room fifteen, not forty, right?", record: try XCTUnwrap(records["w1.transfer.1"]))
        XCTAssertEqual(oralWrongRoom.evaluation, .incorrect)
        XCTAssertTrue(oralWrongRoom.conflicts.contains("room"), "\(oralWrongRoom.conflicts)")
        let oralMissingRoom = Week1Service.evaluateOralDetailed(text: "Room fourteen, right?", record: try XCTUnwrap(records["w1.transfer.1"]))
        XCTAssertEqual(oralMissingRoom.evaluation, .pending)
        XCTAssertTrue(oralMissingRoom.missing.contains("distinguish_40"), "\(oralMissingRoom.missing)")
        let oralWrongDuration = Week1Service.evaluateOralDetailed(text: "Use the backup printer and monitor the main one for ten minutes before switching back.", record: try XCTUnwrap(records["w1.transfer.5"]))
        XCTAssertEqual(oralWrongDuration.evaluation, .incorrect)
        XCTAssertTrue(oralWrongDuration.conflicts.contains("duration"))
        let oralWrongRecipient = Week1Service.evaluateOralDetailed(text: "After the demo, I'll send Jo the latest price list as a file. Please confirm receipt.", record: try XCTUnwrap(records["w1.transfer.6"]))
        XCTAssertEqual(oralWrongRecipient.evaluation, .incorrect)
        XCTAssertTrue(oralWrongRecipient.conflicts.contains("recipient"))
        let oralFinished = Week1Service.evaluateOralDetailed(text: "The check is finished. I'll send an update by eleven.", record: try XCTUnwrap(records["w1.transfer.3"]))
        XCTAssertEqual(oralFinished.evaluation, .incorrect)
        XCTAssertTrue(oralFinished.conflicts.contains("status") || oralFinished.conflicts.contains("commitment"), "\(oralFinished.conflicts)")
    }

    func testR2EvidenceBindingAndHistoricalResultDisplay() throws {
        // 1) 绑定错误：attemptId 不匹配 / 录音版本为 0 / 人工修改 -> 口语均未评估
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        unlockDays(eng)
        let session = try eng.week1.startTransferSession(catalog: eng.catalog, now: d0)
        let record = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == session.families[0] })
        func submitEvidence(family: String, evidence: (String, String) -> Week1OralEvidence) throws -> Week1TransferResult {
            let rec = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == family })
            let start = try eng.week1.startTransfer(family: family, sessionId: session.sessionId, catalog: eng.catalog, now: d0)
            eng.week1.markTransferAudioPlayed(attemptId: start.attemptId, now: d0)
            return try eng.week1.submitTransfer(
                attemptId: start.attemptId, oralText: rec.oral[0], messageText: rec.message,
                recordingAvailable: true, oralEvidence: evidence(start.attemptId, rec.oral[0]), catalog: eng.catalog, now: d0
            )
        }
        let mismatch = try submitEvidence(family: session.families[0]) { _, oral in
            Week1OralEvidence(attemptId: "other-attempt", recordingVersion: 1, recognizedText: oral, source: .recognition)
        }
        XCTAssertEqual(mismatch.oralStatus, .notEvaluated)
        XCTAssertEqual(mismatch.classification, .notEvaluated)
        XCTAssertEqual(mismatch.messageStatus, .accepted)
        XCTAssertFalse(mismatch.reliableOralEvidence)
        let oldVersion = try submitEvidence(family: session.families[1]) { id, oral in
            Week1OralEvidence(attemptId: id, recordingVersion: 0, recognizedText: oral, source: .recognition)
        }
        XCTAssertEqual(oldVersion.oralStatus, .notEvaluated)
        let edited = try submitEvidence(family: session.families[2]) { id, oral in
            Week1OralEvidence(attemptId: id, recordingVersion: 1, recognizedText: oral, source: .recognition, manuallyEdited: true)
        }
        XCTAssertEqual(edited.oralStatus, .notEvaluated)
        // 2) 绑定正确的可靠证据才可评估口语
        let reliable = try submitEvidence(family: session.families[3]) { id, oral in
            Week1OralEvidence(attemptId: id, recordingVersion: 1, recognizedText: oral, source: .recognition, manuallyEdited: false)
        }
        XCTAssertEqual(reliable.oralStatus, .accepted)
        XCTAssertEqual(reliable.classification, .accepted)
        XCTAssertTrue(reliable.reliableOralEvidence)
        XCTAssertTrue(reliable.oralExplanation.contains("可靠识别"), reliable.oralExplanation)
        // 3) 只录音不打字：口语与整体均未评估
        let onlyRecord = try eng.week1.startTransfer(family: session.families[4], sessionId: session.sessionId, catalog: eng.catalog, now: d0)
        eng.week1.markTransferAudioPlayed(attemptId: onlyRecord.attemptId, now: d0)
        let recRecord = try XCTUnwrap(eng.week1.transferRecords(catalog: eng.catalog).first { $0.family == session.families[4] })
        let onlyRecResult = try eng.week1.submitTransfer(attemptId: onlyRecord.attemptId, oralText: "", messageText: recRecord.message, recordingAvailable: true, catalog: eng.catalog, now: d0)
        XCTAssertEqual(onlyRecResult.oralStatus, .notEvaluated)
        XCTAssertEqual(onlyRecResult.oralMatchStatus, .notEvaluated)
        XCTAssertEqual(onlyRecResult.messageStatus, .accepted)
        XCTAssertEqual(onlyRecResult.classification, .notEvaluated)
        // 4) 历史无证据记录的展示：保留原始作答但强制回显未评估
        try eng.userDB.queue.write { db in
            let legacyDetail = #"{"oralStatus":"accepted","oralMatchStatus":"accepted","messageStatus":"accepted","recordingAvailable":true,"statusNote":"旧记录"}"#
            try db.execute(sql: """
                INSERT INTO week1_transfer_attempt(attempt_id, family, from_day, occurrence, session_id, mode, is_unseen, audio_played, oral_text, message_text, hint_shown, oral_skipped, started_at, submitted_at, local_day, classification, detail_json)
                VALUES ('legacy-transfer-1', 'w1.transfer.1', 1, 99, '', 'formal', 1, 1, ?, ?, 0, 0, ?, ?, ?, 'accepted', ?)
                """, arguments: [record.oral[0], record.message, d0.timeIntervalSince1970, d0.timeIntervalSince1970, DayClock.dayKey(for: d0), legacyDetail])
        }
        let legacy = try XCTUnwrap(eng.week1.transferResult(attemptId: "legacy-transfer-1", catalog: eng.catalog))
        XCTAssertEqual(legacy.oralStatus, .notEvaluated)
        XCTAssertEqual(legacy.classification, .notEvaluated)
        XCTAssertEqual(legacy.oralText, record.oral[0])
        XCTAssertEqual(legacy.messageText, record.message)
        XCTAssertFalse(legacy.statusNote.isEmpty)
    }

    func testR3TextExposurePersistsAndBlocksIndependentEvidence() throws {
        let d0 = VocabTestSupport.date(0)
        // A. 返回重进：暴露后不提交，再继续播放提交也不能独立
        let engA = try engine()
        let familyA = "w1.v0001.a"
        let recordA = try XCTUnwrap(engA.week1.listeningRecord(family: familyA, catalog: engA.catalog))
        let startA = try engA.week1.startListeningAttempt(family: familyA, day: 1, catalog: engA.catalog, now: d0)
        _ = try engA.week1.recordListeningTextExposure(attemptId: startA.attemptId, family: familyA, catalog: engA.catalog, now: d0)
        XCTAssertTrue(engA.week1.isListeningTextExposed(attemptId: startA.attemptId, family: familyA))
        XCTAssertNil(engA.week1.listeningState(day: 1, family: familyA))
        let overview = engA.week1.overview(catalog: engA.catalog, now: d0)
        XCTAssertEqual(overview.days[0].listeningDone, 0)
        XCTAssertEqual(overview.days[0].listeningSkipped, 0)
        XCTAssertFalse(overview.days[0].fullyDone)
        XCTAssertEqual(engA.week1.breakpoint(day: 1, catalog: engA.catalog, now: d0)?.family, familyA)
        let resumedA = try engA.week1.startListeningAttempt(family: familyA, day: 1, catalog: engA.catalog, now: d0.addingTimeInterval(30))
        XCTAssertEqual(resumedA.attemptId, startA.attemptId)
        XCTAssertTrue(resumedA.textExposed)
        XCTAssertTrue(resumedA.helpUsed)
        XCTAssertTrue(resumedA.hintShown)
        engA.week1.markListeningAudioPlayed(attemptId: startA.attemptId, now: d0)
        let outA = try engA.week1.submitListeningAttempt(attemptId: startA.attemptId, family: familyA, day: 1, answer: recordA.correctZh, catalog: engA.catalog, now: d0)
        XCTAssertEqual(outA.classification, .assisted, "看过原文后不能产生独立听力证据")
        let masteryA = engA.learning.masteryRow(targetKind: "word_meaning", targetId: recordA.meaningId, ability: "listening")
        XCTAssertNotEqual(masteryA?.level, .initialIndependent)
        XCTAssertNotEqual(masteryA?.level, .independent)
        // B. 杀进程重启（新引擎实例）也保留暴露帮助
        let rootB = VocabTestSupport.tempRoot()
        roots.append(rootB)
        let engB = try EnglishOSEngine(root: rootB, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: VocabTestSupport.dictionaryPackURL, vocabularyCatalogURL: VocabTestSupport.catalogURL, builtinWeek1URL: VocabTestSupport.week1PackURL)
        let startB = try engB.week1.startListeningAttempt(family: familyA, day: 1, catalog: engB.catalog, now: d0)
        _ = try engB.week1.recordListeningTextExposure(attemptId: startB.attemptId, family: familyA, catalog: engB.catalog, now: d0)
        try engB.userDB.queue.writeWithoutTransaction { db in try db.checkpoint(.truncate) }
        engB.userDB.close()
        let engB2 = try EnglishOSEngine(root: rootB, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: VocabTestSupport.dictionaryPackURL, vocabularyCatalogURL: VocabTestSupport.catalogURL, builtinWeek1URL: VocabTestSupport.week1PackURL)
        let resumedB = try engB2.week1.startListeningAttempt(family: familyA, day: 1, catalog: engB2.catalog, now: d0.addingTimeInterval(60))
        XCTAssertEqual(resumedB.attemptId, startB.attemptId)
        XCTAssertTrue(resumedB.textExposed)
        XCTAssertTrue(resumedB.helpUsed)
        engB2.week1.markListeningAudioPlayed(attemptId: startB.attemptId, now: d0)
        let outB = try engB2.week1.submitListeningAttempt(attemptId: startB.attemptId, family: familyA, day: 1, answer: recordA.correctZh, catalog: engB2.catalog, now: d0)
        XCTAssertEqual(outB.classification, .assisted)
        engB2.userDB.close()
        // C. 暴露写入失败时不改作答状态；不影响新未见题
        let engC = try engine()
        let startC = try engC.week1.startListeningAttempt(family: familyA, day: 1, catalog: engC.catalog, now: d0)
        try engC.userDB.queue.write { db in
            try db.execute(sql: "CREATE TRIGGER block_exposure BEFORE INSERT ON week1_progress WHEN NEW.item_kind = 'listening_exposure' BEGIN SELECT RAISE(ABORT, 'injected exposure failure'); END")
        }
        XCTAssertThrowsError(try engC.week1.recordListeningTextExposure(attemptId: startC.attemptId, family: familyA, catalog: engC.catalog, now: d0))
        XCTAssertFalse(engC.week1.isListeningTextExposed(attemptId: startC.attemptId, family: familyA))
        XCTAssertEqual(scalar(engC, "SELECT help_used FROM vocabulary_attempt WHERE attempt_id = '\(startC.attemptId)'"), 0)
        XCTAssertEqual(scalar(engC, "SELECT hint_shown FROM vocabulary_attempt WHERE attempt_id = '\(startC.attemptId)'"), 0)
        XCTAssertEqual(scalar(engC, "SELECT COUNT(*) FROM week1_progress WHERE item_kind = 'listening_exposure'"), 0)
        try engC.userDB.queue.write { db in try db.execute(sql: "DROP TRIGGER block_exposure") }
        _ = try engC.week1.recordListeningTextExposure(attemptId: startC.attemptId, family: familyA, catalog: engC.catalog, now: d0)
        let familyB = "w1.v0001.b"
        let recordB = try XCTUnwrap(engC.week1.listeningRecord(family: familyB, catalog: engC.catalog))
        let startUnseen = try engC.week1.startListeningAttempt(family: familyB, day: 1, catalog: engC.catalog, now: d0)
        XCTAssertFalse(startUnseen.textExposed)
        XCTAssertFalse(startUnseen.helpUsed)
        engC.week1.markListeningAudioPlayed(attemptId: startUnseen.attemptId, now: d0)
        let unseenOut = try engC.week1.submitListeningAttempt(attemptId: startUnseen.attemptId, family: familyB, day: 1, answer: recordB.correctZh, catalog: engC.catalog, now: d0)
        XCTAssertEqual(unseenOut.classification, .independent)
        engC.week1.markListeningAudioPlayed(attemptId: startC.attemptId, now: d0)
        let exposedOut = try engC.week1.submitListeningAttempt(attemptId: startC.attemptId, family: familyA, day: 1, answer: recordA.correctZh, catalog: engC.catalog, now: d0)
        XCTAssertEqual(exposedOut.classification, .assisted)
    }

    func testR4SkipStaysDistinctFromFullyDone() throws {
        let eng = try engine()
        let d0 = VocabTestSupport.date(0)
        let record = try XCTUnwrap(eng.week1.listeningRecord(family: "w1.v0001.a", catalog: eng.catalog))
        let start = try eng.week1.startListeningAttempt(family: "w1.v0001.a", day: 1, catalog: eng.catalog, now: d0)
        eng.week1.markListeningAudioPlayed(attemptId: start.attemptId, now: d0)
        _ = try eng.week1.submitListeningAttempt(attemptId: start.attemptId, family: "w1.v0001.a", day: 1, answer: record.correctZh, catalog: eng.catalog, now: d0)
        let rest = eng.week1.listeningItems(forDay: 1, catalog: eng.catalog).map { $0.family }.filter { $0 != "w1.v0001.a" }
        for family in rest { eng.week1.skipListening(day: 1, family: family, now: d0) }
        let day = try XCTUnwrap(eng.week1.overview(catalog: eng.catalog, now: d0).days.first)
        XCTAssertTrue(day.completed)
        XCTAssertFalse(day.fullyDone)
        XCTAssertEqual(day.listeningDone, 1)
        XCTAssertEqual(day.listeningSkipped, 19)
        XCTAssertEqual(scalar(eng, "SELECT COUNT(*) FROM week1_progress WHERE day = 1 AND item_kind = 'listening' AND item_id = 'w1.v0001.a' AND state = 'done'"), 1)
        // 错误日序在开始时也拒绝
        XCTAssertThrowsError(try eng.week1.startListeningAttempt(family: "w1.v0002.a", day: 2, catalog: eng.catalog, now: d0))
    }

    // MARK: Second group — dictionary sync and offline audio coverage

    private func writeLegacyDictionaryPack(dir: URL) throws -> URL {
        let content = PackContent(
            catalogVersion: "1.0", courses: [], lessons: [], knowledgePoints: [],
            words: [WordRecord(id: "w.v0004", lemma: "hear", pos: "", ipaUs: "", audioId: nil, reviewStatus: "待完善")],
            wordMeanings: [WordMeaningRecord(id: "m.v0004.1", wordId: "w.v0004", pos: "", cn: "听见", enGloss: "", reviewStatus: "待完善")],
            wordForms: [], wordPhonetics: [], wordKeywords: [WordKeywordRecord(keyword: "听见", meaningId: "m.v0004.1", weight: 10)],
            phrases: [], sentences: [], wordExamples: [], questions: [], media: [], sources: [], answerVariants: []
        )
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let data = JSONCoding.encode(content)
        try data.write(to: dir.appendingPathComponent("content.json"))
        let file = ManifestFile(path: "content.json", sha256: Hashing.sha256Hex(data), bytes: data.count, kind: "content")
        let manifest = PackManifest(packId: "VOCAB-CORE", packVersion: "1.2.0", formatVersion: 2, minClientVersion: "1.0.0", title: "旧词典", summary: "旧", license: "test", attribution: "test", releasedAt: "2026-12-21", contentVersionId: "cv.legacy", files: [file], resourceType: "dictionary")
        try JSONCoding.encode(manifest).write(to: dir.appendingPathComponent("pack.json"))
        return dir
    }

    func testDictionarySyncSeventeenNewWordsAndLegacyIsolation() throws {
        let eng = try engine()
        let active = eng.packs.activationRows(status: "active")
        XCTAssertTrue(active.contains { $0.packId == "VOCAB-CORE" && $0.packVersion == "1.2.3" })
        XCTAssertTrue(active.contains { $0.packId == "WEEK1" && $0.packVersion == "1.2.1" })
        // 先验 hear
        let hearLookup = eng.lookup("hear")
        let hear = try XCTUnwrap(hearLookup.entries.first { $0.id == "w.v0004" })
        XCTAssertEqual(hear.pos, "v.")
        XCTAssertEqual(hear.ipaUs, "/hɪr/")
        XCTAssertEqual(hear.reviewStatus, "待完善")
        let hearMeaning = try XCTUnwrap(hear.meanings.first { $0.id == "m.v0004.1" })
        XCTAssertEqual(hearMeaning.cn, "听见")
        XCTAssertEqual(hearMeaning.enGloss, "to notice a sound with your ears")
        XCTAssertEqual(hearMeaning.pos, "v.")
        XCTAssertEqual(hearMeaning.reviewStatus, "待完善")
        XCTAssertEqual(Set(hear.forms.map { $0.form }), ["hears", "heard", "hearing"])
        XCTAssertTrue(hear.phrases.contains { $0.text == "hear you clearly" && $0.cn == "清楚听到你说话" })
        XCTAssertTrue(hear.examples.contains { $0.en == "I can't hear you clearly." && $0.zh == "我听不清你说话。" }, "\(hear.examples)")
        XCTAssertNotNil(hear.audioId.flatMap { eng.catalog.mediaFileURL(id: $0) })
        XCTAssertTrue(hear.sourcePackIds.contains("VOCAB-CORE"))
        // 17 项读回检查
        let newCards = eng.catalog.week1Cards().filter { eng.vocabulary.catalog.candidate(byCandidateId: $0.candidateId)?.isLegacy == false }
        XCTAssertEqual(newCards.count, 17)
        let posMap: [String: String] = ["动词": "v.", "名词": "n.", "形容词": "adj.", "副词": "adv.", "情态动词": "modal", "介词": "prep.", "感叹词": "interj.", "疑问副词": "adv.", "不可数名词": "n."]
        for card in newCards {
            let entry = try XCTUnwrap(eng.catalog.wordEntry(id: card.wordId), card.candidateId)
            let meaning = try XCTUnwrap(entry.meanings.first { $0.id == card.meaningId }, card.candidateId)
            XCTAssertEqual(entry.pos, posMap[card.pos] ?? card.pos, card.candidateId)
            XCTAssertEqual(entry.ipaUs, card.ipaUs, card.candidateId)
            XCTAssertEqual(meaning.pos, entry.pos, card.candidateId)
            XCTAssertEqual(meaning.enGloss, card.enGloss, card.candidateId)
            XCTAssertEqual(entry.reviewStatus, "待完善", card.candidateId)
            XCTAssertEqual(meaning.reviewStatus, "待完善", card.candidateId)
            XCTAssertEqual(Set(entry.forms.map { "\($0.formType):\($0.form)" }), Set(card.forms.map { "\($0.kind):\($0.form)" }), card.candidateId)
            XCTAssertTrue(entry.phrases.contains { $0.text == card.phrase && $0.cn == card.phraseZh }, card.candidateId)
            XCTAssertTrue(entry.examples.contains { $0.en == card.example && $0.zh == card.translation }, card.candidateId)
            XCTAssertTrue(entry.keywords.contains(entry.meanings.first?.cn ?? ""), card.candidateId)
            XCTAssertTrue(entry.sourcePackIds.contains("VOCAB-CORE"), card.candidateId)
            XCTAssertTrue(eng.week1.cardMedia(card: card, catalog: eng.catalog).wordAudioAvailable, card.candidateId)
        }
        // 词典包结构与防泄露
        let dictDir = try XCTUnwrap(eng.catalog.packs.first { $0.activation.packId == "VOCAB-CORE" }?.database.mediaRoot)
        let content = try JSONDecoder().decode(PackContent.self, from: Data(contentsOf: dictDir.appendingPathComponent("content.json")))
        XCTAssertEqual(content.courses.count, 0)
        XCTAssertEqual(content.questions.count, 0)
        XCTAssertEqual(content.wordForms.count, 351)
        XCTAssertEqual(content.phrases.count, 171)
        XCTAssertEqual(content.sentences.count, 171)
        XCTAssertEqual(content.wordExamples.count, 171)
        XCTAssertTrue(content.sources.contains { $0.id == "src.vocab.week1.v122" })
        let listeningScripts = Set(eng.catalog.week1Listening().map { $0.script })
        let transferTexts = Set(eng.catalog.week1Transfers().flatMap { [$0.script, $0.message, $0.reject] })
        for sentence in content.sentences {
            // v1.2.3 词典同步后同时包含 teaching 与 example；仍不得包含首周听辨或复测脚本。
            XCTAssertTrue(["teaching", "example"].contains(sentence.role), "\(sentence.id) \(sentence.role)")
            XCTAssertFalse(listeningScripts.contains(sentence.text), sentence.id)
            XCTAssertFalse(transferTexts.contains(sentence.text), sentence.id)
        }
        for media in content.media {
            XCTAssertFalse(media.kind == "listening" || media.kind == "transfer" || media.kind == "dialogue")
        }
        XCTAssertFalse(eng.lookup("I can hear Sam but not Jo").sentenceMatches.contains { listeningScripts.contains($0.en) })
        // update / work 次义项独立
        let update = try XCTUnwrap(eng.lookup("update").entries.first { $0.id == "update" })
        XCTAssertEqual(Set(update.meanings.map { $0.id }), ["m.update.1", "m.update.2"])
        XCTAssertEqual(update.meanings.count, 2)
        XCTAssertEqual(update.meanings.first { $0.id == "m.update.1" }?.pos, "名词")
        XCTAssertEqual(update.meanings.first { $0.id == "m.update.2" }?.pos, "v.")
        XCTAssertNotEqual(update.meanings.first { $0.id == "m.update.1" }?.cn, update.meanings.first { $0.id == "m.update.2" }?.cn)
        let work = try XCTUnwrap(eng.lookup("work").entries.first { $0.id == "work" })
        XCTAssertEqual(Set(work.meanings.map { $0.id }), ["m.work.1", "m.work.2"])
        XCTAssertEqual(work.meanings.count, 2)
        XCTAssertEqual(work.meanings.first { $0.id == "m.work.1" }?.pos, "动词")
        XCTAssertEqual(work.meanings.first { $0.id == "m.work.2" }?.pos, "n.")
        XCTAssertNotEqual(work.meanings.first { $0.id == "m.work.1" }?.cn, work.meanings.first { $0.id == "m.work.2" }?.cn)
    }

    func testDictionaryUpgradeAndRollbackPreserveUserData() throws {
        let root = VocabTestSupport.tempRoot()
        roots.append(root)
        let oldDir = try writeLegacyDictionaryPack(dir: VocabTestSupport.tempRoot().appendingPathComponent("legacy-dict"))
        let eng = try EnglishOSEngine(root: root, builtinPackURL: VocabTestSupport.starterPackURL, builtinDictionaryURL: oldDir, vocabularyCatalogURL: VocabTestSupport.catalogURL, builtinWeek1URL: VocabTestSupport.week1PackURL)
        XCTAssertEqual(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-CORE" }?.packVersion, "1.2.0")
        let due = "2026-12-25"
        try eng.userDB.queue.write { db in
            try db.execute(sql: "INSERT INTO favorite(kind, ref_id, title, subtitle, created_at) VALUES ('word_meaning', 'm.v0004.1', 'hear 听见', '听见', 100)")
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES ('word_meaning', 'm.v0004.1', '首周笔记', 100, 100)")
            try db.execute(sql: "INSERT INTO review_task(target_kind, target_id, ability, difficulty, due_day, interval_days, state, origin, reason, created_at, updated_at) VALUES ('word_meaning', 'm.v0004.1', 'listening', 'basic', ?, 3, 'active', 'auto', '听辨复查', 100, 100)", arguments: [due])
        }
        func verifyUserData() throws {
            let fav = try eng.userDB.queue.read { db in try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM favorite WHERE ref_id = 'm.v0004.1'") ?? 0 }
            let note = try eng.userDB.queue.read { db in try String.fetchOne(db, sql: "SELECT body FROM note WHERE ref_id = 'm.v0004.1'") }
            let dueDay = try eng.userDB.queue.read { db in try String.fetchOne(db, sql: "SELECT due_day FROM review_task WHERE target_id = 'm.v0004.1'") }
            XCTAssertEqual(fav, 1)
            XCTAssertEqual(note, "首周笔记")
            XCTAssertEqual(dueDay, due)
        }
        _ = try eng.packs.installPack(from: VocabTestSupport.dictionaryPackURL)
        XCTAssertEqual(eng.packs.activationRows(status: "active").first { $0.packId == "VOCAB-CORE" }?.packVersion, "1.2.3")
        let upgraded = try XCTUnwrap(eng.catalog.wordEntry(id: "w.v0004"))
        XCTAssertEqual(upgraded.forms.count, 4)
        XCTAssertEqual(upgraded.reviewStatus, "待完善")
        XCTAssertTrue(upgraded.examples.contains { $0.en == "I can't hear you clearly." })
        try verifyUserData()
        let rollback = try XCTUnwrap(eng.packs.rollbackLast(packId: "VOCAB-CORE"))
        XCTAssertEqual(rollback.packVersion, "1.2.0")
        try verifyUserData()
        XCTAssertNil(eng.catalog.wordEntry(id: "w.v0004")?.examples.first)
    }

    func testWeek1AudioCoverageBuiltinOnly() throws {
        let eng = try engine()
        let coverage = eng.week1.audioCoverage(catalog: eng.catalog)
        XCTAssertEqual(coverage.wordAvailable, 35)
        XCTAssertEqual(coverage.totalWords, 60)
        XCTAssertEqual(coverage.exampleAvailable, 60)
        XCTAssertEqual(coverage.totalExamples, 60)
        XCTAssertEqual(coverage.missingWordCount, 25)
        XCTAssertEqual(coverage.missingGroups.map { $0.pack }, ["B02", "B03", "B04", "B07", "B08", "B15"])
        XCTAssertEqual(Dictionary(uniqueKeysWithValues: coverage.missingGroups.map { ($0.pack, $0.words.count) }), ["B02": 5, "B03": 1, "B04": 2, "B07": 7, "B08": 7, "B15": 3])
        let missingWords = coverage.missingGroups.flatMap { $0.words }
        XCTAssertEqual(missingWords.count, 25)
        XCTAssertEqual(Set(missingWords).count, 25)
        XCTAssertTrue(coverage.missingGroups.first { $0.pack == "B02" }?.words.contains("repeat") == true)
        let repeatCard = try XCTUnwrap(eng.catalog.week1Cards().first { $0.lemma == "repeat" })
        let media = eng.week1.cardMedia(card: repeatCard, catalog: eng.catalog)
        XCTAssertFalse(media.wordAudioAvailable, "词头发音缺失")
        XCTAssertTrue(media.exampleAudioAvailable, "例句音频存在但不得抵扣词头覆盖")
        XCTAssertEqual(media.wordSourcePack, "B02")
        let offline = eng.offlineReadiness(now: VocabTestSupport.date(0))
        let audioItem = try XCTUnwrap(offline.items.first { $0.id == "week1_audio" })
        XCTAssertEqual(audioItem.status, .optional)
        XCTAssertTrue(audioItem.detail.contains("35/60"), audioItem.detail)
        XCTAssertTrue(audioItem.detail.contains("60/60"), audioItem.detail)
        XCTAssertFalse(offline.bannerIsWarning, "\(offline.items)")
    }

    func testWeek1AudioCoverageWithNinePacks() throws {
        guard let folder = ProcessInfo.processInfo.environment["ENGLISHOS_PACK_DIR"], !folder.isEmpty else {
            throw XCTSkip("设置 ENGLISHOS_PACK_DIR 指向九个 1.1.0 样包目录后运行补装与 60/60 覆盖验证")
        }
        let eng = try engine()
        let dir = URL(fileURLWithPath: folder, isDirectory: true)
        for id in ["B01", "B02", "B03", "B04", "B05", "B06", "B07", "B08", "B15"] {
            _ = try eng.packs.installPack(from: dir.appendingPathComponent("\(id)-1.1.0.eospack"))
        }
        let coverage = eng.week1.audioCoverage(catalog: eng.catalog)
        XCTAssertTrue(coverage.isComplete)
        XCTAssertEqual(coverage.wordAvailable, 60)
        XCTAssertEqual(coverage.exampleAvailable, 60)
        XCTAssertTrue(coverage.missingGroups.isEmpty)
        for card in eng.catalog.week1Cards() {
            let media = eng.week1.cardMedia(card: card, catalog: eng.catalog)
            XCTAssertTrue(media.wordAudioAvailable, "\(card.candidateId) \(card.lemma)")
            XCTAssertTrue(media.exampleAudioAvailable, card.candidateId)
            if let wordId = media.wordAudioId { XCTAssertNotNil(eng.catalog.mediaFileURL(id: wordId)) }
            if let exampleId = media.exampleAudioId { XCTAssertNotNil(eng.catalog.mediaFileURL(id: exampleId)) }
        }
        let offline = eng.offlineReadiness(now: VocabTestSupport.date(0))
        XCTAssertEqual(offline.items.first { $0.id == "week1_audio" }?.status, .ready)
        XCTAssertFalse(offline.bannerIsWarning, "\(offline.items)")
        let diagnosis = eng.vocabulary.diagnosisSession(catalog: eng.catalog, now: VocabTestSupport.date(0))
        XCTAssertEqual(diagnosis.items.count, 12)
        for item in diagnosis.items {
            let audioId = try XCTUnwrap(item.audioId)
            XCTAssertNotNil(eng.catalog.mediaFileURL(id: audioId), item.candidateId)
        }
        // 补装失败保留旧包
        let before = eng.packs.activationRows(status: "active").map { "\($0.packId)@\($0.packVersion)" }.sorted()
        let corrupt = VocabTestSupport.tempRoot()
        try FileManager.default.createDirectory(at: corrupt, withIntermediateDirectories: true)
        try Data("not a pack".utf8).write(to: corrupt.appendingPathComponent("pack.json"))
        XCTAssertThrowsError(try eng.packs.installPack(from: corrupt))
        let after = eng.packs.activationRows(status: "active").map { "\($0.packId)@\($0.packVersion)" }.sorted()
        XCTAssertEqual(before, after)
        XCTAssertEqual(eng.week1.audioCoverage(catalog: eng.catalog).wordAvailable, 60)
    }

}
