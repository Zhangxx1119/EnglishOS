import AppKit

func render(pixels: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: pixels, height: pixels)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(pixels)
    let inset = s * 0.045
    let bg = NSBezierPath(roundedRect: NSRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2), xRadius: s * 0.225, yRadius: s * 0.225)
    NSColor(srgbRed: 0.063, green: 0.271, blue: 0.227, alpha: 1).setFill()
    bg.fill()
    // subtle highlight ring
    NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 0.06).setStroke()
    let ring = NSBezierPath(ovalIn: NSRect(x: s * 0.12, y: s * 0.12, width: s * 0.76, height: s * 0.76))
    ring.lineWidth = max(1, s * 0.008)
    ring.stroke()
    let pattern: [CGFloat] = [0.18, 0.34, 0.52, 0.72, 0.94, 0.62, 0.42, 0.78, 1.0, 0.70, 0.46, 0.32, 0.24, 0.40, 0.60, 0.44, 0.26]
    let barCount = pattern.count
    let totalW = s * 0.66
    let startX = (s - totalW) / 2
    let step = totalW / CGFloat(barCount)
    let barW = step * 0.52
    let centerY = s / 2
    NSColor(srgbRed: 0.624, green: 0.89, blue: 0.788, alpha: 1).setFill()
    for (i, h) in pattern.enumerated() {
        let barH = s * 0.56 * h
        let x = startX + CGFloat(i) * step + (step - barW) / 2
        let r = NSRect(x: x, y: centerY - barH / 2, width: barW, height: barH)
        NSBezierPath(roundedRect: r, xRadius: barW / 2, yRadius: barW / 2).fill()
    }
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let iconset = URL(fileURLWithPath: "/tmp/EnglishOS.iconset")
try? FileManager.default.removeItem(at: iconset)
try! FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
let specs: [(String, Int)] = [
    ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024),
]
for (name, px) in specs {
    try! render(pixels: px).write(to: iconset.appendingPathComponent(name))
}
print("iconset ready")
