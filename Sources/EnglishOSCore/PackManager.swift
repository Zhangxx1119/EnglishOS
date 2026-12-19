import Foundation
import GRDB

public struct PackActivationRow: Equatable, Sendable {
    public var id: Int64
    public var packId: String
    public var packVersion: String
    public var generation: Int
    public var installPath: String
    public var manifestSha: String
    public var resourceBytes: Int64
    public var status: String
    public var installedAt: Double
}

public struct PackInstallResult: Equatable, Sendable {
    public var packId: String
    public var packVersion: String
    public var generation: Int
    public var title: String
    public var note: String
}

public enum PackManagerError: Error, LocalizedError {
    case builtinMissing
    case extractFailed(String)
    case noActivePack

    public var errorDescription: String? {
        switch self {
        case .builtinMissing: return "找不到内置起步包"
        case .extractFailed(let msg): return "解包失败：\(msg)"
        case .noActivePack: return "还没有可用的课包"
        }
    }
}

public final class PackManager {
    public let root: URL
    public let userDB: UserDatabase
    public private(set) var catalog: ContentCatalog
    public private(set) var startupWarnings: [String] = []
    private let fm = FileManager.default

    public init(root: URL, userDB: UserDatabase) {
        self.root = root
        self.userDB = userDB
        self.catalog = ContentCatalog()
        try? fm.createDirectory(at: packsDirectory, withIntermediateDirectories: true)
        try? fm.createDirectory(at: stagingDirectory, withIntermediateDirectories: true)
        try? fm.createDirectory(at: recordingsDirectory, withIntermediateDirectories: true)
        try? fm.createDirectory(at: backupsDirectory, withIntermediateDirectories: true)
    }

    public var packsDirectory: URL { root.appendingPathComponent("packs", isDirectory: true) }
    public var stagingDirectory: URL { root.appendingPathComponent("staging", isDirectory: true) }
    public var recordingsDirectory: URL { root.appendingPathComponent("recordings", isDirectory: true) }
    public var backupsDirectory: URL { root.appendingPathComponent("backups", isDirectory: true) }
    public var databaseDirectory: URL { root.appendingPathComponent("database", isDirectory: true) }

    // MARK: - Activation rows

    public func activationRows(status: String? = nil) -> [PackActivationRow] {
        let rows: [PackActivationRow] = (try? userDB.queue.read { db -> [PackActivationRow] in
            var sql = "SELECT * FROM pack_activation"
            var args: [DatabaseValueConvertible] = []
            if let status { sql += " WHERE status = ?"; args.append(status) }
            sql += " ORDER BY pack_id, generation DESC"
            let dbRows = try Row.fetchAll(db, sql: sql, arguments: StatementArguments(args))
            return dbRows.map { row -> PackActivationRow in
                let id: Int64 = row["id"]
                let gen: Int = row["generation"]
                let bytes: Int64 = row["resource_bytes"]
                let installed: Double = row["installed_at"]
                let packId: String = row["pack_id"]
                let version: String = row["pack_version"]
                let path: String = row["install_path"]
                let sha: String = row["manifest_sha"]
                let st: String = row["status"]
                return PackActivationRow(id: id, packId: packId, packVersion: version, generation: gen, installPath: path, manifestSha: sha, resourceBytes: bytes, status: st, installedAt: installed)
            }
        }) ?? []
        return rows
    }

    // MARK: - Startup / bootstrap

    /// 应用启动时调用：加载全部活动包；损坏时回退到上一个完整版本，必要时从内置包修复。
    public func bootstrap(builtinZipURL: URL?) {
        startupWarnings = []
        loadCatalog()
        if catalog.isEmpty {
            if let builtinZipURL {
                do {
                    _ = try installPack(from: builtinZipURL)
                } catch {
                    startupWarnings.append("内置起步包安装失败：\(error.localizedDescription)")
                }
            }
            return
        }
        // 校验活动包是否可读，失败则回退
        var needReload = false
        for row in activationRows(status: "active") {
            if loadPack(row) == nil {
                startupWarnings.append("课包 \(row.packId) 当前版本无法读取，尝试回退")
                if rollbackLast(packId: row.packId, silent: true) == nil {
                    if let builtinZipURL, row.packId == PackManager.builtinPackId {
                        _ = try? reinstallBuiltin(from: builtinZipURL)
                    }
                }
                needReload = true
            }
        }
        if needReload { loadCatalog() }
    }

    public func loadCatalog() {
        var loaded: [LoadedPack] = []
        for row in activationRows(status: "active") {
            if let pack = loadPack(row) { loaded.append(pack) }
        }
        catalog = ContentCatalog(packs: loaded)
    }

    private func loadPack(_ row: PackActivationRow) -> LoadedPack? {
        let dir = root.appendingPathComponent(row.installPath, isDirectory: true)
        let dbURL = dir.appendingPathComponent(PackFormat.databaseName)
        guard fm.fileExists(atPath: dbURL.path) else { return nil }
        guard let db = try? ContentDatabase(databaseURL: dbURL, mediaRoot: dir) else { return nil }
        guard (try? db.integrityCheck()) == true else { return nil }
        return LoadedPack(activation: row, database: db)
    }

    // MARK: - Install

    public static let builtinPackId = "B01"

    @discardableResult
    public func installPack(from sourceURL: URL) throws -> PackInstallResult {
        let runID = UUID().uuidString.prefix(8)
        let staging = stagingDirectory.appendingPathComponent("install-\(runID)", isDirectory: true)
        try fm.createDirectory(at: staging, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: staging) }

        let extracted = staging.appendingPathComponent("extracted", isDirectory: true)
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: sourceURL.path, isDirectory: &isDir) else {
            throw PackError.io("找不到来源 \(sourceURL.lastPathComponent)")
        }
        if isDir.boolValue {
            try fm.copyItem(at: sourceURL, to: extracted)
        } else {
            try fm.createDirectory(at: extracted, withIntermediateDirectories: true)
            try extractZip(sourceURL, to: extracted)
        }

        let manifestURL = extracted.appendingPathComponent(PackFormat.manifestName)
        guard let manifestData = try? Data(contentsOf: manifestURL) else {
            throw PackError.invalidManifest("缺少 pack.json")
        }
        guard let manifest = JSONCoding.decode(PackManifest.self, from: manifestData) else {
            throw PackError.invalidManifest("pack.json 无法解析")
        }
        guard manifest.packId.range(of: "^[A-Za-z0-9._-]{1,32}$", options: .regularExpression) != nil else {
            throw PackError.invalidManifest("包编号不合法")
        }
        guard manifest.packVersion.range(of: "^[A-Za-z0-9._-]{1,24}$", options: .regularExpression) != nil else {
            throw PackError.invalidManifest("版本号不合法")
        }
        guard manifest.formatVersion >= 1, manifest.formatVersion <= PackFormat.currentFormatVersion else {
            throw PackError.unsupportedFormat(manifest.formatVersion)
        }
        // 客户端版本兼容（当前客户端 1.0.0）
        if PackManager.compareVersions("1.0.0", manifest.minClientVersion) < 0 {
            throw PackError.clientTooOld(required: manifest.minClientVersion)
        }
        // 依赖包
        let activePackIDs = Set(activationRows(status: "active").map { $0.packId })
        for dep in manifest.requiredPacks where dep != manifest.packId && !activePackIDs.contains(dep) {
            throw PackError.missingDependency(dep)
        }

        // 路径与哈希校验
        var mediaFiles: [String: ManifestFile] = [:]
        var totalBytes: Int64 = 0
        for file in manifest.files {
            guard PackManager.isSafeRelativePath(file.path) else { throw PackError.unsafePath(file.path) }
            let fileURL = extracted.appendingPathComponent(file.path)
            guard fm.fileExists(atPath: fileURL.path) else { throw PackError.missingFile(file.path) }
            let attrs = try fm.attributesOfItem(atPath: fileURL.path)
            let size = (attrs[.size] as? NSNumber)?.intValue ?? 0
            if size != file.bytes { throw PackError.hashMismatch(file.path) }
            let sha = Hashing.sha256Hex(ofFileAt: fileURL) ?? ""
            if sha != file.sha256 { throw PackError.hashMismatch(file.path) }
            totalBytes += Int64(file.bytes)
            if file.path != PackFormat.contentName { mediaFiles[file.path] = file }
        }
        guard let contentFile = manifest.files.first(where: { $0.path == PackFormat.contentName }) else {
            throw PackError.invalidManifest("清单中没有 content.json")
        }
        let contentURL = extracted.appendingPathComponent(PackFormat.contentName)
        guard let contentData = try? Data(contentsOf: contentURL),
              let content = JSONCoding.decode(PackContent.self, from: contentData) else {
            throw PackError.invalidManifest("content.json 无法解析")
        }
        // 媒体记录必须都在清单中
        for media in content.media {
            guard PackManager.isSafeRelativePath(media.relPath) else { throw PackError.unsafePath(media.relPath) }
            if mediaFiles[media.relPath] == nil {
                // 清单文件集合按内容清单补算（文件本身已在 extracted 中）
                let fileURL = extracted.appendingPathComponent(media.relPath)
                guard fm.fileExists(atPath: fileURL.path) else { throw PackError.missingFile(media.relPath) }
                let attrs = try fm.attributesOfItem(atPath: fileURL.path)
                let size = (attrs[.size] as? NSNumber)?.intValue ?? 0
                let sha = Hashing.sha256Hex(ofFileAt: fileURL) ?? ""
                mediaFiles[media.relPath] = ManifestFile(path: media.relPath, sha256: sha, bytes: size, kind: "media")
                totalBytes += Int64(size)
            }
        }
        // 媒体文件字节数复用清单校验结果
        if let mediaData = try? Data(contentsOf: extracted.appendingPathComponent(PackFormat.contentName)),
           let fullContent = JSONCoding.decode(PackContent.self, from: mediaData) {
            let issues = PackBuilder.validate(fullContent, availableMediaRelPaths: Set(mediaFiles.keys))
            if !issues.isEmpty { throw PackError.validationFailed(issues) }
        }

        // 空间检查（展开资源 + 新库）
        let estimatedAdditional = totalBytes + Int64(max(contentData.count * 2, 1_000_000))
        let available = PackManager.availableCapacity(at: root)
        if available > 0 && available < estimatedAdditional {
            throw PackError.spaceInsufficient(requiredBytes: estimatedAdditional, availableBytes: available)
        }

        // 生成目录
        let nextGeneration = (activationRows().filter { $0.packId == manifest.packId }.map { $0.generation }.max() ?? 0) + 1
        let dirName = "\(manifest.packId)-g\(nextGeneration)-\(runID)"
        let finalDir = packsDirectory.appendingPathComponent(dirName, isDirectory: true)
        try fm.moveItem(at: extracted, to: finalDir)

        do {
            let dbURL = finalDir.appendingPathComponent(PackFormat.databaseName)
            try PackBuilder.build(content: content, manifest: manifest, mediaFiles: mediaFiles, into: dbURL, mediaRoot: finalDir)
            // 构建后自检：只读打开 + 完整性 + 引用文件存在
            let verifyDB = try ContentDatabase(databaseURL: dbURL, mediaRoot: finalDir)
            guard try verifyDB.integrityCheck() else { throw PackError.validationFailed(["生成的教学库完整性检查失败"]) }
            var missing: [String] = []
            for media in try verifyDB.allMedia() {
                let url = finalDir.appendingPathComponent(media.relPath)
                if !fm.fileExists(atPath: url.path) { missing.append(media.relPath) }
            }
            if !missing.isEmpty { throw PackError.validationFailed(missing.map { "缺少媒体文件：\($0)" }) }

            let relPath = "packs/\(dirName)"
            let sha = Hashing.sha256Hex(manifestData)
            let now = Date().timeIntervalSince1970
            try userDB.queue.write { db in
                // 旧 active → previous，更早的 previous → superseded
                try db.execute(sql: "UPDATE pack_activation SET status = 'superseded' WHERE pack_id = ? AND status = 'previous'", arguments: [manifest.packId])
                try db.execute(sql: "UPDATE pack_activation SET status = 'previous' WHERE pack_id = ? AND status = 'active'", arguments: [manifest.packId])
                try db.execute(sql: "INSERT INTO pack_activation(pack_id, pack_version, generation, install_path, manifest_sha, resource_bytes, status, installed_at, activated_at) VALUES (?,?,?,?,?,?, 'active', ?, ?)", arguments: [manifest.packId, manifest.packVersion, nextGeneration, relPath, sha, totalBytes, now, now])
            }
            collectSupersededCleanup()
            loadCatalog()
            return PackInstallResult(packId: manifest.packId, packVersion: manifest.packVersion, generation: nextGeneration, title: manifest.title, note: "已激活 \(manifest.title) \(manifest.packVersion)")
        } catch {
            try? fm.removeItem(at: finalDir)
            throw error
        }
    }

    @discardableResult
    public func reinstallBuiltin(from builtinZipURL: URL) throws -> PackInstallResult {
        try installPack(from: builtinZipURL)
    }

    /// 回退到上一个完整版本；个人学习记录不受影响。
    @discardableResult
    public func rollbackLast(packId: String, silent: Bool = false) -> PackInstallResult? {
        let rows = activationRows()
        guard let active = rows.first(where: { $0.packId == packId && $0.status == "active" }),
              let previous = rows.first(where: { $0.packId == packId && $0.status == "previous" }) else {
            return nil
        }
        guard loadPack(previous) != nil else { return nil }
        let now = Date().timeIntervalSince1970
        try? userDB.queue.write { db in
            try db.execute(sql: "UPDATE pack_activation SET status = 'previous', activated_at = ? WHERE id = ?", arguments: [now, active.id])
            try db.execute(sql: "UPDATE pack_activation SET status = 'active', activated_at = ? WHERE id = ?", arguments: [now, previous.id])
        }
        loadCatalog()
        return PackInstallResult(packId: previous.packId, packVersion: previous.packVersion, generation: previous.generation, title: previous.packVersion, note: "已回退到 \(previous.packVersion)")
    }

    private func collectSupersededCleanup() {
        let rows = activationRows().filter { $0.status == "superseded" }
        for row in rows {
            let dir = root.appendingPathComponent(row.installPath, isDirectory: true)
            try? fm.removeItem(at: dir)
        }
        try? userDB.queue.write { db in
            try db.execute(sql: "DELETE FROM pack_activation WHERE status = 'superseded'")
        }
    }

    // MARK: - Helpers

    private func extractZip(_ zipURL: URL, to destination: URL) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        process.arguments = ["-x", "-k", zipURL.path, destination.path]
        let pipe = Pipe()
        process.standardError = pipe
        process.standardOutput = pipe
        do {
            try process.run()
        } catch {
            throw PackManagerError.extractFailed(error.localizedDescription)
        }
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let msg = String(data: data, encoding: .utf8) ?? "ditto 退出码 \(process.terminationStatus)"
            throw PackManagerError.extractFailed(msg)
        }
    }

    public static func isSafeRelativePath(_ path: String) -> Bool {
        guard !path.isEmpty, !path.hasPrefix("/"), !path.contains("\\") else { return false }
        let parts = path.split(separator: "/")
        return !parts.contains("..") && !parts.contains(".") && parts.allSatisfy { !$0.isEmpty }
    }

    public static func compareVersions(_ a: String, _ b: String) -> Int {
        let pa = a.split(separator: ".").map { Int($0) ?? 0 }
        let pb = b.split(separator: ".").map { Int($0) ?? 0 }
        let n = max(pa.count, pb.count)
        for i in 0..<n {
            let x = i < pa.count ? pa[i] : 0
            let y = i < pb.count ? pb[i] : 0
            if x < y { return -1 }
            if x > y { return 1 }
        }
        return 0
    }

    public static func availableCapacity(at url: URL) -> Int64 {
        if let values = try? url.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]),
           let cap = values.volumeAvailableCapacityForImportantUsage {
            return Int64(cap)
        }
        if let attrs = try? FileManager.default.attributesOfFileSystem(forPath: url.path),
           let free = attrs[.systemFreeSize] as? NSNumber {
            return free.int64Value
        }
        return 0
    }

    public func diskUsageBytes() -> Int64 {
        var total: Int64 = 0
        if let enumerator = fm.enumerator(at: packsDirectory, includingPropertiesForKeys: [.fileSizeKey]) {
            for case let url as URL in enumerator {
                if let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize { total += Int64(size) }
            }
        }
        return total
    }
}
