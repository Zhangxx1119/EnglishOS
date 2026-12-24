import SwiftUI
import AppKit
import EnglishOSCore

/// 引擎在后台线程构造，跨并发边界传递时用盒子包装。
private final class EngineBox: @unchecked Sendable {
    let engine: EnglishOSEngine
    init(_ engine: EnglishOSEngine) { self.engine = engine }
}

@main
struct EnglishOSApp: App {
    @State private var store: AppStore?
    @State private var startupError: String?
    @State private var isPreparing = false

    var body: some Scene {
        Window("EnglishOS", id: "main") {
            Group {
                if let store {
                    RootView()
                        .environmentObject(store)
                } else if let startupError {
                    StartupErrorView(message: startupError) { retry() }
                } else {
                    StartupPreparingView()
                }
            }
            .frame(minWidth: 1024, minHeight: 700)
            .background(Theme.pageBackground)
            .task { await prepare() }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1440, height: 900)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .appInfo) {
                Divider()
                Button("查本机词典") {
                    store?.quickFocusTick += 1
                }
                .keyboardShortcut("k", modifiers: .command)
            }
            CommandMenu("2.0") {
                ForEach(V2Section.visible + [.settings]) { section in
                    Button(section.title) { store?.selectV2Section(section) }
                }
                Divider()
                Button("切换到经典视图") { store?.setNavMode(.classic) }
                Button("切换到 2.0 导航") { store?.setNavMode(.v2) }
            }
            CommandMenu("学习") {
                Button("继续学习") {
                    if store?.navMode == .v2 { store?.selectV2Section(.start) } else { store?.selectSidebar(.today) }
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

    private func retry() {
        startupError = nil
        Task { await prepare() }
    }

    /// 首窗先出现，引擎与课包在后台构造；重复触发只执行一次。
    private func prepare() async {
        guard store == nil, !isPreparing else { return }
        isPreparing = true
        defer { isPreparing = false }
        do {
            let box = try await Task.detached(priority: .userInitiated) {
                EngineBox(try AppStore.makeEngine())
            }.value
            store = try AppStore(engine: box.engine)
        } catch {
            startupError = error.localizedDescription
        }
    }
}

struct StartupPreparingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView().controlSize(.large)
            Text("正在准备本机教材与个人学习库…")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.textPrimary)
            Text("首次启动需要解包课包并核对词库，期间不联网，也不会改动已有学习记录。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 460)
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.pageBackground)
    }
}

struct StartupErrorView: View {
    let message: String
    var onRetry: (() -> Void)? = nil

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
            if let onRetry {
                Button("重试") { onRetry() }
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.pageBackground)
    }
}
