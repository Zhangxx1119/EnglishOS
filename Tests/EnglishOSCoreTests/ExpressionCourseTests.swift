import Foundation
import XCTest
@testable import EnglishOSCore

final class ExpressionCourseTests: XCTestCase {
    let lessons = ExpressionLesson.firstStage

    func testWholeCourse() throws {
        var journal = ExpressionJournal()
        XCTAssertEqual(lessons.count, 17)
        XCTAssertEqual(Set(lessons.map(\.id)).count, lessons.count)
        XCTAssertEqual(lessons.flatMap(\.tasks).count, 54)
        for lesson in lessons {
            XCTAssertEqual(journal.next?.id, lesson.id)
            var p = ExpressionProgress()
            p.advance(lesson)
            for (index, task) in lesson.tasks.enumerated() {
                XCTAssertEqual(p.task, index)
                XCTAssertFalse(task.answers.isEmpty)
                XCTAssertFalse(task.matches(""))
                XCTAssertFalse(task.matches("unrelated"))
                for answer in task.answers { XCTAssertTrue(task.matches("  " + answer.uppercased() + "。 ")) }
                p.draft = task.answers[0]
                p.submit(lesson)
                p.advance(lesson)
            }
            XCTAssertEqual(p.step, .write)
            p.draft = "中文"
            p.advance(lesson)
            XCTAssertEqual(p.step, .write)
            p.draft = "I am here."
            p.advance(lesson)
            XCTAssertNil(p.completed)
            XCTAssertEqual(p.step, .compare)
            p.advance(lesson)
            XCTAssertEqual(p.writing, "I am here.")
            XCTAssertEqual(p.step, .summary)
            let date = p.completed
            p.advance(lesson)
            XCTAssertEqual(p.completed, date)
            XCTAssertNotNil(date)
            XCTAssertTrue(p.missed.isEmpty)
            journal.records[lesson.id] = p
            journal.lastID = lesson.id
        }
        XCTAssertNil(journal.next)
    }

    func testMistakeSwapAndResume() throws {
        let lesson = lessons[0]
        var p = ExpressionProgress()
        p.advance(lesson)
        p.changeQuestion(lesson)
        p.draft = "I tired"
        p.submit(lesson)
        p.submit(lesson)
        p.advance(lesson)
        XCTAssertEqual(p.missed, [1])
        XCTAssertEqual(p.solved, [])
        p = try JSONDecoder().decode(ExpressionProgress.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(p.draft, "I tired")
        XCTAssertTrue(p.submitted)
        p.retry()
        for answer in ["I’m tired!", "I'm happy.", "am"] {
            p.draft = answer; p.submit(lesson); p.advance(lesson)
        }
        XCTAssertEqual(p.step, .write)
        p.draft = "I am busy."
        let now = Date()
        p.advance(lesson); p.advance(lesson, now: now)
        XCTAssertEqual(p.due, Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now)))
        p.begin(lesson, review: true)
        XCTAssertEqual(p.task, 1)
        p.draft = "I tired"; p.submit(lesson); p.retry()
        p.draft = "I am tired"; p.submit(lesson); p.advance(lesson)
        XCTAssertEqual(p.missed, [1])
        XCTAssertEqual(p.reviewCount, 0)
        let due = try XCTUnwrap(p.due)
        p.begin(lesson, review: true)
        p.draft = "I am tired"; p.submit(lesson); p.advance(lesson, now: due.addingTimeInterval(-1))
        XCTAssertEqual(p.missed, [1])
        XCTAssertEqual(p.due, due)
        XCTAssertEqual(p.reviewCount, 0)
        p.begin(lesson, review: true)
        p.draft = "I am tired"; p.submit(lesson); p.advance(lesson, now: due)
        XCTAssertTrue(p.missed.isEmpty)
        XCTAssertEqual(p.reviewCount, 1)
        XCTAssertEqual(p.writing, "I am busy.")
        XCTAssertEqual(p.completed, now)
    }

    func testDeferredDrafts() throws {
        let lesson = lessons[0]
        var p = ExpressionProgress()
        p.advance(lesson)
        p.draft = "a"
        p.changeQuestion(lesson)
        p.draft = "I am ti"
        p.changeQuestion(lesson)
        p = try JSONDecoder().decode(ExpressionProgress.self, from: JSONEncoder().encode(p))
        XCTAssertTrue(p.draft.isEmpty)
        p.draft = "I'm happy"
        p.submit(lesson); p.advance(lesson)
        XCTAssertEqual(p.draft, "a")
        p.draft = "am"
        p.submit(lesson); p.advance(lesson)
        XCTAssertEqual(p.draft, "I am ti")
        XCTAssertFalse(p.submitted)
        XCTAssertEqual(p.solved, [0, 2])
        XCTAssertEqual(p.deferredDrafts, [:])
    }

    func testJournalValidation() throws {
        var journal = ExpressionJournal()
        journal.lastID = "ready"
        journal.records["ready"] = ExpressionProgress()
        journal.records["ready"]?.draft = "I am"
        let copy = try JSONDecoder().decode(ExpressionJournal.self, from: JSONEncoder().encode(journal))
        XCTAssertTrue(copy.valid())
        XCTAssertEqual(copy.next?.id, "ready")
        XCTAssertEqual(copy.records["ready"]?.draft, "I am")
        journal.records["ready"]?.task = 999
        XCTAssertFalse(journal.valid())
    }

    func testRouteCoverage() throws {
        struct Catalog: Decodable {
            struct Gate: Decodable {
                struct Section: Decodable { let id: String; let isRequired: Bool }
                let id: String; let sections: [Section]
            }
            let gates: [Gate]
        }
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("App/Resources/stage_learning_content.json")
        let catalog = try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: url))
        let required = Dictionary(uniqueKeysWithValues: catalog.gates.map { ($0.id, $0.sections.filter(\.isRequired).map(\.id)) })
        let routes = ExpressionStage.routes(requiredIDs: required)
        XCTAssertEqual(routes.count, 14)
        XCTAssertTrue(routes.allSatisfy { !$0.isEmpty })
        let ids = routes.flatMap { $0 }
        XCTAssertEqual(ids.first, "foundation.G07.sv")
        XCTAssertEqual(ids.last, "foundation.G32.cross-team")
        XCTAssertEqual(Set(ids).count, ids.count)
        let expected = required.filter { $0.key == "G07" || $0.key >= "G09" }.values.flatMap { $0 }
        XCTAssertEqual(Set(ids), Set(expected))
    }
}

#if EXPRESSION_STANDALONE
@main enum ExpressionTestRunner {
    static func main() {
        XCTMain([testCase([
            ("whole course", ExpressionCourseTests.testWholeCourse),
            ("mistake, swap, resume", ExpressionCourseTests.testMistakeSwapAndResume),
            ("deferred drafts", ExpressionCourseTests.testDeferredDrafts),
            ("journal", ExpressionCourseTests.testJournalValidation),
            ("route coverage", ExpressionCourseTests.testRouteCoverage)
        ])])
    }
}
#endif
