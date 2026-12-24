import SwiftUI
import EnglishOSCore

struct ExpressionPlayer: View {
    @EnvironmentObject private var store: AppStore
    let lesson: ExpressionLesson
    @Binding var progress: ExpressionProgress
    let next: ExpressionLesson?
    let open: (ExpressionLesson) -> Void
    @FocusState private var editing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text(progress.reviewing ? "回忆练习" : "第 1 阶段   ·   描述自己和别人").foregroundStyle(Theme.accent)
                Spacer()
                Button("笔记", systemImage: "square.and.pencil") {
                    store.v2NoteEditor = store.noteTarget(kind: .lesson, refID: "expression.\(lesson.id)")
                }.buttonStyle(LinkButtonStyle())
                Button("回今日学习") { store.selectV2Section(.start) }.buttonStyle(LinkButtonStyle())
            }
            Text(lesson.title).font(.largeTitle.bold())
            if !progress.reviewing {
                ProgressView(value: Double(phase), total: 4).tint(Theme.accent)
            }
            switch progress.step {
            case .teach: teaching
            case .practice: practice
            case .write: writing
            case .compare: comparison
            case .summary: summary
            }
        }
        .lineSpacing(5)
        .frame(maxWidth: 800, alignment: .leading)
        .frame(maxWidth: .infinity, alignment: .center)
        .onAppear {
            store.clockSource = "lesson"
            store.clockRefId = "expression.\(lesson.id)"
            if progress.step != .summary { store.startClockIfNeeded() }
            focusInput()
        }
        .onChange(of: progress.step) { _, step in
            store.stopAudio()
            if step == .summary { store.stopClockTimer() }
            focusInput()
        }
        .onChange(of: progress.submitted) { _, _ in focusInput() }
        .onChange(of: progress.draft) { _, _ in store.noteInteraction() }
    }

    private var phase: Int {
        switch progress.step {
        case .teach: return 1
        case .practice: return 2
        case .write, .compare: return 3
        case .summary: return 4
        }
    }

    private func focusInput() {
        editing = progress.step == .write || (progress.step == .practice && !progress.submitted)
    }

    private func advance() {
        store.noteInteraction()
        progress.advance(lesson)
    }

    private func listen(_ text: String) -> some View {
        Button { store.playSentenceText(text) } label: { Image(systemName: "speaker.wave.2") }
            .buttonStyle(.plain).foregroundStyle(Theme.accent)
            .help("播放本机合成示范音").accessibilityLabel("播放 \(text)")
    }

    @ViewBuilder private var teaching: some View {
        HStack {
            Text(lesson.example).font(.title.bold()).foregroundStyle(Theme.accent).textSelection(.enabled)
            listen(lesson.example)
        }
        Text(lesson.why).font(Theme.sectionFont).fixedSize(horizontal: false, vertical: true)
        Divider()
        Text("本课用词").bold()
        ForEach(lesson.words.components(separatedBy: " · "), id: \.self) { word in
            let english = String(word.prefix { $0.isASCII || $0 == "’" }).trimmingCharacters(in: .whitespaces)
            HStack { listen(english); Text(word) }
        }
        Label(lesson.pitfall, systemImage: "lightbulb").foregroundStyle(Theme.textSecondary)
        Button("开始练习", action: advance).buttonStyle(PrimaryButtonStyle()).keyboardShortcut(.defaultAction)
    }

    @ViewBuilder private var practice: some View {
        let item = lesson.tasks[progress.task]
        let correct = item.matches(progress.draft)
        Text(progress.reviewing ? "不看例句，凭记忆写一遍" : "\(progress.solved.count + 1) / \(lesson.tasks.count)    ·    \(progress.task == 0 ? "跟着练" : "自己写")")
            .foregroundStyle(Theme.textSecondary)
        Text(item.prompt).font(.title2.bold())
        TextField("输入英文", text: $progress.draft).textFieldStyle(.roundedBorder).font(.title3)
            .focused($editing).disabled(progress.submitted).onSubmit { progress.submit(lesson) }
        if progress.submitted {
            if correct {
                Label("写对了", systemImage: "checkmark.circle.fill").foregroundStyle(Theme.accent)
                Button(progress.reviewing ? "完成复习" : (progress.solved.count + 1 == lesson.tasks.count ? "独立造句" : "下一题"), action: advance)
                    .buttonStyle(PrimaryButtonStyle()).keyboardShortcut(.defaultAction)
            } else {
                Text(lesson.feedback(progress.draft)).foregroundStyle(Theme.amberText)
                HStack { Text("参考写法：\(item.answers[0])").font(Theme.sectionFont); listen(item.answers[0]) }
                Button("再写一次") { progress.retry() }.buttonStyle(PrimaryButtonStyle()).keyboardShortcut(.defaultAction)
            }
        } else {
            Button("检查答案") { progress.submit(lesson) }.buttonStyle(PrimaryButtonStyle())
                .disabled(progress.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if !progress.reviewing && progress.solved.count + 1 < lesson.tasks.count {
                Button("换一道，稍后再做") { progress.changeQuestion(lesson) }.buttonStyle(LinkButtonStyle())
            }
        }
    }

    @ViewBuilder private var writing: some View {
        Text("独立造句").foregroundStyle(Theme.accent)
        Text(lesson.writing).font(Theme.sectionFont)
        TextField("写下你的句子", text: $progress.draft, axis: .vertical)
            .lineLimit(3...8).focused($editing).textFieldStyle(.roundedBorder).font(.title3)
        Button("对照例句", action: advance).buttonStyle(PrimaryButtonStyle())
            .disabled(progress.draft.range(of: "[A-Za-z]", options: .regularExpression) == nil)
    }

    @ViewBuilder private var comparison: some View {
        Text("你的表达").bold()
        Text(progress.draft).font(.title3).textSelection(.enabled)
        Divider()
        Text("一种写法").bold()
        Text(lesson.sample).textSelection(.enabled)
        Label(lesson.pitfall, systemImage: "lightbulb")
        Text("自由造句只做对照，不计正式成绩。").foregroundStyle(Theme.textSecondary)
        HStack {
            Button("完成本课", action: advance).buttonStyle(PrimaryButtonStyle())
            Button("修改句子") { progress.step = .write }.buttonStyle(SecondaryButtonStyle())
        }
    }

    @ViewBuilder private var summary: some View {
        Label(progress.reviewing ? "本次复习完成" : "本课练习完成", systemImage: "checkmark.circle.fill")
            .font(.title2.bold()).foregroundStyle(Theme.accent)
        Text(lesson.why)
        if !progress.writing.isEmpty { Text("我的句子：\(progress.writing)").textSelection(.enabled) }
        if let due = progress.due {
            Text("待巩固 \(progress.missed.count) 题   ·   下次复习 \(due.formatted(date: .abbreviated, time: .omitted))")
            if progress.reviewing && progress.missed.contains(progress.task) {
                Text(progress.assisted ? "这次看过参考写法，留到下次再独立试一次。" : "这是提前练习，原复习日期不变。")
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        if let next {
            Button("下一课：\(next.title)") { open(next) }.buttonStyle(PrimaryButtonStyle())
        } else {
            Button("查看后续课程") { store.selectV2Section(.path) }.buttonStyle(PrimaryButtonStyle())
        }
        Button("今天先学到这里") { store.selectV2Section(.start) }.buttonStyle(LinkButtonStyle())
    }
}
