import SwiftUI
import EnglishOSCore

/// 场景实战：多轮意图理解练习。进度只保存在本机，不产生成绩、不写入掌握度。
struct V2ScenesView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        V2Page(title: "场景实战", subtitle: "在真实情境里做多轮意图判断；练习不计入成绩，也不写掌握度。") {
            if let v2 = store.v2 {
                ForEach(v2.curriculum.scenes) { scene in
                    V2SceneCard(scene: scene)
                }
                note
            }
        }
    }

    private var note: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("练习说明")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("场景练习只记录进度，用来熟悉语境与意图判断。它不产生学习记录，也不会改变任何能力评估。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }
}

struct V2SceneCard: View {
    @EnvironmentObject var store: AppStore
    let scene: V2Scene

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            IconTile(symbol: "bubble.left.and.bubble.right", size: 40)
            VStack(alignment: .leading, spacing: 5) {
                Text(scene.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(scene.context)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(scene.rounds.count) 轮 · 模块 \(scene.moduleID) · \(scene.category)")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 8) {
                if let progress = store.v2SceneProgress(for: scene.id) {
                    StatusBadge(
                        text: progress.finished ? "已完成" : "进行中 \(progress.roundIndex)/\(scene.rounds.count)",
                        foreground: progress.finished ? Theme.greenText : Theme.accent,
                        background: progress.finished ? Theme.greenSoft : Theme.mintSoft
                    )
                } else {
                    StatusBadge(text: "未开始", foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                }
                Button("进入") { store.navigate(to: .v2Scene(scene.id)) }
                    .buttonStyle(MintButtonStyle())
            }
        }
        .padding(16)
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }
}

struct V2SceneView: View {
    @EnvironmentObject var store: AppStore
    let sceneID: String

    private var scene: V2Scene? { store.v2?.curriculum.scene(sceneID) }

    var body: some View {
        V2Page(title: scene?.title ?? "场景", subtitle: scene?.context) {
            if let scene {
                if let message = store.v2SceneMessage {
                    Text(message)
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.danger)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let progress = store.v2SceneProgress, progress.finished {
                    finished(scene: scene, progress: progress)
                } else {
                    currentRound(scene: scene)
                }
                if !scene.note.isEmpty {
                    Text(scene.note)
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 12) {
                    Button("重新开始") { store.v2RestartScene() }
                        .buttonStyle(SecondaryButtonStyle())
                    Button("返回场景列表") { store.selectV2Section(.scenes) }
                        .buttonStyle(LinkButtonStyle())
                }
            } else {
                Text("这个场景不在当前内容里。")
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
            }
        }
    }

    @ViewBuilder
    private func currentRound(scene: V2Scene) -> some View {
        let progress = store.v2SceneProgress ?? V2SceneProgress(sceneID: scene.id)
        if scene.rounds.indices.contains(progress.roundIndex) {
            let round = scene.rounds[progress.roundIndex]
            VStack(alignment: .leading, spacing: 12) {
                Text("第 \(progress.roundIndex + 1) / \(scene.rounds.count) 轮")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
                Text(round.prompt)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if !round.promptZh.isEmpty {
                    Text(round.promptZh)
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let audioID = round.audioID {
                    Button {
                        _ = store.playAudio(mediaId: audioID, token: "v2.scene.\(scene.id).\(progress.roundIndex)")
                    } label: {
                        Label("播放这一轮音频", systemImage: "play.circle")
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                if let outcome = store.v2SceneOutcome, outcome.roundIndex == progress.roundIndex {
                    outcomeCard(outcome)
                } else {
                    ForEach(Array(round.options.enumerated()), id: \.offset) { index, option in
                        Button {
                            store.v2AnswerScene(index)
                        } label: {
                            HStack(spacing: 10) {
                                Text("\(index + 1)")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(Theme.accent)
                                    .frame(width: 24, height: 24)
                                    .background(Theme.mintSoft)
                                    .clipShape(Circle())
                                Text(option)
                                    .font(Theme.bodyFont)
                                    .foregroundStyle(Theme.textPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                            }
                            .padding(14)
                            .background(Theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.border, lineWidth: 1))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        } else {
            Text("场景进度与当前内容不一致，已重置。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
        }
    }

    private func outcomeCard(_ outcome: V2SceneRoundOutcome) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            StatusBadge(
                text: outcome.correct ? "判断正确" : "再看一下",
                foreground: outcome.correct ? Theme.greenText : Theme.amberText,
                background: outcome.correct ? Theme.greenSoft : Theme.amberBg
            )
            Text(outcome.explanationZh)
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if outcome.finished {
                Text("本场景已走完。")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            } else {
                Button("下一轮") { store.v2NextSceneRound() }
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }

    private func finished(scene: V2Scene, progress: V2SceneProgress) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("已完成 \(scene.rounds.count) 轮")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            ForEach(Array(scene.rounds.enumerated()), id: \.offset) { index, round in
                let chosen = progress.answers.indices.contains(index) ? progress.answers[index] : nil
                VStack(alignment: .leading, spacing: 4) {
                    Text("第 \(index + 1) 轮：\(round.prompt)")
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let chosen, round.options.indices.contains(chosen) {
                        Text("你选了：\(round.options[chosen])")
                            .font(Theme.captionFont)
                            .foregroundStyle(chosen == round.correct ? Theme.greenText : Theme.amberText)
                    }
                    Text(round.explanationZh)
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
