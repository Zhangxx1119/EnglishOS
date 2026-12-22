import SwiftUI
import EnglishOSCore

struct PageScroll<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        ScrollView(.vertical) {
            content
                .frame(maxWidth: 1080, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 38)
                .padding(.top, 28)
                .padding(.bottom, 44)
        }
        .background(Theme.contentBackground)
    }
}

struct TodayView: View {
    @EnvironmentObject var store: AppStore

    private let presets = [5, 10, 15, 20]

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 22) {
                header
                chips
                conditionsRow
                heroSection
                wordEntryRow
                upcomingSection
                moreEntries
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            Text("今天想练多久？")
                .font(Theme.titleFont)
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            VStack(alignment: .trailing, spacing: 8) {
                Text("今天已学 \(MinutesFormat.minutes(fromSeconds: store.todaySeconds)) / \(store.dayBudgetMinutes) 分钟")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.border).frame(width: 190, height: 5)
                    Capsule().fill(Theme.accent)
                        .frame(width: max(6, 190 * min(1, Double(store.todaySeconds) / Double(max(store.dayBudgetMinutes * 60, 1)))), height: 5)
                }
            }
            .padding(.top, 8)
        }
    }

    private var isCustomSelected: Bool {
        !presets.contains(store.sessionMinutes)
    }

    private var chips: some View {
        HStack(spacing: 10) {
            ForEach(presets, id: \.self) { minutes in
                TagChip(text: "\(minutes) 分钟", isSelected: store.sessionMinutes == minutes) {
                    store.applySessionMinutes(minutes)
                }
            }
            TagChip(text: isCustomSelected ? "自定义 · \(store.sessionMinutes) 分钟" : "自定义", isSelected: isCustomSelected) {
                store.customMinutesText = isCustomSelected ? String(store.sessionMinutes) : ""
                store.customMinutesError = nil
                store.showCustomMinutesSheet = true
            }
        }
    }

    private var conditionsRow: some View {
        HStack(spacing: 18) {
            Text("当前条件")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
            conditionToggle("现在不能出声", isOn: store.cannotSpeak) { store.toggleCannotSpeak() }
            conditionToggle("暂时不能听音频", isOn: store.cannotListen) { store.toggleCannotListen() }
            Spacer()
        }
        .padding(.top, -8)
    }

    private func conditionToggle(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 13, weight: .semibold))
                Text(title).font(.system(size: 12, weight: isOn ? .semibold : .regular))
            }
            .foregroundStyle(isOn ? Theme.accent : Theme.textSecondary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var heroSection: some View {
        if let hero = store.plan.hero {
            HeroCardView(task: hero)
        } else {
            CompletedCardView()
        }
    }

    private var wordEntryRow: some View {
        let overview = store.vocabularyOverview
        let due = overview?.dueCount ?? 0
        let new = overview?.newTasks.count ?? 0
        let detail: String
        if let overview {
            if due == 0 && new == 0 {
                detail = "「\(overview.planTitle)」今日任务已完成 · 可自由练习或查看词库"
            } else {
                detail = "待复习 \(due) 个 · 今日新词 \(new) 个 · \(overview.weekDayTitle)"
            }
        } else {
            detail = "首周 60 词 · 5,000 词离线词库 · 12 词摸底"
        }
        return HStack(spacing: 12) {
            IconTile(symbol: "rectangle.stack", size: 38)
            VStack(alignment: .leading, spacing: 2) {
                Text("单词学习")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 10)
            Button("去记单词") { store.navigate(to: .wordbook) }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("today.wordbook.open")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("接下来")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Button {
                    store.navigate(to: .report)
                } label: {
                    HStack(spacing: 3) {
                        Text("查看学习报告")
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                    }
                }
                .buttonStyle(LinkButtonStyle())
            }
            if store.plan.upcoming.isEmpty {
                Text("这一课剩下的检查不多了。完成当前推荐后，系统会自动安排下一步复习。")
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(store.plan.upcoming.enumerated()), id: \.element.id) { index, task in
                        UpcomingRow(task: task)
                        if index < store.plan.upcoming.count - 1 {
                            Rectangle().fill(Theme.border).frame(height: 1)
                        }
                    }
                }
            }
        }
    }

    private var moreEntries: some View {
        VStack(alignment: .leading, spacing: 14) {
            Rectangle().fill(Theme.border).frame(height: 1)
            Button {
                withAnimation(.easeInOut(duration: 0.16)) { store.showMoreEntries.toggle() }
            } label: {
                HStack {
                    Text("更多入口：本周课程 · 到期复习 · 自由练习")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Image(systemName: store.showMoreEntries ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if store.showMoreEntries {
                HStack(spacing: 14) {
                    moreEntryCard(title: "本周课程", detail: store.plan.currentLessonId.map { "正在学 \($0)" } ?? "查看 28 个主题", symbol: "books.vertical") {
                        store.navigate(to: .courses)
                    }
                    moreEntryCard(title: "到期复习", detail: store.plan.dueReviewCount > 0 ? "\(store.plan.dueReviewCount) 项到期 · 约 \(store.plan.dueReviewMinutes) 分钟" : "暂无到期复习", symbol: "arrow.triangle.2.circlepath") {
                        store.navigate(to: .review)
                    }
                    moreEntryCard(title: "自由练习", detail: "查本机词典 · 词卡与收藏", symbol: "book") {
                        store.navigate(to: .dictionary(query: ""))
                    }
                }
                Text("听说从基础开始，读写随练习了解。时长与能力分开记录，到达 60 分钟不等于掌握。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    private func moreEntryCard(title: String, detail: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                IconTile(symbol: symbol, size: 36)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                    Text(detail).font(.system(size: 12)).foregroundStyle(Theme.textSecondary).lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.textTertiary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct HeroMintButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Theme.mintButtonText)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Theme.mintButton.opacity(configuration.isPressed ? 0.82 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct HeroCardView: View {
    @EnvironmentObject var store: AppStore
    let task: NextTask

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 12) {
                Text(task.codeLabel ?? task.kind)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.heroMint)
                Text(task.title)
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(Theme.heroText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(task.reason)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.heroSubtext)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 16) {
                    Button {
                        store.openTask(task)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill").font(.system(size: 12, weight: .bold))
                            Text(buttonTitle)
                        }
                    }
                    .buttonStyle(HeroMintButtonStyle())
                    .accessibilityIdentifier("today.hero.start")
                    Text("约 \(task.minutes) 分钟")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.heroSubtext)
                }
                .padding(.top, 6)
            }
            Spacer(minLength: 8)
            HeroDecorativeWave()
                .padding(.trailing, -6)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity, minHeight: 210, alignment: .leading)
        .background(
            LinearGradient(colors: [Theme.hero, Theme.heroDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var buttonTitle: String {
        if task.kind == "continue" { return "继续上次" }
        if task.kind == "review" { return "开始复习" }
        if task.isPracticeRefresher { return "开始复练" }
        switch task.ability {
        case .listening: return "开始听力练习"
        case .speaking: return "开始 AI 课堂"
        case .writing: return "开始写作练习"
        case .reading: return "开始阅读练习"
        default: return "开始练习"
        }
    }
}

struct CompletedCardView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        HStack(spacing: 16) {
            IconTile(symbol: "checkmark.seal", size: 48, tint: Theme.accent, fill: Theme.mintSoft)
            VStack(alignment: .leading, spacing: 6) {
                Text("今天的检查都安排完了")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("B01 的检查已经全部完成。可以按计划复习，或导入新主题继续学习。")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Button("查看复习") { store.navigate(to: .review) }
                .buttonStyle(SecondaryButtonStyle())
            Button("导入主题") { store.navigate(to: .resources) }
                .buttonStyle(PrimaryButtonStyle())
        }
        .padding(26)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }
}

struct UpcomingRow: View {
    @EnvironmentObject var store: AppStore
    let task: NextTask

    var body: some View {
        Button {
            store.openTask(task)
        } label: {
            HStack(spacing: 16) {
                IconTile(symbol: symbol(for: task.ability), size: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                    Text(task.subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 12)
                HStack(spacing: 8) {
                    Text("\(task.minutes) 分钟")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func symbol(for ability: Ability?) -> String {
        switch ability {
        case .speaking: return "mic"
        case .reading: return "book"
        case .writing: return "pencil"
        case .listening: return "headphones"
        default: return "play"
        }
    }
}
