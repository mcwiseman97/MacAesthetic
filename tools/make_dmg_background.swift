// Draws the background of the installer disk image: a light pastel gradient with soft glows,
// an arrow from the app to Applications, and one line of instructions.
// It stays light on purpose: Finder draws icon labels in black over a background picture,
// even in dark mode.
// Usage: swift tools/make_dmg_background.swift <out-folder>
// Writes background.png (1x) and background@2x.png; build.sh joins them into one TIFF
// so Finder picks the sharp one on Retina screens.
//
// The layout must match the icon positions in build.sh: a 660 x 400 window,
// the app centred at (180, 180) and Applications at (480, 180), 128 pt icons.
import AppKit

let size = CGSize(width: 660, height: 400)
let appCentre = CGPoint(x: 180, y: 180)      // top-left origin, as Finder measures
let appsCentre = CGPoint(x: 480, y: 180)

func render(scale: CGFloat) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * scale),
                               pixelsHigh: Int(size.height * scale), bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = size
    NSGraphicsContext.saveGraphicsState()
    let ns = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = ns
    let cg = ns.cgContext
    // Flip to a top-left origin so the numbers match Finder's icon positions.
    cg.translateBy(x: 0, y: size.height)
    cg.scaleBy(x: 1, y: -1)
    let space = CGColorSpace(name: CGColorSpace.displayP3)!

    // Base: lavender to blush to peach, like early light.
    let base = CGGradient(colorsSpace: space, colors: [
        CGColor(red: 0.91, green: 0.92, blue: 1.00, alpha: 1),
        CGColor(red: 0.97, green: 0.92, blue: 0.98, alpha: 1),
        CGColor(red: 1.00, green: 0.93, blue: 0.89, alpha: 1),
    ] as CFArray, locations: [0, 0.55, 1])!
    cg.drawLinearGradient(base, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])

    // Soft glows, like light behind glass: warm under Applications, cool under the app.
    func glow(_ c: CGPoint, _ r: CGFloat, _ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ a: CGFloat) {
        let g = CGGradient(colorsSpace: space, colors: [
            CGColor(red: red, green: green, blue: blue, alpha: a),
            CGColor(red: red, green: green, blue: blue, alpha: 0),
        ] as CFArray, locations: [0, 1])!
        cg.drawRadialGradient(g, startCenter: c, startRadius: 0, endCenter: c, endRadius: r, options: [])
    }
    glow(CGPoint(x: 140, y: 140), 280, 0.45, 0.62, 1.00, 0.30)
    glow(CGPoint(x: 530, y: 200), 260, 1.00, 0.55, 0.65, 0.24)
    glow(CGPoint(x: 620, y: 20), 220, 1.00, 0.78, 0.45, 0.30)
    glow(CGPoint(x: 330, y: 430), 260, 0.70, 0.55, 1.00, 0.22)

    // A faint dot grid, the app's 4 pt grid made visible at 20 pt.
    cg.setFillColor(CGColor(red: 0.25, green: 0.2, blue: 0.45, alpha: 0.07))
    for x in stride(from: CGFloat(10), to: size.width, by: 20) {
        for y in stride(from: CGFloat(10), to: size.height, by: 20) {
            cg.fillEllipse(in: CGRect(x: x - 0.75, y: y - 0.75, width: 1.5, height: 1.5))
        }
    }

    // Halos behind both icons so they sit on a lit surface.
    for c in [appCentre, appsCentre] {
        glow(c, 110, 1, 1, 1, 0.55)
    }

    // The arrow: a gentle arc from the app to Applications, dashed, ending in a rounded head.
    let start = CGPoint(x: appCentre.x + 84, y: appCentre.y)
    let end = CGPoint(x: appsCentre.x - 88, y: appsCentre.y)
    let control = CGPoint(x: (start.x + end.x) / 2, y: appCentre.y - 24)
    // The dots stop short of the tip so the head reads as one clean chevron.
    let angle = atan2(end.y - control.y, end.x - control.x)
    let arcEnd = CGPoint(x: end.x - 5 * cos(angle), y: end.y - 5 * sin(angle))
    let arc = CGMutablePath()
    arc.move(to: start)
    arc.addQuadCurve(to: arcEnd, control: control)
    cg.saveGState()
    cg.setLineCap(.round)
    cg.setLineWidth(3)
    cg.setLineDash(phase: 0, lengths: [0.1, 9])
    cg.setStrokeColor(CGColor(red: 0.22, green: 0.18, blue: 0.42, alpha: 0.55))
    cg.addPath(arc)
    cg.strokePath()
    cg.restoreGState()
    // Head, pointing along the curve's last tangent.
    let head = CGMutablePath()
    let len: CGFloat = 12, spread: CGFloat = .pi / 4
    head.move(to: CGPoint(x: end.x - len * cos(angle - spread), y: end.y - len * sin(angle - spread)))
    head.addLine(to: end)
    head.addLine(to: CGPoint(x: end.x - len * cos(angle + spread), y: end.y - len * sin(angle + spread)))
    cg.setLineCap(.round); cg.setLineJoin(.round)
    cg.setLineWidth(3.5)
    cg.setStrokeColor(CGColor(red: 0.22, green: 0.18, blue: 0.42, alpha: 0.7))
    cg.addPath(head)
    cg.strokePath()

    // Words, drawn unflipped by AppKit.
    cg.translateBy(x: 0, y: size.height)
    cg.scaleBy(x: 1, y: -1)
    func text(_ s: String, y: CGFloat, size points: CGFloat, weight: NSFont.Weight, alpha: CGFloat) {
        let style = NSMutableParagraphStyle(); style.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: points, weight: weight),
            .foregroundColor: NSColor(red: 0.13, green: 0.10, blue: 0.24, alpha: alpha),
            .paragraphStyle: style,
            .kern: points > 14 ? -0.2 : 0,
        ]
        let h = points * 1.4
        (s as NSString).draw(in: CGRect(x: 0, y: size.height - y - h / 2, width: size.width, height: h),
                             withAttributes: attrs)
    }
    text("Drag Mac Aesthetic into Applications", y: 318, size: 15, weight: .semibold, alpha: 0.88)
    text("Then open it from your Applications folder or Spotlight.", y: 344, size: 12, weight: .regular, alpha: 0.55)

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let out = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? ".")
try render(scale: 1).write(to: out.appendingPathComponent("background.png"))
try render(scale: 2).write(to: out.appendingPathComponent("background@2x.png"))
print("wrote \(out.path)/background.png and background@2x.png")
