import SwiftUI
import EnglishOSCore

struct V2TeacherView: View {
    @EnvironmentObject var store: AppStore
    @State private var pending: PendingQuestion?

    private struct PendingQuestion {
        let id = UUID()
        let teacherID: ObjectIdentifier
        let request: V2TeacherRequest
    }

    var body: some View {
        V2Page(title: "AI 教师") {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 12) {
                    IconTile(symbol: "sparkles")
                    VStack(alignment: .leading, spacing: 3) {
                        Text("随课答疑").font(Theme.sectionFont)
                        Text(store.v2TeacherAIEnabled ? "已启用模型讲解 · 失败时使用本地教学资源" : "模型讲解已关闭 · 使用本地教学资源")
                            .font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    }
                }
                V2Bubble(text: introCopy)
                ForEach(store.v2TeacherMessages) { message in
                    V2Bubble(text: message.question, mine: true)
                    V2Bubble(text: message.reply.text)
                    Text(message.reply.usedModel ? (message.reply.source == "local" ? "本机模型" : "联网模型") : "本地教学资源")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                    if let note = message.reply.note { Text(note).font(Theme.captionFont).foregroundStyle(Theme.textSecondary) }
                }
                if let pending {
                    V2Bubble(text: pending.request.question, mine: true)
                    HStack(spacing: 12) {
                        ProgressView().controlSize(.small)
                        Text("正在获取讲解…").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                        Button("改用本地讲解") { useOffline(pending) }.buttonStyle(LinkButtonStyle())
                    }
                }
                V2Wrap {
                    ForEach(["为什么用 could？", "confirm 怎么读？", "怎么回复同事？"], id: \.self) { question in
                        Button(question) { ask(question) }.buttonStyle(SecondaryButtonStyle()).disabled(pending != nil)
                    }
                }
                HStack(spacing: 12) {
                    TextField("试试问 could 或 confirm", text: $store.v2TeacherQuestion).textFieldStyle(.plain).padding(13).background(Theme.cardMuted).clipShape(RoundedRectangle(cornerRadius: 10)).onSubmit { ask(store.v2TeacherQuestion) }
                    Button(store.v2TeacherAIEnabled ? "获取讲解" : "本地讲解") { ask(store.v2TeacherQuestion) }
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(pending != nil || store.v2TeacherQuestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                if store.v2TeacherAIEnabled {
                    Text("只有同时开启「允许发送我的作答文本」和「文本发送」权限，才会把你的问题交给模型。")
                        .font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }
                HStack {
                    Button("清空对话") {
                        pending = nil
                        store.clearV2TeacherHistory()
                    }.buttonStyle(LinkButtonStyle())
                    Spacer()
                    Button("练习这个句型", systemImage: "arrow.right") { store.startV2Practice(store.v2CurrentLesson?.stepKey("s05") ?? "u02.s05") }.buttonStyle(LinkButtonStyle())
                }
                Text("讲解不写成绩。需要原文、译文或参考答案时，请在题目内查看帮助。").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
            }
            .cardStyle(padding: 30).frame(maxWidth: 830).frame(maxWidth: .infinity)
            .task(id: pending?.id) { [submitted = pending] in
                if let submitted { await explain(submitted) }
            }
            .onChange(of: store.v2TeacherGeneration) { _, _ in pending = nil }
            .onDisappear { pending = nil }
        }
    }

    private var introCopy: String {
        guard let lesson = store.v2CurrentLesson else { return "今天我们练习确认时间。可以问我语法、发音或怎么回复同事。" }
        return "今天我们练习\(lesson.title)。可以问我语法、发音或怎么回复同事。"
    }

    private func ask(_ input: String) {
        let question = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard pending == nil, !question.isEmpty, let teacher = store.v2?.teacher else { return }
        let suffix = question.contains("读") || question.contains("发音") ? "s02" : question.contains("回复") ? "s09" : "s04"
        let key = store.v2CurrentLesson?.stepKey(suffix) ?? "u02.\(suffix)"
        store.v2TeacherQuestion = ""
        if teacher.aiEnabled {
            pending = PendingQuestion(teacherID: ObjectIdentifier(teacher), request: V2TeacherRequest(question: question, stepKey: key))
        } else {
            append(teacher.offlineExplanation(stepKey: key, questionID: nil), to: question)
        }
    }

    private func explain(_ submitted: PendingQuestion) async {
        guard !Task.isCancelled, pending?.id == submitted.id, store.currentPage == .v2Teacher else { return }
        guard let teacher = store.v2?.teacher, ObjectIdentifier(teacher) == submitted.teacherID else { pending = nil; return }
        let reply = await teacher.explain(submitted.request)
        guard !Task.isCancelled, pending?.id == submitted.id, store.currentPage == .v2Teacher else { return }
        pending = nil
        guard store.v2?.teacher === teacher else { return }
        append(reply, to: submitted.request.question)
    }

    private func useOffline(_ submitted: PendingQuestion) {
        guard pending?.id == submitted.id else { return }
        pending = nil
        let request = submitted.request
        if let teacher = store.v2?.teacher, ObjectIdentifier(teacher) == submitted.teacherID {
            append(teacher.offlineExplanation(stepKey: request.stepKey, questionID: request.questionID), to: request.question)
        }
    }

    private func append(_ reply: V2TeacherReply, to question: String) {
        store.v2TeacherMessages.append(V2TeacherMessage(question: question, reply: reply))
        if store.v2TeacherMessages.count > 5 { store.v2TeacherMessages.removeFirst() }
    }
}
