import SwiftUI
import EnglishOSCore

struct V2TeacherView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        V2Page(title: "AI 教师") {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    IconTile(symbol: "sparkles")
                    VStack(alignment: .leading, spacing: 3) { Text("随课答疑").font(Theme.sectionFont); Text("本地讲解 · 模型调用受独立授权控制").font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
                }
                V2Bubble(text: "今天我们练习确认时间。可以问我语法、发音或怎么回复同事。")
                ForEach(store.v2TeacherMessages) { message in
                    V2Bubble(text: message.question, mine: true)
                    V2Bubble(text: message.reply.text)
                    if message.reply.usedModel { Text(message.reply.source == "local" ? "本机模型" : "联网模型").font(Theme.captionFont).foregroundStyle(Theme.accent) }
                    if let note = message.reply.note { Text(note).font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                }
                V2Wrap {
                    ForEach(["为什么用 could？", "confirm 怎么读？", "怎么回复同事？"], id: \.self) { question in
                        Button(question) { ask(question) }.buttonStyle(SecondaryButtonStyle()).disabled(store.v2TeacherBusy)
                    }
                }
                HStack(spacing: 12) {
                    TextField("试试问 could 或 confirm", text: $store.v2TeacherQuestion).textFieldStyle(.plain).padding(13).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10)).onSubmit { ask(store.v2TeacherQuestion) }
                    Button(store.v2TeacherBusy ? "讲解中…" : "发送") { ask(store.v2TeacherQuestion) }.buttonStyle(PrimaryButtonStyle()).disabled(store.v2TeacherBusy || store.v2TeacherQuestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                HStack { Button("清空对话") { store.v2TeacherMessages = []; store.v2TeacherReply = nil; store.v2TeacherQuestion = "" }.buttonStyle(LinkButtonStyle()); Spacer(); Button("练习这个句型", systemImage: "arrow.right") { store.startV2Practice("u02.s05") }.buttonStyle(LinkButtonStyle()) }
                Text("讲解不写成绩。需要原文、译文或参考答案时，请在题目内查看帮助。").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }.cardStyle(padding: 30).frame(maxWidth: 830).frame(maxWidth: .infinity)
        }
    }
    private func ask(_ question: String) {
        guard !store.v2TeacherBusy, !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        store.v2TeacherQuestion = question
        let key = question.contains("读") || question.contains("发音") ? "u02.s02" : question.contains("回复") ? "u02.s09" : "u02.s04"
        store.askV2Teacher(stepKey: key)
    }
}
