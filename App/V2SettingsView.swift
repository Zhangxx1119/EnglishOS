import SwiftUI
import EnglishOSCore

/// 2.0 设置：导航模式、AI 教师开关、内容状态与经典功能入口。
struct V2SettingsView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        V2Page(title: "设置", subtitle: "导航模式、AI 教师授权、内容状态与经典功能入口。") {
            navMode
            teacherSwitches
            contentStatus
            classicLinks
            dataNote
        }
    }

    private var navMode: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("导航模式").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            HStack(spacing: 10) {
                ForEach(NavMode.allCases, id: \.self) { mode in
                    TagChip(text: mode.title, isSelected: store.navMode == mode) {
                        store.setNavMode(mode)
                    }
                }
                Spacer(minLength: 0)
            }
            Text("经典视图的全部入口与页面都保留；切换不会改动任何学习数据。")
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private var teacherSwitches: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AI 教师授权").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            row(
                title: "使用模型讲解",
                detail: "默认关闭。关闭时只用本地教学资源。",
                isOn: store.v2TeacherAIEnabled
            ) { store.setV2TeacherAI($0) }
            row(
                title: "允许发送我的作答文本",
                detail: "默认关闭。关闭时不外发个人学习材料。",
                isOn: store.v2TeacherSendsText
            ) { store.setV2TeacherSendsText($0) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func row(title: String, detail: String, isOn: Bool, action: @escaping (Bool) -> Void) -> some View {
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

    @ViewBuilder
    private var contentStatus: some View {
        if let v2 = store.v2 {
            let manifest = v2.curriculum.manifest
            VStack(alignment: .leading, spacing: 8) {
                Text("内容状态").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
                info("内容版本", manifest.contentVersionId)
                info("清单状态", manifest.status)
                info("审校状态", manifest.reviewStatus)
                info("课包", "\(manifest.packId) \(manifest.packVersion)\(v2.packInstalled ? "（已安装）" : "（未安装）")")
                info("课程", "\(manifest.lesson.lessonID) · \(v2.curriculum.lessonSteps.count) 步正课")
                Text(manifest.evidenceNote)
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
    }

    private func info(_ title: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(title)
                .font(Theme.captionFont)
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 72, alignment: .leading)
            Text(value)
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private var classicLinks: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("经典功能").font(Theme.sectionFont).foregroundStyle(Theme.textPrimary)
            HStack(spacing: 18) {
                Button("模型与权限") { store.navigate(to: .models) }
                    .buttonStyle(LinkButtonStyle())
                Button("资源中心") { store.navigate(to: .resources) }
                    .buttonStyle(LinkButtonStyle())
                Button("备份与恢复") { store.navigate(to: .backup) }
                    .buttonStyle(LinkButtonStyle())
                Button("学习报告") { store.navigate(to: .report) }
                    .buttonStyle(LinkButtonStyle())
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }

    private var dataNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("数据边界")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text("2.0 只新增计划、步骤、作答索引与曝光记录；成绩仍由原有评估服务写入，讲解与场景练习不写成绩。经典视图的词书、收藏、笔记、复习计划与首周教材都不受影响。")
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .softCard()
    }
}
