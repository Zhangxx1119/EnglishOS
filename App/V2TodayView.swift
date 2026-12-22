import SwiftUI
import EnglishOSCore

/// 2.0 页面的统一外壳：加载、失败、内容状态与已知问题都如实展示。
struct V2Page<Content: View>: View {
    @EnvironmentObject var store: AppStore
    let title: String
    var subtitle: String? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        PageScroll {
            VStack(alignment: .leading, spacing: 20) {
                PageHeader(title: title, subtitle: subtitle)
                switch store.v2Phase {
                case .idle, .loading:
                    loading
                case .failed(let message):
                    failure(message)
                case .ready:
                    V2ContentStatusBar()
                    ForEach(store.v2Warnings, id: \.self) { warning in
                        notice(warning, tone: .warning)
                    }
                    ForEach(store.v2Issues, id: \.self) { issue in
                        notice(issue, tone: .warning)
                    }
                    content()
                }
            }
        }
    }

    private var loading: some View {
        HStack(spacing: 12) {
            ProgressView().controlSize(.small)
            Text("正在准备 2.0 课程内容…")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func failure(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("2.0 内容暂不可用")
                .font(Theme.sectionFont)
                .foregroundStyle(Theme.textPrimary)
            Text(message)
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 12) {
                Button("重试") { store.loadV2(force: true) }
                    .buttonStyle(PrimaryButtonStyle())
                Button("切回经典视图") { store.setNavMode(.classic) }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func notice(_ text: String, tone: V2NoticeTone) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: tone == .warning ? "exclamationmark.triangle" : "info.circle")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.amberText)
            Text(text)
                .font(Theme.smallFont)
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Theme.amberBg)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.amberBorder, lineWidth: 1))
    }
}

enum V2NoticeTone {
    case info
    case warning
}

/// 清单自述的内容状态。未审校内容只能作为练习出现，不得显示为正式教材。
struct V2ContentStatusBar: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        if let v2 = store.v2 {
            let manifest = v2.curriculum.manifest
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    StatusBadge(
                        text: manifest.status == "published" ? "已发布" : "编辑预览",
                        foreground: manifest.status == "published" ? Theme.greenText : Theme.amberText,
                        background: manifest.status == "published" ? Theme.greenSoft : Theme.amberBg
                    )
                    StatusBadge(
                        text: v2.curriculum.isReviewed ? "已审校" : "未审校",
                        foreground: v2.curriculum.isReviewed ? Theme.greenText : Theme.amberText,
                        background: v2.curriculum.isReviewed ? Theme.greenSoft : Theme.amberBg
                    )
                    StatusBadge(
                        text: v2.packInstalled ? "课包已安装" : "课包未安装",
                        foreground: v2.packInstalled ? Theme.accent : Theme.amberText,
                        background: v2.packInstalled ? Theme.mintSoft : Theme.amberBg
                    )
                    Spacer(minLength: 0)
                }
                Text(manifest.evidenceNote)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .softCard()
        }
    }
}

struct V2TodayView: View {
    @EnvironmentObject var store: AppStore

    var body: some View {
        V2Page(title: "今日学习", subtitle: "按你今天能用的时间排课；每一步都写明为什么出现在这里。") {
            budgetRow
            conditionsRow
            if let message = store.v2PlanMessage {
                Text(message)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.danger)
                    .fixedSize(horizontal: false, vertical: true)
            }
            resumeBanner
            planSection
            footerLinks
        }
    }

    private var budgetRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ForEach(V2Planner.budgets, id: \.self) { minutes in
                    TagChip(text: "\(minutes) 分钟", isSelected: store.v2Budget == minutes) {
                        store.setV2Budget(minutes)
                    }
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 18) {
                toggle("静默模式：不便开口时改用书面完成", isOn: store.v2Quiet) { store.toggleV2Quiet() }
                toggle("现在不能出声", isOn: store.cannotSpeak) { store.toggleCannotSpeak() }
                toggle("暂时不能听音频", isOn: store.cannotListen) { store.toggleCannotListen() }
                Spacer(minLength: 0)
            }
        }
    }

    private var conditionsRow: some View {
        HStack(spacing: 12) {
            Text("今天已学 \(store.todaySeconds / 60) 分钟 / 本次预算 \(store.v2Budget) 分钟")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
            Spacer(minLength: 0)
            if let plan = store.v2Plan {
                Text("本计划 \(plan.queue.count) 步 · 预计 \(max(1, plan.totalSeconds / 60)) 分钟")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }

    private func toggle(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 13, weight: .semibold))
                Text(title).font(.system(size: 12, weight: isOn ? .semibold : .regular))
            }
            .foregroundStyle(isOn ? Theme.accent : Theme.textSecondary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var resumeBanner: some View {
        if let resume = store.v2Resume(), let attemptID = resume.attemptID, !resume.contentChanged {
            HStack(spacing: 12) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                VStack(alignment: .leading, spacing: 3) {
                    Text("上次有一道题没做完")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("作答号 \(attemptID) · 草稿与已记录的帮助都会保留。")
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer(minLength: 0)
                Button("继续") { store.navigate(to: .v2Step(resume.stepID)) }
                    .buttonStyle(MintButtonStyle())
            }
            .padding(16)
            .background(Theme.mintSoft)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        } else if let resume = store.v2Resume(), resume.contentChanged {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.amberText)
                Text("内容已更新：旧草稿只读保留，本次改做新题。")
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(Theme.amberBg)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    @ViewBuilder
    private var planSection: some View {
        if let plan = store.v2Plan {
            let queue = plan.queue
            if queue.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("这个档位今天没有可排的步骤")
                        .font(Theme.sectionFont)
                        .foregroundStyle(Theme.textPrimary)
                    Text("可以换一个时长档位，或到专项训练里自由练习。")
                        .font(Theme.smallFont)
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(queue) { step in
                        V2PlanStepRow(step: step, isNext: step.stepID == plan.nextStep()?.stepID)
                    }
                    let deferred = plan.steps.filter { $0.status == "deferred" }
                    if !deferred.isEmpty {
                        Text("已改期 \(deferred.count) 步：静默模式下改用书面替代，原步骤保留在课程里。")
                            .font(Theme.captionFont)
                            .foregroundStyle(Theme.textTertiary)
                    }
                }
            }
        } else {
            Text("还没有生成今天的计划。")
                .font(Theme.bodyFont)
                .foregroundStyle(Theme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
        }
    }

    private var footerLinks: some View {
        HStack(spacing: 18) {
            Button("系统课程") { store.selectV2Section(.courses) }
                .buttonStyle(LinkButtonStyle())
            Button("专项训练") { store.selectV2Section(.specialty) }
                .buttonStyle(LinkButtonStyle())
            Button("场景实战") { store.selectV2Section(.scenes) }
                .buttonStyle(LinkButtonStyle())
            Button("学习中心") { store.selectV2Section(.center) }
                .buttonStyle(LinkButtonStyle())
            Spacer(minLength: 0)
            Button("经典今日") { store.setNavMode(.classic) }
                .buttonStyle(LinkButtonStyle(color: Theme.textSecondary))
        }
    }
}

struct V2PlanStepRow: View {
    @EnvironmentObject var store: AppStore
    let step: V2PlanStep
    var isNext: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(step.status == "done" ? Theme.greenSoft : Theme.mintSoft)
                Text("\(step.position + 1)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(step.status == "done" ? Theme.greenText : Theme.accent)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    StatusBadge(text: statusLabel, foreground: statusColor, background: statusBackground)
                    if let ability = Ability(rawValue: step.ability) {
                        StatusBadge(text: ability.masteryLabel, foreground: Theme.textSecondary, background: Theme.neutralBadgeBg)
                    }
                }
                Text(step.reason)
                    .font(Theme.smallFont)
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("预计 \(max(1, step.expectedSeconds / 60)) 分钟")
                    .font(Theme.captionFont)
                    .foregroundStyle(Theme.textTertiary)
            }
            Spacer(minLength: 8)
            if step.status == "done" {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Theme.greenText)
            } else if isNext {
                Button("开始") { store.startV2Step(step) }
                    .buttonStyle(MintButtonStyle())
            } else {
                Button("进入") { store.startV2Step(step) }
                    .buttonStyle(SecondaryButtonStyle())
            }
        }
        .padding(16)
        .background(isNext ? Theme.mintSoft.opacity(0.55) : Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(isNext ? Theme.accent.opacity(0.45) : Theme.border, lineWidth: 1))
    }

    private var title: String {
        if let key = step.stepKey, let content = store.v2?.curriculum.step(key) {
            return content.prompt
        }
        if step.sourceKind == "review" {
            return "到期复习"
        }
        return step.questionID
    }

    private var statusLabel: String {
        switch step.status {
        case "done": return "已完成"
        case "started": return "进行中"
        case "deferred": return "已改期"
        case "missing": return "资源缺失"
        default: return "待开始"
        }
    }

    private var statusColor: Color {
        switch step.status {
        case "done": return Theme.greenText
        case "started": return Theme.accent
        case "deferred", "missing": return Theme.amberText
        default: return Theme.textSecondary
        }
    }

    private var statusBackground: Color {
        switch step.status {
        case "done": return Theme.greenSoft
        case "started": return Theme.mintSoft
        case "deferred", "missing": return Theme.amberBg
        default: return Theme.neutralBadgeBg
        }
    }
}
