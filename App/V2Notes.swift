import SwiftUI
import EnglishOSCore

extension NoteKind {
    var symbol: String {
        switch self {
        case .word: return "textformat"
        case .wordMeaning: return "text.book.closed"
        case .lesson: return "book.closed"
        case .step: return "checklist"
        case .expression: return "quote.bubble"
        case .stageSection: return "list.number"
        }
    }
}

enum V2NoteFilter: String, CaseIterable, Identifiable {
    case all, vocabulary, lesson, step, expression, stage

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "全部"
        case .vocabulary: return "词义"
        case .lesson: return "课程"
        case .step: return "步骤"
        case .expression: return "今日表达"
        case .stage: return "阶段学习"
        }
    }

    func matches(_ kind: NoteKind?) -> Bool {
        switch self {
        case .all: return true
        case .vocabulary: return kind == .wordMeaning || kind == .word
        case .lesson: return kind == .lesson
        case .step: return kind == .step
        case .expression: return kind == .expression
        case .stage: return kind == .stageSection
        }
    }
}

struct V2NoteTarget: Identifiable, Equatable {
    let kind: NoteKind
    let refID: String
    let title: String
    let subtitle: String

    var id: String { "\(kind.rawValue)|\(refID)" }
}

struct V2NoteItem: Identifiable, Equatable {
    let id: String
    let kind: NoteKind?
    let kindLabel: String
    let symbol: String
    let title: String
    let subtitle: String
    let body: String
    let refID: String
    let updatedAt: Double
    let target: V2NoteTarget?
}

@MainActor
extension AppStore {
    func refreshV2Notes() {
        v2Notes = engine.notes.all().map { item(for: $0) }
        vocabularyNotes = engine.vocabulary.noteRows()
    }

    func noteBody(kind: NoteKind, refID: String) -> String {
        engine.notes.body(kind: kind, refID: refID)
    }

    func savedNoteBody(kind: NoteKind, refID: String) -> String {
        if let item = v2Notes.first(where: { $0.kind == kind && $0.refID == refID }) {
            return item.body
        }
        return engine.notes.body(kind: kind, refID: refID)
    }

    func hasSavedNote(kind: NoteKind, refID: String) -> Bool {
        !savedNoteBody(kind: kind, refID: refID).isEmpty
    }

    func noteTarget(kind: NoteKind, refID: String) -> V2NoteTarget {
        switch kind {
        case .wordMeaning:
            if let detail = engine.vocabulary.meaningDetail(meaningId: refID, catalog: engine.catalog) {
                let sense = [detail.pos, detail.cn].filter { !$0.isEmpty }.joined(separator: " ")
                return V2NoteTarget(kind: kind, refID: refID, title: detail.lemma, subtitle: sense.isEmpty ? "词义" : sense)
            }
            return V2NoteTarget(kind: kind, refID: refID, title: "词义 \(refID)", subtitle: "词义")
        case .word:
            if let entry = engine.wordEntry(id: refID) {
                return V2NoteTarget(kind: kind, refID: refID, title: entry.lemma, subtitle: "自定义词条")
            }
            return V2NoteTarget(kind: kind, refID: refID, title: "词条 \(refID)", subtitle: "词条")
        case .lesson:
            if let lesson = ExpressionLesson.firstStage.first(where: { "expression.\($0.id)" == refID }) {
                return V2NoteTarget(kind: kind, refID: refID, title: lesson.title, subtitle: lesson.example)
            }
            if let lesson = v2?.curriculum.lesson(id: refID) {
                return V2NoteTarget(kind: kind, refID: refID, title: lesson.title, subtitle: lessonNoteSubtitle(lesson))
            }
            return V2NoteTarget(kind: kind, refID: refID, title: "课程 \(refID)", subtitle: "课程")
        case .step:
            if let step = v2?.curriculum.step(refID) {
                return V2NoteTarget(kind: kind, refID: refID, title: step.displayTitle, subtitle: stepNoteSubtitle(step, refID: refID))
            }
            return V2NoteTarget(kind: kind, refID: refID, title: "步骤 \(refID)", subtitle: "步骤")
        case .expression:
            if let lesson = v2?.curriculum.lesson(id: refID) {
                let line = lesson.expression?.en ?? lesson.objective
                return V2NoteTarget(kind: kind, refID: refID, title: "今日表达 · \(lesson.title)", subtitle: line)
            }
            return V2NoteTarget(kind: kind, refID: refID, title: "今日表达 \(refID)", subtitle: "今日表达")
        case .stageSection:
            if let section = stageCatalog?.section(id: refID) {
                let gateTitle = stageCatalog?.gate(id: section.gateId)?.title ?? section.gateId
                return V2NoteTarget(kind: kind, refID: section.id, title: section.title, subtitle: "\(section.gateId) · \(gateTitle) · 阶段小节")
            }
            return V2NoteTarget(kind: kind, refID: refID, title: "阶段小节 \(refID)", subtitle: "阶段学习")
        }
    }

    @discardableResult
    func saveNote(kind: NoteKind, refID: String, body: String, refreshList: Bool = true, toast: Bool = true) -> String? {
        do {
            let saved = try engine.notes.save(kind: kind, refID: refID, body: body)
            if refreshList { refreshV2Notes() }
            if toast { showToast(saved == nil ? "笔记已清除" : "笔记已保存到本机") }
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    @discardableResult
    func deleteNote(kind: NoteKind, refID: String, refreshList: Bool = true, toast: Bool = true) -> String? {
        do {
            try engine.notes.delete(kind: kind, refID: refID)
            if refreshList { refreshV2Notes() }
            if toast { showToast("笔记已删除") }
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    private func item(for record: NoteRecord) -> V2NoteItem {
        let itemID = "\(record.kind)|\(record.refID)"
        if let kind = record.noteKind {
            let target = noteTarget(kind: kind, refID: record.refID)
            return V2NoteItem(id: itemID, kind: kind, kindLabel: kind.title, symbol: kind.symbol, title: target.title, subtitle: target.subtitle, body: record.body, refID: record.refID, updatedAt: record.updatedAt, target: target)
        }
        return V2NoteItem(id: itemID, kind: nil, kindLabel: "其他", symbol: "note.text", title: record.refID, subtitle: record.kind, body: record.body, refID: record.refID, updatedAt: record.updatedAt, target: nil)
    }

    private func lessonNoteSubtitle(_ lesson: V2Lesson) -> String {
        let parts = [lesson.unitID, lesson.level].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? lesson.lessonID : parts.joined(separator: " · ")
    }

    private func stepNoteSubtitle(_ step: V2Step, refID: String) -> String {
        let owner = v2?.curriculum.lessons.first { lesson in
            lesson.steps.contains { $0.stepKey == refID }
                || lesson.supplementary.contains { $0.stepKey == refID }
                || lesson.silentSubstitute.stepKey == refID
        }
        let parts = [owner?.unitID, owner?.title, step.displayAbility].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.joined(separator: " · ")
    }
}

struct V2NoteInlineSummary: View {
    @EnvironmentObject var store: AppStore
    let target: V2NoteTarget
    var buttonTitle: String = "记笔记"

    var body: some View {
        let saved = store.savedNoteBody(kind: target.kind, refID: target.refID)
        VStack(alignment: .leading, spacing: 8) {
            if !saved.isEmpty {
                Text(saved)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            HStack(spacing: 10) {
                Button(saved.isEmpty ? buttonTitle : "编辑笔记", systemImage: "square.and.pencil") {
                    store.v2NoteEditor = target
                }
                .buttonStyle(LinkButtonStyle())
                if !saved.isEmpty {
                    Text("笔记只保存在本机").font(Theme.captionFont).foregroundStyle(Theme.textTertiary)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardMuted)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct V2NoteDeleteConfirmCard: View {
    let title: String
    let subtitle: String
    let errorMessage: String?
    let onCancel: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                IconTile(symbol: "trash", size: 36, tint: Theme.danger, fill: Theme.dangerBg)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
                    Text(subtitle).font(Theme.smallFont).foregroundStyle(Theme.textSecondary).lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            Text("删除后无法恢复，但不会影响学习记录与成绩。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
            if let errorMessage {
                Text(errorMessage).font(Theme.smallFont).foregroundStyle(Theme.danger)
            }
            HStack {
                Spacer()
                Button("取消") { onCancel() }
                    .buttonStyle(SecondaryButtonStyle())
                    .accessibilityIdentifier("v2.note.delete.cancel")
                Button("删除笔记", role: .destructive) { onDelete() }
                    .buttonStyle(DangerButtonStyle())
                    .accessibilityIdentifier("v2.note.delete.confirm")
            }
        }
    }
}

struct V2NoteEditorSheet: View {
    @EnvironmentObject var store: AppStore
    @Environment(\.dismiss) private var dismiss
    let target: V2NoteTarget
    @State private var draft: String
    @State private var errorMessage: String?
    @State private var confirmDelete = false

    init(target: V2NoteTarget, initialBody: String) {
        self.target = target
        _draft = State(initialValue: initialBody)
    }

    private var overLimit: Bool { draft.count > NoteService.maxBodyLength }
    private var hasSavedNote: Bool { !store.noteBody(kind: target.kind, refID: target.refID).isEmpty }

    var body: some View {
        Group {
            if confirmDelete {
                V2NoteDeleteConfirmCard(
                    title: "删除这条笔记？",
                    subtitle: "\(target.kind.title)笔记 · \(target.title)",
                    errorMessage: errorMessage,
                    onCancel: { confirmDelete = false },
                    onDelete: { delete() }
                )
            } else {
                editorContent
            }
        }
        .padding(26)
        .frame(width: 560)
        .background(Theme.card)
    }

    private var editorContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                IconTile(symbol: target.kind.symbol, size: 40, tint: Theme.accent, fill: Theme.mintSoft)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(target.kind.title)笔记").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
                    Text(target.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textPrimary).lineLimit(2)
                    if !target.subtitle.isEmpty {
                        Text(target.subtitle).font(Theme.smallFont).foregroundStyle(Theme.textSecondary).lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
                Button("关闭", systemImage: "xmark") { dismiss() }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .accessibilityLabel("关闭笔记")
            }
            TextEditor(text: $draft)
                .font(Theme.bodyFont)
                .scrollContentBackground(.hidden)
                .frame(minHeight: 160)
                .padding(10)
                .background(Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(overLimit ? Theme.danger : Theme.border, lineWidth: 1))
                .accessibilityIdentifier("v2.note.editor")
            HStack(alignment: .firstTextBaseline) {
                Text("\(draft.count) / \(NoteService.maxBodyLength) 字 · 只保存在本机，不上传到模型，也不影响成绩。")
                    .font(Theme.captionFont)
                    .foregroundStyle(overLimit ? Theme.danger : Theme.textTertiary)
                Spacer(minLength: 8)
                if hasSavedNote {
                    Button("删除笔记", systemImage: "trash") {
                        errorMessage = nil
                        confirmDelete = true
                    }
                    .buttonStyle(LinkButtonStyle(color: Theme.danger))
                    .accessibilityIdentifier("v2.note.delete")
                }
            }
            if let errorMessage {
                Text(errorMessage).font(Theme.smallFont).foregroundStyle(Theme.danger)
            }
            HStack {
                Spacer()
                Button("取消") { dismiss() }.buttonStyle(SecondaryButtonStyle())
                Button("保存") { save() }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(overLimit)
                    .accessibilityIdentifier("v2.note.save")
            }
        }
    }

    private func save() {
        if let error = store.saveNote(kind: target.kind, refID: target.refID, body: draft) {
            errorMessage = error
            return
        }
        dismiss()
    }

    private func delete() {
        if let error = store.deleteNote(kind: target.kind, refID: target.refID) {
            errorMessage = error
            return
        }
        dismiss()
    }
}
