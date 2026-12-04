// Draws the MaxNits app icon (1024×1024 PNG): a warm sun on a dark rounded square.
// Usage: swift scripts/make-icon.swift out.png
import AppKit

let size: CGFloat = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon.png"
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size), bitsPerSample: 8,
                           samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                           bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

// macOS icon grid: 824pt body inside 1024, corner radius ~185.
let body = CGRect(x: 100, y: 100, width: 824, height: 824)
let path = CGPath(roundedRect: body, cornerWidth: 185, cornerHeight: 185, transform: nil)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: NSColor.black.withAlphaComponent(0.35).cgColor)
ctx.addPath(path); ctx.setFillColor(NSColor.black.cgColor); ctx.fillPath()
ctx.restoreGState()

ctx.saveGState()
ctx.addPath(path); ctx.clip()
let space = CGColorSpaceCreateDeviceRGB()
let bg = CGGradient(colorsSpace: space, colors: [
    NSColor(srgbRed: 0.20, green: 0.11, blue: 0.06, alpha: 1).cgColor,
    NSColor(srgbRed: 0.07, green: 0.05, blue: 0.05, alpha: 1).cgColor] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(bg, start: CGPoint(x: 512, y: 924), end: CGPoint(x: 512, y: 100), options: [])
let center = CGPoint(x: 512, y: 512)
let glow = CGGradient(colorsSpace: space, colors: [
    NSColor(srgbRed: 1.0, green: 0.72, blue: 0.25, alpha: 0.55).cgColor,
    NSColor(srgbRed: 1.0, green: 0.45, blue: 0.10, alpha: 0.0).cgColor] as CFArray, locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: center, startRadius: 0, endCenter: center, endRadius: 420, options: [])

// Rays
ctx.setLineCap(.round)
for i in 0..<12 {
    let a = CGFloat(i) * .pi / 6
    let long = i % 2 == 0
    let r1: CGFloat = 248, r2: CGFloat = long ? 352 : 318
    ctx.setLineWidth(long ? 46 : 34)
    ctx.setStrokeColor(NSColor(srgbRed: 1.0, green: 0.80, blue: 0.36, alpha: 1).cgColor)
    ctx.move(to: CGPoint(x: center.x + cos(a) * r1, y: center.y + sin(a) * r1))
    ctx.addLine(to: CGPoint(x: center.x + cos(a) * r2, y: center.y + sin(a) * r2))
    ctx.strokePath()
}
// Disc
let disc = CGRect(x: center.x - 190, y: center.y - 190, width: 380, height: 380)
ctx.saveGState()
ctx.addEllipse(in: disc); ctx.clip()
let sun = CGGradient(colorsSpace: space, colors: [
    NSColor(srgbRed: 1.0, green: 0.96, blue: 0.78, alpha: 1).cgColor,
    NSColor(srgbRed: 1.0, green: 0.78, blue: 0.30, alpha: 1).cgColor] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(sun, start: CGPoint(x: 512, y: 702), end: CGPoint(x: 512, y: 322), options: [])
ctx.restoreGState()
ctx.restoreGState()

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
