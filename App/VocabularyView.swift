import SwiftUI
import EnglishOSCore

struct VocabularyRootView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        Group {
            if let session = store.vocabularySession {
                VocabularyStudyView(session: session)
            } else if let diagnosis = store.vocabularyDiagnosis {
                VocabularyDiagnosisView(state: diagnosis)
            } else {
                mainContent
            }
        }
        .sheet(isPresented: Binding(get: { store.vocabularyDetail != nil }, set: { if !$0 { store.closeVocabularyDetail() } })) {
            VocabularyWordDetailSheet().environmentObject(store)
        }
        .sheet(isPresented: Binding(get: { store.vocabularyTutor != nil }, set: { if !$0 { store.closeVocabularyTutor() } })) {
            VocabularyTutorSheet().environmentObject(store)
        }
        .onAppear {
            if store.vocabularyOverview == nil { store.refreshVocabulary() }
        }
    }

    private var mainContent: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 18) {
                header
                tabBar
                switch store.vocabularyTab {
                case .today:
                    VocabularyHomePanel()
                case .week1:
                    Week1RootPanel()
                case .plan:
                    VocabularyPlanPanel()
                case .library:
                    VocabularyLibraryPanel()
                case .notebook:
                    VocabularyNotebookPanel()
                case .growth:
                    VocabularyGrowthPanel()
                }
            }
        }
    }

    private var header: some View {
        PageHeader(
            title: "单词学习",
            subtitle: "首周 60 词 → 累计 500/1,000/2,000/3,000/5,000 词与七领域筛选。5,000 词离线词典按义项、能力和难度分别记录证据；不虚报已装或可练，自评不计独立通过。",
            trailing: AnyView(
                HStack(spacing: 10) {
                    if let growth = store.vocabularyGrowth {
                        StatusBadge(text: "候选 \(growth.totalCandidates) · 已装 \(growth.resolvedCandidates) · 可练 \(growth.trainableCandidates)", foreground: Theme.accent, background: Theme.mintSoft)
                    }
                    Button {
                        store.navigate(to: .customWordbook)
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "book.closed").font(.system(size: 13, weight: .semibold))
                            Text("我的词书")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("vocab.openWordbook")
                }
                .padding(.top, 4)
            )
        )
    }

    private var tabBar: some View {
        HStack(spacing: 8) {
            ForEach(VocabularyRootTab.allCases) { tab in
                let selected = store.vocabularyTab == tab
                Button {
                    store.setVocabularyTab(tab)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab.symbol).font(.system(size: 12, weight: .semibold))
                        Text(tab.title).font(.system(size: 13, weight: selected ? .semibold : .regular))
                    }
                    .foregroundStyle(selected ? Theme.accent : Theme.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(selected ? Theme.selection : Theme.cardMuted)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vocab.tab.\(tab.rawValue)")
            }
            Spacer()
        }
    }
}

// MARK: - Home

struct VocabularyHomePanel: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let overview = store.vocabularyOverview {
                if let resume = overview.resumeTask { resumeCard(resume) }
                diagnosisCard
                planCard(overview)
                dueSection(overview)
                newSection(overview)
                HStack(alignment: .top, spacing: 14) {
                    patternCard(overview)
                    collocationCard(overview)
                }
            } else {
                ProgressView("正在整理今日单词计划…").padding(.top, 24)
            }
        }
    }

    private func resumeCard(_ task: VocabularyTask) -> some View {
        HStack(spacing: 14) {
            IconTile(symbol: "arrow.uturn.backward.circle", size: 42, tint: Theme.amberText, fill: Theme.amberBg)
            VStack(alignment: .leading, spacing: 4) {
                Text("继续上次练习")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("\(task.taskType.displayName) · \(task.kind == "learn" ? "教学预览" : "独立检查") · 已保留原题、选项与提示")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                Text("作答前隐藏英文、中文释义与音标；提交后再核对答案。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer()
            Button("继续") { store.startVocabularyTask(task) }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("vocab.home.resume")
        }
        .cardStyle(padding: 16, radius: 16)
    }

    private var diagnosisCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 14) {
                IconTile(symbol: "waveform.path.ecg", size: 42, tint: Theme.accentStrong, fill: Theme.mintSoft)
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.vocabularyLatestDiagnosis == nil ? "先做一次 12 词摸底（约 5 分钟）" : "最近一次摸底")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    if let result = store.vocabularyLatestDiagnosis {
                        Text(result.advice)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("有效听辨 \(result.effectiveListeningTested) 题 · 有效阅读 \(result.effectiveReadingTested) 题 · 未测 \(result.untestedItems) 词")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textTertiary)
                    } else {
                        Text("基础 6 词、职场 3 词、技术 2 词、电商 1 词：先听音理解，再看词选义，最后抽 3 个词口头回应。未完成项记为未测，不外推词汇量。")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 8) {
                    Button(store.vocabularyLatestDiagnosis == nil ? "开始摸底" : "重新摸底") { store.startVocabularyDiagnosis() }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("vocab.diagnosis.start")
                    if let result = store.vocabularyLatestDiagnosis {
                        Text("看懂 \(result.readingUnderstood) · 听懂 \(result.listeningUnderstood)")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
        .cardStyle(padding: 16, radius: 16)
    }

    private func planCard(_ overview: VocabularyDailyOverview) -> some View {
        let fraction = overview.planTotal > 0 ? Double(overview.planMastered) / Double(overview.planTotal) : 0
        return HStack(spacing: 14) {
            IconTile(symbol: "list.bullet.clipboard", size: 42)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(overview.planTitle)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    StatusBadge(text: overview.weekDayTitle, foreground: Theme.accent, background: Theme.mintSoft)
                }
                Text("已掌握口径 \(overview.planMastered)（初次独立 \(overview.planInitialIndependent) · 稳定通过 \(overview.planStable)） · 学习中 \(overview.planLearning) · 待学 \(overview.planNew) · 共 \(overview.planTotal) 个目标义项")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Theme.border)
                        Capsule().fill(Theme.accent).frame(width: max(4, geo.size.width * min(1, max(0, fraction))))
                    }
                }
                .frame(height: 6)
            }
            Spacer(minLength: 10)
            VStack(alignment: .trailing, spacing: 4) {
                Text("今日新词 \(overview.newIntroducedToday)/\(overview.dailyNewLimit)")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Button("切换 / 查看计划") { store.setVocabularyTab(.plan) }
                    .buttonStyle(LinkButtonStyle())
                    .accessibilityIdentifier("vocab.home.plan")
            }
        }
        .cardStyle(padding: 16, radius: 16)
    }

    private func dueSection(_ overview: VocabularyDailyOverview) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("到期复习")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                if overview.dueCount > 0 { StatusBadge(text: "\(overview.dueCount) 项", foreground: Theme.amberText, background: Theme.amberBg) }
                Spacer()
                if overview.upcomingCount > 0 {
                    Text("稍后到期 \(overview.upcomingCount) 项 · 共 \(overview.activeReviewCount) 项在复习队列")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            if overview.dueTasks.isEmpty {
                Text(overview.unresolvedDueCount > 0 ? "有 \(overview.unresolvedDueCount) 个到期词义缺少词典材料，导入词典包后按原日期恢复。" : "今天没有到期的单词复习。完成新词后会按 3/7/14/30 天节奏安排复查。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 10) {
                    ForEach(Array(overview.dueTasks.prefix(6))) { task in
                        VocabularyTaskRow(task: task, actionTitle: "开始复习") { store.startVocabularyTask(task) }
                    }
                }
            }
        }
    }

    private func newSection(_ overview: VocabularyDailyOverview) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("今日新词")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("今日已学 \(overview.newIntroducedToday)/\(overview.dailyNewLimit)，计划剩余 \(overview.planNew) 个新目标")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            if overview.newTasks.isEmpty {
                Text(overview.newIntroducedToday >= overview.dailyNewLimit ? "今天的新词额度已完成，剩余新词会在下一学习日继续，不累加成欠课。" : "当前清单的新词都已学过，可以在词库或生词本里自由练习。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 10) {
                    ForEach(overview.newTasks) { task in
                        VocabularyTaskRow(task: task, actionTitle: "开始学习") { store.startVocabularyTask(task) }
                    }
                }
            }
        }
    }

    private func patternCard(_ overview: VocabularyDailyOverview) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("今日句型")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                StatusBadge(text: "第 \(overview.weekDay) 天", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
            }
            if let pattern = overview.sentencePatterns.first {
                Text(pattern.promptFrame).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.accentStrong)
                Text(pattern.followFrame).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.accentStrong)
                Text(pattern.example).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.textPrimary).fixedSize(horizontal: false, vertical: true)
                Text(pattern.exampleZh).font(.system(size: 12)).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                Text("搭配：" + pattern.collocations.joined(separator: " · "))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 16, radius: 14, fill: Theme.cardMuted)
    }

    private func collocationCard(_ overview: VocabularyDailyOverview) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("今日搭配")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("每日推荐 3 组")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            if overview.collocations.isEmpty {
                Text("当前清单的词暂无可用的已审搭配材料，补充后会出现在这里。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(overview.collocations) { item in
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.text).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                            Text("\(item.cn) · \(item.word)").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                        }
                        Spacer(minLength: 4)
                        Button("练搭配") {
                            store.startVocabularyPractice(meaningId: item.meaningId, type: .collocation)
                        }
                        .buttonStyle(LinkButtonStyle())
                        .accessibilityIdentifier("vocab.collocation.\(item.id)")
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 16, radius: 14, fill: Theme.cardMuted)
    }
}

struct VocabularyTaskRow: View {
    let task: VocabularyTask
    let actionTitle: String
    let action: () -> Void

    private var canStart: Bool {
        if task.taskType == .listening && task.audioId == nil { return false }
        return true
    }

    var body: some View {
        HStack(spacing: 14) {
            IconTile(symbol: task.taskType.ability.symbolName, size: 40)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(task.taskType.displayName)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    StatusBadge(text: task.kind == "learn" ? "教学预览" : "独立检查", foreground: task.kind == "learn" ? Theme.accent : Theme.amberText, background: task.kind == "learn" ? Theme.mintSoft : Theme.amberBg)
                    if task.isReview { StatusBadge(text: "复习", foreground: Theme.amberText, background: Theme.amberBg) }
                    if task.reviewStatus != "published" && task.reviewStatus != "待复核" {
                        StatusBadge(text: task.reviewStatus, foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
                Text("\(task.domain.isEmpty ? "场景词汇" : task.domain) / \(task.topic.isEmpty ? "综合" : task.topic)")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
                Text("作答前隐藏英文、中文释义与音标，提交后再显示答案" + (task.dueDay != nil ? " · 到期 \(task.dueDay!)" : ""))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(2)
            }
            Spacer(minLength: 10)
            if canStart {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("vocab.start.\(task.id)")
            } else {
                Text("缺听力音频")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            }
        }
        .cardStyle(padding: 14, radius: 14)
    }
}

// MARK: - Plan

struct VocabularyPlanPanel: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("选词与学习计划")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("切换清单只改变每日新词的来源，不会清空历史记录、收藏、笔记或复习队列。支持首周 60 词、累计 500/1,000/2,000/3,000/5,000 词、V0501 起新增词与七领域筛选；新计划只从已安装且可查的词条中安排新词，未安装词条不会计为可练。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if store.vocabularyPresets.isEmpty {
                ProgressView("正在读取候选清单…").padding(.top, 16)
            } else {
                VStack(spacing: 10) {
                    ForEach(store.vocabularyPresets) { preset in
                        presetRow(preset)
                    }
                }
            }
        }
    }

    private func presetRow(_ preset: VocabularyPlanPresetInfo) -> some View {
        let current = store.vocabularyOverview?.planTitle == preset.title
        let preview = store.vocabularyPlanPreviews[preset.id]
        return HStack(alignment: .top, spacing: 14) {
            IconTile(symbol: current ? "checkmark.seal" : "list.bullet", size: 40)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(preset.title).font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textPrimary)
                    StatusBadge(text: "\(preset.count) 词", foreground: Theme.accent, background: Theme.mintSoft)
                    if current { StatusBadge(text: "当前计划", foreground: Theme.greenText, background: Theme.greenSoft) }
                }
                Text(preset.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let preview {
                    Text("已掌握口径 \(preview.mastered)（初次独立 \(preview.initialIndependent) · 稳定通过 \(preview.stable)） · 学习中 \(preview.learning) · 新词 \(preview.newItems) · 义项 \(preview.senseCount) · 已装 \(preview.installedCount) · 可练 \(preview.trainableCount)\(preview.pendingCount > 0 ? " · 无释义 \(preview.pendingCount)" : "")")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            Spacer(minLength: 10)
            Button(current ? "当前使用" : "使用这个清单") {
                store.vocabularySetPlan(presetId: preset.id)
            }
            .buttonStyle(current ? AnyButtonStyle(SecondaryButtonStyle()) : AnyButtonStyle(PrimaryButtonStyle()))
            .disabled(current)
            .accessibilityIdentifier("vocab.plan.\(preset.id)")
        }
        .cardStyle(padding: 14, radius: 14)
    }
}

// MARK: - Library

struct VocabularyLibraryPanel: View {
    @EnvironmentObject var store: AppStore

    private var catalog: VocabularyCatalog { store.engine.vocabulary.catalog }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            searchAndFilters
            HStack(spacing: 10) {
                Text("共 \(store.vocabularyLibraryTotal) 条匹配 · 显示前 \(store.vocabularyLibraryResults.count) 条")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
                if let growth = store.vocabularyGrowth {
                    Text("候选 \(growth.totalCandidates) · 有释义 \(growth.glossCandidates) · 已安装可查 \(growth.resolvedCandidates) · 可练 \(growth.trainableCandidates) · 已掌握 \(growth.masteredMeanings)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            if store.vocabularyLibraryResults.isEmpty {
                VStack(spacing: 10) {
                    IconTile(symbol: "books.vertical", size: 48)
                    Text("没有匹配的词条").font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.textPrimary)
                    Text("支持英文原形、词形、中文释义、搭配与场景检索。未安装词条可在词卡中查看目录信息，安装对应课包后才可查、可练与播放发音。")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
                .softCard(padding: 16, radius: 16, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 8) {
                    ForEach(store.vocabularyLibraryResults) { candidate in
                        libraryRow(candidate)
                    }
                }
            }
        }
    }

    private var searchAndFilters: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(Theme.accent)
                TextField("搜索英文、词形、中文释义或场景，如 checked、幂等的、站会", text: Binding(get: { store.vocabularyLibraryFilter.query }, set: { store.vocabularyLibraryFilter.query = $0; store.refreshVocabularyLibrary() }))
                    .textFieldStyle(.plain)
                    .font(.system(size: 14))
                    .accessibilityIdentifier("vocab.library.search")
                if !store.vocabularyLibraryFilter.query.isEmpty {
                    Button { store.vocabularyLibraryFilter.query = ""; store.refreshVocabularyLibrary() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.textTertiary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
            HStack(spacing: 8) {
                filterMenu(title: store.vocabularyLibraryFilter.domain ?? "全部主分类") {
                    Button("全部主分类") { store.vocabularyLibraryFilter.domain = nil; store.refreshVocabularyLibrary() }
                    ForEach(catalog.domains, id: \.self) { domain in
                        Button("\(domain)（\(catalog.filtered(domain: domain).count)）") { store.vocabularyLibraryFilter.domain = domain; store.vocabularyLibraryFilter.topic = nil; store.refreshVocabularyLibrary() }
                    }
                }
                filterMenu(title: store.vocabularyLibraryFilter.topic ?? "全部场景") {
                    Button("全部场景") { store.vocabularyLibraryFilter.topic = nil; store.refreshVocabularyLibrary() }
                    ForEach(topics, id: \.self) { topic in
                        Button(topic) { store.vocabularyLibraryFilter.topic = topic; store.refreshVocabularyLibrary() }
                    }
                }
                filterMenu(title: store.vocabularyLibraryFilter.stage.map { "阶段 \($0)" } ?? "全部阶段") {
                    Button("全部阶段") { store.vocabularyLibraryFilter.stage = nil; store.refreshVocabularyLibrary() }
                    ForEach(catalog.stages, id: \.self) { stage in
                        Button("阶段 \(stage)") { store.vocabularyLibraryFilter.stage = stage; store.refreshVocabularyLibrary() }
                    }
                }
                filterMenu(title: store.vocabularyLibraryFilter.status ?? "全部状态") {
                    Button("全部状态") { store.vocabularyLibraryFilter.status = nil; store.refreshVocabularyLibrary() }
                    ForEach(catalog.statuses, id: \.self) { status in
                        Button(status) { store.vocabularyLibraryFilter.status = status; store.refreshVocabularyLibrary() }
                    }
                }
                if hasActiveFilter {
                    Button("清除筛选") {
                        store.vocabularyLibraryFilter = VocabularyLibraryFilter()
                        store.refreshVocabularyLibrary()
                    }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                }
                Spacer()
            }
        }
    }

    private var topics: [String] {
        let domain = store.vocabularyLibraryFilter.domain
        let pool = domain.map { d in catalog.candidates.filter { $0.domain == d } } ?? catalog.candidates
        var seen = Set<String>()
        var result: [String] = []
        for c in pool where seen.insert(c.topic).inserted { result.append(c.topic) }
        return result
    }

    private var hasActiveFilter: Bool {
        let f = store.vocabularyLibraryFilter
        return f.domain != nil || f.topic != nil || f.stage != nil || f.status != nil || !f.query.isEmpty
    }

    private func filterMenu<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        Menu(content: content) {
            HStack(spacing: 4) {
                Text(title).font(.system(size: 12, weight: .medium))
                Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold))
            }
            .foregroundStyle(Theme.textSecondary)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
    }

    private func libraryRow(_ c: VocabularyCandidate) -> some View {
        let pending = !c.hasGloss
        let installed = store.vocabularyInstalledWordIDs.contains(c.wordId)
        return HStack(alignment: .top, spacing: 12) {
            Text(String(format: "%04d", c.rank))
                .font(.system(size: 11, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 38, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(c.headword)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    StatusBadge(text: c.status.isEmpty ? c.reviewStatus : c.status, foreground: pending ? Theme.amberText : Theme.accent, background: pending ? Theme.amberBg : Theme.mintSoft)
                    StatusBadge(text: installed ? "已安装" : "未安装", foreground: installed ? Theme.greenText : Theme.textSecondary, background: installed ? Theme.greenSoft : Theme.neutralBadgeBg)
                    if c.isLegacy { StatusBadge(text: c.sourcePack, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg) }
                }
                Text(pending ? "暂无中文释义" : c.gloss)
                    .font(.system(size: 13))
                    .foregroundStyle(pending ? Theme.amberText : Theme.textSecondary)
                    .lineLimit(2)
                Text("\(c.domain) / \(c.topic) · 阶段 \(c.stage)\(c.collocations.isEmpty ? "" : " · 搭配 \(c.collocations.count)")")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 8)
            Button("词卡") { store.openVocabularyDetail(wordId: c.wordId) }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("vocab.library.open.\(c.candidateId)")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }
}

// MARK: - Notebook

struct VocabularyNotebookPanel: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            dueSection
            favoritesSection
            notesSection
        }
    }

    private var dueSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("到期复习")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if let overview = store.vocabularyOverview {
                    Text("到期 \(overview.dueCount) · 稍后 \(overview.upcomingCount)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            let due = store.vocabularyOverview?.dueTasks ?? []
            if due.isEmpty {
                Text("没有到期的词义复习。收藏的词义在加入复习或完成练习后，会按 3/7/14/30 天节奏出现在这里。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 10) {
                    ForEach(due) { task in
                        VocabularyTaskRow(task: task, actionTitle: "开始复习") { store.startVocabularyTask(task) }
                    }
                }
            }
        }
    }

    private var favoritesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("收藏的词义（\(store.vocabularyFavorites.count)）")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if store.vocabularyFavorites.isEmpty {
                Text("在「单词与词组」或词卡详情里按义项收藏；同一义项从多处收藏会合并来源，不重复增加复习任务。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 8) {
                    ForEach(store.vocabularyFavorites) { fav in
                        HStack(spacing: 12) {
                            IconTile(symbol: "star.fill", size: 34)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(fav.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                                Text(fav.subtitle).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                            }
                            Spacer()
                            Button("查看") { store.openVocabularyDetail(meaningId: fav.meaningId) }
                                .buttonStyle(LinkButtonStyle())
                            Button("取消收藏") { store.vocabularyUnfavorite(fav) }
                                .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                        }
                        .padding(.horizontal, 14).padding(.vertical, 9)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("我的笔记（\(store.vocabularyNotes.count)）")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if store.vocabularyNotes.isEmpty {
                Text("词卡详情里可以为具体义项保存个人笔记，只保存在本机，并随备份导出。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .softCard(padding: 14, radius: 12, fill: Theme.cardMuted)
            } else {
                VStack(spacing: 8) {
                    ForEach(store.vocabularyNotes) { row in
                        let info = store.engine.vocabulary.catalog.meaningInfo(meaningId: row.meaningId)
                        HStack(alignment: .top, spacing: 12) {
                            IconTile(symbol: "note.text", size: 34)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("\(info?.candidate.headword ?? row.meaningId) · \(info?.sense.cn ?? "")")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Theme.textPrimary)
                                Text(row.body)
                                    .font(.system(size: 13))
                                    .foregroundStyle(Theme.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                            Button("查看词卡") { store.openVocabularyDetail(meaningId: row.meaningId) }
                                .buttonStyle(LinkButtonStyle())
                        }
                        .padding(.horizontal, 14).padding(.vertical, 9)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
            }
        }
    }
}

// MARK: - Growth

struct VocabularyGrowthPanel: View {
    @EnvironmentObject var store: AppStore
    @State private var selectedRow: VocabularyGrowthRow?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let report = store.vocabularyGrowth {
                coverage(report)
                rows(report)
                Text("有效检查只统计独立、辅助与待复练；自评、跳过、设备问题记未评估，不推进间隔。有效样本不足 5 条时只显示次数，不估算比例。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            } else {
                ProgressView("正在汇总本机单词记录…").padding(.top, 24)
            }
        }
        .sheet(item: $selectedRow) { row in
            VocabularyGrowthEvidenceSheet(row: row).environmentObject(store)
        }
    }

    private func coverage(_ report: VocabularyGrowthReport) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("词库与进度（查询与学习分开统计）")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            HStack(spacing: 10) {
                growthCell("候选词头", "\(report.totalCandidates)", "本地清单去重")
                growthCell("有中文释义", "\(report.glossCandidates)", "目录层已填释义")
                growthCell("已安装可查", "\(report.resolvedCandidates)", "内容库含该词条")
                growthCell("可练词条", "\(report.trainableCandidates)", "已装且词头音频可播")
                growthCell("学习中", "\(report.learningMeanings)", "有作答或掌握记录")
                growthCell("已掌握", "\(report.masteredMeanings)", "至少一项能力独立")
                growthCell("今日待复习", "\(report.dueToday)", "自动 + 手动")
            }
            Text("统计范围：\(report.fromDay) 至 \(report.toDay) · 有效检查 \(report.totalValid) · 未评估 \(report.totalNotEvaluated)")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
        .softCard(padding: 16, radius: 16, fill: Theme.cardMuted)
    }

    private func growthCell(_ title: String, _ value: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 11, weight: .medium)).foregroundStyle(Theme.textTertiary)
            Text(value).font(.system(size: 18, weight: .bold)).foregroundStyle(Theme.textPrimary)
            Text(detail).font(.system(size: 11)).foregroundStyle(Theme.textTertiary).lineLimit(1)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func rows(_ report: VocabularyGrowthReport) -> some View {
        VStack(spacing: 10) {
            ForEach(report.rows) { row in
                Button {
                    selectedRow = row
                } label: {
                    HStack(spacing: 14) {
                        IconTile(symbol: row.abilities.first?.symbolName ?? "book", size: 40)
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Text(row.label).font(.system(size: 16, weight: .bold)).foregroundStyle(Theme.textPrimary)
                                if row.valid < 5 {
                                    StatusBadge(text: "样本不足 5 · 只显示次数", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                                } else if let rate = row.rateText {
                                    StatusBadge(text: "独立 \(rate)", foreground: Theme.greenText, background: Theme.greenSoft)
                                }
                            }
                            Text("稳定通过 \(row.stable) · 初次独立 \(row.initialIndependent) · 辅助 \(row.assisted) · 待复练 \(row.retry) · 未评估 \(row.notEvaluated)（自评 \(row.selfAssessed)） · 有效 \(row.valid)")
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.textTertiary)
                    }
                    .cardStyle(padding: 14, radius: 14)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("vocab.growth.row.\(row.id)")
            }
        }
    }
}

struct VocabularyGrowthEvidenceSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let row: VocabularyGrowthRow

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(row.label) · 证据")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("稳定通过 \(row.stable) · 初次独立 \(row.initialIndependent) · 辅助 \(row.assisted) · 待复练 \(row.retry) · 未评估 \(row.notEvaluated)（自评 \(row.selfAssessed)） · 有效 \(row.valid)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Button("关闭") { dismiss() }
                    .buttonStyle(SecondaryButtonStyle())
            }
            Rectangle().fill(Theme.border).frame(height: 1)
            if row.evidences.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "tray").font(.system(size: 28)).foregroundStyle(Theme.textTertiary)
                    Text("这个范围内还没有对应的作答证据。").font(.system(size: 14)).foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(row.evidences) { ev in
                            HStack(alignment: .top, spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(ev.lemma) · \(ev.cn)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("\(ev.taskType.displayName) · \(ev.ability.masteryLabel) · \(ev.day)")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Theme.textTertiary)
                                }
                                Spacer()
                                StatusBadge(text: ev.classification.displayName + (ev.selfAssessed ? " · 自评" : ""), foreground: badgeColor(ev.classification), background: badgeBg(ev.classification))
                            }
                            .padding(12)
                            .background(Theme.cardMuted)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 620, height: 500)
        .background(Theme.card)
    }

    private func badgeColor(_ c: Classification) -> Color {
        switch c {
        case .independent: return Theme.greenText
        case .assisted: return Theme.accent
        case .retry: return Theme.amberText
        case .notEvaluated: return Theme.textSecondary
        }
    }

    private func badgeBg(_ c: Classification) -> Color {
        switch c {
        case .independent: return Theme.greenSoft
        case .assisted: return Theme.mintSoft
        case .retry: return Theme.amberBg
        case .notEvaluated: return Theme.neutralBadgeBg
        }
    }
}

// MARK: - Word detail

struct VocabularyWordDetailSheet: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let detail = store.vocabularyDetail {
                header(detail)
                Rectangle().fill(Theme.border).frame(height: 1)
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        sensesSection(detail)
                        if let sense = store.vocabularyDetailCurrentSense {
                            if !detail.example.isEmpty || !sense.cn.isEmpty {
                                exampleSection(detail)
                            }
                            collocationsSection(detail)
                            reviewActions(detail, sense: sense)
                            noteSection(sense)
                        }
                        if !detail.forms.isEmpty {
                            Text("词形：" + detail.forms.map { "\($0.form)（\($0.label)）" }.joined(separator: " · "))
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textTertiary)
                        }
                        sourceLine(detail)
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 720, height: 620)
        .background(Theme.card)
        .sheet(isPresented: Binding(get: { store.vocabularyTutor != nil }, set: { if !$0 { store.closeVocabularyTutor() } })) {
            VocabularyTutorSheet().environmentObject(store)
        }
    }

    private func header(_ detail: VocabularyWordDetail) -> some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 10) {
                    Text(detail.lemma)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    if !detail.availableInContent {
                        StatusBadge(text: "未安装/不可查", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                    if !detail.status.isEmpty {
                        StatusBadge(text: detail.status, foreground: Theme.accent, background: Theme.mintSoft)
                    }
                    if detail.reviewStatus != "published" {
                        StatusBadge(text: detail.reviewStatus, foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
                HStack(spacing: 10) {
                    if !detail.phonetic.isEmpty {
                        Text(detail.phonetic).font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.textSecondary)
                    } else {
                        Text("音标待补齐").font(.system(size: 12)).foregroundStyle(Theme.amberText)
                    }
                    Text("\(detail.domain.isEmpty ? "未分类" : detail.domain) / \(detail.topic.isEmpty ? "未分类" : detail.topic)")
                        .font(.system(size: 12)).foregroundStyle(Theme.textTertiary)
                    if let rank = detail.rank { Text("候选 #\(rank)").font(.system(size: 12)).foregroundStyle(Theme.textTertiary) }
                }
            }
            Spacer()
            if detail.audioAvailable {
                Button {
                    store.vocabularyDetailPlay()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2").font(.system(size: 13, weight: .semibold))
                        Text("听发音")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("vocab.detail.play")
            } else {
                Text(detail.availableInContent ? "词头音频缺失" : "未安装词条与音频")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            }
            Button("关闭") { store.closeVocabularyDetail() }
                .buttonStyle(SecondaryButtonStyle())
        }
    }

    private func sensesSection(_ detail: VocabularyWordDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("义项（按义项独立记录证据）")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textTertiary)
            if detail.senses.isEmpty {
                Text("这个候选词头尚无可用义项；候选清单信息不等于已安装或可练。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.amberText)
            } else {
                ForEach(detail.senses, id: \.meaningId) { sense in
                    let selected = store.vocabularyDetailMeaningId == sense.meaningId
                    Button {
                        store.vocabularyDetailSelectMeaning(sense.meaningId)
                    } label: {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(selected ? Theme.accent : Theme.textTertiary)
                                .font(.system(size: 14))
                                .padding(.top, 1)
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(sense.pos.isEmpty ? "词性待完善" : sense.pos)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(sense.pos.isEmpty ? Theme.amberText : Theme.accent)
                                    Text(sense.cn).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                                    if sense.reviewStatus != "published" {
                                        StatusBadge(text: sense.reviewStatus, foreground: Theme.amberText, background: Theme.amberBg)
                                    }
                                }
                                if !sense.enGloss.isEmpty {
                                    Text(sense.enGloss).font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
                                }
                                Text(sense.meaningId).font(.system(size: 11)).foregroundStyle(Theme.textTertiary)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(selected ? Theme.selection : Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func exampleSection(_ detail: VocabularyWordDetail) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("示范例句").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textTertiary)
            if detail.example.isEmpty {
                Text("暂无已审示范例句；未审校的编辑稿不会显示或用于正式检查。").font(.system(size: 13)).foregroundStyle(Theme.amberText)
            } else {
                Text(detail.example).font(.system(size: 17, weight: .semibold)).foregroundStyle(Theme.textPrimary).fixedSize(horizontal: false, vertical: true)
                Text(detail.translation).font(.system(size: 13)).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                Text("用于首周教学示范，不作为独立检查题。").font(.system(size: 11)).foregroundStyle(Theme.textTertiary)
            }
        }
    }

    private func collocationsSection(_ detail: VocabularyWordDetail) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("常用搭配").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textTertiary)
            if detail.collocations.isEmpty {
                Text("暂无已审搭配材料；暂不开放搭配专项。").font(.system(size: 13)).foregroundStyle(Theme.amberText)
            } else {
                ForEach(detail.collocations, id: \.text) { item in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(item.text).font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.accentStrong)
                        Text(item.cn).font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        }
    }

    private func reviewActions(_ detail: VocabularyWordDetail, sense: VocabularySense) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("练习与复习").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textTertiary)
            if !detail.availableInContent {
                Text("当前只显示候选目录信息；安装对应课程包/词典后才可练习并记录词义证据。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            }
            HStack(spacing: 8) {
                practiceButton("看词识义", .recognition, enabled: detail.availableInContent)
                practiceButton("听音识义", .listening, enabled: detail.availableInContent && detail.audioAvailable)
                practiceButton("单词拼写", .spelling, enabled: detail.availableInContent)
                practiceButton("主动口语", .speaking, enabled: detail.availableInContent)
                practiceButton("场景搭配", .collocation, enabled: detail.availableInContent && !detail.collocations.isEmpty)
            }
            HStack(spacing: 8) {
                ForEach([Ability.reading, .listening, .speaking, .spelling], id: \.self) { ability in
                    let active = store.vocabularyDetailReviewAbilities.contains(ability.rawValue)
                    Button {
                        store.vocabularyDetailToggleReview(ability: ability)
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: active ? "checkmark.circle.fill" : "plus.circle").font(.system(size: 11, weight: .semibold))
                            Text(active ? "已加入\(ability.masteryLabel)" : "复习\(ability.masteryLabel)")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                Spacer()
            }
            HStack(spacing: 8) {
                Button {
                    store.vocabularyDetailToggleFavorite()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: store.vocabularyDetailFavorite ? "star.fill" : "star").font(.system(size: 12, weight: .semibold))
                        Text(store.vocabularyDetailFavorite ? "已收藏此义项" : "收藏此义项")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("vocab.detail.favorite")
                Button {
                    store.askVocabularyTutor(meaningId: sense.meaningId, ability: .reading)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "sparkles").font(.system(size: 12, weight: .semibold))
                        Text("问 AI 教师")
                    }
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("vocab.detail.tutor")
                Spacer()
            }
        }
    }

    private func practiceButton(_ title: String, _ type: VocabularyTaskType, enabled: Bool) -> some View {
        Button(title) {
            guard let mid = store.vocabularyDetailMeaningId else { return }
            store.startVocabularyPractice(meaningId: mid, type: type)
        }
        .buttonStyle(SecondaryButtonStyle())
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.45)
    }

    private func noteSection(_ sense: VocabularySense) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("个人笔记（只保存在本机，随备份导出）").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.textTertiary)
            HStack(spacing: 8) {
                TextField("记下这个词义、搭配或易错点…", text: $store.vocabularyDetailNote)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13))
                    .padding(.horizontal, 11).padding(.vertical, 8)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                Button("保存笔记") { store.vocabularyDetailSaveNote() }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    private func sourceLine(_ detail: VocabularyWordDetail) -> some View {
        let packs = detail.sourcePackIds.isEmpty ? (detail.availableInContent ? "来源待补齐" : "未安装") : detail.sourcePackIds.joined(separator: "、")
        let suffix = detail.candidateId.map { " · 候选 \($0)" } ?? ""
        let status = detail.status.isEmpty ? "" : " · 目录状态：\(detail.status)"
        return Text("来源：\(packs)\(suffix)\(status) · 评价状态：\(detail.reviewStatus == "published" ? "已发布" : detail.reviewStatus)")
            .font(.system(size: 11))
            .foregroundStyle(Theme.textTertiary)
    }
}

struct VocabularyTutorSheet: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("AI 教师 · \(store.vocabularyTutor?.title ?? "")")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    if let meaning = store.vocabularyTutor?.meaning {
                        Text(meaning).font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                    }
                }
                Spacer()
                Button("关闭") { store.closeVocabularyTutor() }
                    .buttonStyle(SecondaryButtonStyle())
            }
            if let tutor = store.vocabularyTutor {
                HStack(spacing: 8) {
                    StatusBadge(text: tutor.source, foreground: Theme.accent, background: Theme.mintSoft)
                    if tutor.isLoading { ProgressView().controlSize(.small) }
                }
                ScrollView {
                    Text(tutor.response)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                if let note = tutor.note {
                    Text(note).font(.system(size: 12)).foregroundStyle(Theme.amberText)
                }
                Text("AI 只提供讲解建议，不修改正式成绩，不生成发音分数。")
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(24)
        .frame(width: 560, height: 420)
        .background(Theme.card)
    }
}
