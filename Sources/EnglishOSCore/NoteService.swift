import Foundation
import GRDB

public enum NoteKind: String, CaseIterable, Sendable {
    case word
    case wordMeaning = "word_meaning"
    case lesson = "v2_lesson"
    case step = "v2_step"
    case expression = "v2_expression"
    case stageSection = "v2_stage_section"

    public var title: String {
        switch self {
        case .word: return "词条"
        case .wordMeaning: return "词义"
        case .lesson: return "课程"
        case .step: return "步骤"
        case .expression: return "今日表达"
        case .stageSection: return "阶段学习"
        }
    }
}

public enum NoteServiceError: Error, LocalizedError, Equatable {
    case invalidTarget
    case bodyTooLong(max: Int)

    public var errorDescription: String? {
        switch self {
        case .invalidTarget: return "笔记目标无效，无法保存。"
        case .bodyTooLong(let max): return "笔记最多 \(max) 个字符，请精简后再保存。"
        }
    }
}

public struct NoteRecord: Identifiable, Equatable, Sendable {
    public let id: Int64
    public let kind: String
    public let refID: String
    public let body: String
    public let createdAt: Double
    public let updatedAt: Double

    public var noteKind: NoteKind? { NoteKind(rawValue: kind) }
}

public final class NoteService {
    public static let maxBodyLength = 2000
    private let userDB: UserDatabase

    public init(userDB: UserDatabase) {
        self.userDB = userDB
    }

    public func body(kind: NoteKind, refID: String) -> String {
        body(refKind: kind.rawValue, refID: refID)
    }

    public func body(refKind: String, refID: String) -> String {
        let target = Self.target(refKind: refKind, refID: refID)
        guard let target else { return "" }
        return (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT body FROM note WHERE ref_kind = ? AND ref_id = ? ORDER BY updated_at DESC, id DESC", arguments: [target.kind, target.refID])
                .compactMap { Self.normalize($0["body"] as String) }
                .first { !$0.isEmpty }
        }) ?? ""
    }

    @discardableResult
    public func save(kind: NoteKind, refID: String, body: String, now: Date = Date()) throws -> NoteRecord? {
        try save(refKind: kind.rawValue, refID: refID, body: body, now: now)
    }

    @discardableResult
    public func save(refKind: String, refID: String, body: String, now: Date = Date()) throws -> NoteRecord? {
        guard let target = Self.target(refKind: refKind, refID: refID) else { throw NoteServiceError.invalidTarget }
        let text = Self.normalize(body)
        if text.isEmpty {
            try delete(refKind: target.kind, refID: target.refID)
            return nil
        }
        guard text.count <= Self.maxBodyLength else { throw NoteServiceError.bodyTooLong(max: Self.maxBodyLength) }
        let stamp = now.timeIntervalSince1970
        return try userDB.queue.write { db in
            let rows = try Row.fetchAll(db, sql: "SELECT id, created_at FROM note WHERE ref_kind = ? AND ref_id = ? ORDER BY updated_at DESC, id DESC", arguments: [target.kind, target.refID])
            if let latest = rows.first {
                let id: Int64 = latest["id"]
                let created: Double = latest["created_at"]
                try db.execute(sql: "UPDATE note SET body = ?, updated_at = ? WHERE id = ?", arguments: [text, stamp, id])
                if rows.count > 1 {
                    try db.execute(sql: "DELETE FROM note WHERE ref_kind = ? AND ref_id = ? AND id <> ?", arguments: [target.kind, target.refID, id])
                }
                return NoteRecord(id: id, kind: target.kind, refID: target.refID, body: text, createdAt: created, updatedAt: stamp)
            }
            try db.execute(sql: "INSERT INTO note(ref_kind, ref_id, body, created_at, updated_at) VALUES (?,?,?,?,?)", arguments: [target.kind, target.refID, text, stamp, stamp])
            return NoteRecord(id: db.lastInsertedRowID, kind: target.kind, refID: target.refID, body: text, createdAt: stamp, updatedAt: stamp)
        }
    }

    public func delete(kind: NoteKind, refID: String) throws {
        try delete(refKind: kind.rawValue, refID: refID)
    }

    public func delete(refKind: String, refID: String) throws {
        guard let target = Self.target(refKind: refKind, refID: refID) else { throw NoteServiceError.invalidTarget }
        try userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM note WHERE ref_kind = ? AND ref_id = ?", arguments: [target.kind, target.refID])
        }
    }

    public func all() -> [NoteRecord] {
        let rows = (try? userDB.queue.read { db in
            try Row.fetchAll(db, sql: "SELECT * FROM note ORDER BY updated_at DESC, id DESC")
        }) ?? []
        var seen = Set<String>()
        var result: [NoteRecord] = []
        for row in rows {
            let kind: String = row["ref_kind"]
            let refID: String = row["ref_id"]
            let id: Int64 = row["id"]
            let body = Self.normalize(row["body"] as String)
            guard !body.isEmpty else { continue }
            let key = Self.key(kind: kind, refID: refID)
            guard seen.insert(key).inserted else { continue }
            let created: Double = row["created_at"]
            let updated: Double = row["updated_at"]
            result.append(NoteRecord(id: id, kind: kind, refID: refID, body: body, createdAt: created, updatedAt: updated))
        }
        return result
    }

    public func rows(kind: NoteKind) -> [NoteRecord] {
        all().filter { $0.kind == kind.rawValue }
    }

    public func rows(refKind: String) -> [NoteRecord] {
        all().filter { $0.kind == refKind }
    }

    public func search(_ query: String) -> [NoteRecord] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return all() }
        return all().filter { record in
            let kindTitle = NoteKind(rawValue: record.kind)?.title ?? "其他"
            return record.body.localizedCaseInsensitiveContains(needle)
                || record.refID.localizedCaseInsensitiveContains(needle)
                || kindTitle.localizedCaseInsensitiveContains(needle)
                || record.kind.localizedCaseInsensitiveContains(needle)
        }
    }

    public func count() -> Int {
        all().count
    }

    static func normalize(_ body: String) -> String {
        body.replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func target(refKind: String, refID: String) -> (kind: String, refID: String)? {
        let kind = refKind.trimmingCharacters(in: .whitespacesAndNewlines)
        let ref = refID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !kind.isEmpty, !ref.isEmpty else { return nil }
        return (kind, ref)
    }

    private static func key(kind: String, refID: String) -> String {
        "\(kind)\u{0}\(refID)"
    }
}
