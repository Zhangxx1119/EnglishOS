import SwiftUI
import AppKit
import EnglishOSCore

struct V2Page<Content: View>: View {
    @EnvironmentObject var store: AppStore
    let title: String
    var subtitle: String? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 21) {
                    switch store.v2Phase {
                    case .idle, .loading:
                        HStack(spacing: 12) { ProgressView(); Text("正在准备本机课程…") }.cardStyle()
                    case .failed(let message):
                        VStack(alignment: .leading, spacing: 16) {
                            Text("课程暂时无法打开").font(Theme.sectionFont)
                            Text(message).foregroundStyle(Theme.textSecondary)
                            Button("重试") { store.loadV2(force: true) }.buttonStyle(PrimaryButtonStyle())
                        }.cardStyle()
                    case .ready:
                        content()
                        let diagnostics = store.v2Warnings + (store.v2?.contentStatus.issues ?? [])
                        if !diagnostics.isEmpty {
                            DisclosureGroup("教材状态与问题") {
                                ForEach(diagnostics, id: \.self) { Text($0).font(Theme.smallFont) }
                            }.foregroundStyle(Theme.textSecondary).padding(16).background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .font(.system(size: store.v2LargeText ? 17 : 14))
                .frame(maxWidth: 1310, alignment: .leading)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, geometry.size.width < 900 ? 24 : 38)
                .padding(.top, 24)
                .padding(.bottom, 50)
            }
            .background(Theme.contentBackground)
        }
    }
}

struct V2ContentStatusBar: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        if let v2 = store.v2 {
            HStack(spacing: 8) {
                Image(systemName: "info.circle")
                if !v2.contentStatus.packInstalled {
                    Text("预览课包未就绪 · 未安装或无法读取")
                } else if !v2.contentStatus.issues.isEmpty {
                    Text("教材有缺失或异常的材料 · 请查看资源中心")
                }
                Text(v2.curriculum.isReviewed ? "已审校课程" : "编辑预览 · 本课尚未审校，仅记录练习，不计正式成绩")
                Spacer(minLength: 0)
            }.font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
        }
    }
}

extension V2Lesson {
    var stepPrefix: String {
        if let unitID, !unitID.isEmpty { return unitID.lowercased() }
        if let key = steps.first?.stepKey, let prefix = key.split(separator: ".").first { return String(prefix) }
        return "u02"
    }

    func stepKey(_ suffix: String) -> String { "\(stepPrefix).\(suffix)" }
}

extension V2Step {
    var displayTitle: String {
        if let title, !title.isEmpty { return title }
        switch stepKey {
        case "u02.s01": return "先听，再选时间"
        case "u02.s02": return "辨别单词重音"
        case "u02.s03": return "记住 confirm"
        case "u02.s04": return "礼貌地提出请求"
        case "u02.s05": return "组出完整问句"
        case "u02.s06": return "开口确认时间"
        case "u02.s07": return "看懂会议变更"
        case "u02.s08": return "写一条确认消息"
        case "u02.s09": return "回应同事的改期请求"
        case "u02.r01": return "改写请求"
        case "u02.x01": return "听懂截止时间"
        case "u02.x02": return "数字听辨"
        case "u02.x03": return "阅读短消息"
        case "u02.x04": return "确认新的会议时间"
        case "u02.x05": return "确认发布日期"
        default: return prompt
        }
    }
    var displayAbility: String {
        if let abilityLabel, !abilityLabel.isEmpty { return abilityLabel }
        switch stepKey {
        case "u02.s01": return "听力"
        case "u02.s02": return "发音"
        case "u02.s03": return "词汇"
        case "u02.s04": return "语法"
        case "u02.s05": return "句型"
        case "u02.s06": return "口语"
        case "u02.s07": return "阅读"
        case "u02.s08", "u02.r01": return "写作"
        case "u02.s09": return "实战"
        default: return evidenceAbilityValue?.masteryLabel ?? "练习"
        }
    }
    var displaySymbol: String {
        switch displayAbility {
        case "听力", "听辨": return "headphones"
        case "发音": return "waveform"
        case "词汇", "阅读", "认读": return "book"
        case "语法": return "textformat"
        case "句型": return "square.grid.2x2"
        case "口语": return "mic"
        case "实战": return "bubble.left.and.bubble.right"
        default: return "pencil"
        }
    }
    var displayTint: Color {
        switch displayAbility {
        case "听力", "句型": return Color(hex: 0x426D9D)
        case "发音", "阅读": return Color(hex: 0x75559A)
        case "语法", "写作": return Color(hex: 0x97621F)
        case "口语": return Color(hex: 0xB85946)
        default: return Theme.accent
        }
    }
}

struct V2TodayView: View {
    @EnvironmentObject var store: AppStore

    private var lesson: V2Lesson? { store.v2CurrentLesson }
    private var expressionData: V2Expression {
        lesson?.expression ?? V2Expression(en: "Could you confirm the meeting time?", zh: "可以请你确认一下会议时间吗？", focusWord: "confirm")
    }
    private var heroUnitLabel: String {
        let digits = (lesson?.unitID ?? "U02").filter { $0.isNumber }
        let number = Int(digits).map { String(format: "%02d", $0) } ?? "02"
        return "单元 \(number) · 第 1 课"
    }
    private var heroSubtitle: String {
        guard let lesson else { return "听懂时间变化，用英语礼貌地确认。" }
        return lesson.unitID == "U02" ? "听懂时间变化，用英语礼貌地确认。" : lesson.objective + "。"
    }

    var body: some View {
        if store.stagePlanAdapter?.isFoundationMainline == true {
            V2StageTodayContent()
        } else {
            V2Page(title: "今日学习") {
            V2Columns {
                hero
                progress
            }
            V2Columns {
                checklist
                VStack(alignment: .leading, spacing: 21) {
                    review
                    expression
                    Button { store.navigate(to: .v2Placement) } label: {
                        Label("首次使用？做个起点自测", systemImage: "flag").frame(maxWidth: .infinity)
                    }.buttonStyle(SecondaryButtonStyle())
                }
            }
            V2ContentStatusBar()
            }
        }
    }

    private var hero: some View {
        ZStack(alignment: .leading) {
            LinearGradient(colors: [Color(hex: 0xE1F2E4), Color(hex: 0xC8E6DC)], startPoint: .topLeading, endPoint: .bottomTrailing)
            GeometryReader { geometry in
                if let url = Bundle.main.url(forResource: "V2Lighthouse", withExtension: "png"), let image = NSImage(contentsOf: url) {
                    Image(nsImage: image).resizable().scaledToFill()
                        .frame(width: geometry.size.width * 0.72, height: geometry.size.height)
                        .clipped().frame(maxWidth: .infinity, alignment: .trailing)
                }
            }.allowsHitTesting(false)
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Text("\(lesson?.level ?? "A1") · 职场沟通").font(.system(size: 12, weight: .semibold)).padding(.horizontal, 10).padding(.vertical, 5).background(.white.opacity(0.65)).clipShape(Capsule())
                    Text(heroUnitLabel).font(.system(size: 12))
                }
                Text(lesson?.title ?? "确认会议时间").font(.system(size: 34, weight: .bold)).tracking(-1)
                Text(heroSubtitle).font(.system(size: 15)).foregroundStyle(Color(hex: 0x3B6257))
                HStack(spacing: 10) {
                    Button {
                        if let resume = store.v2Resume(), !resume.contentChanged { store.navigate(to: .v2Step(resume.stepID)) }
                        else if let next = store.v2Plan?.nextStep() { store.startV2Step(next) }
                        else { store.navigate(to: .v2Summary) }
                    } label: { Label(primaryTitle, systemImage: "arrow.right") }.buttonStyle(PrimaryButtonStyle())
                    Button("5 分钟快练", systemImage: "bolt") { store.v2ShowQuick = true }.buttonStyle(SecondaryButtonStyle())
                }.padding(.top, 18)
            }.padding(30).foregroundStyle(Color(hex: 0x143F37))
        }
        .frame(height: 280)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var primaryTitle: String {
        if store.v2Resume() != nil { return "继续学习" }
        if store.v2Plan?.nextStep() == nil { return "查看小结" }
        return store.v2Plan?.queue.contains(where: { $0.status == "done" }) == true ? "继续学习" : "开始学习"
    }

    private var progress: some View {
        let plan = store.v2Plan
        let done = plan?.queue.filter { $0.status == "done" }.count ?? 0
        let total = plan?.queue.count ?? 0
        let fraction = total > 0 ? Double(done) / Double(total) : 0
        let budgetFraction = min(1, Double(plan?.doneSeconds ?? 0) / Double(max(1, store.v2Budget * 60)))
        return VStack(alignment: .leading, spacing: 22) {
            HStack {
                Text("今日进度").font(Theme.sectionFont)
                Spacer(minLength: 6)
                Button("调整计划") { store.v2ShowBudget = true }.buttonStyle(LinkButtonStyle())
            }
            HStack(spacing: 16) {
                ZStack {
                    Circle().stroke(Theme.cardMuted, lineWidth: 10)
                    Circle().trim(from: 0, to: budgetFraction).stroke(Theme.accent, style: StrokeStyle(lineWidth: 10, lineCap: .round)).rotationEffect(.degrees(-90))
                    VStack(spacing: 0) { Text("\(Int((budgetFraction * 100).rounded()))%").font(.system(size: 26, weight: .bold)); Text("已完成").font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                }.frame(width: 100, height: 100)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\((plan?.doneSeconds ?? 0) / 60)").font(.system(size: 30, weight: .bold))
                    Text("/ \(store.v2Budget) 分钟").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    Text("按任务预计时长折算").font(.system(size: 11)).foregroundStyle(Theme.textSecondary)
                }
            }.frame(maxWidth: .infinity)
            VStack(spacing: 8) {
                HStack { Text("学习任务").foregroundStyle(Theme.textSecondary); Spacer(); Text("\(done) / \(total)").fontWeight(.semibold) }.font(Theme.smallFont)
                ProgressView(value: fraction).tint(Theme.accent)
                Text("实际已学 \(store.todaySeconds / 60) 分钟").font(.system(size: 11)).foregroundStyle(Theme.textTertiary).frame(maxWidth: .infinity, alignment: .leading)
            }
        }.frame(height: 232).cardStyle(padding: 24)
    }

    private var checklist: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("学习清单").font(Theme.sectionFont)
                Spacer()
                Button(store.v2Quiet ? "静默学习中" : "切换静默模式", systemImage: store.v2Quiet ? "checkmark" : "mic") { store.toggleV2Quiet() }.buttonStyle(LinkButtonStyle())
            }
            if let message = store.v2PlanMessage { Text(message).font(Theme.smallFont).foregroundStyle(Theme.danger) }
            if let plan = store.v2Plan {
                ForEach(plan.queue) { step in V2PlanStepRow(step: step, isNext: step.stepID == plan.nextStep()?.stepID) }
                if plan.queue.isEmpty { Text("当前没有可排的步骤，可以到专项训练里自由练习。").foregroundStyle(Theme.textSecondary) }
            }
        }.frame(maxWidth: .infinity, alignment: .leading).cardStyle(padding: 24)
    }

    private var review: some View {
        let count = store.engine.learning.submittedCount(mistakesOnly: true)
        return VStack(alignment: .leading, spacing: 14) {
            HStack { Text("复习与巩固").font(Theme.sectionFont); Spacer(); Image(systemName: "arrow.counterclockwise").foregroundStyle(Theme.textSecondary) }
            HStack {
                Text("\(count)").font(.system(size: 30, weight: .bold)) + Text(" 项待复练").font(Theme.smallFont)
                Spacer()
                Button("去复习") { store.v2CenterTab = .mistakes; store.selectV2Section(.center) }.buttonStyle(LinkButtonStyle())
            }
            Text(count == 0 ? "今天还没有待复练项，试试换个场景。" : "先重做答错或看过提示的题。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            Button("换场景自测") { store.startV2Practice(lesson?.stepKey("x01") ?? "u02.x01") }.buttonStyle(SecondaryButtonStyle(fullWidth: true))
        }.cardStyle(padding: 24)
    }

    private var expression: some View {
        let exp = expressionData
        let focus = exp.focusWord ?? ""
        return VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("今日表达").font(Theme.sectionFont)
                Spacer()
                Button { store.playSentenceText(exp.en) } label: { Image(systemName: "speaker.wave.2").font(.system(size: 18)) }.buttonStyle(.plain).foregroundStyle(Theme.accent).accessibilityLabel("播放今日表达")
            }
            expressionHeadline(exp)
            Text(exp.zh).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            if let lesson {
                V2NoteInlineSummary(target: store.noteTarget(kind: .expression, refID: lesson.lessonID))
            }
            Divider()
            HStack {
                if !focus.isEmpty {
                    Button("查看 \(focus)") { store.navigate(to: .dictionary(query: focus)) }.buttonStyle(LinkButtonStyle())
                }
                Spacer()
                if !focus.isEmpty, let word = store.engine.vocabulary.catalog.candidates.first(where: { $0.headword.lowercased() == focus.lowercased() }) {
                    let favorite = store.favorites.contains { $0.kind == "word_meaning" && $0.refId == word.primaryMeaningId }
                    Button {
                        _ = store.engine.vocabulary.toggleFavoriteMeaning(wordId: word.wordId, meaningId: word.primaryMeaningId, title: word.headword, subtitle: word.gloss, sourceKind: "catalog", sourceId: "V5000", sourceLesson: nil)
                        store.refreshFavoritesAndLookups()
                    } label: { Image(systemName: favorite ? "star.fill" : "star") }.buttonStyle(LinkButtonStyle()).accessibilityLabel(favorite ? "取消收藏 \(focus)" : "收藏 \(focus)")
                }
            }
        }.font(.system(size: 23, design: .serif)).cardStyle(padding: 24)
    }

    private func expressionHeadline(_ exp: V2Expression) -> Text {
        guard let focus = exp.focusWord, !focus.isEmpty,
              let range = exp.en.range(of: focus, options: .caseInsensitive) else { return Text(exp.en) }
        return Text(String(exp.en[..<range.lowerBound]))
            + Text(String(exp.en[range])).foregroundColor(Theme.accent)
            + Text(String(exp.en[range.upperBound...]))
    }
}

struct V2PlanStepRow: View {
    @EnvironmentObject var store: AppStore
    let step: V2PlanStep
    var isNext = false

    var body: some View {
        if step.sourceKind.hasPrefix("stage_") {
            StagePlanStepRow(step: step, isNext: isNext)
        } else {
            textbookRow
        }
    }

    @ViewBuilder
    private var textbookRow: some View {
        let content = step.stepKey.flatMap { store.v2?.curriculum.step($0) }
        Button {
            if step.status == "done", let key = step.stepKey { store.startV2Practice(key) }
            else if step.status != "done" { store.startV2Step(step) }
        } label: {
            HStack(spacing: 14) {
                IconTile(symbol: step.status == "done" ? "checkmark" : (content?.displaySymbol ?? "book"), size: 42, tint: content?.displayTint ?? Theme.accent, fill: (content?.displayTint ?? Theme.accent).opacity(0.1))
                VStack(alignment: .leading, spacing: 3) {
                    Text(content?.displayTitle ?? "到期复习").font(.system(size: store.v2LargeText ? 18 : 15, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                    Text("\(content?.displayAbility ?? "复习")训练 · \(max(1, step.expectedSeconds / 60)) 分钟").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 8)
                Text(step.status == "done" ? "已完成" : step.status == "started" ? "继续" : isNext ? "下一项" : "").font(Theme.smallFont).foregroundStyle(Theme.accent)
                Image(systemName: isNext ? "play.fill" : "chevron.right").font(.system(size: 12)).foregroundStyle(Theme.textSecondary)
            }.padding(.horizontal, isNext ? 12 : 4).padding(.vertical, 14)
                .background(isNext ? Theme.cardMuted : Color.clear).clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(alignment: .bottom) { if !isNext { Rectangle().fill(Theme.border).frame(height: 1) } }
                .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

struct V2BudgetSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    private var isStage: Bool { store.stagePlanAdapter?.isFoundationMainline == true }
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack { Text("今天能学多久？").font(Theme.sectionFont); Spacer(); Button("关闭", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly).buttonStyle(.plain) }
            Text(isStage ? "阶段主线四档预算：只重排今日阶段计划，不改原教材课次与预算快照；今天已完成的小节直接继承完成状态。" : "选择适合当前时间的组合。切换计划会保留已有的练习记录。").foregroundStyle(Theme.textSecondary)
            ForEach(V2Planner.budgets, id: \.self) { minutes in
                Button { store.setV2Budget(minutes); dismiss() } label: {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(minutes) 分钟").fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                            Text(label(minutes)).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        }
                        Spacer()
                        if store.v2Budget == minutes { Image(systemName: "checkmark").foregroundStyle(Theme.accent) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading).padding(14)
                    .background(store.v2Budget == minutes ? Theme.mintSoft : Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10))
                }.buttonStyle(.plain)
                .accessibilityIdentifier("stage.budget.\(minutes)")
            }
            Toggle("现在不能出声", isOn: Binding(get: { store.cannotSpeak }, set: { _ in store.toggleCannotSpeak(); store.refreshV2Today() }))
            Toggle("暂时不能听音频", isOn: Binding(get: { store.cannotListen }, set: { _ in store.toggleCannotListen(); store.refreshV2Today() }))
        }.padding(26).frame(width: isStage ? 560 : 490).background(Theme.card)
    }
    private func label(_ minutes: Int) -> String {
        if isStage, let b = store.stageCatalog?.budget(minutes: minutes) {
            return "阶段配比：复习 \(b.review) · 词汇 \(b.vocab) · 讲解 \(b.teaching) · 练习 \(b.practice) · 小结 \(b.wrapUp) 分钟"
        }
        switch minutes { case 5: return "单词重音"; case 15: return "听辨与词义"; case 30: return "听辨、语法、表达与写作"; default: return "完整学习清单" }
    }
}

struct V2QuickSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    private var isStage: Bool { store.stagePlanAdapter?.isFoundationMainline == true }
    var body: some View {
        if isStage {
            stageBody
        } else {
            textbookBody
        }
    }

    private var stageBody: some View {
        let gateID = store.stageProfile?.currentGateID ?? store.stageProgress?.profile().currentGateID ?? "G01"
        return VStack(alignment: .leading, spacing: 18) {
            HStack { Text("5 分钟快练").font(Theme.sectionFont); Spacer(); Button("关闭", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly).buttonStyle(.plain) }
            Text("阶段快练为当前关抽取最多 4 道边界内练习题：每题使用新尝试号，批次做完即停，不标记今日计划步骤完成，也不改复习到期日。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            Button {
                dismiss()
                store.startStageQuickPractice(gateID: gateID)
            } label: {
                HStack(spacing: 14) {
                    IconTile(symbol: "timer", tint: Theme.accent, fill: Theme.accent.opacity(0.1))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(store.stageCatalog?.gate(id: gateID)?.title ?? "当前关") · 5 分钟快练").fontWeight(.semibold).foregroundStyle(Theme.textPrimary)
                        Text("最多 4 题 · 缺音频题与自由表达自动避开").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .padding(14).background(Theme.mintSoft.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("stage.quickSheet.start")
        }
        .padding(26).frame(width: 540).background(Theme.card)
    }

    private var textbookBody: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack { Text("5 分钟快练").font(Theme.sectionFont); Spacer(); Button("关闭", systemImage: "xmark") { dismiss() }.labelStyle(.iconOnly).buttonStyle(.plain) }
            Text("只练一项，完成后即可结束，不会改动今天的计划。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            ForEach(["s02", "x02", "x03"].map { store.v2CurrentLesson?.stepKey($0) ?? "u02.\($0)" }, id: \.self) { key in
                if let step = store.v2?.curriculum.step(key) {
                    Button { dismiss(); store.startV2Practice(key) } label: {
                        HStack(spacing: 14) { IconTile(symbol: step.displaySymbol, tint: step.displayTint, fill: step.displayTint.opacity(0.1)); VStack(alignment: .leading) { Text(step.displayTitle).fontWeight(.semibold); Text("\(step.minutes) 分钟 · \(step.displayAbility)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }; Spacer(); Image(systemName: "chevron.right") }.padding(14).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
                    }.buttonStyle(.plain).disabled(store.cannotListen && step.requiresAudio)
                }
            }
        }.padding(26).frame(width: 490).background(Theme.card)
    }
}

struct V2SummaryView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        if store.stagePlanAdapter?.isFoundationMainline == true {
            StageV2SummaryView()
        } else {
            textbookSummary
        }
    }

    private var textbookSummary: some View {
        V2Page(title: "学习小结") {
            let queue = store.v2Plan?.queue ?? []
            let done = queue.filter { $0.status == "done" }
            let records = done.compactMap { step in step.attemptID.flatMap { store.engine.learning.attempt(attemptId: $0) } }
            let completed = records.filter { !$0.skipped && !$0.deviceFailure }
            let seconds = store.v2Plan.map { store.engine.userDB.effectiveSeconds(day: $0.dayKey) } ?? 0
            VStack(alignment: .leading, spacing: 20) {
                StatusBadge(text: "本次学习 · 作答记录")
                Text("完成了 \(completed.count) / \(queue.count) 项任务").font(Theme.titleFont)
                Text("当日实际学习 \(seconds / 60) 分 \(seconds % 60) 秒 · 计划 \(store.v2Plan?.minutes ?? 0) 分钟")
                    .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                if !records.isEmpty {
                    V2Wrap {
                        StatusBadge(text: "有辅助 \(records.filter { $0.effectiveClassification == .assisted }.count)")
                        StatusBadge(text: "待复练 \(records.filter { $0.effectiveClassification == .retry }.count)")
                        StatusBadge(text: "自评 \(records.filter(\.selfAssessed).count)")
                        StatusBadge(text: "其他未评估 \(records.filter { !$0.selfAssessed && $0.effectiveClassification == .notEvaluated }.count)")
                    }
                }
                Text("完成任务不等于掌握。预览题与自评不计正式成绩，跳过及设备异常都不算答错。")
                    .foregroundStyle(Theme.textSecondary)
                ForEach(done) { step in
                    VStack(alignment: .leading, spacing: 4) {
                        V2PlanStepRow(step: step)
                        if let record = records.first(where: { $0.attemptId == step.attemptID }) {
                            Text(outcome(record)).font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
                HStack {
                    Button("查看复习") { store.v2CenterTab = .review; store.selectV2Section(.center) }.buttonStyle(PrimaryButtonStyle())
                    Button("回到今日") { store.selectV2Section(.today) }.buttonStyle(SecondaryButtonStyle())
                }
            }.frame(maxWidth: .infinity, alignment: .leading).cardStyle(padding: 30).frame(maxWidth: 830).frame(maxWidth: .infinity)
        }
    }

    private func outcome(_ record: AttemptRecord) -> String {
        if record.disputed { return "已有异议 · 不计入成绩" }
        if record.skipped { return "已跳过 · 未评估" }
        if record.deviceFailure { return "设备异常 · 未评估" }
        if record.selfAssessed { return "已自评 · 不计入成绩" }
        if record.effectiveClassification == .assisted {
            return "有辅助：" + record.helpKinds.map(\.displayName).joined(separator: "、")
        }
        if record.effectiveClassification == .retry { return "待复练 · 可到学习中心换题" }
        return store.v2HistoryRow(record)?.statusText ?? "未评估"
    }
}
