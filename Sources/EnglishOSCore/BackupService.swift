import Foundation
import GRDB

public struct BackupManifest: Codable, Equatable, Sendable {
    public var formatVersion: Int
    public var createdAt: Double
    public var schemaVersion: Int
    public var appVersion: String
    public var records: Int
    public var favoritesAndNotes: Int
    public var dueReviews: Int
    public var packs: [BackupPackRef]
    public var includesCredentials: Bool

    public init(formatVersion: Int = 1, createdAt: Double, schemaVersion: Int, appVersion: String, records: Int, favoritesAndNotes: Int, dueReviews: Int, packs: [BackupPackRef], includesCredentials: Bool = false) {
        self.formatVersion = formatVersion; self.createdAt = createdAt; self.schemaVersion = schemaVersion; self.appVersion = appVersion
        self.records = records; self.favoritesAndNotes = favoritesAndNotes; self.dueReviews = dueReviews; self.packs = packs; self.includesCredentials = includesCredentials
    }
}

public struct BackupPackRef: Codable, Equatable, Sendable {
    public var packId: String
    public var packVersion: String
    public var generation: Int

    public init(packId: String, packVersion: String, generation: Int) {
        self.packId = packId; self.packVersion = packVersion; self.generation = generation
    }
}

public struct BackupSummary: Equatable, Sendable {
    public var url: URL
    public var fileName: String
    public var manifest: BackupManifest
    public var sizeBytes: Int64
}

public struct BackupPreview: Equatable, Sendable {
    public var valid: Bool
    public var issues: [String]
    public var manifest: BackupManifest?
    public var missingPacks: [BackupPackRef]
    public var relinkablePackCount: Int
    public var fileSizeBytes: Int64
    public var previewPath: URL?
}

public struct RestoreResult: Equatable, Sendable {
    public var success: Bool
    public var message: String
    public var rollbackBackupPath: URL?
    public var restoredRecords: Int
    public var missingPacks: [BackupPackRef]
}

public enum BackupService {
    public static let userTablesInRestoreOrder: [String] = [
        "user_profile", "preference", "learning_record", "record_revision", "assistance_event", "evaluation", "dispute",
        "knowledge_mastery", "review_task", "study_interval", "daily_statistics", "favorite", "note", "pending_lookup",
        "saved_recording", "personal_resource", "ai_memory", "permission", "usage_record", "job", "backup_ledger",
        "user_word", "word_study_attempt",
        "vocabulary_source", "vocabulary_plan_item", "vocabulary_attempt", "vocabulary_diagnosis",
        "week1_progress", "week1_transfer_session", "week1_transfer_attempt",
        "eos2_plan", "eos2_step", "eos2_attempt_link", "eos2_exposure", "eos2_resume",
        "stage_profile", "stage_gate_state", "stage_section_progress", "stage_attempt", "stage_check_session"
    ]

    // MARK: - Export

    public static func exportBackup(userDB: UserDatabase, packs: PackManager, now: Date = Date()) throws -> BackupSummary {
        let fm = FileManager.default
        let stamp = timestamp(now)
        let dirName = "backup-\(stamp)-\(UUID().uuidString.prefix(6))"
        let staging = packs.stagingDirectory.appendingPathComponent(dirName, isDirectory: true)
        try fm.createDirectory(at: staging, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: staging) }

        // SQLite 一致快照（VACUUM INTO），不直接复制 WAL 主文件
        let snapshotURL = staging.appendingPathComponent("english_user.db")
        try userDB.queue.vacuum(into: snapshotURL.path)

        // 校验快照可打开且完整
        var config = Configuration()
        config.readonly = true
        let verify = try DatabaseQueue(path: snapshotURL.path, configuration: config)
        let today = DayClock.dayKey(for: now)
        let snapshot: (integrity: [String], records: Int, favNotes: Int, due: Int) = try verify.read { db in
            let integrity = try String.fetchAll(db, sql: "PRAGMA integrity_check")
            let records = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM learning_record WHERE submitted_at IS NOT NULL") ?? 0
            let favNotes = try Int.fetchOne(db, sql: "SELECT (SELECT COUNT(*) FROM favorite) + (SELECT COUNT(*) FROM note)") ?? 0
            let due = try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM review_task WHERE state = 'active' AND due_day <= ?", arguments: [today]) ?? 0
            return (integrity, records, favNotes, due)
        }
        try? verify.close()
        guard snapshot.integrity == ["ok"] else {
            throw NSError(domain: "EnglishOS.Backup", code: 1, userInfo: [NSLocalizedDescriptionKey: "快照完整性检查失败"])
        }
        let records = snapshot.records
        let favNotes = snapshot.favNotes
        let due = snapshot.due

        let activePacks = packs.activationRows(status: "active").map { BackupPackRef(packId: $0.packId, packVersion: $0.packVersion, generation: $0.generation) }
        let manifest = BackupManifest(createdAt: now.timeIntervalSince1970, schemaVersion: UserDatabase.currentSchemaVersion, appVersion: PackManager.clientVersion, records: records, favoritesAndNotes: favNotes, dueReviews: due, packs: activePacks)
        try JSONCoding.encode(manifest).write(to: staging.appendingPathComponent("manifest.json"))

        let fileName = "EnglishOS-Backup-\(stamp).englishbackup"
        let finalURL = packs.backupsDirectory.appendingPathComponent(fileName)
        try? fm.createDirectory(at: packs.backupsDirectory, withIntermediateDirectories: true)
        if fm.fileExists(atPath: finalURL.path) { try fm.removeItem(at: finalURL) }
        try zipDirectory(staging, to: finalURL)

        // 记录备份台账
        try userDB.queue.write { db in
            try db.execute(sql: "INSERT INTO backup_ledger(path, kind, local_day, created_at) VALUES (?,?,?,?)", arguments: [fileName, "manual", today, now.timeIntervalSince1970])
        }
        let size = ((try? fm.attributesOfItem(atPath: finalURL.path)[.size]) as? NSNumber)?.int64Value ?? 0
        return BackupSummary(url: finalURL, fileName: fileName, manifest: manifest, sizeBytes: size)
    }

    // MARK: - Preview

    public static func previewBackup(url: URL, packs: PackManager) -> BackupPreview {
        let staging = packs.stagingDirectory.appendingPathComponent("preview-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: staging) }
        return extractAndInspect(url: url, into: staging, userDB: packs.userDB, packs: packs)
    }

    private static func extractAndInspect(url: URL, into extracted: URL, userDB: UserDatabase, packs: PackManager) -> BackupPreview {
        let fm = FileManager.default
        let size = ((try? fm.attributesOfItem(atPath: url.path)[.size]) as? NSNumber)?.int64Value ?? 0
        func invalid(_ issue: String, manifest: BackupManifest? = nil) -> BackupPreview {
            BackupPreview(valid: false, issues: [issue], manifest: manifest, missingPacks: [], relinkablePackCount: 0, fileSizeBytes: size, previewPath: nil)
        }

        do {
            try fm.createDirectory(at: extracted, withIntermediateDirectories: true)
        } catch {
            return invalid("无法创建备份暂存目录：\(error.localizedDescription)")
        }
        do {
            try unzip(url, to: extracted)
        } catch {
            return invalid("备份文件无法解压：\(error.localizedDescription)")
        }
        let manifestURL = extracted.appendingPathComponent("manifest.json")
        guard isRegularFile(manifestURL), let manifestData = try? Data(contentsOf: manifestURL),
              let manifest = JSONCoding.decode(BackupManifest.self, from: manifestData) else {
            return invalid("备份缺少可读的 manifest.json")
        }
        guard manifest.formatVersion == 1 else {
            return invalid("不支持备份格式版本 \(manifest.formatVersion)，当前客户端仅支持格式 1", manifest: manifest)
        }
        guard manifest.schemaVersion <= UserDatabase.currentSchemaVersion else {
            return invalid("备份来自更新版本的客户端（结构版本 \(manifest.schemaVersion)），当前客户端无法迁移", manifest: manifest)
        }
        guard manifest.schemaVersion >= 1 else {
            return invalid("备份结构版本 \(manifest.schemaVersion) 无效", manifest: manifest)
        }
        let dbURL = extracted.appendingPathComponent("english_user.db")
        guard isRegularFile(dbURL) else {
            return invalid("备份中没有可读的个人学习库", manifest: manifest)
        }
        // 格式 1 保存的是 VACUUM INTO 的独立快照，不依赖日志文件。
        guard ["-wal", "-shm", "-journal"].allSatisfy({ (try? fm.attributesOfItem(atPath: dbURL.path + $0)) == nil }) else {
            return invalid("备份中的个人学习库不是独立快照", manifest: manifest)
        }
        do {
            try validateSnapshot(at: dbURL, schemaVersion: manifest.schemaVersion, against: userDB)
        } catch {
            return invalid("无法校验备份中的个人学习库：\(error.localizedDescription)", manifest: manifest)
        }
        let active = packs.activationRows(status: "active")
        let activeIDs = Set(active.map { $0.packId })
        let activeVersions: [String: Set<String>] = Dictionary(grouping: active, by: { $0.packId }).mapValues { Set($0.map { $0.packVersion }) }
        var missing: [BackupPackRef] = []
        var relinkable = 0
        for ref in manifest.packs {
            if !activeIDs.contains(ref.packId) {
                missing.append(ref)
            } else if let versions = activeVersions[ref.packId], !versions.contains(ref.packVersion) {
                relinkable += 1
            }
        }
        return BackupPreview(valid: true, issues: [], manifest: manifest, missingPacks: missing, relinkablePackCount: relinkable, fileSizeBytes: size, previewPath: nil)
    }

    // MARK: - Restore

    public static func restoreBackup(url: URL, sourceName: String? = nil, userDB: UserDatabase, packs: PackManager, now: Date = Date()) throws -> RestoreResult {
        try restoreBackup(url: url, sourceName: sourceName, userDB: userDB, packs: packs, now: now) {
            KeychainStore.delete(account: KeychainStore.onlineAccount)
        }
    }

    // 测试可注入凭据清除操作，不接触系统钥匙串。
    static func restoreBackup(url: URL, sourceName: String? = nil, userDB: UserDatabase, packs: PackManager, now: Date, clearOnlineKey: () -> Void) throws -> RestoreResult {
        let fm = FileManager.default
        let staging = packs.stagingDirectory.appendingPathComponent("restore-\(UUID().uuidString)", isDirectory: true)
        defer { try? fm.removeItem(at: staging) }
        let extracted = staging.appendingPathComponent("extracted", isDirectory: true)
        let preview = extractAndInspect(url: url, into: extracted, userDB: userDB, packs: packs)
        guard preview.valid, let manifest = preview.manifest else {
            throw validationError(preview.issues.first ?? "备份预检未通过")
        }
        let restoredDBURL = extracted.appendingPathComponent("english_user.db")

        // 1) 只迁移已校验的暂存库；原备份文件不变。
        if manifest.schemaVersion < UserDatabase.currentSchemaVersion {
            do {
                let migrated = try UserDatabase(url: restoredDBURL)
                try migrated.queue.close()
                try validateSnapshot(at: restoredDBURL, schemaVersion: UserDatabase.currentSchemaVersion, against: userDB)
            } catch {
                throw validationError("备份中的个人学习库迁移失败：\(error.localizedDescription)")
            }
        }

        // 2) 恢复前为当前档案留一份可回退副本
        let rollbackURL = packs.backupsDirectory.appendingPathComponent("Rollback-before-restore-\(timestamp(now)).englishbackup")
        do {
            let rollbackDir = staging.appendingPathComponent("rollback-src", isDirectory: true)
            try fm.createDirectory(at: rollbackDir, withIntermediateDirectories: true)
            try userDB.queue.vacuum(into: rollbackDir.appendingPathComponent("english_user.db").path)
            let activePacks = packs.activationRows(status: "active").map { BackupPackRef(packId: $0.packId, packVersion: $0.packVersion, generation: $0.generation) }
            let currentManifest = BackupManifest(createdAt: now.timeIntervalSince1970, schemaVersion: UserDatabase.currentSchemaVersion, appVersion: PackManager.clientVersion, records: 0, favoritesAndNotes: 0, dueReviews: 0, packs: activePacks)
            try JSONCoding.encode(currentManifest).write(to: rollbackDir.appendingPathComponent("manifest.json"))
            try? fm.createDirectory(at: packs.backupsDirectory, withIntermediateDirectories: true)
            if fm.fileExists(atPath: rollbackURL.path) { try fm.removeItem(at: rollbackURL) }
            try zipDirectory(rollbackDir, to: rollbackURL)
        } catch {
            throw NSError(domain: "EnglishOS.Backup", code: 3, userInfo: [NSLocalizedDescriptionKey: "无法创建恢复前的回退副本：\(error.localizedDescription)"])
        }

        // 3) 用一致事务替换已校验列顺序的个人表；保留本机课包指针 pack_activation
        do {
            try userDB.queue.writeWithoutTransaction { db in
                try db.execute(sql: "ATTACH DATABASE ? AS restored", arguments: [restoredDBURL.path])
                defer { try? db.execute(sql: "DETACH DATABASE restored") }
                try db.inTransaction {
                    for table in userTablesInRestoreOrder {
                        try db.execute(sql: "DELETE FROM main.\(table)")
                        try db.execute(sql: "INSERT INTO main.\(table) SELECT * FROM restored.\(table)")
                    }
                    // 恢复后外部服务保持关闭，许可与凭据重新确认
                    try db.execute(sql: "UPDATE permission SET value = '0', generation = generation + 1, updated_at = ?", arguments: [now.timeIntervalSince1970])
                    try db.execute(sql: "UPDATE usage_record SET status = 'pending_verification' WHERE status = 'reserved'")
                    try db.execute(sql: "DELETE FROM preference WHERE key IN ('mode', 'only_local', 'ollama_enabled', 'ollama_last_probe', 'ollama_model', 'online_key_present', 'v2_teacher_ai_enabled', 'v2_teacher_send_learner_text')")
                    try db.execute(sql: "INSERT INTO preference(key, value, updated_at) VALUES ('mode', 'basic', ?), ('only_local', '1', ?) ON CONFLICT(key) DO UPDATE SET value = excluded.value, updated_at = excluded.updated_at", arguments: [now.timeIntervalSince1970, now.timeIntervalSince1970])
                    return .commit
                }
            }
        } catch {
            throw NSError(domain: "EnglishOS.Backup", code: 4, userInfo: [NSLocalizedDescriptionKey: "恢复失败，已保留原学习记录：\(error.localizedDescription)"])
        }

        // 4) 恢复后核对；设备上的在线密钥视为需要重新确认的凭据，一并清除
        clearOnlineKey()
        let restoredCount = (try? userDB.queue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM learning_record WHERE submitted_at IS NOT NULL") ?? 0
        }) ?? 0
        let today = DayClock.dayKey(for: now)
        userDB.rebuildDailyStatistics()
        let ledgerName = (sourceName?.isEmpty == false ? sourceName! : url.lastPathComponent)
        try? userDB.queue.write { db in
            try db.execute(sql: "INSERT INTO backup_ledger(path, kind, local_day, created_at) VALUES (?, 'restore', ?, ?)", arguments: [ledgerName, today, now.timeIntervalSince1970])
        }
        return RestoreResult(success: true, message: "已恢复学习备份。缺失课包的内容保留记录，导入课包后自动重新关联。", rollbackBackupPath: rollbackURL, restoredRecords: restoredCount, missingPacks: preview.missingPacks)
    }

    // MARK: - Clear

    public static func clearPersonalData(userDB: UserDatabase, packs: PackManager, now: Date = Date()) throws {
        try clearPersonalData(userDB: userDB, packs: packs, now: now) {
            KeychainStore.delete(account: KeychainStore.onlineAccount)
        }
    }

    static func clearPersonalData(userDB: UserDatabase, packs: PackManager, now: Date, clearOnlineKey: () -> Void) throws {
        let fm = FileManager.default
        try userDB.queue.write { db in
            for table in userTablesInRestoreOrder {
                try db.execute(sql: "DELETE FROM \(table)")
            }
            try db.execute(sql: "DELETE FROM preference")
            try db.execute(sql: "DELETE FROM app_meta WHERE key NOT IN ('schema_version', 'created_at')")
            try db.execute(sql: "INSERT INTO user_profile(id, display_name, created_at, updated_at) VALUES ('default', '本机学习者', ?, ?)", arguments: [now.timeIntervalSince1970, now.timeIntervalSince1970])
        }
        // 删除保存的录音、备份、临时文件与本地保存的在线密钥；保留已安装课包
        for dir in [packs.recordingsDirectory, packs.backupsDirectory, packs.stagingDirectory] {
            if let items = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) {
                for item in items { try? fm.removeItem(at: item) }
            }
        }
        clearOnlineKey()
        try? userDB.queue.writeWithoutTransaction { db in
            try db.checkpoint(.truncate)
        }
    }

    // MARK: - Helpers

    private static func validationError(_ issue: String) -> NSError {
        NSError(domain: "EnglishOS.Backup", code: 2, userInfo: [NSLocalizedDescriptionKey: issue])
    }

    private static func isRegularFile(_ url: URL) -> Bool {
        let values = try? url.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey])
        return values?.isRegularFile == true && values?.isSymbolicLink == false
    }

    private static let knownMigrations = Result<[String], Error> {
        let reference = try DatabaseQueue()
        try UserDatabase.migrate(queue: reference)
        return try reference.read { db in
            try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations ORDER BY rowid")
        }
    }

    private static func validateSnapshot(at url: URL, schemaVersion: Int, against userDB: UserDatabase) throws {
        var config = Configuration()
        config.readonly = true
        let snapshot = try DatabaseQueue(path: url.path, configuration: config)
        defer { try? snapshot.close() }
        try snapshot.read { db in
            guard try String.fetchOne(db, sql: "PRAGMA integrity_check(1)") == "ok",
                  try Row.fetchOne(db, sql: "PRAGMA foreign_key_check") == nil else {
                throw validationError("个人学习库完整性检查失败")
            }
            guard try db.tableExists("app_meta"),
                  try String.fetchOne(db, sql: "SELECT value FROM app_meta WHERE key = 'schema_version'") == String(schemaVersion) else {
                throw validationError("个人学习库结构版本与清单不一致")
            }

            let migrations = try knownMigrations.get()
            guard migrations.count == UserDatabase.currentSchemaVersion, try db.tableExists("grdb_migrations") else {
                throw validationError("无法核对个人学习库迁移记录")
            }
            let applied = try String.fetchAll(db, sql: "SELECT identifier FROM grdb_migrations LIMIT ?", arguments: [schemaVersion + 1])
            guard applied.count == schemaVersion, Set(applied) == Set(migrations.prefix(schemaVersion)) else {
                throw validationError("备份迁移记录与结构版本不一致")
            }

            // 用既有迁移在内存构建旧版表结构，预览无需修改备份或当前档案。
            let reference: DatabaseQueue
            if schemaVersion < UserDatabase.currentSchemaVersion {
                reference = try DatabaseQueue()
                try UserDatabase.migrate(queue: reference, upTo: migrations[schemaVersion - 1])
            } else {
                reference = userDB.queue
            }
            try reference.read { expected in
                for table in userTablesInRestoreOrder {
                    let columns = try columnNames(in: expected, table: table)
                    guard columns != nil || schemaVersion < UserDatabase.currentSchemaVersion,
                          try columnNames(in: db, table: table) == columns else {
                        throw validationError("个人学习库的 \(table) 表结构不一致")
                    }
                }
            }
        }
    }

    private static func columnNames(in db: Database, table: String) throws -> [String]? {
        guard try db.tableExists(table) else { return nil }
        return try db.columns(in: table).map(\.name)
    }

    private static func timestamp(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyyMMdd-HHmmss"
        return f.string(from: date)
    }

    private static func zipDirectory(_ dir: URL, to zipURL: URL) throws {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        p.arguments = ["-c", "-k", "--norsrc", dir.path, zipURL.path]
        let pipe = Pipe()
        p.standardError = pipe
        p.standardOutput = pipe
        try p.run()
        p.waitUntilExit()
        if p.terminationStatus != 0 {
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            throw NSError(domain: "EnglishOS.Backup", code: 10, userInfo: [NSLocalizedDescriptionKey: "打包失败：\(String(data: data, encoding: .utf8) ?? "")"])
        }
    }

    private static func unzip(_ zipURL: URL, to dir: URL) throws {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        p.arguments = ["-x", "-k", zipURL.path, dir.path]
        let pipe = Pipe()
        p.standardError = pipe
        p.standardOutput = pipe
        try p.run()
        p.waitUntilExit()
        if p.terminationStatus != 0 {
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            throw NSError(domain: "EnglishOS.Backup", code: 11, userInfo: [NSLocalizedDescriptionKey: "解压失败：\(String(data: data, encoding: .utf8) ?? "")"])
        }
    }
}
