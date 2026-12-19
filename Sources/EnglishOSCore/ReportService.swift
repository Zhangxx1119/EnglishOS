import Foundation
import GRDB

public struct SkillReport: Identifiable, Equatable, Sendable {
    public var ability: Ability
    public var independent: Int
    public var assisted: Int
    public var retry: Int
    public var notEvaluated: Int
    public var id: String { ability.rawValue }
    public var valid: Int { independent + assisted + retry }
    public var hasSamples: Bool { valid > 0 }
    /// 少于 5 个有效样本只显示次数，不计算比例。
    public var showsRate: Bool { valid >= 5 }
    public var independenceRateText: String? {
        guard showsRate else { return nil }
        return "\(independent)/\(valid)"
    }
}

public struct ReportEvidence: Identifiable, Equatable, Sendable {
    public var id: String
    public var attemptId: String
    public var questionId: String
    public var lessonId: String
    public var title: String
    public var lessonLabel: String
    public var ability: Ability
    public var classification: Classification
    public var originalClassification: Classification
    public var day: String
    public var submittedAt: Double
    public var helpKinds: [String]
    public var disputed: Bool
    public var answerKind: String
    public var points: [InfoPointResult]
    public var headline: String
    public var questionKind: QuestionKind?
}

public struct WeeklyReport: Equatable, Sendable {
    public var fromDay: String
    public var toDay: String
    public var filterLabel: String
    public var skills: [SkillReport]
    public var speakingFootnote: String?
    public var headline: String
    public var body: String
    public var totalValid: Int
    public var totalNotEvaluated: Int
    public var evidences: [ReportEvidence]
    public var nextAction: NextTask?
    public var nextActionAbility: Ability?
}

public enum ReportService {
    public static func weeklyReport(learning: LearningService, catalog: ContentCatalog, days: Int? = 7, difficulty: String? = "basic", now: Date = Date()) -> WeeklyReport {
        let today = DayClock.dayKey(for: now)
        let fromDay = days.map { DayClock.addDays(-($0 - 1), to: today) } ?? "0000-01-01"
        var records = learning.formalRecords(fromDay: (days == nil ? nil : fromDay), toDay: today)
        if let difficulty {
            records = records.filter { $0.difficulty == difficulty }
        }

        var counts: [Ability: [Classification: Int]] = [:]
        var evidences: [ReportEvidence] = []
        var speakingNotEvaluated = 0
        for rec in records {
            let original = rec.classification ?? .notEvaluated
            let effective: Classification = rec.disputed ? .notEvaluated : original
            counts[rec.ability, default: [:]][effective, default: 0] += 1
            let question = catalog.question(id: rec.questionId)
            let lesson = catalog.lesson(id: rec.lessonId)
            let eval = learning.activeEvaluation(attemptId: rec.attemptId)
            let title: String
            if let q = question, !q.stem.isEmpty { title = q.stem }
            else if let q = question, let task = q.payload.taskZh, !task.isEmpty { title = task }
            else { title = lesson?.title ?? rec.lessonId }
            let lessonLabel = lesson.map { "\($0.id) / \($0.title)" } ?? rec.lessonId
            evidences.append(ReportEvidence(
                id: rec.attemptId, attemptId: rec.attemptId, questionId: rec.questionId, lessonId: rec.lessonId,
                title: title, lessonLabel: lessonLabel, ability: rec.ability, classification: effective, originalClassification: original,
                day: rec.localDay, submittedAt: rec.submittedAt ?? 0, helpKinds: rec.helpKinds.map { $0.displayName }, disputed: rec.disputed,
                answerKind: rec.answerKind, points: eval?.points ?? [], headline: eval?.headline ?? "", questionKind: question?.kind
            ))
            if rec.ability == .speaking && effective == .notEvaluated && !rec.disputed {
                if rec.selfAssessed || rec.deviceFailure {
                    speakingNotEvaluated += 1
                }
            }
        }
        evidences.sort { $0.submittedAt > $1.submittedAt }

        let skills: [SkillReport] = Ability.reportSkills.map { ability in
            let c = counts[ability] ?? [:]
            return SkillReport(ability: ability, independent: c[.independent] ?? 0, assisted: c[.assisted] ?? 0, retry: c[.retry] ?? 0, notEvaluated: c[.notEvaluated] ?? 0)
        }
        let totalValid = skills.reduce(0) { $0 + $1.valid }
        let totalNotEvaluated = skills.reduce(0) { $0 + $1.notEvaluated }

        let speakingFootnote: String? = speakingNotEvaluated > 0 ? "有 \(speakingNotEvaluated) 次录音没有听清，未计入口语成绩。" : nil
        let difficultyLabel = difficulty == nil ? "全部难度" : "基础难度"
        let rangeLabel = days.map { "过去 \($0) 天" } ?? "全部记录"
        let filterLabel = "\(rangeLabel) · \(difficultyLabel) · 只看新的检查题"

        // 洞察：先肯定能独立完成的，再给出与实际推荐一致的下一步
        let mastery = learning.allMasteryRows()
        let intentMastery = mastery.filter { $0.targetKind == "intent" }
        let positive = records.reversed().first(where: { ($0.classification == .independent) && !$0.disputed })
        var headline: String
        var body: String
        var nextAbility: Ability?

        func weakTitle(forKnowledgePointId id: String?, in rows: [MasteryRow]) -> String? {
            guard let id else { return nil }
            guard let row = rows.first(where: { $0.targetId == id && ($0.level == .needsRetrain || $0.level == .needsHelp) }) else { return nil }
            return catalog.knowledgePoint(id: row.targetId)?.title
        }

        if totalValid == 0 {
            headline = "还没有本周的有效检查记录。"
            body = "先用 5 分钟完成一次听力练习，系统会按能力分别记录。"
            nextAbility = .listening
        } else {
            if let pos = positive, let kp = catalog.knowledgePoint(id: pos.knowledgePointId) {
                headline = "你能独立完成「\(kp.title)」了。"
            } else {
                headline = "先看分项记录：每次检查按能力单独入账。"
            }
            let weakAbilities = skills.filter { $0.retry + $0.assisted > 0 }.sorted { ($0.retry * 2 + $0.assisted) > ($1.retry * 2 + $1.assisted) }
            if let weak = weakAbilities.first {
                nextAbility = weak.ability
            } else if let unassessed = skills.first(where: { $0.valid == 0 }) {
                nextAbility = unassessed.ability
            }
            if let weakmastery = intentMastery.first(where: { $0.level == .needsRetrain || $0.level == .needsHelp }), let ab = Ability(rawValue: weakmastery.ability) {
                nextAbility = ab
            }
            let candidate = nextAbility.flatMap { learning.suggestedTask(for: $0, catalog: catalog) }
                ?? learning.suggestedTask(for: .speaking, catalog: catalog)
                ?? learning.suggestedTask(for: .listening, catalog: catalog)
            if let task = candidate, let ab = nextAbility ?? task.ability {
                let taskKP = task.questionId.flatMap { catalog.question(id: $0)?.knowledgePointId }
                if task.isPracticeRefresher {
                    body = "下一步，练一次「\(ab.reportLabel)」：当前新材料已用完，先做复练巩固。"
                } else if let kpTitle = weakTitle(forKnowledgePointId: taskKP, in: intentMastery) {
                    body = "下一步，先练「\(kpTitle)」，换一条新材料再试一次。"
                } else {
                    var title = task.title.trimmingCharacters(in: .whitespacesAndNewlines)
                    let endings = ["。", "？", "！", "?", "!"]
                    if !endings.contains(where: { title.hasSuffix($0) }) { title += "。" }
                    body = "下一步，练一次「\(ab.reportLabel)」：\(title)"
                }
            } else {
                body = "继续保持：到期复习会自动排进今天。"
            }
        }
        let action = nextAbility.flatMap { learning.suggestedTask(for: $0, catalog: catalog) } ?? learning.suggestedTask(for: .speaking, catalog: catalog) ?? learning.suggestedTask(for: .listening, catalog: catalog)

        return WeeklyReport(
            fromDay: fromDay, toDay: today, filterLabel: filterLabel, skills: skills, speakingFootnote: speakingFootnote,
            headline: headline, body: body, totalValid: totalValid, totalNotEvaluated: totalNotEvaluated,
            evidences: evidences, nextAction: action, nextActionAbility: nextAbility
        )
    }

    public static func evidence(learning: LearningService, catalog: ContentCatalog, for ability: Ability, days: Int? = 7, difficulty: String? = "basic", now: Date = Date()) -> [ReportEvidence] {
        weeklyReport(learning: learning, catalog: catalog, days: days, difficulty: difficulty, now: now).evidences.filter { $0.ability == ability }
    }
}
