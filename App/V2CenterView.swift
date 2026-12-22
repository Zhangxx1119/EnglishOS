import SwiftUI
import EnglishOSCore

enum V2CenterTab: String, CaseIterable, Identifiable {
    case history, mistakes, favorites, notes, weak, skills, review
    var id: String { rawValue }
    var title: String {
        switch self {
        case .history: return "练习记录"
        case .mistakes: return "复习与错题"
        case .favorites: return "收藏"
        case .notes: return "笔记"
        case .weak: return "薄弱项"
        case .skills: return "分项能力"
        case .review: return "智能复习"
        }
    }
}

/// 学习中心：只读投影，不产生新成绩。
struct V2CenterView: View {
    @EnvironmentObject var store: AppStore
    private var tab: V2CenterTab { store.v2CenterTab }

    var body: some View {
        V2Page(title: "学习中心", subtitle: "历史、错题、收藏笔记、薄弱项、分项能力与智能复习；全部来自本机记录。") {
            recentSkills
            overview
            VStack(alignment: .leading, spacing: 20) {
                V2Wrap {
                    ForEach([V2CenterTab.history, .mistakes, .favorites, .notes]) { item in
                        Button(item.title) { store.v2CenterTab = item }.buttonStyle(V2FilterStyle(selected: tab == item))
                    }
                }
                content
                HStack { Button("回到今日") { store.selectV2Section(.today) }; Button("换场景自测") { store.startV2Practice("u02.x01") }; Button("起点自测") { store.navigate(to: .v2Placement) } }.buttonStyle(SecondaryButtonStyle())
            }.cardStyle(padding: 24)
            DisclosureGroup("分项证据与智能复习") {
                V2Wrap {
                    ForEach([V2CenterTab.weak, .skills, .review]) { item in Button(item.title) { store.v2CenterTab = item }.buttonStyle(LinkButtonStyle()) }
                }.padding(.vertical, 12)
                exposures
            }.font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
        }
    }

    private var recentSkills: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack { Text("分项练习").font(Theme.sectionFont); Spacer(); StatusBadge(text: "本地档案", foreground: Theme.textSecondary, background: Theme.cardMuted) }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(Ability.reportSkills, id: \.self) { ability in
                    let row = store.v2History().first { $0.ability == ability }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack { Text(ability.masteryLabel).fontWeight(.semibold); Spacer(); Text(row?.classification?.displayName ?? "暂无记录").font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                        Text(row?.stem ?? "完成对应练习后，这里会显示实际结果。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary).lineLimit(2)
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            Text("听懂选项、口语自评与独立表达分开记录。完成不等于掌握。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
        }.cardStyle(padding: 24)
    }

    private var overview: some View {
        HStack(spacing: 16) {
            metric("累计提交", "\(store.v2History(limit: 200).count)")
            metric("待复练", "\(store.v2Mistakes().count)")
            metric("练过的场景", "\(store.v2?.curriculum.scenes.filter { store.v2SceneProgress(for: $0.id)?.finished == true }.count ?? 0)")
        }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text(title)
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    @ViewBuilder
    private var content: some View {
        switch tab {
        case .history: historyList
        case .mistakes: mistakeList
        case .favorites: favoritesList
        case .notes: notesList
        case .weak: weakList
        case .skills: skillsList
        case .review: reviewList
        }
    }

    private var historyList: some View {
        let rows = store.v2History()
        return VStack(alignment: .leading, spacing: 10) {
            if rows.isEmpty {
                empty("还没有已提交的作答。")
            } else {
                ForEach(rows) { row in
                    V2HistoryRowView(row: row)
                }
            }
        }
    }

    private var mistakeList: some View {
        let rows = store.v2Mistakes()
        return VStack(alignment: .leading, spacing: 10) {
            Text("待复练 \(rows.count) 条")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if rows.isEmpty {
                empty("没有待复练的题目。")
            } else {
                ForEach(rows) { row in
                    V2HistoryRowView(row: row, offersVariant: true)
                }
            }
            if !store.v2ReviewQueue().isEmpty { reviewList }
        }
    }

    private var favoritesList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("收藏 \(store.favorites.count) 条 · 笔记 \(store.vocabularyNotes.count) 条")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if store.favorites.isEmpty && store.vocabularyNotes.isEmpty {
                empty("还没有收藏或笔记。")
            }
            ForEach(store.favorites) { fav in
                Button { store.navigate(to: .dictionary(query: fav.title)); store.dictionarySelectMeaning(fav.refId) } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(fav.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Text(fav.subtitle)
                                .font(Theme.captionFont)
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer(minLength: 0)
                        Text(formatDate(fav.createdAt))
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textTertiary)
                    }
                    .padding(14)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var notesList: some View {
        VStack(alignment: .leading, spacing: 14) {
            if store.vocabularyNotes.isEmpty { empty("还没有笔记。可以在词条页面写下自己的提示。") }
            ForEach(store.vocabularyNotes) { note in
                VStack(alignment: .leading, spacing: 4) {
                    Text(note.body)
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("词义 \(note.meaningId) · \(formatDate(note.updatedAt))")
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.textTertiary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private var weakList: some View {
        let rows = store.v2ObjectiveProgress
            .sorted { ($0.retry * 2 + $0.assisted, $0.attempts) > ($1.retry * 2 + $1.assisted, $1.attempts) }
            .map { (id: "\($0.objectiveID)|\($0.family)", row: $0) }
        return VStack(alignment: .leading, spacing: 10) {
            Text("按待复练与辅助完成排序")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if rows.isEmpty {
                empty("2.0 步骤还没有已提交的作答。")
            } else {
                ForEach(rows, id: \.id) { item in
                    let row = item.row
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(row.objectiveID)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Text("题族 \(row.family) · 最近提交 \(formatDate(row.lastSubmittedAt))")
                                .font(Theme.captionFont)
                                .foregroundStyle(Theme.textTertiary)
                        }
                        Spacer(minLength: 8)
                        StatusBadge(text: "独立 \(row.independent)", foreground: Theme.greenText, background: Theme.greenSoft)
                        StatusBadge(text: "辅助 \(row.assisted)", foreground: Theme.accent, background: Theme.mintSoft)
                        StatusBadge(text: "待复练 \(row.retry)", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                    .padding(14)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
                }
            }
        }
    }

    private var skillsList: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let report = store.report {
                Text("\(report.filterLabel) · \(report.fromDay) 至 \(report.toDay)")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Text(report.headline)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(report.skills) { skill in
                    HStack(spacing: 12) {
                        Image(systemName: skill.ability.symbolName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(width: 22)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(skill.ability.reportLabel)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                            Text("独立 \(skill.independent) · 辅助 \(skill.assisted) · 待复练 \(skill.retry) · 未评估 \(skill.notEvaluated)")
                                .font(Theme.captionFont)
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer(minLength: 8)
                        if let rate = skill.independenceRateText {
                            StatusBadge(text: rate, foreground: Theme.accent, background: Theme.mintSoft)
                        } else {
                            StatusBadge(text: "样本不足", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                        }
                    }
                    .padding(14)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
                }
                if let footnote = report.speakingFootnote {
                    Text(footnote)
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                empty("还没有可用的分项报告。")
            }
        }
    }

    private var reviewList: some View {
        let items = store.v2ReviewQueue()
        return VStack(alignment: .leading, spacing: 10) {
            Text("到期复习 \(items.filter(\.isDue).count) 条 / 共 \(items.count) 条")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if items.isEmpty {
                empty("复习队列是空的。")
            } else {
                ForEach(items) { item in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(item.subtitle)
                                .font(Theme.captionFont)
                                .foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 8)
                        StatusBadge(
                            text: item.isDue ? "到期" : "未到期",
                            foreground: item.isDue ? Theme.amberText : Theme.textSecondary,
                            background: item.isDue ? Theme.amberBg : Theme.neutralBadgeBg
                        )
                        Button("开始") { store.startReviewItem(item) }
                            .buttonStyle(SecondaryButtonStyle())
                    }
                    .padding(14)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
                }
            }
        }
    }

    @ViewBuilder
    private var exposures: some View {
        if !store.v2Exposures.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("为什么有些步骤会换题")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Text("下面这些题族的答案已经暴露过，排课时会换成同族新题，避免用见过的答案冒充独立完成。")
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(store.v2Exposures) { row in
                    HStack(spacing: 10) {
                        Text("\(row.family) · \(row.variantGroup)")
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textPrimary)
                        Spacer(minLength: 0)
                        Text("\(row.origin) · \(formatDate(row.firstAt))")
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .softCard()
        }
    }

    private func empty(_ text: String) -> some View {
        Text(text)
            .font(Theme.smallFont)
            .foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
    }
}

struct V2HistoryRowView: View {
    @EnvironmentObject var store: AppStore
    let row: V2HistoryRow
    var offersVariant = false

    var body: some View {
        if let service = store.v2, let step = service.curriculum.allSteps.first(where: { $0.questionID == row.questionID }) {
            Button {
                let variant = offersVariant ? service.curriculum.variant(of: step.stepKey) : nil
                let unseen = variant.flatMap { service.planner.isExposed(family: $0.family, variantGroup: $0.variantGroup, eventKind: "answer") ? nil : $0 }
                store.startV2Practice(unseen?.stepKey ?? step.stepKey)
            } label: { rowContent }.buttonStyle(.plain)
        } else { rowContent }
    }

    private var rowContent: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(row.stem.isEmpty ? row.questionID : row.stem)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(row.ability.masteryLabel) · 作答 \(row.attemptID) · \(formatDate(row.submittedAt))")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 8)
            StatusBadge(
                text: row.classification?.displayName ?? "未评估",
                foreground: classificationColor,
                background: classificationBackground
            )
            if !row.formal {
                StatusBadge(text: "练习", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
            }
        }
        .padding(14)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private var classificationColor: Color {
        switch row.classification {
        case .independent: return Theme.greenText
        case .assisted: return Theme.accent
        case .retry: return Theme.amberText
        case .notEvaluated, .none: return Theme.textSecondary
        }
    }

    private var classificationBackground: Color {
        switch row.classification {
        case .independent: return Theme.greenSoft
        case .assisted: return Theme.mintSoft
        case .retry: return Theme.amberBg
        case .notEvaluated, .none: return Theme.neutralBadgeBg
        }
    }
}
