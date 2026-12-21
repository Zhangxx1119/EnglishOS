import SwiftUI
import AppKit

@main
struct EnglishOSApp: App {
    @State private var store: AppStore?
    @State private var startupError: String?

    init() {
        do {
            _store = State(initialValue: try AppStore())
        } catch {
            _startupError = State(initialValue: error.localizedDescription)
        }
    }

    var body: some Scene {
        Window("EnglishOS", id: "main") {
            Group {
                if let store {
                    RootView()
                        .environmentObject(store)
                } else {
                    StartupErrorView(message: startupError ?? "无法打开个人学习库")
                }
            }
            .frame(minWidth: 1120, minHeight: 700)
            .background(Theme.pageBackground)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1248, height: 742)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .appInfo) {
                Divider()
                Button("查本机词典") {
                    store?.quickFocusTick += 1
                }
                .keyboardShortcut("k", modifiers: .command)
            }
            CommandMenu("学习") {
                Button("继续学习") {
                    store?.selectSidebar(.today)
                }
                .keyboardShortcut("1", modifiers: .command)
                Button("记单词") { store?.selectSidebar(.wordbook) }
                Divider()
                Button("听力训练") { store?.selectSidebar(.listening) }
                Button("AI 课堂") { store?.selectSidebar(.classroom) }
                Button("单词与词组") { store?.selectSidebar(.dictionary) }
                Button("写作练习") { store?.selectSidebar(.writing) }
                Divider()
                Button("复习") { store?.navigate(to: .review) }
                Button("系统课程") { store?.navigate(to: .courses) }
                Button("学习报告") { store?.navigate(to: .report) }
            }
        }
    }
}

struct StartupErrorView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Theme.amberText)
            Text("暂时无法打开 EnglishOS")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
            Text(message)
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 460)
            Text("个人学习库和课包仍保留在本机。请检查磁盘空间或备份后重新打开应用。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.pageBackground)
    }
}
