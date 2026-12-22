import Foundation
import GRDB

public struct V2SceneProgress: Codable, Equatable, Sendable {
    public var sceneID: String
    public var roundIndex: Int
    /// 已完成轮次所选选项下标。
    public var answers: [Int]
    public var finished: Bool

    public init(sceneID: String, roundIndex: Int = 0, answers: [Int] = [], finished: Bool = false) {
        self.sceneID = sceneID; self.roundIndex = roundIndex; self.answers = answers; self.finished = finished
    }
}

public struct V2SceneRoundOutcome: Equatable, Sendable {
    public var sceneID: String
    public var roundIndex: Int
    public var correct: Bool
    public var explanationZh: String
    public var finished: Bool
    public var nextRoundIndex: Int?
}

public enum V2SceneError: Error, LocalizedError {
    case sceneNotFound(String)
    case roundOutOfRange(Int)
    case optionOutOfRange(Int)
    case alreadyFinished(String)

    public var errorDescription: String? {
        switch self {
        case .sceneNotFound(let id): return "找不到场景 \(id)"
        case .roundOutOfRange(let index): return "场景没有第 \(index + 1) 轮"
        case .optionOutOfRange(let index): return "选项 \(index) 不存在"
        case .alreadyFinished(let id): return "场景 \(id) 已完成"
        }
    }
}

/// 2.0 场景实战：多轮意图理解练习。进度只写入 eos2_resume，
/// 不产生 learning_record、不计分、不写入掌握度。
public final class V2Scenes {
    public let userDB: UserDatabase
    public let curriculum: V2Curriculum

    public init(userDB: UserDatabase, curriculum: V2Curriculum) {
        self.userDB = userDB
        self.curriculum = curriculum
    }

    public var scenes: [V2Scene] { curriculum.scenes }

    public func scene(id: String) -> V2Scene? { curriculum.scene(id) }

    private func sessionID(_ sceneID: String) -> String { "eos2.scene.\(sceneID)" }

    /// 读取进度。内容代变化后旧进度不再适用，返回 nil 并清除。
    public func progress(sceneID: String) -> V2SceneProgress? {
        let current = curriculum.manifest.contentVersionId
        guard let row = try? userDB.queue.read({ db in
            try Row.fetchOne(db, sql: "SELECT * FROM eos2_resume WHERE session_id = ?", arguments: [sessionID(sceneID)])
        }) else { return nil }
        let stored: String = row["source_version"]
        let anchorJSON: String = row["anchor_json"]
        guard let progress = JSONCoding.decode(V2SceneProgress.self, fromString: anchorJSON) else { return nil }
        guard stored == current else {
            clear(sceneID: sceneID)
            return nil
        }
        return progress
    }

    public func start(sceneID: String, now: Date = Date()) throws -> V2SceneProgress {
        guard let scene = scene(id: sceneID) else { throw V2SceneError.sceneNotFound(sceneID) }
        if let existing = progress(sceneID: sceneID), !existing.finished { return existing }
        let fresh = V2SceneProgress(sceneID: scene.id)
        save(fresh, now: now)
        return fresh
    }

    public func answer(sceneID: String, round: Int, choice: Int, now: Date = Date()) throws -> V2SceneRoundOutcome {
        guard let scene = scene(id: sceneID) else { throw V2SceneError.sceneNotFound(sceneID) }
        guard scene.rounds.indices.contains(round) else { throw V2SceneError.roundOutOfRange(round) }
        let item = scene.rounds[round]
        guard item.options.indices.contains(choice) else { throw V2SceneError.optionOutOfRange(choice) }
        var progress = try (self.progress(sceneID: sceneID) ?? start(sceneID: sceneID, now: now))
        guard !progress.finished else { throw V2SceneError.alreadyFinished(sceneID) }
        guard progress.roundIndex == round else { throw V2SceneError.roundOutOfRange(progress.roundIndex) }
        if choice != item.correct {
            return V2SceneRoundOutcome(sceneID: sceneID, roundIndex: round, correct: false, explanationZh: "这句话没有回应对方的问题。再看一遍对方想知道什么。", finished: false, nextRoundIndex: round)
        }
        progress.answers.append(choice)
        let next = round + 1
        progress.finished = next >= scene.rounds.count
        progress.roundIndex = progress.finished ? round : next
        save(progress, now: now)
        return V2SceneRoundOutcome(
            sceneID: sceneID, roundIndex: round, correct: choice == item.correct,
            explanationZh: item.explanationZh, finished: progress.finished,
            nextRoundIndex: progress.finished ? nil : next
        )
    }

    public func clear(sceneID: String) {
        try? userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM eos2_resume WHERE session_id = ?", arguments: [sessionID(sceneID)])
        }
    }

    private func save(_ progress: V2SceneProgress, now: Date) {
        try? userDB.queue.write { db in
            try db.execute(sql: """
                INSERT INTO eos2_resume(session_id, route, step_id, source_version, anchor_json, updated_at)
                VALUES (?,?,?,?,?,?)
                ON CONFLICT(session_id) DO UPDATE SET route = excluded.route, step_id = excluded.step_id,
                    source_version = excluded.source_version, anchor_json = excluded.anchor_json, updated_at = excluded.updated_at
                """, arguments: [
                    sessionID(progress.sceneID), "eos2.scene", progress.sceneID,
                    curriculum.manifest.contentVersionId, JSONCoding.encodeString(progress), now.timeIntervalSince1970
                ])
        }
    }
}
