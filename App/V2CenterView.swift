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

struct V2CenterView: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedRow: V2HistoryRow?
    @State private var sampleAbility: Ability?
    @State private var pendingNoteDelete: V2NoteItem?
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
                HStack { Button("回到今日") { store.selectV2Section(.today) }; Button("换场景自测") { store.startV2Practice(store.v2CurrentLesson?.stepKey("x01") ?? "u02.x01") }; Button("起点自测") { store.navigate(to: .v2Placement) } }.buttonStyle(SecondaryButtonStyle())
            }.cardStyle(padding: 24)
            DisclosureGroup("分项证据与智能复习") {
                V2Wrap {
                    ForEach([V2CenterTab.weak, .skills, .review]) { item in Button(item.title) { store.v2CenterTab = item }.buttonStyle(LinkButtonStyle()) }
                }.padding(.vertical, 12)
                exposures
            }.font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
        }
        .sheet(item: $selectedRow) { row in
            V2EvidenceDetail(row: row).environmentObject(store)
        }
        .overlay {
            if let pending = pendingNoteDelete, let target = pending.target {
                ZStack {
                    Color.black.opacity(0.28).ignoresSafeArea()
                        .onTapGesture { pendingNoteDelete = nil }
                    V2NoteDeleteConfirmCard(
                        title: "删除这条笔记？",
                        subtitle: "\(pending.kindLabel) · \(pending.title)",
                        errorMessage: nil,
                        onCancel: { pendingNoteDelete = nil },
                        onDelete: {
                            if let error = store.deleteNote(kind: target.kind, refID: target.refID) {
                                store.alertMessage = error
                            }
                            pendingNoteDelete = nil
                        }
                    )
                    .padding(24)
                    .frame(width: 420)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.18), radius: 24, y: 10)
                }
            }
        }
    }

    private var recentSkills: some View {
        let recent = store.v2History()
        return VStack(alignment: .leading, spacing: 18) {
            HStack { Text("分项练习").font(Theme.sectionFont); Spacer(); StatusBadge(text: "本地档案", foreground: Theme.textSecondary, background: Theme.cardMuted) }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(Ability.reportSkills, id: \.self) { ability in
                    let row = recent.first { $0.ability == ability }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack { Text(ability.masteryLabel).fontWeight(.semibold); Spacer(); Text(row?.statusText ?? "暂无记录").font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                        Text(row?.stem ?? "完成对应练习后，这里会显示实际结果。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary).lineLimit(2)
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            Text("听懂选项、口语自评与独立表达分开记录。完成不等于掌握。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
        }.cardStyle(padding: 24)
    }

    private var overview: some View {
        HStack(spacing: 16) {
            metric("累计提交", "\(store.engine.learning.submittedCount())")
            metric("待复练", "\(store.engine.learning.submittedCount(mistakesOnly: true))")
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
                if store.engine.learning.submittedCount() > rows.count {
                    Text("显示最近 \(rows.count) 条").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }
                ForEach(rows) { row in
                    V2HistoryRowView(row: row) { selectedRow = row }
                }
            }
        }
    }

    private var mistakeList: some View {
        let rows = store.v2Mistakes()
        let count = store.engine.learning.submittedCount(mistakesOnly: true)
        return VStack(alignment: .leading, spacing: 10) {
            Text("待复练 \(count) 条")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if rows.isEmpty {
                empty("没有待复练的题目。")
            } else {
                if count > rows.count { Text("显示最近 \(rows.count) 条").font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                ForEach(rows) { row in
                    V2HistoryRowView(row: row, offersVariant: true) { selectedRow = row }
                }
            }
            if !store.v2ReviewQueue().isEmpty { reviewList }
        }
    }

    private var favoritesList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("收藏 \(store.favorites.count) 条 · 笔记 \(store.v2Notes.count) 条")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if store.favorites.isEmpty && store.v2Notes.isEmpty {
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

    private var filteredNotes: [V2NoteItem] {
        let query = store.v2NoteSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        return store.v2Notes.filter { item in
            guard store.v2NoteFilter.matches(item.kind) else { return false }
            guard !query.isEmpty else { return true }
            return [item.title, item.subtitle, item.body, item.kindLabel, item.refID].contains {
                $0.localizedCaseInsensitiveContains(query)
            }
        }
    }

    private var notesList: some View {
        let rows = filteredNotes
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Text("共 \(store.v2Notes.count) 条笔记" + (rows.count == store.v2Notes.count ? "" : " · 显示 \(rows.count) 条"))
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer(minLength: 8)
                TextField("搜索标题、词义或正文", text: $store.v2NoteSearch)
                    .textFieldStyle(.plain)
                    .font(Theme.smallFont)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .frame(width: 230)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .accessibilityIdentifier("v2.notes.search")
            }
            V2Wrap {
                ForEach(V2NoteFilter.allCases) { filter in
                    Button(filter.title) { store.v2NoteFilter = filter }
                        .buttonStyle(V2FilterStyle(selected: store.v2NoteFilter == filter))
                }
            }
            if store.v2Notes.isEmpty {
                empty("还没有笔记。可以在词条、今日表达、课程详情或学习步骤里记下自己的提示。")
            } else if rows.isEmpty {
                empty("没有匹配的笔记。换个关键字或类型筛选试试。")
            }
            ForEach(rows) { item in
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 12) {
                        IconTile(symbol: item.symbol, size: 34, tint: Theme.accent, fill: Theme.mintSoft)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(item.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Theme.textPrimary)
                                    .lineLimit(2)
                                StatusBadge(text: item.kindLabel, foreground: Theme.accent, background: Theme.mintSoft)
                                Spacer(minLength: 8)
                                Text(formatDate(item.updatedAt))
                                    .font(Theme.captionFont)
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            if !item.subtitle.isEmpty {
                                Text(item.subtitle)
                                    .font(Theme.captionFont)
                                    .foregroundStyle(Theme.textSecondary)
                                    .lineLimit(2)
                            }
                        }
                    }
                    Text(item.body)
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                    HStack(spacing: 12) {
                        if let target = item.target {
                            Button("编辑", systemImage: "square.and.pencil") {
                                store.v2NoteEditor = target
                            }
                            .buttonStyle(LinkButtonStyle())
                            .accessibilityIdentifier("v2.notes.edit")
                            if item.kind == .stageSection {
                                Button("回到原小节", systemImage: "arrow.uturn.backward.circle") {
                                    store.refreshV2Notes()
                                    store.openStageSection(sectionID: item.refID)
                                }
                                .buttonStyle(LinkButtonStyle())
                                .accessibilityIdentifier("v2.notes.backToStageSection")
                            }
                            Spacer(minLength: 0)
                            Button("删除", systemImage: "trash") {
                                pendingNoteDelete = item
                            }
                            .buttonStyle(LinkButtonStyle(color: Theme.danger))
                            .accessibilityIdentifier("v2.notes.delete")
                        } else {
                            Text("旧版其他类型笔记 · 只读保留")
                                .font(Theme.captionFont)
                                .foregroundStyle(Theme.textTertiary)
                        }
                    }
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
            .filter { $0.retry + $0.assisted > 0 }
            .sorted { ($0.retry * 2 + $0.assisted, $0.validSamples) > ($1.retry * 2 + $1.assisted, $1.validSamples) }
            .map { (id: "\($0.objectiveID)|\($0.family)", row: $0) }
        return VStack(alignment: .leading, spacing: 10) {
            Text("按待复练与辅助完成排序")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if rows.isEmpty {
                empty("还没有需要巩固的正式样本。预览练习可在「练习记录」和「复习与错题」查看，不用于判定薄弱项。")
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
                Text(report.fromDay == "0000-01-01" ? "\(report.filterLabel) · 截至 \(report.toDay)" : "\(report.filterLabel) · \(report.fromDay) 至 \(report.toDay)")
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
                    Button(sampleAbility == skill.ability ? "收起\(skill.ability.reportLabel)样本" : "查看\(skill.ability.reportLabel)样本") {
                        sampleAbility = sampleAbility == skill.ability ? nil : skill.ability
                    }
                    .buttonStyle(LinkButtonStyle())
                    if sampleAbility == skill.ability {
                        let samples = report.evidences.filter { $0.ability == skill.ability }
                        if samples.isEmpty { empty("这个日期范围没有正式样本。") }
                        ForEach(samples) { evidence in
                            let row = V2HistoryRow(attemptID: evidence.attemptId, questionID: evidence.questionId,
                                stem: evidence.title, ability: evidence.ability, classification: evidence.classification,
                                formal: true, disputed: evidence.disputed, localDay: evidence.day, submittedAt: evidence.submittedAt)
                            V2HistoryRowView(row: row) { selectedRow = row }
                        }
                    }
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
    let showDetail: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(row.stem.isEmpty ? row.questionID : row.stem)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(row.ability.masteryLabel) · \(row.localDay)")
                    .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 8)
            StatusBadge(text: row.statusText, foreground: Theme.textSecondary, background: Theme.cardMuted)
            Button("查看详情", action: showDetail).buttonStyle(LinkButtonStyle())
            if offersVariant, let service = store.v2, let step = service.curriculum.allSteps.first(where: { $0.questionID == row.questionID }) {
                let variant = service.curriculum.variant(of: step.stepKey).flatMap {
                    service.planner.isExposed(family: $0.family, variantGroup: $0.variantGroup, eventKind: "answer") ? nil : $0
                }
                Button(variant == nil ? "原题复练" : "换题复练") {
                    store.startV2Practice(variant?.stepKey ?? step.stepKey)
                }.buttonStyle(SecondaryButtonStyle())
            }
        }
        .cardStyle(padding: 14)
    }
}

private struct V2EvidenceDetail: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    @State private var reason = ""
    @State private var message: String?
    let row: V2HistoryRow

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("作答详情").font(Theme.sectionFont)
                Spacer()
                Button("关闭") { dismiss() }.buttonStyle(SecondaryButtonStyle())
            }
            if let record = store.engine.learning.attempt(attemptId: row.attemptID) {
                detail(record)
            } else {
                Text("这条作答已不存在。").foregroundStyle(Theme.textSecondary)
            }
            if let message { Text(message).font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
        }.padding(24).frame(width: 530).background(Theme.card)
    }

    private func detail(_ record: AttemptRecord) -> some View {
        let evaluation = store.engine.learning.activeEvaluation(attemptId: record.attemptId)
        let canDispute = record.formal && !record.disputed && record.effectiveClassification != .notEvaluated
        return VStack(alignment: .leading, spacing: 16) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(row.stem).fontWeight(.semibold)
                    Text("\(record.ability.masteryLabel) · \(formatDate(row.submittedAt)) · \(record.difficulty)")
                    Text("首答：\(answerText(record))")
                    Text("帮助：\(record.helpKinds.isEmpty ? "无" : record.helpKinds.map(\.displayName).joined(separator: "、"))")
                    Text("原始结果：\((record.classification ?? .notEvaluated).displayName)")
                    if record.disputed { Text("已提出异议。保留原作答与反馈，不计入掌握和复习证据。") }
                    else if !record.formal { Text("仅练习，不计入正式样本。") }
                    else { Text("统计结果：\(record.effectiveClassification.displayName)") }
                    if let evaluation {
                        Text(evaluation.headline).fontWeight(.semibold)
                        Text(evaluation.body)
                        ForEach(evaluation.points, id: \.id) { point in
                            Text("\(point.status == "met" ? "符合" : "待巩固")：\(point.label)")
                        }
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).font(Theme.smallFont)
            }.frame(maxHeight: 275)
            if canDispute {
                Divider()
                Text("有异议？提交后在本机排除此样本，按剩余有效记录重算相关进度和复习日期。")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                HStack {
                    TextField("异议原因（选填）", text: $reason)
                    Button("提出异议") {
                        do {
                            let note = reason.trimmingCharacters(in: .whitespacesAndNewlines)
                            try store.excludeEvidence(attemptID: record.attemptId, reason: note.isEmpty ? "用户提出异议" : String(note.prefix(500)))
                            store.refreshV2Center()
                            message = "已重算相关进度与复习。"
                        } catch { message = "未能记录异议：\(error.localizedDescription)" }
                    }.buttonStyle(SecondaryButtonStyle())
                }
            }
        }
    }

    private func answerText(_ record: AttemptRecord) -> String {
        if record.skipped { return "已跳过" }
        if record.deviceFailure { return "设备异常" }
        if record.selfAssessed { return record.firstAnswer == "self:good" ? "自评：做到了" : "自评：还要练习" }
        if record.answerKind == AnswerKind.choice.rawValue {
            let positions = AttemptAnswer.selection(fromStored: record.firstAnswer)
            return positions.isEmpty ? "未选择" : positions.map { "第 \($0 + 1) 项" }.joined(separator: "、")
        }
        return record.firstAnswer.isEmpty ? "未作答" : record.firstAnswer
    }
}
