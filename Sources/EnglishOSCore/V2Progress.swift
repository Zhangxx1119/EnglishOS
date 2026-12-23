import Foundation
import GRDB

public struct V2ObjectiveProgress: Equatable, Sendable {
    public var objectiveID: String
    public var family: String
    public var attempts: Int
    public var independent: Int
    public var assisted: Int
    public var retry: Int
    public var practice: Int
    public var notEvaluated: Int
    public var lastSubmittedAt: Double

    public var validSamples: Int { independent + assisted + retry }
}

/// 2.0 学习中心投影：按作答号去重，只读 eos2_attempt_link 与原有成绩表。
/// 这里不产生新成绩，只是把索引与原有评估结果对齐展示。
public final class V2Progress {
    public let userDB: UserDatabase

    public init(userDB: UserDatabase) {
        self.userDB = userDB
    }

    public func objectiveProgress(limit: Int = 200) -> [V2ObjectiveProgress] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: """
                SELECT l.objective_id, l.family,
                       COUNT(*) AS attempts,
                       SUM(CASE WHEN r.formal = 1 AND r.disputed = 0 AND r.classification = 'independent' THEN 1 ELSE 0 END) AS independent,
                       SUM(CASE WHEN r.formal = 1 AND r.disputed = 0 AND r.classification = 'assisted' THEN 1 ELSE 0 END) AS assisted,
                       SUM(CASE WHEN r.formal = 1 AND r.disputed = 0 AND r.classification = 'retry' THEN 1 ELSE 0 END) AS retry,
                       SUM(CASE WHEN r.formal = 0 THEN 1 ELSE 0 END) AS practice,
                       SUM(CASE WHEN r.formal = 1 AND (r.disputed = 1 OR COALESCE(r.classification, 'not_evaluated') = 'not_evaluated') THEN 1 ELSE 0 END) AS not_evaluated,
                       MAX(r.submitted_at) AS last_at
                FROM eos2_attempt_link l
                JOIN learning_record r ON r.attempt_id = l.attempt_id
                WHERE l.namespace = ? AND r.submitted_at IS NOT NULL
                GROUP BY l.objective_id, l.family
                ORDER BY last_at DESC
                LIMIT ?
                """, arguments: [V2Planner.namespace, limit]).map { row in
                V2ObjectiveProgress(
                    objectiveID: row["objective_id"], family: row["family"],
                    attempts: row["attempts"], independent: row["independent"],
                    assisted: row["assisted"], retry: row["retry"], practice: row["practice"],
                    notEvaluated: row["not_evaluated"], lastSubmittedAt: row["last_at"]
                )
            }
        }) ?? []
    }

    public func linkedAttemptCount() -> Int {
        (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: """
                SELECT COUNT(*) FROM eos2_attempt_link l JOIN learning_record r ON r.attempt_id = l.attempt_id
                WHERE l.namespace = ? AND r.submitted_at IS NOT NULL
                """, arguments: [V2Planner.namespace]) ?? 0
        }) ?? 0
    }

    /// 答案已暴露的题族，用于学习中心说明「为什么换题」。
    public func answerExposures(limit: Int = 100) -> [(family: String, variantGroup: String, firstAt: Double, origin: String)] {
        (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM eos2_exposure WHERE event_kind = 'answer' ORDER BY first_at DESC LIMIT ?", arguments: [limit]).map { row in
                (family: row["family"] as String, variantGroup: row["variant_group"] as String, firstAt: row["first_at"] as Double, origin: row["origin"] as String)
            }
        }) ?? []
    }
}
