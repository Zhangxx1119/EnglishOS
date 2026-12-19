import SwiftUI
import EnglishOSCore

// MARK: - Courses

struct CoursesView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(title: "系统课程", subtitle: "7 个阶段 · 28 个主题 · 当前已安装 \(store.courses.filter { $0.installed }.count) 个。课程决定方向，AI 负责因材施教。")
                ForEach(store.courses) { course in
                    courseCard(course)
                }
                HStack {
                    Button("回到今天") { store.goToRoot(.today) }
                        .buttonStyle(SecondaryButtonStyle())
                    Spacer()
                    Text("听说从基础开始，读写随练习了解。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
                .padding(.top, 4)
            }
        }
        .onAppear { store.refreshCourses() }
    }

    private func courseCard(_ course: CourseInfo) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 10) {
                Text("\(course.id) · \(course.stage) \(course.title)")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(course.installed ? Theme.textPrimary : Theme.textSecondary)
                StatusBadge(
                    text: course.installed ? "已安装" : "未安装",
                    foreground: course.installed ? Theme.greenText : Theme.textTertiary,
                    background: course.installed ? Theme.greenSoft : Theme.neutralBadgeBg
                )
                Spacer()
                if course.installed, let current = store.plan.currentLessonId, current.hasPrefix(course.id) {
                    Text("正在学 \(current)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            Text(course.summary)
                .font(.system(size: 13))
                .foregroundStyle(Theme.textSecondary)
            if course.installed {
                VStack(spacing: 0) {
                    ForEach(Array(course.lessons.filter { $0.installed }.enumerated()), id: \.element.id) { index, lesson in
                        lessonRow(lesson)
                        if index < course.lessons.filter({ $0.installed }).count - 1 {
                            Rectangle().fill(Theme.border).frame(height: 1)
                        }
                    }
                }
            } else {
                Text(course.lessons.map { $0.title }.joined(separator: " · "))
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                    .lineLimit(2)
                HStack {
                    Text("从本地资源包导入该主题后即可离线学习。")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                    Spacer()
                    Button("去资源中心导入") { store.navigate(to: .resources) }
                        .buttonStyle(LinkButtonStyle())
                }
            }
        }
        .cardStyle(padding: 20, radius: 16)
    }

    private func lessonRow(_ lesson: LessonInfo) -> some View {
        let progress = store.lessonProgressByLesson[lesson.id]
        return Button {
            store.navigate(to: .courseDetail(lesson.id))
        } label: {
            HStack(spacing: 12) {
                Text(lesson.id)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 54, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(lesson.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text(lesson.goal)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Text(progress?.statusText ?? "未开始")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle((progress?.remaining == 0 && progress?.total ?? 0 > 0) ? Theme.greenText : Theme.textSecondary)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Course detail (lesson study page)

struct CourseDetailView: View {
    @EnvironmentObject var store: AppStore
    let courseId: String

    private var lesson: LessonInfo? {
        if let l = store.engine.catalog.lesson(id: courseId) { return l }
        return nil
    }

    var body: some View {
        if let lesson {
            PageScroll {
                VStack(alignment: .leading, spacing: 20) {
                    Button {
                        store.navigate(to: .courses)
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.left").font(.system(size: 11, weight: .bold))
                            Text("系统课程")
                        }
                    }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
                    header(lesson)
                    if !lesson.installed {
                        notInstalledCard
                    } else {
                        if !lesson.teaching.isEmpty {
                            teachingSection(lesson)
                        }
                        explanationCard(lesson)
                        questionsSection(lesson)
                        bottomBar(lesson)
                    }
                }
            }
            .onAppear { store.refreshLessonProgress() }
        } else {
            EmptyPracticeView(title: "找不到这个课时", message: "它可能来自尚未安装的课包。请从资源中心导入对应主题。", symbol: "questionmark.folder")
        }
    }

    private func header(_ lesson: LessonInfo) -> some View {
        let course = store.courses.first { $0.id == lesson.courseId }
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text("\(lesson.id) · \(lesson.title)")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                if let course {
                    StatusBadge(text: "\(course.stage) · \(course.title)", foreground: Theme.accent, background: Theme.mintSoft)
                }
                if lesson.isComprehensive {
                    StatusBadge(text: "综合任务", foreground: Theme.amberText, background: Theme.amberBg)
                }
            }
            Text(lesson.goal)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
            if !lesson.objective.isEmpty {
                Text(lesson.objective)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.accentStrong)
            }
            HStack(spacing: 12) {
                Text("约 \(lesson.minutes) 分钟")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
                if !lesson.prereq.isEmpty {
                    Text("先修词：")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                    ForEach(lesson.prereq, id: \.self) { word in
                        Button {
                            store.navigate(to: .dictionary(query: word))
                        } label: {
                            Text(word)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Theme.accent)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Theme.mintSoft)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var notInstalledCard: some View {
        HStack(spacing: 14) {
            IconTile(symbol: "shippingbox", size: 44, tint: Theme.amberText, fill: Theme.amberBg)
            VStack(alignment: .leading, spacing: 4) {
                Text("这个课时来自尚未安装的课包")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("导入对应主题的资源包后即可离线学习。已安装的课程不受影响。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
            Button("去资源中心") { store.navigate(to: .resources) }
                .buttonStyle(PrimaryButtonStyle())
        }
        .cardStyle(padding: 18, radius: 16)
    }

    private func teachingSection(_ lesson: LessonInfo) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("教学与示范")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            VStack(spacing: 10) {
                ForEach(lesson.teaching, id: \.id) { item in
                    teachingRow(item)
                }
            }
        }
    }

    private func teachingRow(_ item: TeachingItemRecord) -> some View {
        let token = "teach.\(item.id)"
        let playing = store.audio.isPlaying && store.audio.activeToken == token
        return HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(item.en)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(item.zh)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                if let note = item.note, !note.isEmpty {
                    Text("提示：\(note)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 8)
            Button {
                if playing { store.stopAudio(); return }
                if let audioId = item.audioId {
                    _ = store.playAudio(mediaId: audioId, token: token)
                } else {
                    store.playSentenceText(item.en)
                }
            } label: {
                Image(systemName: playing ? "speaker.wave.2.fill" : "speaker.wave.2")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 34, height: 34)
                    .background(Theme.mintSoft)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("播放示范")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard(padding: 16, radius: 14, fill: Theme.cardMuted)
    }

    private func explanationCard(_ lesson: LessonInfo) -> some View {
        Group {
            if !lesson.explanation.isEmpty || !lesson.examTip.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("讲解要点")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.accent)
                    if !lesson.explanation.isEmpty {
                        Text(lesson.explanation)
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.textPrimary)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if !lesson.examTip.isEmpty {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.seal").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.accent).padding(.top, 2)
                            Text(lesson.examTip)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .softCard(padding: 16, radius: 14, fill: Theme.mintSoft)
            }
        }
    }

    private func questionsSection(_ lesson: LessonInfo) -> some View {
        let questions = store.engine.catalog.questions(lessonId: lesson.id)
        let order: [QuestionKind] = [.listeningChoice, .speakingResponse, .writingPrompt, .readingChoice]
        let sorted = questions.sorted { a, b in
            let ia = order.firstIndex(of: a.kind) ?? 9, ib = order.firstIndex(of: b.kind) ?? 9
            if ia != ib { return ia < ib }
            return (a.seq, a.id) < (b.seq, b.id)
        }
        return VStack(alignment: .leading, spacing: 10) {
            Text("本课检查")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if sorted.isEmpty {
                Text("这个课时暂无检查材料。")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                VStack(spacing: 10) {
                    ForEach(sorted) { q in
                        questionRow(q)
                    }
                }
            }
        }
    }

    private func questionRow(_ q: QuestionInfo) -> some View {
        let used = store.engine.learning.hasPriorFormal(questionId: q.id)
        let mastery = store.engine.learning.masteryRow(targetKind: "intent", targetId: q.knowledgePointId, ability: q.ability.rawValue, difficulty: q.difficulty)
        let level = mastery?.level ?? .unseen
        return HStack(spacing: 14) {
            IconTile(symbol: q.ability.symbolName, size: 38)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(kindTitle(q.kind))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.accent)
                    Text(q.stem.isEmpty ? q.knowledgePointId : q.stem)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .lineLimit(1)
                }
                Text("掌握状态：\(level.label(for: q.ability))" + (mastery?.reason.isEmpty == false ? " · \(mastery?.reason ?? "")" : ""))
                    .font(.system(size: 12))
                    .foregroundStyle(level.isWarning ? Theme.amberText : Theme.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 10)
            Button(used ? "复练" : "开始") {
                store.nextSessionKind = used ? .practice : .check
                store.navigate(to: page(for: q))
            }
            .buttonStyle(used ? AnyButtonStyle(SecondaryButtonStyle()) : AnyButtonStyle(PrimaryButtonStyle()))
            .accessibilityIdentifier("course.start.\(q.id)")
        }
        .cardStyle(padding: 14, radius: 14)
    }

    private func kindTitle(_ kind: QuestionKind) -> String {
        switch kind {
        case .listeningChoice: return "听力"
        case .speakingResponse: return "口头回应"
        case .readingChoice: return "阅读"
        case .writingPrompt: return "写作"
        }
    }

    private func page(for q: QuestionInfo) -> AppPage {
        switch q.kind {
        case .listeningChoice: return .listening(lessonId: q.lessonId, questionId: q.id)
        case .speakingResponse: return .classroom(lessonId: q.lessonId, questionId: q.id)
        case .writingPrompt: return .writing(lessonId: q.lessonId, questionId: q.id)
        case .readingChoice: return .reading(lessonId: q.lessonId, questionId: q.id)
        }
    }

    private func bottomBar(_ lesson: LessonInfo) -> some View {
        HStack(spacing: 12) {
            Button {
                store.navigate(to: .courses)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left").font(.system(size: 11, weight: .bold))
                    Text("返回系统课程")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
            Spacer()
            Button("回到今天") { store.goToRoot(.today) }
                .buttonStyle(LinkButtonStyle())
        }
    }
}

// MARK: - Review

struct ReviewView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .top) {
                    PageHeader(title: "复习", subtitle: "按「知识点 · 能力 · 难度」分别调度：首次独立 3 天后复查，不同学习日换场景再独立通过后 7 天，之后 14 天、30 天。")
                    Spacer()
                    if store.reviewItems.contains(where: { $0.isDue }) {
                        StatusBadge(text: "今天有 \(store.reviewItems.filter { $0.isDue }.count) 项到期", foreground: Theme.amberText, background: Theme.amberBg)
                            .padding(.top, 8)
                    }
                }
                if store.reviewItems.isEmpty {
                    emptyState
                } else {
                    let due = store.reviewItems.filter { $0.isDue }
                    let upcoming = store.reviewItems.filter { !$0.isDue }
                    if !due.isEmpty {
                        sectionHeader("到期复习")
                        VStack(spacing: 10) {
                            ForEach(due) { item in reviewRow(item) }
                        }
                    }
                    if !upcoming.isEmpty {
                        sectionHeader("即将到期")
                        VStack(spacing: 10) {
                            ForEach(upcoming) { item in reviewRow(item) }
                        }
                    }
                }
                Text("每日自动安排的复习不超过 15 分钟与当日预算一半中的较小值；主动加练不受此限。缺包时任务挂起，补齐后按原日期恢复。")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
                HStack {
                    Button("回到今天") { store.goToRoot(.today) }
                        .buttonStyle(SecondaryButtonStyle())
                    Spacer()
                }
            }
        }
        .onAppear { store.refreshReviewQueue() }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(Theme.sectionFont)
            .foregroundStyle(Theme.textPrimary)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            IconTile(symbol: "arrow.triangle.2.circlepath", size: 52)
            Text("还没有复习任务")
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text("完成一次检查后，系统会按 3、7、14、30 天的节奏安排复查：需要帮助的下一学习日再练，独立通过的按间隔拉长。")
                .font(.system(size: 14))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 480)
            Button("用 5 分钟开始一次检查") { store.goToRoot(.today) }
                .buttonStyle(PrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 50)
        .softCard(padding: 20, radius: 18, fill: Theme.cardMuted)
    }

    private func reviewRow(_ item: ReviewQueueItem) -> some View {
        HStack(spacing: 14) {
            IconTile(symbol: item.isWordTask ? "book" : (Ability(rawValue: item.task.ability)?.symbolName ?? "arrow.triangle.2.circlepath"), size: 40)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(item.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    if item.isWordTask {
                        StatusBadge(text: "单词", foreground: Theme.accent, background: Theme.mintSoft)
                    }
                    if item.isPracticeRefresher {
                        StatusBadge(text: "复练 · 不产生新独立证据", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
                Text(item.subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
                HStack(spacing: 8) {
                    Text(item.abilityLabel)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.accent)
                    Text("· 到期 \(item.task.dueDay)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                    Text("· 间隔 \(item.task.intervalDays) 天")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            Spacer(minLength: 10)
            if item.isWordTask {
                Button("打开词卡") { store.startReviewItem(item) }
                    .buttonStyle(SecondaryButtonStyle())
                Button("标记已复习") {
                    store.engine.learning.markReviewDone(id: item.task.id)
                    store.refreshReviewQueue()
                    store.refreshHome()
                    store.showToast("已标记复习完成")
                }
                .buttonStyle(LinkButtonStyle())
            } else if item.nextQuestion != nil {
                Button(item.isPracticeRefresher ? "开始复练" : "开始复习") {
                    store.startReviewItem(item)
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityIdentifier("review.start.\(item.task.id)")
            } else {
                Text("等待课包")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .cardStyle(padding: 16, radius: 14)
    }
}
