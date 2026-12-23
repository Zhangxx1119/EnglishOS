import Foundation

public enum OfflineItemStatus: String, Equatable, Sendable {
    case ready
    case needsRepair
    case notInstalled
    case optional
}

public struct OfflineItem: Identifiable, Equatable, Sendable {
    public var id: String
    public var title: String
    public var detail: String
    public var status: OfflineItemStatus
    public var symbol: String
}

public struct OfflineReadiness: Equatable, Sendable {
    public var headline: String
    public var bannerTitle: String
    public var bannerDetail: String
    public var bannerIsWarning: Bool
    public var items: [OfflineItem]
    public var missingRequiredCount: Int
    public var availableBytes: Int64
    public var usedBytes: Int64
    public var installedTopicCount: Int
    public var totalTopicCount: Int
    public var planDays: Int
}

/// 出行前离线检查：展开未来课程与到期复习所需的词条、音频、题目与反馈，逐项校验实物。
public enum OfflineChecker {
    public static func check(catalog: ContentCatalog, learning: LearningService, packs: PackManager, aiReady: Bool, aiDetail: String, planDays: Int = 7, now: Date = Date()) -> OfflineReadiness {
        let today = DayClock.dayKey(for: now)
        let horizon = DayClock.addDays(planDays - 1, to: today)
        var items: [OfflineItem] = []
        var missingRequired = 0
        var firstIssue: String?

        let courses = catalog.courseList()
        let installed = courses.filter { $0.installed }
        let previewPack = packs.activationRows(status: "active").first { $0.packId == PackManager.v2PreviewPackId }
        let previewDatabase = catalog.packs.first { $0.activation.packId == PackManager.v2PreviewPackId }?.database
        let previewCourses = Set(((try? previewDatabase?.courseList()) ?? []).map(\.id))
        for course in installed where !previewCourses.contains(course.id) {
            var issues: [String] = []
            let lessons = course.lessons.filter { $0.installed }
            if lessons.isEmpty { issues.append("没有可用课时") }
            for lesson in lessons {
                for item in lesson.teaching {
                    if let audioId = item.audioId, catalog.mediaFileURL(id: audioId) == nil {
                        issues.append("\(lesson.id) 教学音频缺失")
                    }
                }
                let questions = catalog.questions(lessonId: lesson.id)
                if questions.isEmpty {
                    issues.append("\(lesson.id) 缺检查题")
                }
                for q in questions {
                    if let audioId = q.payload.audioId, catalog.mediaFileURL(id: audioId) == nil {
                        issues.append("\(lesson.id) 听力音频缺失")
                    }
                    for board in q.payload.board ?? [] {
                        if let audioId = board.audioId, catalog.mediaFileURL(id: audioId) == nil {
                            issues.append("\(lesson.id) 示范音频缺失")
                        }
                    }
                }
            }
            var uniqueIssues: [String] = []
            for i in issues where !uniqueIssues.contains(i) { uniqueIssues.append(i) }
            if uniqueIssues.isEmpty {
                let coreCount = lessons.filter { !$0.isComprehensive }.count
                let hasComp = lessons.contains { $0.isComprehensive }
                let detail: String
                if lessons.count < course.lessons.count {
                    detail = "已安装 \(lessons.count)/\(course.lessons.count) 个课时，未安装的课时暂不可用"
                } else {
                    detail = hasComp ? "\(coreCount) 节课和综合任务均可使用" : "\(lessons.count) 个课时均可使用"
                }
                items.append(OfflineItem(id: "course_\(course.id)", title: "\(course.id) \(course.title)", detail: detail, status: .ready, symbol: "checkmark"))
            } else {
                missingRequired += 1
                let detail = uniqueIssues.prefix(2).joined(separator: "、") + "，其他内容可用"
                if firstIssue == nil { firstIssue = "\(course.id) 的\(uniqueIssues[0])" }
                items.append(OfflineItem(id: "course_\(course.id)", title: "\(course.id) \(course.title)", detail: detail, status: .needsRepair, symbol: "exclamationmark.circle"))
            }
        }

        // 编辑预览不要求正式检查题；使用与 PackManager 修复/回退一致的哈希校验。
        if let previewPack {
            let intact = packs.verifiedSnapshot(previewPack) != nil
            if !intact {
                missingRequired += 1
                if firstIssue == nil { firstIssue = "2.0 预览包文件缺失或损坏" }
            }
            let detail = intact ? "预览包文件与音频已校验，仅供编辑预览" : "文件缺失或校验失败，可重新导入 2.0 预览包修复"
            items.append(OfflineItem(id: "v2_preview", title: "2.0 编辑预览", detail: detail,
                                     status: intact ? .ready : .needsRepair, symbol: intact ? "checkmark" : "exclamationmark.circle"))
        }

        // 未安装主题：给出下一个主题与汇总行
        let uninstalled = courses.filter { !$0.installed && $0.kind == "core" }
        if let next = uninstalled.first {
            items.append(OfflineItem(id: "course_\(next.id)", title: "\(next.id) \(next.title)", detail: "尚未安装 · 可从本地资源包导入", status: .notInstalled, symbol: "arrow.down.circle"))
            if uninstalled.count > 1 {
                items.append(OfflineItem(id: "course_more", title: "其余 \(uninstalled.count - 1) 个主题", detail: "\(uninstalled[1].id)–\(uninstalled.last?.id ?? "") 未安装，可按需导入", status: .notInstalled, symbol: "shippingbox"))
            }
        }

        // 本地词库包：纯词典包不增加课程数，但缺失媒体不能误报为可离线
        let dictionaryPacks = catalog.packs.filter { $0.database.info.resourceType == PackFormat.resourceTypeDictionary }
        if !dictionaryPacks.isEmpty {
            var dictIssues: [String] = []
            var wordCount = 0
            var packCounts: [String] = []
            for pack in dictionaryPacks {
                let entries = (try? pack.database.allWordEntries()) ?? []
                wordCount += entries.count
                packCounts.append("\(pack.activation.packId) \(entries.count)")
                if entries.isEmpty { dictIssues.append("\(pack.activation.packId) 没有词条") }
                for media in (try? pack.database.allMedia()) ?? [] {
                    if !FileManager.default.fileExists(atPath: pack.database.mediaRoot.appendingPathComponent(media.relPath).path) {
                        dictIssues.append("\(pack.activation.packId) 缺少 \(media.relPath)")
                    }
                }
            }
            if dictIssues.isEmpty {
                items.append(OfflineItem(id: "dictionary", title: "本地词库", detail: "\(dictionaryPacks.count) 个词典包（\(packCounts.joined(separator: " + "))）、\(wordCount) 个词条与音频齐全", status: .ready, symbol: "checkmark"))
            } else {
                missingRequired += 1
                if firstIssue == nil { firstIssue = dictIssues[0] }
                items.append(OfflineItem(id: "dictionary", title: "本地词库", detail: dictIssues.prefix(2).joined(separator: "、") + "，可重新导入词典包修复", status: .needsRepair, symbol: "exclamationmark.circle"))
            }
        }

        // 首周课程：独立 WEEK1 资源包，检查卡片、听辨、复测与配音完整性
        if let week1db = catalog.week1Database {
            let lessons = catalog.week1Lessons()
            let cards = catalog.week1Cards()
            let listening = catalog.week1Listening()
            let transfers = catalog.week1Transfers()
            var week1Issues: [String] = []
            if lessons.isEmpty || cards.isEmpty || listening.isEmpty || transfers.isEmpty {
                week1Issues.append("首周课程数据不完整")
            }
            for media in (try? week1db.allMedia()) ?? [] {
                if !FileManager.default.fileExists(atPath: week1db.mediaRoot.appendingPathComponent(media.relPath).path) {
                    week1Issues.append("缺少 \(media.relPath)")
                }
            }
            if week1Issues.isEmpty {
                items.append(OfflineItem(id: "week1", title: "首周词汇课程", detail: "\(lessons.count) 天 · \(cards.count) 张卡 · \(listening.count) 条听辨 · \(transfers.count) 组复测与配音齐全", status: .ready, symbol: "checkmark"))
                var wordAudioReady = 0
                var exampleAudioReady = 0
                for card in cards {
                    if let entry = catalog.wordEntry(id: card.wordId),
                       let audioId = entry.audioId, catalog.mediaFileURL(id: audioId) != nil {
                        wordAudioReady += 1
                    }
                    if let exampleId = card.exampleAudioId, catalog.mediaFileURL(id: exampleId) != nil {
                        exampleAudioReady += 1
                    }
                }
                let missingWords = max(0, cards.count - wordAudioReady)
                if missingWords == 0 && exampleAudioReady == cards.count {
                    items.append(OfflineItem(id: "week1_audio", title: "首周词头与例句发音", detail: "词头 \(wordAudioReady)/\(cards.count) · 例句 \(exampleAudioReady)/\(cards.count) 均可播放（分别计数）", status: .ready, symbol: "checkmark"))
                } else {
                    items.append(OfflineItem(id: "week1_audio", title: "首周词头与例句发音", detail: "词头 \(wordAudioReady)/\(cards.count) · 例句 \(exampleAudioReady)/\(cards.count)（分别计数）；缺少 \(missingWords) 个词头发音，可在资源中心按来源课包补装 B02–B08/B15", status: .optional, symbol: "info.circle"))
                }
            } else {
                missingRequired += 1
                if firstIssue == nil { firstIssue = "首周课程的\(week1Issues[0])" }
                items.append(OfflineItem(id: "week1", title: "首周词汇课程", detail: "\(week1Issues.prefix(2).joined(separator: "、"))，可重新导入首周课程包修复", status: .needsRepair, symbol: "exclamationmark.circle"))
            }
        }

        // 本周复习
        let weekTasks = learning.activeReviewTasks().filter { $0.dueDay <= horizon }
        var reviewReady = 0
        var reviewMissing = 0
        for task in weekTasks {
            if task.targetKind == "word_meaning" {
                if let entry = catalog.entry(containingMeaningId: task.targetId) {
                    if task.ability == Ability.listening.rawValue {
                        if let audioId = entry.audioId, catalog.mediaFileURL(id: audioId) != nil {
                            reviewReady += 1
                        } else {
                            reviewMissing += 1
                        }
                    } else {
                        reviewReady += 1
                    }
                } else {
                    reviewMissing += 1
                }
                continue
            }
            if task.targetKind == "word" {
                if task.targetId.hasPrefix("uw.") {
                    if let word = WordbookService(userDB: learning.userDB).userWord(wordId: task.targetId),
                       !word.meaning.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        reviewReady += 1
                    } else {
                        reviewMissing += 1
                    }
                    continue
                }
                guard let word = catalog.wordEntry(id: task.targetId),
                      !word.meanings.isEmpty else {
                    reviewMissing += 1
                    continue
                }
                if let audioID = word.audioId, catalog.mediaFileURL(id: audioID) == nil {
                    reviewMissing += 1
                } else {
                    reviewReady += 1
                }
                continue
            }
            guard let kpId = task.knowledgePointId, catalog.knowledgePoint(id: kpId) != nil,
                  let lesson = catalog.lesson(id: task.lessonId ?? "") ?? catalog.lesson(id: catalog.knowledgePoint(id: kpId)?.lessonId ?? ""), lesson.installed else {
                reviewMissing += 1
                continue
            }
            let resolved = learning.resolveReviewTask(task, today: today, catalog: catalog)
            if resolved != nil { reviewReady += 1 } else { reviewMissing += 1 }
        }
        if reviewMissing > 0 {
            missingRequired += 1
            if firstIssue == nil { firstIssue = "\(reviewMissing) 个复习项目的课包材料" }
            items.append(OfflineItem(id: "reviews", title: "本周复习", detail: "\(reviewMissing) 个复习项目缺少课包材料，补齐后恢复", status: .needsRepair, symbol: "exclamationmark.circle"))
        } else {
            let detail = weekTasks.isEmpty ? "未来 \(planDays) 天暂无到期复习" : "\(reviewReady) 个复习项目所需的材料已就绪"
            items.append(OfflineItem(id: "reviews", title: "本周复习", detail: detail, status: .ready, symbol: "checkmark"))
        }

        // 本机 AI：单独显示，不影响课包完整性
        items.append(OfflineItem(id: "ai", title: "本机 AI", detail: aiDetail, status: aiReady ? .ready : .optional, symbol: aiReady ? "checkmark" : "info.circle"))

        let statusWord = { (s: OfflineItemStatus) -> String in
            switch s {
            case .ready: return "已就绪"
            case .needsRepair: return "需修复"
            case .notInstalled: return "未安装"
            case .optional: return "可选"
            }
        }
        _ = statusWord

        let bannerTitle: String
        let bannerDetail: String
        if missingRequired == 0 {
            bannerTitle = "已装课程和复习材料齐全"
            bannerDetail = "断网也能继续学习、查词、交卷和按计划复习。"
        } else {
            bannerTitle = "还缺 \(missingRequired) 项离线材料"
            bannerDetail = "不影响已就绪的课程。请从磁盘补齐：\(firstIssue ?? "缺失内容")。"
        }

        return OfflineReadiness(
            headline: "接下来 \(planDays) 天，离线能学吗？",
            bannerTitle: bannerTitle, bannerDetail: bannerDetail, bannerIsWarning: missingRequired > 0,
            items: items, missingRequiredCount: missingRequired,
            availableBytes: PackManager.availableCapacity(at: packs.root),
            usedBytes: packs.diskUsageBytes(),
            installedTopicCount: installed.count, totalTopicCount: courses.count, planDays: planDays
        )
    }
}
