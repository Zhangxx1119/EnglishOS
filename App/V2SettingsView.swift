import SwiftUI
import EnglishOSCore

struct V2SettingsView: View {
    @EnvironmentObject var store: AppStore
    var body: some View {
        V2Page(title: "设置") {
            V2Columns {
                VStack(alignment: .leading, spacing: 14) {
                    Text("学习偏好").font(Theme.sectionFont)
                    setting("每日目标", "\(store.v2Budget) 分钟", "clock") { store.v2ShowBudget = true }
                    setting("静默模式", store.v2Quiet ? "已开启 · 用改写替代口语" : "关闭", "mic") { store.toggleV2Quiet() }
                    setting("示范语速", "\(String(format: "%.1f", store.v2Rate))× · 点击切换", "waveform") {
                        let rates: [Float] = [0.6, 0.8, 1, 1.2]
                        let index = rates.firstIndex(of: store.v2Rate) ?? 2
                        store.v2SetRate(rates[(index + 1) % rates.count])
                    }
                    setting("练习大字", store.v2LargeText ? "已开启" : "关闭", "textformat.size") { store.v2ToggleLargeText() }
                    Toggle("现在不能听音频", isOn: Binding(get: { store.cannotListen }, set: { if $0 != store.cannotListen { store.toggleCannotListen() } }))
                    Toggle("现在不便开口", isOn: Binding(get: { store.cannotSpeak }, set: { if $0 != store.cannotSpeak { store.toggleCannotSpeak() } }))
                    HStack(spacing: 14) {
                        IconTile(symbol: "circle.lefthalf.filled")
                        Picker("外观", selection: Binding(get: { store.appearance }, set: store.v2SetAppearance)) {
                            Text("跟随系统").tag("system")
                            Text("浅色").tag("light")
                            Text("深色").tag("dark")
                        }.accessibilityIdentifier("v2.settings.appearance")
                    }.padding(.vertical, 10)
                    setting("教材与词库", "本地数据覆盖和教材状态", "book") { store.navigate(to: .resources) }
                }.cardStyle(padding: 24)
                VStack(alignment: .leading, spacing: 18) {
                    Text("数据与隐私").font(Theme.sectionFont)
                    Text("原生 EnglishOS · 本地学习档案。默认使用内置示范音频和本地词库，讲解使用本地教学资源。").foregroundStyle(Theme.textSecondary)
                    Text("记录与偏好保存在本机。麦克风录音仅用于本页回听，离开即丢弃。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    Button("导出学习备份") { store.exportBackup() }.buttonStyle(SecondaryButtonStyle(fullWidth: true))
                    Button("备份与恢复") { store.navigate(to: .backup) }.buttonStyle(SecondaryButtonStyle(fullWidth: true))
                    Button("模型与权限") { store.navigate(to: .models) }.buttonStyle(SecondaryButtonStyle(fullWidth: true))
                    if let backup = store.lastBackupSummary { Text("已导出：" + backup.fileName).font(Theme.captionFont).foregroundStyle(Theme.accent) }
                }.cardStyle(padding: 24)
            }
            V2Columns(ratio: 1) {
                VStack(alignment: .leading, spacing: 16) {
                    Text("AI 教师授权").font(Theme.sectionFont)
                    Toggle("使用模型讲解", isOn: Binding(get: { store.v2TeacherAIEnabled }, set: { store.setV2TeacherAI($0) }))
                    Toggle("允许发送我的作答文本", isOn: Binding(get: { store.v2TeacherSendsText }, set: { store.setV2TeacherSendsText($0) }))
                    Text("两个开关默认关闭。模型不可用时仍使用本地讲解，个人材料还受系统级授权控制。").font(Theme.captionFont).foregroundStyle(Theme.textSecondary)
                }.cardStyle(padding: 24)
                VStack(alignment: .leading, spacing: 16) {
                    Text("经典功能").font(Theme.sectionFont)
                    Text("原来的词书、首周课程、报告与所有学习记录都保留。切换只改变导航。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                    HStack { Button("切换到经典视图") { store.setNavMode(.classic) }.buttonStyle(SecondaryButtonStyle()); Button("记单词") { store.selectSidebar(.wordbook) }.buttonStyle(LinkButtonStyle()) }
                    Button("学习报告") { store.navigate(to: .report) }.buttonStyle(LinkButtonStyle())
                }.cardStyle(padding: 24)
            }
            DisclosureGroup("教材状态与资料声明") {
                if let v2 = store.v2 {
                    Text("内容版本：" + v2.curriculum.manifest.contentVersionId).font(Theme.captionFont)
                    V2ContentStatusBar()
                    Text("示范音频为合成语音，当前教材未经过人工审校，不作为正式评测。词库与课程的来源、许可与包状态可在资源中心检查。").font(Theme.smallFont).foregroundStyle(Theme.textSecondary)
                }
            }.padding(20).background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func setting(_ title: String, _ detail: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                IconTile(symbol: symbol)
                VStack(alignment: .leading, spacing: 4) { Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.textPrimary); Text(detail).font(Theme.smallFont).foregroundStyle(Theme.textSecondary) }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.textSecondary)
            }.padding(.vertical, 12).overlay(alignment: .bottom) { Rectangle().fill(Theme.border).frame(height: 1) }
        }.buttonStyle(.plain)
    }
}
