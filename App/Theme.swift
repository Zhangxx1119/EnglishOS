import SwiftUI
import AppKit

extension NSColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        let r = CGFloat((hex >> 16) & 0xFF) / 255
        let g = CGFloat((hex >> 8) & 0xFF) / 255
        let b = CGFloat(hex & 0xFF) / 255
        self.init(srgbRed: r, green: g, blue: b, alpha: alpha)
    }
}

extension Color {
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
    }

    init(hex: UInt32, alpha: Double = 1) {
        self.init(nsColor: NSColor(hex: hex, alpha: CGFloat(alpha)))
    }
}

enum Theme {
    static let pageBackground = Color.dynamic(light: 0xF6F8F6, dark: 0x141C19)
    static let sidebarBackground = Color.dynamic(light: 0xFFFFFF, dark: 0x18211D)
    static let contentBackground = Color.dynamic(light: 0xF6F8F6, dark: 0x141C19)
    static let card = Color.dynamic(light: 0xFFFFFF, dark: 0x1E2825)
    static let cardMuted = Color.dynamic(light: 0xF5F8F6, dark: 0x222D29)
    static let border = Color.dynamic(light: 0xE2EAE6, dark: 0x2C3834)
    static let borderStrong = Color.dynamic(light: 0xCFDCD6, dark: 0x394743)

    static let textPrimary = Color.dynamic(light: 0x1A3331, dark: 0xF0F5F2)
    static let textSecondary = Color.dynamic(light: 0x667B78, dark: 0xA2B2AC)
    static let textTertiary = Color.dynamic(light: 0x93A19C, dark: 0x74837E)
    static let textFaint = Color.dynamic(light: 0xB4C0BB, dark: 0x5C6A65)

    static let accent = Color.dynamic(light: 0x106653, dark: 0x66C3A4)
    static let primaryFill = Color.dynamic(light: 0x106653, dark: 0x17674F)
    static let accentStrong = Color.dynamic(light: 0x0C5D49, dark: 0x58C4A1)
    static let mintSoft = Color.dynamic(light: 0xE3F2EB, dark: 0x1F3A31)
    static let mintSoftStrong = Color.dynamic(light: 0xD3EDE1, dark: 0x26483C)
    static let selection = Color.dynamic(light: 0xDCEFE6, dark: 0x24453A)
    static let mintButton = Color.dynamic(light: 0xB9EBD6, dark: 0x2F6B58)
    static let mintButtonText = Color.dynamic(light: 0x0B3B31, dark: 0xEAF8F2)

    static let hero = Color(hex: 0x10453A)
    static let heroDeep = Color(hex: 0x0C392F)
    static let heroMint = Color(hex: 0x9FE3C9)
    static let heroText = Color(hex: 0xFFFFFF)
    static let heroSubtext = Color(hex: 0xC6E7D9)
    static let heroWave = Color(hex: 0x8FDCC0)

    static let amberText = Color.dynamic(light: 0xB4611A, dark: 0xE7A45E)
    static let amberBg = Color.dynamic(light: 0xFCF2E2, dark: 0x3A2D1D)
    static let amberBorder = Color.dynamic(light: 0xF2DFC2, dark: 0x4E3C26)
    static let greenSoft = Color.dynamic(light: 0xE4F3EB, dark: 0x1F3A31)
    static let greenText = Color.dynamic(light: 0x0E7A5F, dark: 0x5AC7A3)
    static let danger = Color.dynamic(light: 0xB3402F, dark: 0xE8796A)
    static let dangerBg = Color.dynamic(light: 0xFBEDEA, dark: 0x3B2421)
    static let neutralBadgeBg = Color.dynamic(light: 0xEEF2F0, dark: 0x2A3532)

    static let titleFont = Font.system(size: 27, weight: .bold)
    static let sectionFont = Font.system(size: 19, weight: .semibold)
    static let bodyFont = Font.system(size: 15)
    static let smallFont = Font.system(size: 13)
    static let captionFont = Font.system(size: 12)
}

// MARK: - Button styles

struct PrimaryButtonStyle: ButtonStyle {
    var fullWidth: Bool = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 11)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(Theme.primaryFill.opacity(configuration.isPressed ? 0.82 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct DangerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 22)
            .padding(.vertical, 11)
            .background(Theme.danger.opacity(configuration.isPressed ? 0.82 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct MintButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Theme.mintButtonText)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .background(Theme.mintButton.opacity(configuration.isPressed ? 0.85 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    var fullWidth: Bool = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Theme.textPrimary)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .background(Theme.card.opacity(configuration.isPressed ? 0.7 : 1))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct LinkButtonStyle: ButtonStyle {
    var color: Color = Theme.accent
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(color.opacity(configuration.isPressed ? 0.65 : 1))
            .contentShape(Rectangle())
    }
}

extension View {
    func cardStyle(padding: CGFloat = 20, radius: CGFloat = 18, fill: Color = Theme.card) -> some View {
        self.padding(padding)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(Theme.border, lineWidth: 1))
    }

    func softCard(padding: CGFloat = 18, radius: CGFloat = 16, fill: Color = Theme.cardMuted) -> some View {
        self.padding(padding)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

// MARK: - Reusable views

struct IconTile: View {
    let symbol: String
    var size: CGFloat = 44
    var tint: Color = Theme.accent
    var fill: Color = Theme.mintSoft

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous).fill(fill)
            Image(systemName: symbol)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(tint)
        }
        .frame(width: size, height: size)
    }
}

struct StatusBadge: View {
    let text: String
    var foreground: Color = Theme.accent
    var background: Color = Theme.mintSoft

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(background)
            .clipShape(Capsule())
    }
}

struct PageHeader: View {
    let title: String
    var subtitle: String? = nil
    var trailing: AnyView? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(Theme.titleFont)
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 12)
            if let trailing { trailing }
        }
    }
}

/// 确定性波形条：相同种子生成稳定形状，进度随播放推进。
struct WaveformView: View {
    var seed: String
    var progress: Double
    var barColor: Color = Theme.accent
    var playedColor: Color = Theme.accentStrong
    var barCount: Int = 72
    var spacing: CGFloat = 3
    var minHeight: CGFloat = 8
    var maxHeight: CGFloat = 52

    private var heights: [CGFloat] {
        var h = UInt64(1469598103934665603)
        for byte in seed.utf8 { h = (h ^ UInt64(byte)) &* 1099511628211 }
        var result: [CGFloat] = []
        for i in 0..<barCount {
            h = h &* 6364136223846793005 &+ 1442695040888963407
            let unit = CGFloat((h >> 33) % 1000) / 1000.0
            let envelope = 0.55 + 0.45 * sin(Double(i) / Double(max(barCount - 1, 1)) * .pi)
            let mixed = 0.25 + 0.75 * (0.55 * unit + 0.45 * CGFloat(envelope))
            result.append(minHeight + (maxHeight - minHeight) * mixed)
        }
        return result
    }

    var body: some View {
        GeometryReader { geo in
            let hs = heights
            let totalSpacing = spacing * CGFloat(max(barCount - 1, 0))
            let barWidth = max(1.5, (geo.size.width - totalSpacing) / CGFloat(max(barCount, 1)))
            HStack(alignment: .center, spacing: spacing) {
                ForEach(0..<barCount, id: \.self) { index in
                    let fraction = Double(index) / Double(max(barCount - 1, 1))
                    Capsule()
                        .fill(progress > 0 && fraction <= progress ? playedColor : barColor)
                        .frame(width: barWidth, height: min(hs[index], geo.size.height))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(height: maxHeight)
    }
}

struct HeroDecorativeWave: View {
    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.08), lineWidth: 1.2).frame(width: 190, height: 190)
            Circle().stroke(Color.white.opacity(0.07), lineWidth: 1.2).frame(width: 232, height: 232)
            HStack(spacing: 5) {
                ForEach(0..<26, id: \.self) { index in
                    Capsule()
                        .fill(Theme.heroMint.opacity(index % 5 == 0 ? 0.55 : 0.92))
                        .frame(width: 4.5, height: heroHeight(index))
                }
            }
        }
        .frame(width: 250, height: 250)
        .allowsHitTesting(false)
    }

    private func heroHeight(_ index: Int) -> CGFloat {
        let pattern: [CGFloat] = [10, 26, 44, 30, 62, 84, 48, 34, 74, 96, 58, 38, 66, 88, 52, 28, 40, 70, 92, 60, 36, 22, 46, 64, 34, 14]
        return pattern[index % pattern.count]
    }
}

/// 无边框窗口下让顶部区域可以拖动窗口。
struct WindowDragView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { DraggingView() }
    func updateNSView(_ nsView: NSView, context: Context) {}

    final class DraggingView: NSView {
        override var mouseDownCanMoveWindow: Bool { true }
        override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
    }
}

struct KeyCaptureView: NSViewRepresentable {
    var onSpace: () -> Void = {}
    var onEscape: () -> Void = {}
    var onReturn: () -> Void = {}

    func makeNSView(context: Context) -> NSView { CaptureView(onSpace: onSpace, onEscape: onEscape, onReturn: onReturn) }
    func updateNSView(_ nsView: NSView, context: Context) {
        (nsView as? CaptureView)?.update(onSpace: onSpace, onEscape: onEscape, onReturn: onReturn)
    }

    final class CaptureView: NSView {
        var onSpace: () -> Void
        var onEscape: () -> Void
        var onReturn: () -> Void
        init(onSpace: @escaping () -> Void, onEscape: @escaping () -> Void, onReturn: @escaping () -> Void) {
            self.onSpace = onSpace; self.onEscape = onEscape; self.onReturn = onReturn
            super.init(frame: .zero)
        }
        required init?(coder: NSCoder) { fatalError() }
        func update(onSpace: @escaping () -> Void, onEscape: @escaping () -> Void, onReturn: @escaping () -> Void) {
            self.onSpace = onSpace; self.onEscape = onEscape; self.onReturn = onReturn
        }
        override var acceptsFirstResponder: Bool { true }
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            DispatchQueue.main.async { [weak self] in
                guard let self, let window = self.window else { return }
                if window.firstResponder is NSTextView { return }
                window.makeFirstResponder(self)
            }
        }
        override func keyDown(with event: NSEvent) {
            switch event.keyCode {
            case 49: onSpace()
            case 53: onEscape()
            case 36, 76: onReturn()
            default: super.keyDown(with: event)
            }
        }
    }
}

struct V2Columns: Layout {
    var ratio: CGFloat = 2.15
    var minimumWidth: CGFloat = 720
    var spacing: CGFloat = 21

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? 900
        let widths = columnWidths(width)
        let heights = subviews.enumerated().map { index, view in
            view.sizeThatFits(ProposedViewSize(width: widths[min(index, 1)], height: nil)).height
        }
        return CGSize(width: width, height: width >= minimumWidth ? (heights.max() ?? 0) : heights.reduce(0, +) + spacing * CGFloat(max(0, heights.count - 1)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let widths = columnWidths(bounds.width)
        var y = bounds.minY
        for (index, view) in subviews.enumerated() {
            let width = widths[min(index, 1)]
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            let x = bounds.minX + (bounds.width >= minimumWidth && index > 0 ? widths[0] + spacing : 0)
            view.place(at: CGPoint(x: x, y: bounds.width >= minimumWidth ? bounds.minY : y), anchor: .topLeading, proposal: ProposedViewSize(width: width, height: size.height))
            y += size.height + spacing
        }
    }

    private func columnWidths(_ width: CGFloat) -> [CGFloat] {
        guard width >= minimumWidth else { return [width, width] }
        let right = max(255, (width - spacing) / (ratio + 1))
        return [width - spacing - right, right]
    }
}

struct V2Wrap: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        positions(width: proposal.width ?? 800, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let layout = positions(width: bounds.width, subviews: subviews)
        for (index, view) in subviews.enumerated() {
            let item = layout.items[index]
            view.place(at: CGPoint(x: bounds.minX + item.origin.x, y: bounds.minY + item.origin.y), anchor: .topLeading, proposal: ProposedViewSize(item.size))
        }
    }

    private func positions(width: CGFloat, subviews: Subviews) -> (size: CGSize, items: [CGRect]) {
        let width = width.isFinite ? max(1, width) : 800
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var items: [CGRect] = []
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x > 0 && x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            items.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: width, height: y + rowHeight), items)
    }
}

struct V2FilterStyle: ButtonStyle {
    let selected: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size: 13, weight: selected ? .semibold : .medium))
            .foregroundStyle(selected ? Theme.accent : Theme.textSecondary)
            .padding(.horizontal, 13).padding(.vertical, 9)
            .background(selected ? Theme.mintSoft : configuration.isPressed ? Theme.cardMuted : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .contentShape(RoundedRectangle(cornerRadius: 9))
    }
}

struct V2Bubble: View {
    let text: String
    var mine: Bool = false

    var body: some View {
        HStack {
            if mine { Spacer(minLength: 48) }
            Text(text)
                .font(.system(size: 15))
                .foregroundStyle(Theme.textPrimary)
                .textSelection(.enabled)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(mine ? Theme.mintSoft : Theme.cardMuted)
                .clipShape(RoundedRectangle(cornerRadius: 15))
            if !mine { Spacer(minLength: 48) }
        }
    }
}

struct TagChip: View {
    let text: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(isSelected ? Theme.accentStrong : Theme.textPrimary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(isSelected ? Theme.mintSoft : Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(isSelected ? Theme.accent.opacity(0.65) : Theme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
