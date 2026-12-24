import AppKit

let size = NSSize(width: 640, height: 360)
let image = NSImage(size: size, flipped: true) { rect in
    func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> NSColor {
        NSColor(srgbRed: r / 255, green: g / 255, blue: b / 255, alpha: 1)
    }
    NSGradient(starting: color(252, 251, 255), ending: color(230, 225, 255))!
        .draw(in: rect, angle: 65)
    func label(_ text: String, y: CGFloat, font: NSFont, ink: NSColor) {
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: ink]
        let width = text.size(withAttributes: attributes).width
        text.draw(at: NSPoint(x: (rect.width - width) / 2, y: y), withAttributes: attributes)
    }
    label("Install ShowNotes Keys", y: 37, font: .systemFont(ofSize: 26, weight: .bold),
          ink: color(40, 25, 87))
    label("Drag ShowNotes Keys to Applications", y: 299,
          font: .systemFont(ofSize: 15, weight: .medium), ink: color(73, 56, 120))

    let arrow = NSBezierPath()
    arrow.move(to: NSPoint(x: 267, y: 173))
    arrow.line(to: NSPoint(x: 373, y: 173))
    arrow.move(to: NSPoint(x: 351, y: 151))
    arrow.line(to: NSPoint(x: 373, y: 173))
    arrow.line(to: NSPoint(x: 351, y: 195))
    arrow.lineWidth = 8
    arrow.lineCapStyle = .round
    arrow.lineJoinStyle = .round
    color(103, 54, 215).setStroke()
    arrow.stroke()
    return true
}

let output = URL(fileURLWithPath: CommandLine.arguments[1])
for scale in [1, 2] {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 640 * scale,
        pixelsHigh: 360 * scale, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
        isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    bitmap.size = size
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    image.draw(in: NSRect(origin: .zero, size: size))
    NSGraphicsContext.restoreGraphicsState()
    try bitmap.tiffRepresentation!.write(to: output.appendingPathComponent("install-\(scale).tiff"))
}
