import SwiftUI
import EnglishOSCore

/// AI 教师：离线讲解始终可用；模型讲解受独立开关控制，失败自动回退本地教学资源。
/// 讲解不写成绩、不写掌握度，也不直接给出答案内容。
struct V2TeacherView: View {
    @EnvironmentObject var store: AppStore
    @State private var stepKey: String?

    var body: some View {
        V2Page(title: "AI 教师", subtitle: "先给本地讲解；只有你打开模型开关才会调用模型，失败时自动回到本地教学资源。") {
            switches
            questionBox
            reply
            policy
        }
    }

    private var switches: some View {
        VStack(alignment: .leading, spacing: 12) {
            toggleRow(
                title: "使用模型讲解",
                detail: "默认关闭。关闭时只用本地教学资源，不产生任何外部请求。",
                isOn: store.v2TeacherAIEnabled
            ) { store.setV2TeacherAI($0) }
            toggleRow(
                title: "允许发送我的作答文本",
                detail: "默认关闭。关闭时只讲解题目本身，不外发个人学习材料。",
                isOn: store.v2TeacherSendsText
            ) { store.setV2TeacherSendsText($0) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func toggleRow(title: String, detail: String, isOn: Bool, action: @escaping (Bool) -> Void) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(detail)
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Toggle("", isOn: Binding(get: { isOn }, set: { action($0) }))
                .toggleStyle(.switch)
                .labelsHidden()
        }
    }

    private var questionBox: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("想问什么")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            if let v2 = store.v2 {
                Menu {
                    Button("不指定步骤") { stepKey = nil }
                    ForEach(v2.curriculum.allSteps) { step in
                        Button("\(step.stepKey) · \(step.prompt)") { stepKey = step.stepKey }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "list.bullet")
                        Text(stepKey ?? "不指定步骤")
                            .font(Theme.smallFont)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(Theme.textPrimary)
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background(Theme.cardMuted)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .menuStyle(.borderlessButton)
            }
            TextEditor(text: $store.v2TeacherQuestion)
                .font(Theme.bodyFont)
                .frame(minHeight: 88)
                .padding(10)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            HStack(spacing: 12) {
                Button {
                    store.askV2Teacher(stepKey: stepKey)
                } label: {
                    if store.v2TeacherBusy {
                        HStack(spacing: 8) {
                            ProgressView().controlSize(.small)
                            Text("讲解中…")
                        }
                    } else {
                        Text("请老师讲解")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(store.v2TeacherBusy || store.v2TeacherQuestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Button("清空") {
                    store.v2TeacherQuestion = ""
                    store.v2TeacherReply = nil
                }
                .buttonStyle(SecondaryButtonStyle())
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    @ViewBuilder
    private var reply: some View {
        if let reply = store.v2TeacherReply {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    StatusBadge(
                        text: sourceLabel(reply.source),
                        foreground: reply.usedModel ? Theme.accent : Theme.textSecondary,
                        background: reply.usedModel ? Theme.mintSoft : Theme.neutralBadgeBg
                    )
                    if reply.usedModel {
                        StatusBadge(text: "模型讲解", foreground: Theme.accent, background: Theme.mintSoft)
                    }
                    Spacer(minLength: 0)
                }
                Text(reply.text)
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = reply.note {
                    Text(note)
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.amberText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
    }

    private var policy: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("讲解边界")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("讲解不会给出原文、译文、板书或范句；要查看这些内容请在题目里使用帮助按钮，查看后会记为辅助完成。讲解也不写任何成绩或掌握度。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }

    private func sourceLabel(_ source: String) -> String {
        switch source {
        case "offline": return "本地教学资源"
        case "local": return "本机模型"
        case "online": return "联网模型"
        default: return source
        }
    }
}
