import SwiftUI
import EnglishOSCore

enum GuidedPage: Hashable {
    case home, course, review, library, history, lesson(String)

    var section: V2Section {
        switch self {
        case .home, .lesson: return .start
        case .course: return .path
        case .review: return .mistakes
        case .library: return .library
        case .history: return .history
        }
    }
}

extension AppStore {
    var guidedRoutes: [[String]] {
        guard let catalog = stageCatalog else { return [] }
        return ExpressionStage.routes(requiredIDs: Dictionary(uniqueKeysWithValues:
            catalog.gates.map { ($0.id, $0.requiredSections.map(\.id)) }))
    }

    var followingGuidedPath: Bool {
        for page in pages.reversed() {
            switch page {
            case .stageSection: continue
            case .guided(.course), .guided(.home), .guided(.lesson): return true
            default: return false
            }
        }
        return false
    }
}

struct GuidedView: View {
    @EnvironmentObject private var store: AppStore
    let page: GuidedPage
    private let key = "expression.journal.v1"
    private let lessons = ExpressionLesson.firstStage
    @State private var journal = ExpressionJournal()
    @State private var failure: String?
    @State private var loaded = false
    @State private var routes: [[String]] = []
    @State private var nextSection: String?
    @State private var expanded = Set<Int>()
    @State private var learned = Set<String>()
    @State private var checking = false

    private var finished: Int { lessons.filter { journal.records[$0.id]?.completed != nil }.count }
    private var due: [ExpressionLesson] {
        lessons.filter { (journal.records[$0.id]?.due ?? .distantFuture) <= Date() }
    }

    var body: some View {
        StageScaffold {
            if let failure {
                Label(failure, systemImage: "exclamationmark.triangle")
                Button("重新读取") { load() }.buttonStyle(SecondaryButtonStyle())
            } else if !loaded { ProgressView() }
            else {
                switch page {
                case .home: home
                case .course: course
                case .history: history
                case .library: library
                case .review: review
                case .lesson(let id):
                    if let lesson = lessons.first(where: { $0.id == id }) {
                        ExpressionPlayer(lesson: lesson, progress: Binding(
                            get: { journal.records[id] ?? ExpressionProgress() },
                            set: { journal.records[id] = $0; journal.lastID = id; save() }),
                            next: journal.next, open: { start($0) })
                    } else { Button("回到今日学习") { store.selectV2Section(.start) } }
                }
            }
        }
        .onAppear { load() }
        .task(id: routes) {
            guard !routes.isEmpty, let progress = store.stageProgress else { return }
            let ids = routes.flatMap { $0 }
            let done = await Task.detached(priority: .userInitiated) {
                Set(ids.filter { progress.sectionProgress(sectionID: $0)?.isLearned == true })
            }.value
            guard !Task.isCancelled else { return }
            learned = done
            nextSection = ids.first { !done.contains($0) }
            if let nextSection, journal.next == nil, let i = routes.firstIndex(where: { $0.contains(nextSection) }) {
                expanded = [i + 2]
            }
            checking = false
        }
    }

    private func load() {
        failure = nil
        if let raw = store.engine.userDB.preference(key) {
            guard let restored = try? JSONDecoder().decode(ExpressionJournal.self, from: Data(raw.utf8)), restored.valid() else {
                failure = "课程记录无法读取，已保留原记录。请先检查备份。"; return
            }
            journal = restored
        } else { journal = ExpressionJournal() }
        if page == .course || page == .home && journal.next == nil {
            routes = store.guidedRoutes
            checking = !routes.isEmpty && store.stageProgress != nil
            expanded = [1]
        }
        loaded = true
    }

    private func save() {
        guard failure == nil, let data = try? JSONEncoder().encode(journal) else { return }
        let text = String(decoding: data, as: UTF8.self)
        store.engine.userDB.setPreference(key, text)
        if store.engine.userDB.preference(key) != text { failure = "保存失败，请检查磁盘空间。重新读取会恢复到上次保存的位置。" }
    }

    private func start(_ lesson: ExpressionLesson, review: Bool = false) {
        var record = journal.records[lesson.id] ?? ExpressionProgress()
        if record.step == .summary { record.begin(lesson, review: review) }
        journal.records[lesson.id] = record
        journal.lastID = lesson.id
        save()
        if failure == nil { store.navigate(to: .guided(.lesson(lesson.id))) }
    }

    private func number(_ lesson: ExpressionLesson) -> String {
        String(format: "%02d", (lessons.firstIndex { $0.id == lesson.id } ?? 0) + 1)
    }

    @ViewBuilder private var home: some View {
        if let lesson = journal.next {
            let active = journal.records[lesson.id]
            let reviewing = active?.reviewing == true
            Label("第 1 阶段   描述自己和别人     ·     第 \(number(lesson)) 课", systemImage: "book.open")
                .foregroundStyle(Theme.accent).font(Theme.sectionFont)
            ProgressView(value: Double(finished), total: Double(lessons.count)).tint(Theme.accent)
            Text(lesson.title).font(.largeTitle.bold())
            if !reviewing && (active == nil || active?.step == .teach) {
                Text(lesson.example).font(.title).foregroundStyle(Theme.accent)
            }
            Text(reviewing ? "复习上次的句子" : (lesson.id == "busy" ? "学会用 I am 描述自己的状态，独立写出一句回答。" : lesson.writing)).font(Theme.sectionFont)
            Text(reviewing ? "1 道回忆练习" : "约 10 分钟   ·   \(lesson.tasks.count) 道练习   ·   1 次独立造句")
                .foregroundStyle(Theme.textSecondary)
            Button(active == nil ? "开始学习" : "继续学习", systemImage: "play.fill") { start(lesson) }
                .buttonStyle(PrimaryButtonStyle()).keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("expression.start")
            Divider()
            Text("本阶段已完成 \(finished) / \(lessons.count) 课").foregroundStyle(Theme.textSecondary)
            if let next = lessons.first(where: { $0.id != lesson.id && journal.records[$0.id]?.completed == nil }) {
                Text("下一课   \(next.title)")
            }
        } else if checking { ProgressView("正在恢复课程进度…") }
        else if let id = nextSection, let section = store.stageCatalog?.section(id: id),
                  let i = routes.firstIndex(where: { $0.contains(id) }) {
            Text("第 \(i + 2) 阶段   \(ExpressionStage.continuation[i].title)").foregroundStyle(Theme.accent)
            Text(section.title).font(.largeTitle.bold())
            Text(section.objective)
            Button("继续学习", systemImage: "play.fill") { store.openStageSection(sectionID: id) }.buttonStyle(PrimaryButtonStyle())
        } else if routes.isEmpty || store.stageProgress == nil { Text(store.stageLoadError ?? "后续课程暂时无法读取。") }
        else {
            Text("课程已学完").font(.title.bold())
            Button("回顾课程") { store.selectV2Section(.path) }.buttonStyle(PrimaryButtonStyle())
        }
        if !due.isEmpty { Button("今日复习   \(due.count) 课") { store.selectV2Section(.mistakes) }.buttonStyle(LinkButtonStyle()) }
    }

    private func expandedBinding(_ index: Int) -> Binding<Bool> {
        Binding(get: { expanded.contains(index) }, set: { open in
            if open { expanded.insert(index) } else { expanded.remove(index) }
        })
    }

    @ViewBuilder private var course: some View {
        DisclosureGroup("01   描述自己和别人     \(finished) / \(lessons.count)", isExpanded: expandedBinding(1)) {
            ForEach(lessons) { lesson in
                let record = journal.records[lesson.id]
                row("\(number(lesson))    \(lesson.title)", record?.step == .summary ? "再学一次" : (record == nil ? "开始" : "继续")) { start(lesson) }
            }
        }
        if routes.isEmpty { Text(store.stageLoadError ?? "后续课程暂时无法读取。") }
        ForEach(routes.indices, id: \.self) { i in
            Divider()
            DisclosureGroup(String(format: "%02d   ", i + 2) + ExpressionStage.continuation[i].title, isExpanded: expandedBinding(i + 2)) {
                ForEach(routes[i], id: \.self) { id in
                    if let section = store.stageCatalog?.section(id: id) {
                        row(section.title, learned.contains(id) ? "回看" : "学习") {
                            store.openStageSection(sectionID: id)
                        }
                    }
                }
            }
        }
    }

    private func row(_ title: String, _ action: String, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            HStack {
                Text(title).multilineTextAlignment(.leading)
                Spacer()
                Text(action).foregroundStyle(Theme.accent)
                Image(systemName: "chevron.right").foregroundStyle(Theme.textSecondary)
            }.padding(.vertical, 9).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    @ViewBuilder private var review: some View {
        let dueIDs = Set(due.map(\.id))
        let pending = lessons.filter { dueIDs.contains($0.id) || journal.records[$0.id]?.missed.isEmpty == false }
        Text("待复习与易错句").font(Theme.sectionFont)
        if pending.isEmpty { Text("目前没有到期或答错的句子。") }
        ForEach(pending) { lesson in
            if let record = journal.records[lesson.id] {
                row(lesson.title + (record.missed.isEmpty ? "    ·    今日到期" : "    ·    待巩固 \(record.missed.count) 题"), record.step == .summary ? "复习" : "继续本课") { start(lesson, review: true) }
            }
        }
        Divider()
        row("原课程复习", "查看") { store.v2CenterTab = .review; store.navigate(to: .v2Center) }
        row("原课程错题", "查看") { store.v2CenterTab = .mistakes; store.navigate(to: .v2Center) }
    }

    @ViewBuilder private var history: some View {
        Text("第一阶段   已完成 \(finished) / \(lessons.count) 课").font(Theme.sectionFont)
        ForEach(lessons) { lesson in
            if let record = journal.records[lesson.id], let date = record.completed {
                Text("\(lesson.title)   ·   \(date.formatted(date: .abbreviated, time: .omitted))").bold()
                Text(record.writing).textSelection(.enabled)
                if let due = record.due { Text("下次复习   \(due.formatted(date: .abbreviated, time: .omitted))").foregroundStyle(Theme.textSecondary) }
                Divider()
            }
        }
        row("统一笔记与学习中心", "打开") { store.navigate(to: .v2Center) }
        row("学习报告", "打开") { store.navigate(to: .report) }
    }

    @ViewBuilder private var library: some View {
        Text("选修与查阅").font(Theme.sectionFont)
        row("美式音标", "选修") { store.openStageGate("G02") }
        row("自然拼读", "选修") { store.openStageGate("G03") }
        row("基础 300 词", "查看") { store.openStageGate("G04") }
        row("离线词典", "查词") { store.navigate(to: .dictionary(query: "")) }
        Divider()
        Text("原课程与进度").font(Theme.sectionFont)
        ForEach([V2Section.today, .courses, .stageLearning, .specialty, .scenes]) { item in
            row(item.title, "打开") { store.navigate(to: item.page) }
        }
    }
}
