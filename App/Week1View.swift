import SwiftUI
import EnglishOSCore

struct Week1RootPanel: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        if let day = store.week1SelectedDay {
            Week1DayView(day: day)
        } else {
            Week1HomeView()
        }
    }
}

// MARK: - Overview

struct Week1HomeView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let overview = store.week1Overview, overview.hasContent {
                summaryCard(overview)
                ForEach(overview.days) { day in
                    dayRow(day)
                }
                transferRow(overview)
                Text("每天最多 10 个新词；只有把当天的听辨材料处理完（提交或跳过）才解锁下一天，打开页面不会自动推进。单次可用 5 分钟，断点会保留原题。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("首周课程尚未安装")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("请在资源中心检查首周课程包（WEEK1 1.2.1）。课程数据与配音独立存放在只读内容库，不会改动个人学习数据。")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                    Button("打开资源中心") { store.navigate(to: .resources) }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("week1.openResources")
                }
                .cardStyle(padding: 16, radius: 16)
            }
        }
        .onAppear {
            if store.week1Overview == nil { store.refreshWeek1() }
        }
    }

    private func summaryCard(_ overview: Week1ProgressSummary) -> some View {
        let fullyDoneDays = overview.days.filter { $0.fullyDone }.count
        let processedDays = overview.days.filter { $0.completed }.count
        return HStack(alignment: .top, spacing: 14) {
            IconTile(symbol: "calendar.badge.clock", size: 44, tint: Theme.accentStrong, fill: Theme.mintSoft)
            VStack(alignment: .leading, spacing: 5) {
                Text("首周 60 词 · 七天路径")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("已练完 \(fullyDoneDays)/6 · 已处理 \(processedDays)/6（含跳过） · 当前进度 D\(overview.currentDay) · 第 7 天综合复测\(overview.d7Unlocked ? "已解锁" : "待解锁")")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                Text("每天 10 词、20 条听辨；听辨只给音频与两条乱序中文选项，提交后才解释混淆点。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 8)
        }
        .cardStyle(padding: 16, radius: 16)
    }

    private func dayRow(_ progress: Week1DayProgress) -> some View {
        let lesson = store.week1Lesson(day: progress.day)
        let statusText: String
        let statusColor: Color
        let statusBg: Color
        if progress.fullyDone {
            statusText = "已练完"; statusColor = Theme.greenText; statusBg = Theme.greenSoft
        } else if progress.completed {
            statusText = "已处理（跳过 \(progress.listeningSkipped)）"; statusColor = Theme.amberText; statusBg = Theme.amberBg
        } else if progress.unlocked {
            statusText = "进行中"; statusColor = Theme.accent; statusBg = Theme.mintSoft
        } else {
            statusText = "未解锁"; statusColor = Theme.textSecondary; statusBg = Theme.neutralBadgeBg
        }
        return HStack(alignment: .center, spacing: 14) {
            IconTile(symbol: progress.fullyDone ? "checkmark.circle.fill" : (progress.completed ? "minus.circle" : (progress.unlocked ? "calendar" : "lock.fill")), size: 40, tint: statusColor, fill: progress.completed ? statusBg : Theme.cardMuted)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text("D\(progress.day)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(statusText)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(statusColor)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(statusBg)
                        .clipShape(Capsule())
                    if progress.day == 1 && !progress.completed {
                        StatusBadge(text: "可离线学习", foreground: Theme.accent, background: Theme.mintSoft)
                    }
                }
                Text(lesson?.goal ?? "首周主题课程")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(2)
                Text("听辨完成 \(progress.listeningDone)/\(progress.listeningTotal) · 跳过 \(progress.listeningSkipped) · 卡片 \(progress.cardsStudied)/\(progress.cardTotal)")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 8)
            Button(progress.fullyDone ? "复习" : "进入") { store.openWeek1Day(progress.day) }
                .buttonStyle(progress.unlocked ? AnyButtonStyle(PrimaryButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))
                .disabled(!progress.unlocked)
                .accessibilityIdentifier("week1.day.\(progress.day)")
        }
        .cardStyle(padding: 14, radius: 14)
    }

    private func transferRow(_ overview: Week1ProgressSummary) -> some View {
        let transfer = store.week1TransferOverview
        let formal = transfer?.formalAvailable ?? false
        return HStack(alignment: .center, spacing: 14) {
            IconTile(symbol: overview.d7Unlocked ? "arrow.triangle.branch" : "lock.fill", size: 40, tint: overview.d7Unlocked ? Theme.amberText : Theme.textTertiary, fill: overview.d7Unlocked ? Theme.amberBg : Theme.cardMuted)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text("D7 · 模拟交接综测")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.textPrimary)
                    StatusBadge(text: overview.d7Unlocked ? (formal ? "6 组未见题" : "练习模式") : "未解锁", foreground: overview.d7Unlocked ? Theme.amberText : Theme.textSecondary, background: overview.d7Unlocked ? Theme.amberBg : Theme.neutralBadgeBg)
                }
                Text(overview.d7Unlocked ? (transfer?.reason ?? "六次听请求 → 口头确认 → 短消息，每次 5 分钟；交卷后再看反馈。") : "完成 D1–D6 后解锁；不新增词。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("已提交 \(overview.d7SubmittedFamilies.count)/6 组")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 8)
            Button(formal ? "进入复测" : "进入练习") { store.openWeek1Day(7) }
                .buttonStyle(overview.d7Unlocked ? AnyButtonStyle(PrimaryButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))
                .disabled(!overview.d7Unlocked)
                .accessibilityIdentifier("week1.day.7")
        }
        .cardStyle(padding: 14, radius: 14)
    }
}

// MARK: - Day

struct Week1DayView: View {
    @EnvironmentObject var store: AppStore
    let day: Int

    var body: some View {
        if day == 7 {
            Week1TransferView()
        } else if store.week1ListeningSession != nil {
            Week1ListeningQuizView()
        } else {
            dayContent
        }
    }

    private var dayContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            topBar
            if let lesson = store.week1Lesson(day: day) {
                lessonCard(lesson)
            }
            Week1DialogueCard(day: day)
            Week1ListeningSection(day: day)
            cardsSection
        }
        .onAppear { store.noteInteraction() }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                store.closeWeek1Day()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                    Text("返回首周目录")
                }
            }
            .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            .accessibilityIdentifier("week1.day.back")
            Spacer()
            if store.week1AudioIssue != nil {
                Button("资源中心修复") { store.navigate(to: .resources) }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("week1.repair")
            }
            if let info = store.week1Overview?.days.first(where: { $0.day == day }) {
                if info.fullyDone {
                    StatusBadge(text: "D\(day) 已练完", foreground: Theme.greenText, background: Theme.greenSoft)
                } else if info.completed {
                    StatusBadge(text: "D\(day) 已处理（跳过 \(info.listeningSkipped)）", foreground: Theme.amberText, background: Theme.amberBg)
                } else {
                    StatusBadge(text: "D\(day) 进行中", foreground: Theme.accent, background: Theme.mintSoft)
                }
            }
        }
    }

    private func lessonCard(_ lesson: Week1LessonRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text("D\(day) · \(lesson.goal)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(lesson.focus, id: \.self) { item in
                    Text(item)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, 9).padding(.vertical, 4)
                        .background(Theme.mintSoft)
                        .clipShape(Capsule())
                }
                ForEach(lesson.frames, id: \.self) { item in
                    Text(item)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(.horizontal, 9).padding(.vertical, 4)
                        .background(Theme.cardMuted)
                        .clipShape(Capsule())
                }
            }
            Text("提示：\(lesson.cue)")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
            Text("换情境：\(lesson.swap)")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
            Text("出口表达：\(lesson.exit)")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
        }
        .cardStyle(padding: 16, radius: 16)
    }

    private var cardsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("今日 10 词 · 听示范、查义项、跟读")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                let progress = store.week1Overview?.days.first(where: { $0.day == day })
                if let progress {
                    Text("已学 \(max(progress.cardsStudied, store.week1StudiedCards.count))/\(progress.cardTotal)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            ForEach(store.week1Cards(day: day), id: \.candidateId) { card in
                Week1CardRow(card: card)
            }
        }
    }
}

struct Week1DialogueCard: View {
    @EnvironmentObject var store: AppStore
    let day: Int

    var body: some View {
        let lines = store.week1Dialogue(day: day)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("开场对话")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                if store.week1DialoguePlayingLine != nil {
                    Button("停止播放") { store.week1StopDialogue() }
                        .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                }
            }
            Text("先听完整对话；需要对照原文时再点提示显示。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
            HStack(spacing: 10) {
                Button(store.week1DialoguePlayingLine == nil ? "播放对话" : "播放中…") {
                    store.week1PlayDialogue(day: day)
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(lines.isEmpty)
                .accessibilityIdentifier("week1.dialogue.play")
                if !store.week1DialogueRevealed {
                    Button("显示对话全文（提示）") { store.week1RevealDialogue() }
                        .buttonStyle(SecondaryButtonStyle())
                        .accessibilityIdentifier("week1.dialogue.hint")
                }
            }
            if store.week1DialogueRevealed {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(lines, id: \.line) { line in
                        HStack(alignment: .top, spacing: 10) {
                            Text(line.speaker)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(line.speaker == "A" ? Theme.accent : Theme.amberText)
                                .frame(width: 22)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(line.en)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(Theme.textPrimary)
                                Text(line.zh)
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            Spacer(minLength: 6)
                            Button {
                                store.week1PlayDialogue(day: day, line: line, autoAdvance: false)
                            } label: {
                                Image(systemName: store.week1DialoguePlayingLine == line.line ? "stop.circle" : "play.circle")
                                    .font(.system(size: 16))
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(Theme.accent)
                        }
                        .padding(.vertical, 3)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            if let issue = store.week1AudioIssue {
                Text(issue)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            }
        }
        .cardStyle(padding: 16, radius: 16)
    }
}

struct Week1CardRow: View {
    @EnvironmentObject var store: AppStore
    let card: Week1CardRecord
    @State private var showDetails = false

    var body: some View {
        let media = store.week1CardMedia(card)
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(card.lemma)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text(card.ipaUs)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                Text(card.pos)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(Theme.mintSoft)
                    .clipShape(Capsule())
                Spacer()
                if store.week1StudiedCards.contains(card.meaningId) {
                    StatusBadge(text: "已学", foreground: Theme.greenText, background: Theme.greenSoft)
                }
            }
            Text("\(card.phraseZh) · \(card.phrase)")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
            Text("\(card.enGloss) · \(card.example) / \(card.translation)")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Button {
                    store.week1PlayWordAudio(card)
                } label: {
                    Label("示范", systemImage: media.wordAudioAvailable ? "speaker.wave.2" : "speaker.slash")
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("week1.card.wordAudio.\(card.candidateId)")
                Button {
                    store.week1PlayExampleAudio(card)
                } label: {
                    Label("例句", systemImage: "text.bubble")
                }
                .buttonStyle(SecondaryButtonStyle())
                Button("查义项") { store.week1OpenCardDictionary(card) }
                    .buttonStyle(SecondaryButtonStyle())
                Button(showDetails ? "收起" : "跟读与详情") { showDetails.toggle() }
                    .buttonStyle(LinkButtonStyle())
                Spacer()
                Button("标记已学") { store.week1MarkCardStudied(card) }
                    .buttonStyle(LinkButtonStyle(color: Theme.accent))
                    .accessibilityIdentifier("week1.card.studied.\(card.candidateId)")
            }
            if !media.wordAudioAvailable, let hint = media.missingWordAudioHint {
                HStack(spacing: 8) {
                    Text(hint)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.amberText)
                    Button("资源中心") { store.navigate(to: .resources) }
                        .buttonStyle(LinkButtonStyle(color: Theme.amberText))
                }
            }
            if showDetails {
                VStack(alignment: .leading, spacing: 6) {
                    Text("出口句：\(card.model)（提示：\(card.promptZh)）")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                    if !card.forms.isEmpty {
                        Text("词形：" + card.forms.map { "\($0.form)（\(formLabel($0.kind))）" }.joined(separator: " · "))
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    Week1RecordingControls(note: "跟读仅作练习：本机只录音与回放，不生成转写评分；麦克风被拒绝时可直接看例句文字练习。")
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .cardStyle(padding: 14, radius: 14)
    }

    private func formLabel(_ kind: String) -> String {
        switch kind {
        case "third_person": return "三单"
        case "past": return "过去式"
        case "past_participle": return "过去分词"
        case "gerund": return "现在分词"
        case "plural": return "复数"
        default: return kind
        }
    }
}

struct Week1RecordingControls: View {
    @EnvironmentObject var store: AppStore
    let note: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Button(store.recordingIsActive ? "停止录音 \(MinutesFormat.mmss(store.recordingElapsed))" : (store.week1RecordingURL == nil ? "开始跟读录音" : "重录")) {
                    store.week1ToggleRecording()
                }
                .buttonStyle(store.recordingIsActive ? AnyButtonStyle(DangerPillButtonStyle()) : AnyButtonStyle(SecondaryButtonStyle()))
                .accessibilityIdentifier("week1.record.toggle")
                if store.week1RecordingURL != nil, !store.recordingIsActive {
                    Button {
                        store.week1PlayRecording()
                    } label: {
                        Label(store.recordingIsPlayingBack ? "停止回放" : "回放录音", systemImage: store.recordingIsPlayingBack ? "stop.fill" : "play.fill")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                    Button("删除录音") { store.week1DiscardRecording() }
                        .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                }
            }
            if store.week1RecordingDenied {
                Text("未获得麦克风权限：可改用文字回答，口语记为未评估。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            } else if store.week1RecordingInterrupted {
                Text("录音被中断，已保留已录部分，可回放或重录。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            } else if store.week1RecordingSilent {
                Text("未检测到明显声音，请确认麦克风输入。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.amberText)
            }
            Text(note)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct Week1ListeningSection: View {
    @EnvironmentObject var store: AppStore
    let day: Int

    var body: some View {
        let items = store.week1ListeningItems(day: day)
        let progress = store.week1Overview?.days.first(where: { $0.day == day })
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("听辨检查")
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.textPrimary)
                if let progress {
                    StatusBadge(text: "完成 \(progress.listeningDone) · 跳过 \(progress.listeningSkipped) / \(progress.listeningTotal)", foreground: progress.listeningSkipped > 0 ? Theme.amberText : Theme.accent, background: progress.listeningSkipped > 0 ? Theme.amberBg : Theme.mintSoft)
                }
                Spacer()
                Button((progress?.listeningDone == 0 && (progress?.listeningSkipped ?? 0) == 0 && !store.week1HasOpenListeningDraft(day: day)) ? "开始听辨" : "继续听辨") {
                    store.week1StartNextListening(day: day)
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(items.isEmpty || (progress?.remainingListening ?? 0) == 0)
                .accessibilityIdentifier("week1.listening.start")
            }
            Text("每条只播放音频和两条乱序中文选项；提交后才解释混淆点。音频未成功播放不能作答，可跳过或改用文字替代练习（记未评估）。")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 64), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    let state = store.week1ListeningState(day: day, family: item.family)
                    Text("听辨 \(index + 1)")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(state == "done" ? Theme.greenText : (state == "skipped" ? Theme.amberText : Theme.textSecondary))
                        .padding(.horizontal, 8).padding(.vertical, 5)
                        .background(state == "done" ? Theme.greenSoft : (state == "skipped" ? Theme.amberBg : Theme.cardMuted))
                        .clipShape(Capsule())
                        .accessibilityIdentifier("week1.listening.dot.\(index + 1)")
                }
            }
            if let issue = store.week1AudioIssue {
                HStack(spacing: 8) {
                    Text(issue).font(.system(size: 12)).foregroundStyle(Theme.amberText)
                    Button("去资源中心修复") { store.navigate(to: .resources) }
                        .buttonStyle(LinkButtonStyle(color: Theme.amberText))
                }
            }
        }
        .cardStyle(padding: 16, radius: 16)
    }
}

// MARK: - Listening quiz

struct Week1ListeningQuizView: View {
    @EnvironmentObject var store: AppStore
    @State private var elapsedSeconds = 0
    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        if let session = store.week1ListeningSession {
            VStack(alignment: .leading, spacing: 16) {
                topBar(session)
                if elapsedSeconds >= 300 && session.phase == .question {
                    breakpointBanner
                }
                questionCard(session)
            }
            .onReceive(ticker) { _ in
                if session.phase == .question { elapsedSeconds += 1 }
            }
        }
    }

    private func topBar(_ session: Week1ListeningSession) -> some View {
        HStack(spacing: 10) {
            Button {
                store.week1LeaveListening()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                    Text("保留断点返回")
                }
            }
            .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            .accessibilityIdentifier("week1.listening.back")
            Spacer()
            StatusBadge(text: "D\(session.day) 听辨 \(session.itemIndex)/\(session.itemTotal)", foreground: Theme.accent, background: Theme.mintSoft)
            StatusBadge(text: "已用 \(MinutesFormat.mmss(Double(elapsedSeconds)))", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
        }
    }

    private var breakpointBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "cup.and.saucer").foregroundStyle(Theme.amberText)
            Text("已到 5 分钟，可以休息。原题、选项和进度会保留，回来继续。")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            Button("保留断点并休息") { store.week1LeaveListening() }
                .buttonStyle(SecondaryButtonStyle())
        }
        .padding(12)
        .background(Theme.amberBg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func questionCard(_ session: Week1ListeningSession) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(session.textPracticeMode ? "文字替代练习" : "这句话表达了什么？")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            if session.phase == .question {
                if session.textPracticeMode {
                    Text("音频不可用时的替代练习：已显示原句，只记录未评估，不计入听力证据。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.amberText)
                    Text(session.record.script)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.cardMuted)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    optionButtons(session, textPractice: true)
                    HStack(spacing: 10) {
                        Button("提交文字练习（记未评估）") { store.week1SubmitTextPractice() }
                            .buttonStyle(PrimaryButtonStyle())
                            .accessibilityIdentifier("week1.listening.textPractice.submit")
                        Spacer()
                    }
                } else {
                    audioArea(session)
                    optionButtons(session, textPractice: false)
                    HStack(spacing: 10) {
                        Button("提交答案") { store.week1SubmitListening() }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(session.selectedIndex == nil || !session.start.audioPlayed)
                            .accessibilityIdentifier("week1.listening.submit")
                        Button("跳过这一条（不计听力证据）") { store.week1SkipListening() }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("week1.listening.skip")
                        Spacer()
                    }
                }
                if let error = session.inputError {
                    Text(error).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.danger)
                }
            } else {
                resultArea(session)
            }
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private func audioArea(_ session: Week1ListeningSession) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                IconTile(symbol: "headphones", size: 46)
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.start.audioPlayed ? "音频已播放，可以作答" : "请先播放音频")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("音频未成功播放前，选项与提交都不可用。可重听，不会因此记为辅助。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Button(session.start.audioPlayed ? "重听音频" : "播放音频") { store.week1PlayListeningAudio() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("week1.listening.play")
            }
            if let audioError = session.audioError {
                HStack(spacing: 8) {
                    Text(audioError).font(.system(size: 12)).foregroundStyle(Theme.amberText)
                    Button("重试") { store.week1PlayListeningAudio() }
                        .buttonStyle(LinkButtonStyle(color: Theme.amberText))
                    Button("去资源中心修复") { store.navigate(to: .resources) }
                        .buttonStyle(LinkButtonStyle(color: Theme.amberText))
                    Button("改用文字替代练习") { store.week1StartTextPractice() }
                        .buttonStyle(LinkButtonStyle(color: Theme.accent))
                        .accessibilityIdentifier("week1.listening.textPractice")
                }
            } else if !session.start.audioPlayed {
                Button("改用文字替代练习（记未评估）") { store.week1StartTextPractice() }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            }
        }
        .padding(12)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func optionButtons(_ session: Week1ListeningSession, textPractice: Bool) -> some View {
        let selected = textPractice ? session.textPracticeSelected : session.selectedIndex
        let disabled = !textPractice && !session.start.audioPlayed
        return VStack(spacing: 10) {
            ForEach(Array(session.start.options.enumerated()), id: \.offset) { index, option in
                Button {
                    if textPractice { store.week1SelectTextPracticeOption(index) } else { store.week1SelectListeningOption(index) }
                } label: {
                    HStack(spacing: 12) {
                        Text(verbatim: "\(index + 1)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(selected == index ? Color.white : Theme.accent)
                            .frame(width: 26, height: 26)
                            .background(selected == index ? Theme.accent : Theme.mintSoft)
                            .clipShape(Circle())
                        Text(option)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(selected == index ? Theme.selection : Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(disabled)
                .opacity(disabled ? 0.5 : 1)
                .accessibilityIdentifier("week1.listening.option.\(index)")
            }
        }
    }

    private func resultArea(_ session: Week1ListeningSession) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let outcome = session.outcome {
                let badge = outcome.classification == .independent ? "独立答对" : (outcome.classification == .assisted ? "借助提示答对" : (outcome.classification == .retry ? "答错待复练" : "未评估"))
                StatusBadge(text: badge, foreground: outcome.classification == .retry ? Theme.amberText : Theme.greenText, background: outcome.classification == .retry ? Theme.amberBg : Theme.greenSoft)
            } else if let correct = session.textPracticeResult {
                StatusBadge(text: correct ? "文字练习选对（未评估）" : "文字练习选错（未评估）", foreground: Theme.amberText, background: Theme.amberBg)
            }
            if let feedback = session.feedback {
                Text(feedback)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("week1.listening.feedback")
            }
            Text("原句：\(session.record.script)")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
            Text("正确理解：\(session.record.correctZh) · 易混项：\(session.record.distractorZh)")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
            HStack(spacing: 10) {
                Button("下一条听辨") { store.week1NextListening() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("week1.listening.next")
                Button("返回当天课程") { store.week1LeaveListening() }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("week1.listening.return")
            }
        }
    }
}

// MARK: - Day 7 transfer

struct Week1TransferView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            topBar
            if let result = store.week1TransferResult {
                resultView(result)
            } else if let attempt = store.week1TransferAttempt, let session = store.week1TransferSession {
                activeView(attempt: attempt, session: session)
            } else {
                startView
            }
        }
        .onAppear { store.refreshWeek1() }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                if store.week1TransferSession != nil {
                    store.week1LeaveTransfer()
                } else {
                    store.closeWeek1Day()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 12, weight: .bold))
                    Text("返回首周目录")
                }
            }
            .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            .accessibilityIdentifier("week1.transfer.back")
            Spacer()
            StatusBadge(text: "D7 · 综合复测", foreground: Theme.amberText, background: Theme.amberBg)
        }
    }

    private var startView: some View {
        let info = store.week1TransferOverview
        return VStack(alignment: .leading, spacing: 12) {
            Text("D7 · 模拟交接")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("今天不学新词。六次「听请求 → 口头确认 → 写短消息」，每次约 5 分钟；先播 audioText，只显示任务提示，交卷后才看反馈。没有录音条件时可打字，口语留作未评估；未评估口语不能用写作替代。")
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if let info {
                if !info.unlocked {
                    Text(info.reason)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.amberText)
                } else {
                    Text(info.reason)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(info.formalAvailable ? Theme.accent : Theme.amberText)
                    Text("六组材料状态：未见 \(info.unseenFamilies.count)/\(info.totalFamilies) · 已提交 \(info.submittedFamilies.count) · 已预览 \(info.previewedFamilies.count)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                    Button(info.formalAvailable ? "开始综合复测（6 组未见题）" : "开始练习（不计首次复测）") {
                        store.week1StartTransferSession()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("week1.transfer.start")
                    if info.openSessionId != nil {
                        Text("检测到未完成的复测会话，将按原会话继续；若已预览或缺少音频，请按要求改为练习。")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
            }
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private func activeView(attempt: Week1TransferStart, session: Week1TransferSessionInfo) -> some View {
        let index = (session.families.firstIndex(of: attempt.family) ?? 0) + 1
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                StatusBadge(text: session.mode == "formal" ? "正式复测" : "练习模式", foreground: session.mode == "formal" ? Theme.accent : Theme.amberText, background: session.mode == "formal" ? Theme.mintSoft : Theme.amberBg)
                StatusBadge(text: attempt.isUnseen ? "未见题" : "已预览/练习", foreground: attempt.isUnseen ? Theme.accent : Theme.amberText, background: attempt.isUnseen ? Theme.mintSoft : Theme.amberBg)
                StatusBadge(text: "第 \(index)/\(session.families.count) 组", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                Spacer()
                Button("放弃这一组") { store.week1AbandonTransferTask() }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            }
            if attempt.isResumed {
                Text("已恢复上次未提交的输入与音频状态。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
            Text(attempt.prompt)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                IconTile(symbol: "ear", size: 42)
                VStack(alignment: .leading, spacing: 3) {
                    Text(attempt.audioPlayed ? "音频已播放" : "先播音频，再作答")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("提交前不显示 audioText；音频未成功播放不能提交。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Button(attempt.audioPlayed ? "重播音频" : "播放音频") { store.week1PlayTransferAudio() }
                    .buttonStyle(PrimaryButtonStyle())
                    .accessibilityIdentifier("week1.transfer.play")
            }
            .padding(12)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            if let audioError = store.week1TransferAudioError {
                HStack(spacing: 8) {
                    Text(audioError).font(.system(size: 12)).foregroundStyle(Theme.amberText)
                    Button("去资源中心修复") { store.navigate(to: .resources) }
                        .buttonStyle(LinkButtonStyle(color: Theme.amberText))
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("口头确认（先说出来；可录音回放，也可直接写下来）")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                TextEditor(text: Binding(get: { store.week1TransferOralText }, set: { store.week1UpdateTransferOral($0) }))
                    .font(.system(size: 14))
                    .frame(minHeight: 64)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityIdentifier("week1.transfer.oral")
                Week1RecordingControls(note: "录音只用于回放；没有可靠语音识别或人工核听时，即使有录音并手打正确文本，口语仍记未评估、文字反馈单列，综合不能显示通过。未评估的口语不能用写作替代。")
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("短消息")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                TextEditor(text: Binding(get: { store.week1TransferMessageText }, set: { store.week1UpdateTransferMessage($0) }))
                    .font(.system(size: 14))
                    .frame(minHeight: 64)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityIdentifier("week1.transfer.message")
            }
            if let error = store.week1TransferInputError {
                Text(error).font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.danger)
            }
            HStack(spacing: 10) {
                Button("提交这组") { store.week1SubmitTransfer() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!attempt.audioPlayed)
                    .accessibilityIdentifier("week1.transfer.submit")
                Button("跳过口语，仅提交短消息") { store.week1SubmitTransfer(oralSkipped: true) }
                    .buttonStyle(SecondaryButtonStyle())
                    .disabled(!attempt.audioPlayed)
                    .accessibilityIdentifier("week1.transfer.skipOral")
                Spacer()
            }
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private func resultView(_ result: Week1TransferResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                StatusBadge(text: result.classification.displayName, foreground: result.classification == .accepted ? Theme.greenText : (result.classification == .incorrect ? Theme.danger : Theme.amberText), background: result.classification == .accepted ? Theme.greenSoft : (result.classification == .incorrect ? Theme.danger.opacity(0.12) : Theme.amberBg))
                StatusBadge(text: result.mode == "formal" ? "正式复测" : "练习", foreground: Theme.accent, background: Theme.mintSoft)
                StatusBadge(text: result.isUnseen ? "未见题" : "已预览", foreground: result.isUnseen ? Theme.accent : Theme.amberText, background: result.isUnseen ? Theme.mintSoft : Theme.amberBg)
                Spacer()
            }
            Text("口语：\(result.oralStatus.displayName)\(result.oralMatchStatus != result.oralStatus ? "（文字反馈：\(result.oralMatchStatus.displayName)）" : "") · 短消息：\(result.messageStatus.displayName)")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .accessibilityIdentifier("week1.transfer.result")
            Text(result.statusNote)
                .font(.system(size: 13))
                .foregroundStyle(Theme.amberText)
                .fixedSize(horizontal: false, vertical: true)
            if !result.oralExplanation.isEmpty {
                feedbackBlock("口语文字反馈判定（单列）", result.oralExplanation)
            }
            if !result.messageExplanation.isEmpty {
                feedbackBlock("短消息事实判定", result.messageExplanation)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("audioText：\(result.script)")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                Text("任务：\(result.prompt)")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                Text("你的口头确认：\(result.oralText.isEmpty ? "（未作答）" : result.oralText)")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textPrimary)
                Text("你的短消息：\(result.messageText.isEmpty ? "（未填写）" : result.messageText)")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textPrimary)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cardMuted)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            feedbackBlock("必须涵盖 must", result.must.joined(separator: " · "))
            feedbackBlock("可接受的口头确认 oral", result.oralAccepted.joined(separator: "\n"))
            feedbackBlock("参考短消息 message", result.message + "\n对应要点：\(result.must.joined(separator: "、"))")
            feedbackBlock("错误示例 reject", "\(result.reject)\n原因：\(result.why)")
            HStack(spacing: 10) {
                let session = store.week1TransferSession
                let finished = session.map { s in s.families.allSatisfy { s.completedFamilies.contains($0) } } ?? true
                Button(finished ? "完成并返回" : "下一组") {
                    if finished {
                        store.week1LeaveTransfer()
                    } else {
                        store.week1NextTransferTask()
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("week1.transfer.next")
                Button("返回首周目录") { store.closeWeek1Day() }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private func feedbackBlock(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.accent)
            Text(body)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
