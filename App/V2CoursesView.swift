import SwiftUI
import EnglishOSCore

struct V2CoursesView: View {
    @EnvironmentObject var store: AppStore
    private var levelID: String { store.v2BrowseLevel }
    var body: some View {
        V2Page(title: "系统课程") {
            if let curriculum = store.v2?.curriculum {
                V2Columns {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack { Text("分级学习路线").font(Theme.sectionFont); Spacer(); Button("起点自测", systemImage: "flag") { store.navigate(to: .v2Placement) }.buttonStyle(LinkButtonStyle()) }
                        ForEach(curriculum.levels) { level in
                            Button { store.v2BrowseLevel = level.id } label: {
                                HStack(spacing: 14) {
                                    Text(level.id).font(.system(size: 14, weight: .semibold)).frame(width: 42, height: 42).background(Theme.mintSoft).foregroundStyle(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 12))
                                    VStack(alignment: .leading, spacing: 3) { Text(level.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.textPrimary); Text(level.focus).font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
                                    Spacer()
                                    if levelID == level.id { StatusBadge(text: "浏览中") } else { Image(systemName: "chevron.right").foregroundStyle(Theme.textSecondary) }
                                }.padding(14).background(levelID == level.id ? Theme.cardMuted : Color.clear).clipShape(RoundedRectangle(cornerRadius: 12))
                            }.buttonStyle(.plain)
                        }
                    }.cardStyle(padding: 24)
                    VStack(alignment: .leading, spacing: 21) {
                        if let level = curriculum.levels.first(where: { $0.id == levelID }) {
                            VStack(alignment: .leading, spacing: 16) {
                                StatusBadge(text: "\(level.id) · \(level.title)")
                                Text(level.task).font(.system(size: 24, weight: .semibold))
                                Text(level.focus + (level.startStep == nil ? " · 大纲预览，课程素材待制作。" : " · 示范内容，完成后可复练。")).foregroundStyle(Theme.textSecondary)
                                if level.id == "A1" { Button("进入课程") { store.navigate(to: .v2Unit("U02")) }.buttonStyle(PrimaryButtonStyle()) }
                                else if let key = level.startStep { Button("进入练习") { store.startV2Practice(key) }.buttonStyle(PrimaryButtonStyle()) }
                                else { Text("课程素材待制作").font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
                            }.cardStyle(padding: 24)
                        }
                        V2NavigationTile(title: "教材中心", subtitle: "首周教材、第二周编辑稿和词库", symbol: "book", tint: Color(hex: 0x426D9D)) { store.navigate(to: .resources) }
                        V2NavigationTile(title: "学习词表", subtitle: "5,000 词 · 七个领域", symbol: "square.grid.2x2") { store.navigate(to: .dictionary(query: "")) }
                    }
                }
                if let graph = store.v2?.graph { V2KnowledgeView(graph: graph) }
                DisclosureGroup("查看八个单元大纲") {
                    ForEach(curriculum.units) { unit in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) { Text("\(unit.id) · \(unit.task)").fontWeight(.semibold); Text(unit.grammar + " · " + unit.transfer).font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
                            Spacer()
                            if unit.lessonID != nil { Button("进入课程") { store.navigate(to: .v2Unit(unit.id)) }.buttonStyle(LinkButtonStyle()) }
                            else { Text("待制作").font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                        }.padding(.vertical, 9)
                    }
                }.cardStyle(padding: 24)
                V2ContentStatusBar()
            }
        }
    }
}

struct V2NavigationTile: View {
    let title: String
    let subtitle: String
    let symbol: String
    var tint: Color = Theme.accent
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 13) {
                IconTile(symbol: symbol, tint: tint, fill: tint.opacity(0.1))
                Text(title).font(.system(size: 17, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                Text(subtitle).font(Theme.smallFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
            }.frame(maxWidth: .infinity, minHeight: 115, alignment: .topLeading).cardStyle(padding: 24)
        }.buttonStyle(.plain)
    }
}

struct V2KnowledgeView: View {
    @EnvironmentObject var store: AppStore
    let graph: V2SkillGraph
    @State private var query = ""
    private var moduleID: String { store.v2MapModuleID }
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack { Text("学习地图").font(Theme.sectionFont); Spacer(); StatusBadge(text: "11 模块 · 233 个知识点") }
            TextField("搜知识点名称或编号", text: $query).textFieldStyle(.roundedBorder)
            V2Wrap {
                ForEach(graph.modules) { module in Button(module.name) { store.v2MapModuleID = module.id; query = "" }.buttonStyle(V2FilterStyle(selected: moduleID == module.id)) }
            }
            Divider()
            if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let results = graph.search(query)
                if results.isEmpty { Text("没有匹配的知识点").foregroundStyle(Theme.textSecondary) }
                ForEach(results) { topic in topicRow(topic) }
            } else if let module = graph.module(id: moduleID) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                    ForEach(module.submodules) { submodule in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack { Text(submodule.name).font(.system(size: 16, weight: .semibold)); Spacer(); StatusBadge(text: submodule.level + " 起") }
                            Text(submodule.topics.map(\.name).joined(separator: "、")).font(Theme.smallFont).fixedSize(horizontal: false, vertical: true)
                            Text("练习目标 · " + submodule.objective).font(Theme.smallFont).foregroundStyle(Theme.textSecondary).fixedSize(horizontal: false, vertical: true)
                            if let demo = submodule.topics.first(where: { $0.demo.kind != "outline" }) { V2TopicAction(topic: demo) }
                            else { Text("大纲预览").font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                            DisclosureGroup("逐个知识点") { ForEach(submodule.topics) { topic in topicRow(topic) } }.font(Theme.smallFont)
                        }.frame(maxWidth: .infinity, alignment: .leading).padding(18).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
        }.cardStyle(padding: 24)
    }

    private func topicRow(_ topic: V2Topic) -> some View {
        HStack {
            Text(topic.name).font(Theme.smallFont)
            Spacer(minLength: 12)
            if topic.demo.kind == "outline" { Text("待制作").font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
            else { V2TopicAction(topic: topic) }
        }.padding(.vertical, 5)
    }
}

struct V2UnitView: View {
    @EnvironmentObject var store: AppStore
    let unitID: String
    var body: some View {
        V2Page(title: "课程详情") {
            VStack(alignment: .leading, spacing: 20) {
                Button("学习路线", systemImage: "arrow.left") { store.selectV2Section(.courses) }.buttonStyle(LinkButtonStyle())
                if let curriculum = store.v2?.curriculum, let lesson = curriculum.lesson(forUnit: unitID) {
                    VStack(alignment: .leading, spacing: 18) {
                        StatusBadge(text: lesson.level + " · 职场沟通")
                        Text(lesson.title).font(Theme.titleFont)
                        Text("本课目标 · " + lesson.objective + "。先独立尝试，再对照示范。").foregroundStyle(Theme.textSecondary)
                        V2NoteInlineSummary(target: store.noteTarget(kind: .lesson, refID: lesson.lessonID), buttonTitle: "记本课笔记")
                        HStack(spacing: 12) {
                            Button(store.v2LessonID == lesson.lessonID ? "继续今日课程" : "学习本课", systemImage: "arrow.right") {
                                store.selectV2Lesson(lesson.lessonID)
                                store.selectV2Section(.today)
                            }.buttonStyle(PrimaryButtonStyle())
                            if store.v2LessonID == lesson.lessonID { StatusBadge(text: "当前今日课程") }
                        }
                        ForEach(lesson.steps) { step in
                            Button { store.startV2Practice(step.stepKey) } label: { V2LessonStepRow(step: step) }.buttonStyle(.plain)
                        }
                        if !lesson.supplementary.isEmpty {
                            Text("补充练习").font(Theme.sectionFont).padding(.top, 8)
                            ForEach(lesson.supplementary) { step in
                                Button { store.startV2Practice(step.stepKey) } label: { V2LessonStepRow(step: step) }.buttonStyle(.plain)
                            }
                        }
                        V2ContentStatusBar()
                    }.cardStyle(padding: 30)
                } else { Text("这个单元尚未制作，暂时只有训练大纲。").cardStyle() }
            }.frame(maxWidth: 830).frame(maxWidth: .infinity)
        }
    }
}

struct V2LessonStepRow: View {
    let step: V2Step
    var body: some View {
        HStack(spacing: 14) {
            IconTile(symbol: step.displaySymbol, tint: step.displayTint, fill: step.displayTint.opacity(0.1))
            VStack(alignment: .leading, spacing: 3) { Text(step.displayTitle).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textPrimary); Text(step.displayAbility + " · \(step.minutes) 分钟").font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(Theme.textSecondary)
        }.padding(.vertical, 13).overlay(alignment: .bottom) { Rectangle().fill(Theme.border).frame(height: 1) }.contentShape(Rectangle())
    }
}

struct V2SpecialtyView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        V2Page(title: "专项训练") {
            HStack {
                Text("选择想练的能力").font(Theme.sectionFont)
                if let lesson = store.v2CurrentLesson { Text("当前课程 · \(lesson.title)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
                Spacer()
                Button("起点自测", systemImage: "flag") { store.navigate(to: .v2Placement) }.buttonStyle(SecondaryButtonStyle())
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 245), spacing: 16)], spacing: 16) {
                ForEach(["s02", "s03", "s04", "s05", "s01", "s06", "s07", "s08"], id: \.self) { suffix in
                    if let lesson = store.v2CurrentLesson, let step = store.v2?.curriculum.step(lesson.stepKey(suffix)) {
                        let key = step.stepKey
                        V2NavigationTile(title: step.displayAbility + "训练", subtitle: suffix == "s03" ? "5,000 词 · 中英文与词形检索" : step.displayTitle, symbol: step.displaySymbol, tint: step.displayTint) {
                            if suffix == "s03" { store.navigate(to: .dictionary(query: "")) } else { store.startV2Practice(key) }
                        }
                    }
                }
                V2NavigationTile(title: "综合测评", subtitle: "3 道起点题 · 不生成等级证书", symbol: "chart.bar", tint: Color(hex: 0x97621F)) { store.navigate(to: .v2Placement) }
            }
            VStack(alignment: .leading, spacing: 14) {
                Text("快捷练习").font(Theme.sectionFont)
                ForEach(["x02", "s03"].map { store.v2CurrentLesson?.stepKey($0) ?? "u02.\($0)" }, id: \.self) { key in if let step = store.v2?.curriculum.step(key) { Button { store.startV2Practice(key) } label: { V2LessonStepRow(step: step) }.buttonStyle(.plain) } }
            }.cardStyle(padding: 24)
            if let graph = store.v2?.graph { V2KnowledgeView(graph: graph) }
        }
    }
}

struct V2TopicAction: View {
    @EnvironmentObject var store: AppStore
    let topic: V2Topic
    var body: some View {
        Button("相关示范", systemImage: "arrow.right") {
            switch topic.demo.kind {
            case "practice":
                if let index = topic.demo.index, let all = store.v2?.curriculum.allSteps, all.indices.contains(index) { store.startV2Practice(all[index].stepKey) }
            case "dictionary": store.navigate(to: .dictionary(query: ""))
            case "scene": store.selectV2Section(.scenes)
            case "placement": store.navigate(to: .v2Placement)
            case "teacher": store.selectV2Section(.teacher)
            case "center": store.selectV2Section(.center)
            default: break
            }
        }.buttonStyle(LinkButtonStyle())
    }
}
