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
    private let catalogLock = NSLock()
    private var activeCatalog = ContentCatalog()
    public var catalog: ContentCatalog {
        catalogLock.lock()
        defer { catalogLock.unlock() }
        return activeCatalog
    }
    public private(set) var startupWarnings: [String] = []
    private let fm = FileManager.default

    public init(root: URL, userDB: UserDatabase) {
        self.root = root
        self.userDB = userDB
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
        let active = activationRows(status: "active")
        // 即使所有活动库都损坏，也先尝试各自的上一代，不能用起步包覆盖可回退版本。
        for row in active where loadPack(row) == nil {
            if rollbackLast(packId: row.packId, silent: true) != nil {
                startupWarnings.append("课包 \(row.packId) 已回退至上一完整版本")
            } else {
                startupWarnings.append("课包 \(row.packId) 无法读取，需修复或重新导入")
            }
        }
        loadCatalog()
        if let builtinZipURL {
            activateBundledIfNeeded(from: builtinZipURL)
        }
    }

    public func loadCatalog() {
        var loaded: [LoadedPack] = []
        for row in activationRows(status: "active") {
            if let pack = loadPack(row) { loaded.append(pack) }
        }
        let snapshot = ContentCatalog(packs: loaded)
        catalogLock.lock()
        activeCatalog = snapshot
        catalogLock.unlock()
    }

    /// 读取包内 manifest，不落盘；用于启动时比较内置包版本，避免覆盖用户已装的更新版本。
    public func inspectManifest(at sourceURL: URL) -> (manifest: PackManifest, sha: String)? {
        var data: Data?
        var isDir: ObjCBool = false
        guard fm.fileExists(atPath: sourceURL.path, isDirectory: &isDir) else { return nil }
        if isDir.boolValue {
            data = try? Data(contentsOf: sourceURL.appendingPathComponent(PackFormat.manifestName))
        } else {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
            process.arguments = ["-p", sourceURL.path, PackFormat.manifestName]
            let out = Pipe()
            process.standardOutput = out
            process.standardError = Pipe()
            do { try process.run() } catch { return nil }
            let output = out.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            if process.terminationStatus == 0 { data = output }
        }
        guard let manifestData = data, let manifest = JSONCoding.decode(PackManifest.self, from: manifestData) else { return nil }
        return (manifest, Hashing.sha256Hex(manifestData))
    }

    /// 内置包随应用升级：缺失则安装；同版本同内容幂等；同版本异内容保留本机并提示；本机更新时不降级。
    public func activateBundledIfNeeded(from sourceURL: URL) {
        guard let info = inspectManifest(at: sourceURL) else {
            startupWarnings.append("内置包 \(sourceURL.lastPathComponent) 清单无法读取")
            return
        }
        let manifest = info.manifest
        if let current = activationRows(status: "active").first(where: { $0.packId == manifest.packId }) {
            let order = PackManager.compareVersions(manifest.packVersion, current.packVersion)
            if order < 0 { return }
            if order == 0 {
                if current.manifestSha != info.sha {
                    startupWarnings.append("内置包 \(manifest.packId) \(manifest.packVersion) 与本机同版本内容不同，已保留本机版本")
                    return
                }
                if verifiedSnapshot(current) != nil { return }
            }
        }
        do {
            _ = try installPack(from: sourceURL)
        } catch {
            startupWarnings.append("内置包 \(manifest.packId) 安装失败：\(error.localizedDescription)")
        }
    }

    private func loadPack(_ row: PackActivationRow) -> LoadedPack? {
        let dir = root.appendingPathComponent(row.installPath, isDirectory: true)
        let dbURL = dir.appendingPathComponent(PackFormat.databaseName)
        guard fm.fileExists(atPath: dbURL.path) else { return nil }
        guard let db = try? ContentDatabase(databaseURL: dbURL, mediaRoot: dir) else { return nil }
        guard db.info.packId == row.packId, db.info.packVersion == row.packVersion,
              (try? db.integrityCheck()) == true else { return nil }
        return LoadedPack(activation: row, database: db)
    }

    /// 离线检查、复用同版快照和手动回退共用的磁盘校验。
    func verifiedSnapshot(_ row: PackActivationRow) -> LoadedPack? {
        guard let pack = loadPack(row) else { return nil }
        let dir = pack.database.mediaRoot
        guard let data = try? Data(contentsOf: dir.appendingPathComponent(PackFormat.manifestName)),
              Hashing.sha256Hex(data) == row.manifestSha,
              let manifest = JSONCoding.decode(PackManifest.self, from: data),
              manifest.packId == row.packId, manifest.packVersion == row.packVersion,
              let media = try? pack.database.allMedia() else { return nil }
        let paths = Set(manifest.files.filter { $0.kind == "media" }.map { $0.path })
        guard media.allSatisfy({ paths.contains($0.relPath) }) else { return nil }
        for entry in manifest.files {
            guard Self.isSafeRelativePath(entry.path),
                  Hashing.sha256Hex(ofFileAt: dir.appendingPathComponent(entry.path)) == entry.sha256 else { return nil }
        }
        return pack
    }

    // MARK: - Install

    public static let builtinPackId = "B01"
    public static let builtinDictionaryPackId = "VOCAB-CORE"
    public static let builtinPlusPackId = "VOCAB-PLUS"
    public static let week1PackId = "WEEK1"
    public static let v2PreviewPackId = "EOS2-PREVIEW"
    public static let clientVersion = "2.1.0"

    @discardableResult
    public func installPack(from sourceURL: URL) throws -> PackInstallResult {
        try installPack(from: sourceURL, forceRepair: false)
    }

    private func installPack(from sourceURL: URL, forceRepair: Bool) throws -> PackInstallResult {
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
        let resourceType = manifest.resourceType ?? PackFormat.resourceTypeCourse
        guard resourceType == PackFormat.resourceTypeCourse || resourceType == PackFormat.resourceTypeDictionary else {
            throw PackError.invalidManifest("未识别的资源类型：\(resourceType)")
        }
        if manifest.formatVersion >= 2 && manifest.resourceType == nil {
            throw PackError.invalidManifest("格式 2 课包必须声明 resourceType")
        }
        if manifest.formatVersion < 2 && resourceType != PackFormat.resourceTypeCourse {
            throw PackError.invalidManifest("仅格式 2 支持词典资源包")
        }
        // 客户端版本兼容
        if PackManager.compareVersions(PackManager.clientVersion, manifest.minClientVersion) < 0 {
            throw PackError.clientTooOld(required: manifest.minClientVersion)
        }
        // 依赖包
        let activePackIDs = Set(catalog.packs.map { $0.activation.packId })
        for dep in manifest.requiredPacks where dep != manifest.packId && !activePackIDs.contains(dep) {
            throw PackError.missingDependency(dep)
        }

        // 路径与哈希校验
        var mediaFiles: [String: ManifestFile] = [:]
        var totalBytes: Int64 = 0
        for file in manifest.files {
            guard PackManager.isSafeRelativePath(file.path) else { throw PackError.unsafePath(file.path) }
            guard mediaFiles[file.path] == nil else {
                throw PackError.invalidManifest("清单路径重复：\(file.path)")
            }
            let fileURL = extracted.appendingPathComponent(file.path)
            guard fm.fileExists(atPath: fileURL.path) else { throw PackError.missingFile(file.path) }
            let attrs = try fm.attributesOfItem(atPath: fileURL.path)
            let size = (attrs[.size] as? NSNumber)?.intValue ?? 0
            if size != file.bytes { throw PackError.hashMismatch(file.path) }
            let sha = Hashing.sha256Hex(ofFileAt: fileURL) ?? ""
            if sha != file.sha256 { throw PackError.hashMismatch(file.path) }
            totalBytes += Int64(file.bytes)
            mediaFiles[file.path] = file
        }
        guard mediaFiles[PackFormat.contentName]?.kind == "content" else {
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
            guard mediaFiles[media.relPath]?.kind == "media" else {
                throw PackError.invalidManifest("音频未经清单校验：\(media.relPath)")
            }
        }
        let issues = PackBuilder.validate(content, resourceType: resourceType, availableMediaRelPaths: Set(mediaFiles.keys))
        guard issues.isEmpty else { throw PackError.validationFailed(issues) }

        // 空的主题目录不能替换课程。独立词典等非 Bxx 资源不受此限制。
        if resourceType == PackFormat.resourceTypeCourse, manifest.packId.range(of: "^B[0-9]{2}$", options: .regularExpression) != nil {
            let lessons = content.lessons.filter { $0.courseId == manifest.packId && $0.installed }
            let checked = Set(content.questions.filter {
                $0.status == "published" && $0.variantRole == "check"
            }.map { $0.lessonId })
            guard content.courses.contains(where: { $0.id == manifest.packId && $0.installed }),
                  !lessons.isEmpty, lessons.allSatisfy({ checked.contains($0.id) }) else {
                throw PackError.validationFailed(["主题缺少可用课时或正式检查题"])
            }
        }
        let sha = Hashing.sha256Hex(manifestData)
        // 空间检查（展开资源 + 新库），在版本比较之前完成
        let estimatedAdditional = totalBytes + Int64(max(contentData.count * 2, 1_000_000))
        let available = PackManager.availableCapacity(at: root)
        if available > 0 && available < estimatedAdditional {
            throw PackError.spaceInsufficient(requiredBytes: estimatedAdditional, availableBytes: available)
        }
        if let current = activationRows(status: "active").first(where: { $0.packId == manifest.packId }) {
            let order = PackManager.compareVersions(manifest.packVersion, current.packVersion)
            if order < 0 {
                throw PackError.versionDowngrade(packId: manifest.packId, current: current.packVersion, incoming: manifest.packVersion)
            }
            if order == 0 {
                if current.manifestSha != sha {
                    throw PackError.sameVersionConflict(packId: manifest.packId, version: manifest.packVersion)
                }
                if !forceRepair, verifiedSnapshot(current) != nil {
                    return PackInstallResult(packId: current.packId, packVersion: current.packVersion,
                        generation: current.generation, title: manifest.title, note: "本机已安装相同课包")
                }
            }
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
            let conflicts = try vocabularyConflicts(newDB: verifyDB, packId: manifest.packId)
            if !conflicts.isEmpty { throw PackError.validationFailed(conflicts) }

            let relPath = "packs/\(dirName)"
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

    /// 词典与既有包同 ID 时必须语义一致；冲突时拒绝激活，保留旧包。
    private func vocabularyConflicts(newDB: ContentDatabase, packId: String) throws -> [String] {
        let incoming = try newDB.allWordEntries()
        var existingByID: [String: WordEntry] = [:]
        var existingByMeaning: [String: WordEntry] = [:]
        for pack in catalog.packs where pack.activation.packId != packId {
            guard let entries = try? pack.database.allWordEntries() else { continue }
            for entry in entries {
                if existingByID[entry.id] == nil { existingByID[entry.id] = entry }
                for meaning in entry.meanings where existingByMeaning[meaning.id] == nil {
                    existingByMeaning[meaning.id] = entry
                }
            }
        }
        var issues: [String] = []
        for entry in incoming {
            if let old = existingByID[entry.id] {
                if WordNormalizer.normalize(old.lemma) != WordNormalizer.normalize(entry.lemma) {
                    issues.append("词条 \(entry.id) 与已装包 \(old.sourcePackIds.joined(separator: ",")) 同 ID 异形：\(old.lemma) / \(entry.lemma)")
                }
                let oldMeanings = Dictionary(uniqueKeysWithValues: old.meanings.map { ($0.id, $0) })
                for meaning in entry.meanings {
                    if let oldMeaning = oldMeanings[meaning.id],
                       (oldMeaning.cn != meaning.cn || (oldMeaning.pos != meaning.pos && !oldMeaning.pos.isEmpty && !meaning.pos.isEmpty)) {
                        issues.append("词义 \(meaning.id) 与已装包 \(old.sourcePackIds.joined(separator: ",")) 语义冲突")
                    }
                }
            }
            for meaning in entry.meanings {
                if let old = existingByMeaning[meaning.id], old.id != entry.id {
                    issues.append("词义 \(meaning.id) 已属于词条 \(old.id)，与 \(entry.id) 冲突")
                }
            }
        }
        var unique: [String] = []
        for i in issues where !unique.contains(i) { unique.append(i) }
        return unique
    }

    @discardableResult
    public func reinstallBuiltin(from builtinZipURL: URL) throws -> PackInstallResult {
        try installPack(from: builtinZipURL, forceRepair: true)
    }

    /// 回退到上一个完整版本；个人学习记录不受影响。
    @discardableResult
    public func rollbackLast(packId: String, silent: Bool = false) -> PackInstallResult? {
        let rows = activationRows()
        guard let active = rows.first(where: { $0.packId == packId && $0.status == "active" }),
              let previous = rows.first(where: { $0.packId == packId && $0.status == "previous" }) else {
            return nil
        }
        guard verifiedSnapshot(previous) != nil else { return nil }
        let now = Date().timeIntervalSince1970
        do {
            try userDB.queue.write { db in
                try db.execute(sql: "UPDATE pack_activation SET status = 'previous', activated_at = ? WHERE id = ? AND status = 'active'", arguments: [now, active.id])
                guard db.changesCount == 1 else { throw PackManagerError.noActivePack }
                try db.execute(sql: "UPDATE pack_activation SET status = 'active', activated_at = ? WHERE id = ? AND status = 'previous'", arguments: [now, previous.id])
                guard db.changesCount == 1 else { throw PackManagerError.noActivePack }
            }
        } catch {
            return nil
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
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            let msg = String(data: data, encoding: .utf8) ?? "ditto 退出码 \(process.terminationStatus)"
            throw PackManagerError.extractFailed(msg)
        }
    }

    public static func isSafeRelativePath(_ path: String) -> Bool {
        guard !path.isEmpty, !path.hasPrefix("/"), !path.contains("\\") else { return false }
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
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
