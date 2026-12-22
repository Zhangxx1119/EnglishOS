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
            Text("每个情境包含两轮选择与即时反馈。你可以先说出自己的回答，再选出最合适的回应。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary).frame(maxWidth: .infinity, alignment: .leading).softCard()
        }
    }
}

struct V2SceneView: View {
    @EnvironmentObject var store: AppStore
    let sceneID: String
    var body: some View {
        V2Page(title: "对话练习") {
            if let scene = store.v2?.curriculum.scene(sceneID), let progress = store.v2SceneProgress {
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
