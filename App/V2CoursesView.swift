import SwiftUI
import EnglishOSCore

/// 系统课程：级别、单元与已制作的示范课。未制作的单元如实标注，不用空页面冒充完成。
struct V2CoursesView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        V2Page(title: "系统课程", subtitle: "L0–C2 七个级别、U01–U08 八个单元；只有已制作的课程可以进入。") {
            if let v2 = store.v2 {
                levelsSection(v2.curriculum)
                unitsSection(v2.curriculum)
                placementSection(v2.curriculum)
            }
        }
    }

    private func levelsSection(_ curriculum: V2Curriculum) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("级别").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            ForEach(curriculum.levels) { level in
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.mintSoft)
                        Text(level.id)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Theme.accent)
                    }
                    .frame(width: 44, height: 34)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(level.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text(level.focus)
                            .font(Theme.smallFont)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("任务：\(level.task)")
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if level.startStep != nil {
                        StatusBadge(text: "有起点步骤", foreground: Theme.accent, background: Theme.mintSoft)
                    } else {
                        StatusBadge(text: "未制作", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
                .padding(16)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
            }
        }
    }

    private func unitsSection(_ curriculum: V2Curriculum) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("单元").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            ForEach(curriculum.units) { unit in
                HStack(alignment: .top, spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(unit.lessonID == nil ? Theme.neutralBadgeBg : Theme.mintSoft)
                        Text(unit.id)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(unit.lessonID == nil ? Theme.textSecondary : Theme.accent)
                    }
                    .frame(width: 44, height: 34)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(unit.task)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("关键表达：\(unit.key)")
                            .font(Theme.smallFont)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("语法：\(unit.grammar)　迁移：\(unit.transfer)")
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    if unit.lessonID != nil {
                        VStack(alignment: .trailing, spacing: 8) {
                            StatusBadge(
                                text: unit.status == "published" ? "已发布" : "编辑预览",
                                foreground: unit.status == "published" ? Theme.greenText : Theme.amberText,
                                background: unit.status == "published" ? Theme.greenSoft : Theme.amberBg
                            )
                            Button("打开课程") { store.navigate(to: .v2Unit(unit.id)) }
                                .buttonStyle(MintButtonStyle())
                        }
                    } else {
                        StatusBadge(text: "未制作", foreground: Theme.amberText, background: Theme.amberBg)
                    }
                }
                .padding(16)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
            }
        }
    }

    private func placementSection(_ curriculum: V2Curriculum) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("起点自测").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            Text(curriculum.manifest.placement.note)
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("题目：\(curriculum.placementSteps.map(\.stepKey).joined(separator: "、"))")
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }
}

/// 单元详情。只有挂接了课程的单元才有内容，其余如实说明未制作。
struct V2UnitView: View {
    @EnvironmentObject var store: AppStore
    let unitID: String

    var body: some View {
        V2Page(title: unitTitle, subtitle: unitSubtitle) {
            if let v2 = store.v2 {
                if let unit = v2.curriculum.units.first(where: { $0.id == unitID }), unit.lessonID != nil {
                    lessonHeader(v2.curriculum.lesson)
                    stepGroup(title: "正课九步", steps: v2.curriculum.lessonSteps)
                    stepGroup(title: "静默替代", steps: [v2.curriculum.silentSubstitute])
                    stepGroup(title: "补充练习", steps: v2.curriculum.supplementarySteps)
                    planNote
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("这个单元尚未制作")
                            .font(Theme.sectionFont)
                            .foregroundStyle(Theme.textPrimary)
                        Text("没有可展示的教材内容。制作并审校后才会出现在这里，不会用占位内容代替。")
                            .font(Theme.smallFont)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Button("回到系统课程") { store.selectV2Section(.courses) }
                            .buttonStyle(SecondaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
                }
            }
        }
    }

    private var unitTitle: String {
        store.v2?.curriculum.units.first(where: { $0.id == unitID })?.id ?? unitID
    }

    private var unitSubtitle: String? {
        store.v2?.curriculum.units.first(where: { $0.id == unitID })?.task
    }

    private func lessonHeader(_ lesson: V2Lesson) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(lesson.title)
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("目标：\(lesson.objective)")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Text("意图：\(lesson.intent)")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                StatusBadge(text: "级别 \(lesson.level)", foreground: Theme.accent, background: Theme.mintSoft)
                StatusBadge(text: "预算 \(lesson.budgetMinutes) 分钟", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                StatusBadge(text: "课程 \(lesson.lessonID)", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                Spacer(minLength: 0)
            }
            if !lesson.prerequisites.isEmpty {
                Text("前置：\(lesson.prerequisites.joined(separator: "、"))")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func stepGroup(title: String, steps: [V2Step]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            ForEach(steps) { step in
                V2LessonStepRow(step: step)
            }
        }
    }

    private var planNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("练习入口")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("课程步骤由今日计划按时间档位排入：已暴露答案的步骤会换成同族新题，静默模式下口语步骤会换成书面替代。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("去今日学习") { store.selectV2Section(.today) }
                .buttonStyle(PrimaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }
}

struct V2LessonStepRow: View {
    let step: V2Step

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(step.stepKey)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
                StatusBadge(text: V2Labels.interaction(step.interaction), foreground: Theme.accent, background: Theme.mintSoft)
                StatusBadge(text: V2Labels.evidencePolicy(step.evidencePolicy), foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                StatusBadge(
                    text: step.reviewStatus == "reviewed" ? "已审校" : "未审校",
                    foreground: step.reviewStatus == "reviewed" ? Theme.greenText : Theme.amberText,
                    background: step.reviewStatus == "reviewed" ? Theme.greenSoft : Theme.amberBg
                )
                Spacer(minLength: 0)
                Text("\(step.minutes) 分钟")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            Text(step.prompt)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            if let relation = relationText {
                Text(relation)
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            Text("题族 \(step.family) · 暴露组 \(step.variantGroup) · 知识点 \(step.topicsInModule.joined(separator: "、"))")
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private var relationText: String? {
        if let variant = step.variantOf { return "换题：对应原步骤 \(variant)" }
        if let substitute = step.substitutesFor { return "静默替代：对应原步骤 \(substitute)" }
        return nil
    }
}

enum V2Labels {
    static func interaction(_ value: String) -> String {
        switch value {
        case "choice": return "选择题"
        case "assembly": return "组句"
        case "speaking": return "口语"
        case "writing": return "写作"
        default: return value
        }
    }

    static func evidencePolicy(_ value: String) -> String {
        switch value {
        case "demo": return "教学演示"
        case "assistedOnly": return "仅辅助"
        case "independentEligible": return "可独立证据"
        case "selfCheck": return "自评"
        default: return value
        }
    }

    static func demoKind(_ value: String) -> String {
        switch value {
        case "practice": return "示范练习"
        case "dictionary": return "词典"
        case "scene": return "场景"
        case "placement": return "起点自测"
        case "center": return "学习中心"
        case "teacher": return "教师讲解"
        case "outline": return "大纲"
        default: return value
        }
    }
}

/// 专项训练：八个专项模块与知识地图导航。示范入口按类型跳到已实现的页面，未制作的如实标注。
struct V2SpecialtyView: View {
    @EnvironmentObject var store: AppStore
    @State private var query: String = ""

    var body: some View {
        V2Page(title: "专项训练", subtitle: "发音、词汇、语法、句子、听力、口语、阅读、写作八个专项，按知识地图定位到具体知识点。") {
            if let v2 = store.v2 {
                if let graph = v2.graph {
                    searchField(graph)
                    let modules = graph.specialtyModules
                    if query.trimmingCharacters(in: .whitespaces).isEmpty {
                        ForEach(modules) { module in
                            V2ModuleCard(module: module)
                        }
                        otherModules(graph)
                    } else {
                        let hits = graph.search(query)
                        if hits.isEmpty {
                            Text("没有匹配的知识点。")
                                .font(Theme.smallFont)
                                .foregroundStyle(Theme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .cardStyle()
                        } else {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("匹配 \(hits.count) 个知识点")
                                    .font(Theme.sectionFont)
                                    .foregroundStyle(Theme.textPrimary)
                                ForEach(hits) { topic in
                                    V2TopicRow(topic: topic)
                                }
                            }
                        }
                    }
                    coverageNote(graph)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("知识地图未安装")
                            .font(Theme.sectionFont)
                            .foregroundStyle(Theme.textPrimary)
                        Text("应用包内缺少 knowledge_map_v2.json，专项训练无法展示模块结构。")
                            .font(Theme.smallFont)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
                }
            }
        }
    }

    private func searchField(_ graph: V2SkillGraph) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
            TextField("搜知识点名称或编号", text: $query)
                .textFieldStyle(.plain)
                .font(Theme.smallFont)
            if !query.isEmpty {
                Button("清除") { query = "" }
                    .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private func otherModules(_ graph: V2SkillGraph) -> some View {
        let others = graph.modules.filter { $0.kind != "specialty" }
        return VStack(alignment: .leading, spacing: 10) {
            Text("其他模块").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            ForEach(others) { module in
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(module.id) \(module.name)")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text("\(module.submodules.count) 个二级模块 · \(module.submodules.reduce(0) { $0 + $1.topics.count }) 个知识点")
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textTertiary)
                    }
                    Spacer(minLength: 8)
                    routeButton(for: module.kind)
                }
                .padding(14)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
            }
        }
    }

    @ViewBuilder
    private func routeButton(for kind: String) -> some View {
        switch kind {
        case "scenario":
            Button("场景实战") { store.selectV2Section(.scenes) }
                .buttonStyle(SecondaryButtonStyle())
        case "teacher":
            Button("AI 教师") { store.selectV2Section(.teacher) }
                .buttonStyle(SecondaryButtonStyle())
        default:
            StatusBadge(text: "未制作", foreground: Theme.amberText, background: Theme.amberBg)
        }
    }

    private func coverageNote(_ graph: V2SkillGraph) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("覆盖说明")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("知识地图共 \(graph.moduleCount) 个模块、\(graph.submoduleCount) 个二级模块、\(graph.topicCount) 个知识点。当前只有示范练习（U02）具备教材内容，其余知识点的教材尚未制作，示范入口会如实标注为未制作。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }
}

struct V2ModuleCard: View {
    @EnvironmentObject var store: AppStore
    let module: V2Module
    @State private var expanded: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button { expanded.toggle() } label: {
                HStack(spacing: 12) {
                    IconTile(symbol: symbol, size: 38)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(module.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text("\(module.id) · \(module.submodules.count) 个二级模块 · \(module.submodules.reduce(0) { $0 + $1.topics.count }) 个知识点")
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textTertiary)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: expanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.textSecondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if expanded {
                ForEach(module.submodules) { submodule in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(submodule.name)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.textPrimary)
                        Text(submodule.objective)
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        ForEach(submodule.topics) { topic in
                            V2TopicRow(topic: topic)
                        }
                    }
                    .padding(12)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    private var symbol: String {
        switch module.id {
        case "K01": return "waveform"
        case "K02": return "textformat.abc"
        case "K03": return "text.alignleft"
        case "K04": return "text.quote"
        case "K05": return "headphones"
        case "K06": return "mic"
        case "K07": return "book"
        case "K08": return "pencil"
        default: return "square.grid.2x2"
        }
    }
}

struct V2TopicRow: View {
    @EnvironmentObject var store: AppStore
    let topic: V2Topic

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(topic.name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(topic.id)
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 8)
            StatusBadge(text: topic.level, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
            StatusBadge(text: V2Labels.demoKind(topic.demo.kind), foreground: Theme.accent, background: Theme.mintSoft)
            action
        }
        .padding(10)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    @ViewBuilder
    private var action: some View {
        switch topic.demo.kind {
        case "practice":
            Button("示范练习") {
                if let unitID = store.v2?.curriculum.units.first(where: { $0.lessonID != nil })?.id {
                    store.navigate(to: .v2Unit(unitID))
                }
            }
            .buttonStyle(LinkButtonStyle())
        case "scene":
            Button("场景") { store.selectV2Section(.scenes) }
                .buttonStyle(LinkButtonStyle())
        case "teacher":
            Button("讲解") { store.selectV2Section(.teacher) }
                .buttonStyle(LinkButtonStyle())
        case "dictionary":
            Button("词典") { store.navigate(to: .dictionary(query: "")) }
                .buttonStyle(LinkButtonStyle())
        default:
            StatusBadge(text: "未制作", foreground: Theme.amberText, background: Theme.amberBg)
        }
    }
}
