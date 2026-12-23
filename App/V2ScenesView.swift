import SwiftUI
import EnglishOSCore

struct V2ScenesView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        V2Page(title: "场景实战") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 270), spacing: 16)], spacing: 16) {
                ForEach(store.v2?.curriculum.scenes ?? []) { scene in
                    let status = store.v2SceneProgress(for: scene.id)?.finished == true ? " · 已练习" : ""
                    V2NavigationTile(title: scene.title, subtitle: scene.category + " · " + scene.context + status, symbol: "bubble.left.and.bubble.right") { store.navigate(to: .v2Scene(scene.id)) }
                }
            }
            Text("每个情境包含两轮选择与即时反馈。两轮都答对后，可选做两问英语追问，再查看本地复盘。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary).frame(maxWidth: .infinity, alignment: .leading).softCard()
        }
    }
}

struct V2SceneView: View {
    @EnvironmentObject var store: AppStore
    let sceneID: String
    var body: some View {
        V2Page(title: "对话练习") {
            if let scene = store.v2?.curriculum.scene(sceneID), let progress = store.v2SceneProgress, progress.sceneID == scene.id {
                VStack(alignment: .leading, spacing: 22) {
                    Button("全部场景", systemImage: "arrow.left") { store.selectV2Section(.scenes) }.buttonStyle(LinkButtonStyle())
                    VStack(alignment: .leading, spacing: 18) {
                        StatusBadge(text: scene.category)
                        Text(scene.title).font(Theme.sectionFont)
                        Text(scene.context).font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        ForEach(Array(scene.rounds.enumerated()), id: \.offset) { index, round in
                            if index <= progress.answers.count {
                                HStack { V2Bubble(text: round.prompt); if let audio = round.audioID { Button { _ = store.playAudio(mediaId: audio, rate: store.v2Rate, token: "scene.\(index)") } label: { Image(systemName: "speaker.wave.2").font(.system(size: 20)) }.buttonStyle(.plain).foregroundStyle(Theme.accent).accessibilityLabel("播放对话") } }
                                if progress.answers.indices.contains(index), round.options.indices.contains(progress.answers[index]) { V2Bubble(text: round.options[progress.answers[index]], mine: true) }
                            }
                        }
                        if progress.finished {
                            Text(scene.note).padding(18).frame(maxWidth: .infinity, alignment: .leading).background(Theme.mintSoft).foregroundStyle(Theme.accent).clipShape(RoundedRectangle(cornerRadius: 12))
                            if scene.rounds.count == 2, progress.answers == scene.rounds.map(\.correct),
                               let offline = V2Teacher.offlineScenePractice(sceneID: scene.id) {
                                V2ScenePracticeView(sceneID: scene.id, offline: offline).id(scene.id)
                            }
                            Button("完成实战") { store.selectV2Section(.scenes) }.buttonStyle(PrimaryButtonStyle())
                        } else if scene.rounds.indices.contains(progress.roundIndex) {
                            Divider()
                            Text("选择你的回应 · \(progress.roundIndex + 1) / \(scene.rounds.count)").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                            ForEach(Array(scene.rounds[progress.roundIndex].options.enumerated()), id: \.offset) { index, text in
                                Button(text) { store.v2AnswerScene(index) }.buttonStyle(SecondaryButtonStyle(fullWidth: true))
                            }
                            if let outcome = store.v2SceneOutcome, !outcome.correct { Text(outcome.explanationZh).font(Theme.smallFont).foregroundStyle(Theme.amberText).padding(14).background(Theme.amberBg).clipShape(RoundedRectangle(cornerRadius: 12)) }
                        }
                        Button("重新练习") { store.v2RestartScene() }.buttonStyle(LinkButtonStyle())
                    }.frame(maxWidth: .infinity, alignment: .leading).cardStyle(padding: 30)
                    Text("只记录情境练习，不计入口语掌握成绩。").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }.frame(maxWidth: 830).frame(maxWidth: .infinity)
            }
        }
    }
}

private struct V2ScenePracticeView: View {
    @EnvironmentObject var store: AppStore
    let sceneID: String
    let offline: V2ScenePractice

    @State private var practice: V2ScenePractice?
    @State private var turn = 0
    @State private var modelRequestID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            Text("英语追问 · 可选").font(Theme.sectionFont)
            Text("用英语说出或默想回答。应用不收集回答、不录音，也不计分。")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            if let practice {
                practiceContent(practice)
            } else if modelRequestID != nil {
                HStack(spacing: 12) {
                    ProgressView().controlSize(.small)
                    Text("正在生成两问…").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    Button("改用离线追问") { useOffline() }.buttonStyle(LinkButtonStyle())
                }
            } else {
                V2Wrap {
                    Button("开始离线追问") { useOffline() }.buttonStyle(SecondaryButtonStyle())
                    if store.v2TeacherAIEnabled {
                        Button("用模型生成两问") {
                            guard practice == nil, modelRequestID == nil else { return }
                            modelRequestID = UUID()
                        }.buttonStyle(SecondaryButtonStyle())
                    }
                }
                if store.v2TeacherAIEnabled {
                    Text("模型仅接收预设的练习情境。若使用已授权的联网模型，服务可能计费。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .task(id: modelRequestID) { [requestID = modelRequestID] in
            if let requestID { await loadPrompts(requestID: requestID) }
        }
        .onDisappear {
            modelRequestID = nil
            practice = nil
            turn = 0
        }
    }

    @ViewBuilder
    private func practiceContent(_ practice: V2ScenePractice) -> some View {
        if practice.prompts.indices.contains(turn) {
            let index = turn
            let source = practice.source == "offline" ? "离线追问" : (practice.source == "local" ? "本机模型" : "联网模型")
            Text("第 \(index + 1) / \(practice.prompts.count) 问 · \(source)")
                .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
            if let note = practice.note { Text(note).font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
            V2Bubble(text: practice.prompts[index])
            Button(index + 1 < practice.prompts.count ? "下一问" : "查看复盘") {
                if turn == index { turn += 1 }
            }.buttonStyle(SecondaryButtonStyle())
        } else {
            Text("本地复盘").font(Theme.sectionFont)
            Text(practice.debrief).foregroundStyle(Theme.textPrimary).frame(maxWidth: .infinity, alignment: .leading).softCard()
        }
    }

    private var isCurrentScene: Bool {
        store.currentPage == .v2Scene(sceneID)
            && store.v2SceneProgress?.sceneID == sceneID
            && store.v2SceneProgress?.finished == true
    }

    private func loadPrompts(requestID: UUID) async {
        guard !Task.isCancelled, modelRequestID == requestID, isCurrentScene else { return }
        guard let teacher = store.v2?.teacher else { useOffline(); return }
        let result = await teacher.scenePractice(sceneID: sceneID)
        guard !Task.isCancelled, modelRequestID == requestID, isCurrentScene else { return }
        modelRequestID = nil
        practice = store.v2?.teacher === teacher ? (result ?? offline) : offline
    }

    private func useOffline() {
        modelRequestID = nil
        practice = offline
    }
}
