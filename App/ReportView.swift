import SwiftUI
import EnglishOSCore

struct ReportView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                header
                if let report = store.report {
                    insightBanner(report)
                    skillsTable(report)
                    if let growth = store.vocabularyGrowth { wordStatsCard(growth) }
                    footnotes(report)
                    bottomBar(report)
                } else {
                    ProgressView("正在汇总本机记录…").padding(.top, 40)
                }
            }
        }
        .sheet(isPresented: Binding(get: { store.evidenceAbility != nil }, set: { if !$0 { store.closeEvidence() } })) {
            EvidenceSheet().environmentObject(store)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("这周，你能自己说清什么？")
                    .font(Theme.titleFont)
                    .foregroundStyle(Theme.textPrimary)
                if let report = store.report {
                    Text(report.filterLabel)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 8) {
                Text("本机记录")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                HStack(spacing: 8) {
                    Menu {
                        Button("过去 7 天") { store.setReportFilter(days: 7, difficulty: store.reportDifficulty) }
                        Button("过去 30 天") { store.setReportFilter(days: 30, difficulty: store.reportDifficulty) }
                        Button("全部记录") { store.setReportFilter(days: nil, difficulty: store.reportDifficulty) }
                    } label: {
                        filterLabel(store.reportDays.map { "过去 \($0) 天" } ?? "全部记录")
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    Menu {
                        Button("基础难度") { store.setReportFilter(days: store.reportDays, difficulty: "basic") }
                        Button("全部难度") { store.setReportFilter(days: store.reportDays, difficulty: nil) }
                    } label: {
                        filterLabel(store.reportDifficulty == nil ? "全部难度" : "基础难度")
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                }
            }
            .padding(.top, 6)
        }
    }

    private func filterLabel(_ text: String) -> some View {
        HStack(spacing: 4) {
            Text(text).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.textSecondary)
            Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold)).foregroundStyle(Theme.textTertiary)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func insightBanner(_ report: WeeklyReport) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: "checkmark")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.accent)
                .padding(.top, 3)
            VStack(alignment: .leading, spacing: 6) {
                Text(report.headline)
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("report.headline")
                Text(report.body)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 20, radius: 16, fill: Theme.greenSoft)
    }

    private func skillsTable(_ report: WeeklyReport) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text("分项表现")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ForEach(Classification.allCasesOrdered, id: \.self) { col in
                    Text(col.columnTitle)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                        .frame(width: 86, alignment: .center)
                }
                Spacer().frame(width: 26)
            }
            .padding(.bottom, 12)
            Rectangle().fill(Theme.border).frame(height: 1)
            ForEach(Array(report.skills.enumerated()), id: \.element.id) { index, skill in
                skillRow(skill)
                if index < report.skills.count - 1 {
                    Rectangle().fill(Theme.border).frame(height: 1)
                }
            }
        }
    }

    private func skillRow(_ skill: SkillReport) -> some View {
        Button {
            store.openEvidence(for: skill.ability)
        } label: {
            HStack(spacing: 0) {
                HStack(spacing: 11) {
                    Image(systemName: skill.ability.symbolName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .frame(width: 22)
                    Text(skill.ability.reportLabel)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                countCell(skill.independent, color: Theme.greenText, bold: true)
                countCell(skill.assisted, color: Theme.textPrimary, bold: false)
                countCell(skill.retry, color: skill.retry > 0 ? Theme.amberText : Theme.textTertiary, bold: false)
                countCell(skill.notEvaluated, color: Theme.textTertiary, bold: false)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
                    .frame(width: 26, alignment: .trailing)
            }
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("report.row.\(skill.ability.rawValue)")
    }

    private func countCell(_ value: Int, color: Color, bold: Bool) -> some View {
        Text("\(value)")
            .font(.system(size: 16, weight: bold ? .bold : .medium))
            .monospacedDigit()
            .foregroundStyle(color)
            .frame(width: 86, alignment: .center)
    }

    private func wordStatsCard(_ growth: VocabularyGrowthReport) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                IconTile(symbol: "rectangle.stack", size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text("单词学习")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("查询与学习分开统计：候选词库 \(growth.totalCandidates) 词、\(growth.glossCandidates) 条有中文释义、\(growth.resolvedCandidates) 条已安装可查、\(growth.trainableCandidates) 条可练。单词证据不占用课程分项样本。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Button {
                    store.navigate(to: .wordbook)
                } label: {
                    HStack(spacing: 3) {
                        Text("去记单词")
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                    }
                }
                .buttonStyle(LinkButtonStyle())
                .accessibilityIdentifier("report.wordbook.open")
            }
            HStack(spacing: 10) {
                wordStatCell("可练词条", "\(growth.trainableCandidates)", detail: "含可播音频")
                wordStatCell("已掌握", "\(growth.masteredMeanings)", detail: "至少一项能力独立")
                wordStatCell("学习中", "\(growth.learningMeanings)", detail: "有作答或记录")
                wordStatCell("有效检查", "\(growth.totalValid)", detail: "未评估 \(growth.totalNotEvaluated)")
                wordStatCell("今日待复习", "\(growth.dueToday)", detail: "口径与单词学习一致")
            }
        }
        .softCard(padding: 16, radius: 16, fill: Theme.cardMuted)
    }

    private func wordStatCell(_ title: String, _ value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text(detail)
                .font(.system(size: 11))
                .foregroundStyle(Theme.textTertiary)
                .lineLimit(1)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func footnotes(_ report: WeeklyReport) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if let footnote = report.speakingFootnote {
                Text(footnote)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .accessibilityIdentifier("report.footnote")
            }
            if report.totalValid == 0 {
                Text("还没有有效样本：完成一次检查后，这里会按能力分别记录独立、辅助与待复练。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            } else if report.totalValid < 5 {
                Text("当前有效样本 \(report.totalValid) 个（少于 5 个）：只显示次数，不估算比例。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            }
            Text("每次检查只占一个统计位置；重做、练习与复练不增加分母，设备问题单列未评估。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
    }

    private func bottomBar(_ report: WeeklyReport) -> some View {
        HStack(spacing: 12) {
            if let action = report.nextAction {
                Button {
                    store.openTask(action)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: (report.nextActionAbility ?? action.ability ?? .speaking) == .speaking ? "mic" : "play.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("练一次\(report.nextActionAbility?.reportLabel ?? action.ability?.reportLabel ?? "练习")")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("report.practice")
                Text(action.title)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
            } else {
                Button("导入新主题") { store.navigate(to: .resources) }
                    .buttonStyle(PrimaryButtonStyle())
            }
            Spacer()
            Button {
                store.navigate(to: .resources)
            } label: {
                HStack(spacing: 3) {
                    Text("准备离线课程")
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                }
            }
            .buttonStyle(LinkButtonStyle())
        }
        .padding(.top, 8)
    }
}

extension Classification {
    static var allCasesOrdered: [Classification] { [.independent, .assisted, .retry, .notEvaluated] }
}

struct EvidenceSheet: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(store.evidenceAbility?.reportLabel ?? "证据") · 原证据")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("每次检查保留首次作答、帮助和当前有效分类。误判可以提出异议或删除，系统会重算进度。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Button("关闭") { store.closeEvidence() }
                    .buttonStyle(SecondaryButtonStyle())
            }
            Rectangle().fill(Theme.border).frame(height: 1)
            if store.evidenceItems.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray").font(.system(size: 28)).foregroundStyle(Theme.textTertiary)
                    Text("这个时间范围里还没有这项能力的正式检查记录。")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(store.evidenceItems) { item in
                            evidenceCard(item)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .padding(24)
        .frame(width: 580, height: 500)
        .background(Theme.card)
    }

    private func evidenceCard(_ item: ReportEvidence) -> some View {
        let badge = badgeInfo(item)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                StatusBadge(text: badge.0, foreground: badge.1, background: badge.2)
                Text(item.lessonLabel)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
                Text(item.day)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Text(item.title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            if !item.headline.isEmpty {
                Text(item.headline)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            }
            HStack(spacing: 8) {
                if !item.helpKinds.isEmpty {
                    Text("用过：" + item.helpKinds.joined(separator: "、"))
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.amberText)
                }
                if item.disputed {
                    Text("争议已暂停计入统计与排课")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.amberText)
                }
                Spacer()
                if !item.disputed {
                    Button("提出异议") { store.disputeEvidence(item) }
                        .buttonStyle(LinkButtonStyle(color: Theme.amberText))
                }
                Button("删除记录") { store.deleteEvidence(item) }
                    .buttonStyle(LinkButtonStyle(color: Theme.danger))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func badgeInfo(_ item: ReportEvidence) -> (String, Color, Color) {
        if item.disputed { return ("争议中 · 未评估", Theme.amberText, Theme.amberBg) }
        switch item.classification {
        case .independent: return ("独立完成", Theme.greenText, Theme.greenSoft)
        case .assisted: return ("辅助完成", Theme.accent, Theme.mintSoft)
        case .retry: return ("待复练", Theme.amberText, Theme.amberBg)
        case .notEvaluated: return ("未评估", Theme.textSecondary, Theme.neutralBadgeBg)
        }
    }
}
