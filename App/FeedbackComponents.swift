import SwiftUI
import EnglishOSCore

enum FeedbackStyle {
    static func badge(for receipt: AttemptReceipt) -> (String, Color, Color) {
        if !receipt.isFormal {
            return ("复练 · 不计入检查", Theme.amberText, Theme.amberBg)
        }
        switch receipt.effectiveClassification {
        case .independent: return ("独立完成", Theme.greenText, Theme.greenSoft)
        case .assisted: return ("辅助完成", Theme.accent, Theme.mintSoft)
        case .retry: return ("待复练", Theme.amberText, Theme.amberBg)
        case .notEvaluated: return ("未评估", Theme.textSecondary, Theme.neutralBadgeBg)
        }
    }

    static func titleColor(for receipt: AttemptReceipt) -> Color {
        if receipt.effectiveClassification == .retry && receipt.tag != nil { return Theme.amberText }
        return Theme.textPrimary
    }
}

struct FeedbackBanner: View {
    let receipt: AttemptReceipt
    var revealsOriginal: Bool = false

    var body: some View {
        let badge = FeedbackStyle.badge(for: receipt)
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                StatusBadge(text: badge.0, foreground: badge.1, background: badge.2)
                if let tag = receipt.tag, !tag.isEmpty {
                    StatusBadge(text: tag, foreground: Theme.amberText, background: Theme.amberBg)
                }
                if let summary = receipt.pointSummary, !summary.isEmpty {
                    Text(summary)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                if receipt.classification != receipt.firstClassification {
                    Text("首次：\(receipt.firstClassification.displayName)")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            if !receipt.feedbackTitle.isEmpty {
                Text(receipt.feedbackTitle)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(FeedbackStyle.titleColor(for: receipt))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !receipt.feedbackBody.isEmpty {
                Text(receipt.feedbackBody)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if revealsOriginal, let text = receipt.audioText, !text.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("刚才听到的是").font(.system(size: 12, weight: .medium)).foregroundStyle(Theme.textTertiary)
                    Text(text).font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.textPrimary)
                    if let zh = receipt.audioZh, !zh.isEmpty {
                        Text(zh).font(.system(size: 13)).foregroundStyle(Theme.textSecondary)
                    }
                }
                .padding(.top, 2)
            }
            if let reason = receipt.practiceOnlyReason {
                Text(reason)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(padding: 18, radius: 16)
    }
}

struct EmptyPracticeView: View {
    @EnvironmentObject var store: AppStore
    let title: String
    let message: String
    var symbol: String = "tray"

    var body: some View {
        PageScroll {
            VStack(spacing: 16) {
                IconTile(symbol: symbol, size: 56)
                Text(title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Text(message)
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 440)
                HStack(spacing: 12) {
                    Button("回到今天") { store.goToRoot(.today) }
                        .buttonStyle(SecondaryButtonStyle())
                    Button("查看系统课程") { store.navigate(to: .courses) }
                        .buttonStyle(PrimaryButtonStyle())
                }
                .padding(.top, 6)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 90)
        }
    }
}
