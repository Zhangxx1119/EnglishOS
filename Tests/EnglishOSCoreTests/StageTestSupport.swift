import XCTest
import GRDB
@testable import EnglishOSCore

struct StageFixture {
    let engine: EnglishOSEngine
    let catalog: StageCatalog
    let progress: StageProgressService
    let checks: StageCheckSessionService
    let adapter: StagePlanAdapter

    var userDB: UserDatabase { engine.userDB }
}

class StageTestCase: XCTestCase {
    var tempRoots: [URL] = []

    override func tearDown() {
        for root in tempRoots { try? FileManager.default.removeItem(at: root) }
        tempRoots.removeAll()
        super.tearDown()
    }

    var repoRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    }

    var starterPackURL: URL { repoRoot.appendingPathComponent("App/Resources/StarterPack.eospack") }
    var corePackURL: URL { repoRoot.appendingPathComponent("App/Resources/VocabularyCore.eospack") }
    var plusPackURL: URL { repoRoot.appendingPathComponent("App/Resources/VocabularyPlus.eospack") }
    var vocabCatalogURL: URL { repoRoot.appendingPathComponent("App/Resources/vocabulary_catalog.json") }

    func makeTempRoot() -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("eos-stage-test-\(UUID().uuidString)")
        tempRoots.append(root)
        return root
    }

    func makeEngine(installCoreAndPlus: Bool = false) throws -> EnglishOSEngine {
        let root = makeTempRoot()
        let engine = try EnglishOSEngine(
            root: root,
            builtinPackURL: starterPackURL,
            vocabularyCatalogURL: vocabCatalogURL,
            builtinPlusURL: installCoreAndPlus ? plusPackURL : nil
        )
        if installCoreAndPlus {
            _ = try engine.packs.installPack(from: corePackURL)
        }
        return engine
    }

    func makeCatalog(
        approvedCheckItems: Bool = false,
        approveAllItems: Bool = false,
        mutate: ((inout StageCatalogDocument) -> Void)? = nil
    ) throws -> StageCatalog {
        var doc = try StageCatalog.loadBundled().document
        if approvedCheckItems || approveAllItems {
            for gi in doc.gates.indices {
                for ci in doc.gates[gi].checkItems.indices {
                    if doc.gates[gi].checkItems[ci].type != "freeSentence",
                       doc.gates[gi].checkItems[ci].gradingMode == "objective" {
                        doc.gates[gi].checkItems[ci].reviewStatus = "approved"
                        doc.gates[gi].checkItems[ci].formalEvidence = true
                    }
                }
            }
        }
        if approveAllItems {
            for gi in doc.gates.indices {
                for si in doc.gates[gi].sections.indices {
                    for ii in doc.gates[gi].sections[si].practice.indices {
                        let it = doc.gates[gi].sections[si].practice[ii]
                        if it.gradingMode == "objective" && it.type != "freeSentence" {
                            doc.gates[gi].sections[si].practice[ii].reviewStatus = "approved"
                            doc.gates[gi].sections[si].practice[ii].formalEvidence = true
                        }
                    }
                    for ii in doc.gates[gi].sections[si].transfer.indices {
                        let it = doc.gates[gi].sections[si].transfer[ii]
                        if it.gradingMode == "objective" && it.type != "freeSentence" {
                            doc.gates[gi].sections[si].transfer[ii].reviewStatus = "approved"
                            doc.gates[gi].sections[si].transfer[ii].formalEvidence = true
                        }
                    }
                }
            }
        }
        mutate?(&doc)
        return StageCatalog(document: doc)
    }

    func makeFixture(
        approvedCheckItems: Bool = false,
        approveAllItems: Bool = false,
        installCoreAndPlus: Bool = false,
        engine existingEngine: EnglishOSEngine? = nil,
        mutate: ((inout StageCatalogDocument) -> Void)? = nil
    ) throws -> StageFixture {
        let engine = try existingEngine ?? makeEngine(installCoreAndPlus: installCoreAndPlus)
        let catalog = try makeCatalog(approvedCheckItems: approvedCheckItems, approveAllItems: approveAllItems, mutate: mutate)
        return makeFixture(engine: engine, catalog: catalog)
    }

    func makeFixture(engine: EnglishOSEngine, catalog: StageCatalog) -> StageFixture {
        let progress = StageProgressService(
            userDB: engine.userDB, catalog: catalog, notes: engine.notes,
            vocabularyCatalog: engine.vocabulary.catalog
        )
        let checks = StageCheckSessionService(userDB: engine.userDB, catalog: catalog, progress: progress)
        let adapter = StagePlanAdapter(userDB: engine.userDB, catalog: catalog, progress: progress)
        return StageFixture(engine: engine, catalog: catalog, progress: progress, checks: checks, adapter: adapter)
    }

    func correctAnswer(for item: StageItem, textAssisted: Bool = false) -> StageAnswer {
        switch item.type {
        case "singleChoice", "trueFalse", "audioChoice":
            return StageAnswer(selectedOptionIds: Array(item.correctOptionIds.prefix(1)), textAssistedAudio: textAssisted)
        case "multiChoice":
            return StageAnswer(selectedOptionIds: item.correctOptionIds, textAssistedAudio: textAssisted)
        default:
            let text = item.acceptedAnswers.first ?? item.sampleAnswer
            return StageAnswer(text: text, textAssistedAudio: textAssisted)
        }
    }

    func wrongAnswer(for item: StageItem) -> StageAnswer {
        switch item.type {
        case "singleChoice", "trueFalse", "audioChoice":
            let wrong = item.options.first(where: { !item.correctOptionIds.contains($0.id) })?.id ?? "__wrong_option__"
            return StageAnswer(selectedOptionIds: [wrong])
        case "multiChoice":
            return StageAnswer(selectedOptionIds: ["__wrong_option__"])
        default:
            return StageAnswer(text: "zzz completely wrong answer 987654")
        }
    }

    func practiceAnswer(for item: StageItem) -> StageAnswer {
        if item.type == "freeSentence" || item.gradingMode == "selfCheck" {
            return StageAnswer(text: "Yesterday we checked the build and fixed the issue.", selfAssess: true, selfAssessPassed: true)
        }
        let undeliveredAudio = item.requiresListeningEvidence && !item.isAudioDelivered
        return correctAnswer(for: item, textAssisted: undeliveredAudio)
    }

    func learnSection(_ section: StageSection, in f: StageFixture, now: Date = Date()) throws {
        _ = try f.progress.completeTeaching(sectionID: section.id, elapsedSeconds: 25, now: now)
        for item in section.practice {
            let started = try f.progress.startOrResumeAttempt(
                item: item, context: .practice, contextRef: section.id,
                resumeExisting: false, now: now
            )
            _ = try f.progress.submit(
                attemptID: started.attemptID, item: item, answer: practiceAnswer(for: item),
                elapsedSeconds: 15, now: now
            )
        }
        let transferItems = section.transfer.isEmpty ? Array(section.practice.prefix(1)) : Array(section.transfer.prefix(1))
        for item in transferItems {
            let started = try f.progress.startOrResumeAttempt(
                item: item, context: .practice, contextRef: section.id,
                resumeExisting: false, now: now
            )
            _ = try f.progress.submit(
                attemptID: started.attemptID, item: item, answer: practiceAnswer(for: item),
                elapsedSeconds: 20, now: now
            )
        }
    }

    func countRows(_ table: String, where clause: String = "", in engine: EnglishOSEngine) -> Int {
        let sql = clause.isEmpty ? "SELECT COUNT(*) FROM \(table)" : "SELECT COUNT(*) FROM \(table) WHERE \(clause)"
        return (try? engine.userDB.queue.read { db in try Int.fetchOne(db, sql: sql) ?? 0 }) ?? -1
    }

    func answerCheckSlot(
        _ f: StageFixture, sessionID: String, slot: Int, correct: Bool = true,
        useWrongAnswer: Bool = false, now: Date = Date()
    ) throws -> StageSubmitResult {
        let info = try XCTUnwrap(f.checks.loadSession(sessionID: sessionID))
        let itemID = try XCTUnwrap(info.itemID(at: slot))
        let item = try XCTUnwrap(f.catalog.item(id: itemID))
        let aid = try f.checks.attemptForSlot(sessionID: sessionID, slot: slot, now: now)
        let answer = correct ? correctAnswer(for: item) : wrongAnswer(for: item)
        return try f.progress.submit(attemptID: aid, item: item, answer: answer, elapsedSeconds: 20, now: now)
    }
}
