import AppKit
import SwiftUI

/// A labelled colour chip.
struct ColorChip: View {
    let color: Color
    var label = ""
    var detail = ""
    var height: CGFloat = 36

    var body: some View {
        VStack(spacing: 3) {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(color)
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(.separator))
                .frame(height: height)
            if !label.isEmpty {
                Text(label).font(.system(size: 9, weight: .medium)).foregroundStyle(.secondary).lineLimit(1)
            }
            if !detail.isEmpty {
                Text(detail).font(.system(size: 9).monospaced()).foregroundStyle(.tertiary).lineLimit(1)
            }
        }
    }
}

extension Color {
    /// sRGB hex as this colour resolves now, like #3478F6.
    var hex: String {
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return "—" }
        return String(format: "#%02X%02X%02X", Int((c.redComponent * 255).rounded()),
                      Int((c.greenComponent * 255).rounded()), Int((c.blueComponent * 255).rounded()))
    }

    var hsb: (h: Double, s: Double, b: Double) {
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return (0, 0, 0) }
        return (c.hueComponent, c.saturationComponent, c.brightnessComponent)
    }

    /// The same colour with its hue turned by a fraction of the wheel.
    func rotated(by turn: Double) -> Color {
        let (h, s, b) = hsb
        return Color(hue: (h + turn + 1).truncatingRemainder(dividingBy: 1), saturation: s, brightness: b)
    }

    var hsbLiteral: String {
        let (h, s, b) = hsb
        return String(format: "Color(hue: %.3f, saturation: %.2f, brightness: %.2f)", h, s, b)
    }
}

/// A mesh gradient whose middle point drifts, unless Reduce Motion is on.
struct AnimatedMesh: View {
    let colors: [Color]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            MeshGradient(width: 3, height: 3, points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [Float(0.5 + 0.25 * sin(t * 0.9)), Float(0.5 + 0.25 * cos(t * 0.7))], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1],
            ], colors: colors)
        }
    }
}

extension ColorSwatches {
    // MARK: Shape styles

    static var shapeStyles: [Swatch] {
        [
            Swatch("style.fills", "Fill Levels", caption: "For shapes behind content: wells, tracks, chips.",
                   height: 110, background: false,
                   code: { _ in SwatchCode(
                       swiftUI: ".fill(.fill)\n.fill(.fill.secondary)\n.fill(.fill.tertiary)\n.fill(.fill.quaternary)",
                       appKit: "NSColor.systemFill\nNSColor.secondarySystemFill\nNSColor.tertiarySystemFill\nNSColor.quaternarySystemFill",
                       uiKit: "UIColor.systemFill\nUIColor.secondarySystemFill\nUIColor.tertiarySystemFill\nUIColor.quaternarySystemFill") }) {
                HStack(spacing: 6) {
                    ColorChipStyle(style: AnyShapeStyle(.fill), label: ".fill")
                    ColorChipStyle(style: AnyShapeStyle(.fill.secondary), label: ".secondary")
                    ColorChipStyle(style: AnyShapeStyle(.fill.tertiary), label: ".tertiary")
                    ColorChipStyle(style: AnyShapeStyle(.fill.quaternary), label: ".quaternary")
                }
            },
            Swatch("style.backgrounds", "Background Levels", caption: "Layered surfaces, each a step from the one behind.",
                   height: 110, background: false,
                   code: { _ in SwatchCode(
                       swiftUI: ".background(.background)\n.background(.background.secondary)\n.background(.background.tertiary)",
                       appKit: "NSColor.windowBackgroundColor\nNSColor.controlBackgroundColor\nNSColor.underPageBackgroundColor",
                       uiKit: "UIColor.systemBackground\nUIColor.secondarySystemBackground\nUIColor.tertiarySystemBackground") }) {
                HStack(spacing: 6) {
                    ColorChipStyle(style: AnyShapeStyle(.background), label: ".background")
                    ColorChipStyle(style: AnyShapeStyle(.background.secondary), label: ".secondary")
                    ColorChipStyle(style: AnyShapeStyle(.background.tertiary), label: ".tertiary")
                }
            },
            Swatch("style.accents", "Accent Styles", caption: "Styles with a job: tint, selection, links, separators.",
                   height: 110, background: false,
                   code: { _ in SwatchCode(
                       swiftUI: ".foregroundStyle(.tint)\n.background(.selection)\n.foregroundStyle(.link)\n.background(.separator)\n.foregroundStyle(.placeholder)\n.background(.windowBackground)",
                       appKit: "NSColor.controlAccentColor\nNSColor.selectedContentBackgroundColor\nNSColor.linkColor\nNSColor.separatorColor\nNSColor.placeholderTextColor\nNSColor.windowBackgroundColor",
                       uiKit: "UIColor.tintColor\nUIColor.systemBlue\nUIColor.link\nUIColor.separator\nUIColor.placeholderText\nUIColor.systemBackground") }) {
                HStack(spacing: 6) {
                    ColorChipStyle(style: AnyShapeStyle(.tint), label: ".tint")
                    ColorChipStyle(style: AnyShapeStyle(.selection), label: ".selection")
                    ColorChipStyle(style: AnyShapeStyle(.link), label: ".link")
                    ColorChipStyle(style: AnyShapeStyle(.separator), label: ".separator")
                    ColorChipStyle(style: AnyShapeStyle(.placeholder), label: ".placeholder")
                    ColorChipStyle(style: AnyShapeStyle(.windowBackground), label: ".window")
                }
            },
        ]
    }

    // MARK: Gradients

    private static func layerCode(_ type: String, _ m: LabModel, appKitPoints: String, uiKitPoints: String,
                                  colors: (LabModel) -> (String, String) = { m in (m.tint.nsLiteral, m.secondColor.nsLiteral) })
        -> (String, String) {
        let ns = colors(m)
        let appKit = """
        let gradient = CAGradientLayer()
        gradient.type = .\(type)
        gradient.colors = [\(ns.0).cgColor, \(ns.1).cgColor]
        \(appKitPoints)
        gradient.frame = view.bounds
        view.wantsLayer = true
        view.layer?.addSublayer(gradient)
        """
        let uiKit = """
        let gradient = CAGradientLayer()
        gradient.type = .\(type)
        gradient.colors = [\(m.tint.uiLiteral).cgColor, \(m.secondColor.uiLiteral).cgColor]
        \(uiKitPoints)
        gradient.frame = view.bounds
        view.layer.addSublayer(gradient)
        """
        return (appKit, uiKit)
    }

    static var gradients: [Swatch] {
        [
            Swatch("gradient.linear", "Linear", caption: "Along a line between two points.", height: 120, background: false,
                   code: { m in
                       let (a, u) = layerCode("axial", m,
                                              appKitPoints: "gradient.startPoint = CGPoint(x: 0, y: 1)  // AppKit layers start bottom-left\ngradient.endPoint = CGPoint(x: 1, y: 0)",
                                              uiKitPoints: "gradient.startPoint = CGPoint(x: 0, y: 0)\ngradient.endPoint = CGPoint(x: 1, y: 1)")
                       return SwatchCode(swiftUI: "LinearGradient(colors: [\(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral)],\n               startPoint: .topLeading, endPoint: .bottomTrailing)",
                                         appKit: a, uiKit: u)
                   }) {
                WithModel { m in
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [m.tint, m.secondColor], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
            },
            Swatch("gradient.radial", "Radial", caption: "Out from a centre in circles.", height: 120, background: false,
                   code: { m in
                       let (a, u) = layerCode("radial", m, appKitPoints: "gradient.startPoint = CGPoint(x: 0.5, y: 0.5)\ngradient.endPoint = CGPoint(x: 1, y: 1)",
                                              uiKitPoints: "gradient.startPoint = CGPoint(x: 0.5, y: 0.5)\ngradient.endPoint = CGPoint(x: 1, y: 1)")
                       return SwatchCode(swiftUI: "RadialGradient(colors: [\(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral)],\n               center: .center, startRadius: 0, endRadius: 90)",
                                         appKit: a, uiKit: u)
                   }) {
                WithModel { m in
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(RadialGradient(colors: [m.tint, m.secondColor], center: .center, startRadius: 0, endRadius: 90))
                }
            },
            Swatch("gradient.angular", "Angular", caption: "Around a centre, like a colour wheel. Also called conic.", height: 120,
                   background: false,
                   code: { m in
                       let (a, u) = layerCode("conic", m, appKitPoints: "gradient.startPoint = CGPoint(x: 0.5, y: 0.5)\ngradient.endPoint = CGPoint(x: 0.5, y: 1)",
                                              uiKitPoints: "gradient.startPoint = CGPoint(x: 0.5, y: 0.5)\ngradient.endPoint = CGPoint(x: 0.5, y: 0)")
                       return SwatchCode(swiftUI: "AngularGradient(colors: [\(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral), \(m.tint.swiftLiteral)],\n                center: .center)",
                                         appKit: a, uiKit: u)
                   }) {
                WithModel { m in
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AngularGradient(colors: [m.tint, m.secondColor, m.tint], center: .center))
                }
            },
            Swatch("gradient.elliptical", "Elliptical", caption: "Radial, stretched to fill the shape.", height: 120, background: false,
                   code: { m in .swiftUI("EllipticalGradient(colors: [\(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral)],\n                   center: .center, startRadiusFraction: 0, endRadiusFraction: 0.6)") }) {
                WithModel { m in
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(EllipticalGradient(colors: [m.tint, m.secondColor], center: .center,
                                                 startRadiusFraction: 0, endRadiusFraction: 0.6))
                }
            },
            Swatch("gradient.automatic", "Automatic", caption: "A subtle system gradient from one colour, as on app icons and widgets.",
                   height: 120, background: false,
                   code: { m in .swiftUI(".fill(\(m.tint.swiftLiteral).gradient)\n// or .foregroundStyle(.tint.gradient)") }) {
                WithModel { m in
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 14, style: .continuous).fill(m.tint.gradient)
                        RoundedRectangle(cornerRadius: 14, style: .continuous).fill(m.secondColor.gradient)
                    }
                }
            },
            Swatch("gradient.stops", "Hard Stops", caption: "Two stops at the same location make a crisp edge.",
                   height: 120, background: false,
                   code: { m in .swiftUI("""
                   let a = \(m.tint.swiftLiteral), b = \(m.secondColor.swiftLiteral)
                   let mid = a.mix(with: b, by: 0.5)
                   LinearGradient(stops: [
                       .init(color: a, location: 0), .init(color: a, location: 0.33),
                       .init(color: mid, location: 0.33), .init(color: mid, location: 0.66),
                       .init(color: b, location: 0.66), .init(color: b, location: 1),
                   ], startPoint: .leading, endPoint: .trailing)
                   """) }) {
                WithModel { m in
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(stops: [
                            .init(color: m.tint, location: 0), .init(color: m.tint, location: 0.33),
                            .init(color: m.tint.mix(with: m.secondColor, by: 0.5), location: 0.33),
                            .init(color: m.tint.mix(with: m.secondColor, by: 0.5), location: 0.66),
                            .init(color: m.secondColor, location: 0.66), .init(color: m.secondColor, location: 1),
                        ], startPoint: .leading, endPoint: .trailing))
                }
            },
            Swatch("gradient.text", "Gradient Text", caption: "Any shape style works as a text colour.", height: 120,
                   background: false,
                   code: { m in .swiftUI("Text(\"Aesthetic\")\n    .font(.system(size: 40, weight: .black, design: .rounded))\n    .foregroundStyle(LinearGradient(colors: [\(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral)],\n                                    startPoint: .leading, endPoint: .trailing))") }) {
                WithModel { m in
                    Text("Aesthetic")
                        .font(.system(size: 40, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [m.tint, m.secondColor], startPoint: .leading, endPoint: .trailing))
                }
            },
            Swatch("gradient.border", "Gradient Border", caption: "An angular gradient as a stroke.", height: 120,
                   background: false,
                   code: { m in .swiftUI("RoundedRectangle(cornerRadius: 18, style: .continuous)\n    .strokeBorder(AngularGradient(colors: [\(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral), \(m.tint.swiftLiteral)],\n                                  center: .center), lineWidth: 4)") }) {
                WithModel { m in
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(AngularGradient(colors: [m.tint, m.secondColor, m.tint], center: .center), lineWidth: 4)
                        .overlay(Text("Featured").font(.headline))
                        .frame(width: 160, height: 80)
                }
            },
            Swatch("gradient.fade", "Fade Mask", caption: "A gradient mask fades content out, for long text or edges.",
                   height: 120, background: false,
                   code: { _ in .swiftUI("content\n    .mask(LinearGradient(colors: [.black, .black, .clear], startPoint: .top, endPoint: .bottom))") }) {
                Text("Liquid Glass reflects and refracts what sits behind it. Materials blur it. Gradients fade it out gently so the eye knows there's more below the fold.")
                    .font(.callout)
                    .mask(LinearGradient(colors: [.black, .black, .clear], startPoint: .top, endPoint: .bottom))
            },
            Swatch("gradient.scrim", "Scrim", caption: "A dark fade behind text on images keeps it readable.", height: 120,
                   code: { _ in .swiftUI("image\n    .overlay(alignment: .bottom) {\n        LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)\n            .frame(height: 80)\n    }\n    .overlay(alignment: .bottomLeading) {\n        Text(\"Caption\").foregroundStyle(.white).padding()\n    }") }) {
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)
                    Text("Sunset over the ridge").font(.headline).foregroundStyle(.white).padding(10)
                }
                .padding(-12)
            },
        ]
    }

    // MARK: Mesh gradients

    static var meshes: [Swatch] {
        [
            Swatch("mesh.2x2", "2 × 2 Soft", caption: "Four corners. Calm backgrounds.", height: 130, background: false,
                   code: { m in .swiftUI("MeshGradient(width: 2, height: 2, points: [\n    [0, 0], [1, 0], [0, 1], [1, 1],\n], colors: [\n    \(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral),\n    .white, \(m.tint.swiftLiteral).opacity(0.6),\n])") }) {
                WithModel { m in
                    MeshGradient(width: 2, height: 2, points: [[0, 0], [1, 0], [0, 1], [1, 1]],
                                 colors: [m.tint, m.secondColor, .white, m.tint.opacity(0.6)])
                        .clipShape(.rect(cornerRadius: 14, style: .continuous))
                }
            },
            Swatch("mesh.3x3", "3 × 3 Vivid", caption: "Nine points with the middle one moved off-centre.", height: 130,
                   background: false,
                   code: { _ in .swiftUI("MeshGradient(width: 3, height: 3, points: [\n    [0, 0], [0.5, 0], [1, 0],\n    [0, 0.5], [0.6, 0.4], [1, 0.5],\n    [0, 1], [0.5, 1], [1, 1],\n], colors: [\n    .indigo, .purple, .pink,\n    .blue, .orange, .red,\n    .teal, .mint, .yellow,\n])") }) {
                MeshBackground().clipShape(.rect(cornerRadius: 14, style: .continuous))
            },
            Swatch("mesh.yours", "From Your Colours", caption: "Tint, second colour and the mixes between them.", height: 130,
                   background: false,
                   code: { m in .swiftUI("let a = \(m.tint.swiftLiteral), b = \(m.secondColor.swiftLiteral)\nMeshGradient(width: 3, height: 3, points: [\n    [0, 0], [0.5, 0], [1, 0],\n    [0, 0.5], [0.4, 0.6], [1, 0.5],\n    [0, 1], [0.5, 1], [1, 1],\n], colors: [\n    a, a.mix(with: b, by: 0.3), b,\n    a.mix(with: .white, by: 0.4), .white, b.mix(with: .white, by: 0.4),\n    b, a.mix(with: b, by: 0.7), a,\n])") }) {
                WithModel { m in
                    let a = m.tint, b = m.secondColor
                    MeshGradient(width: 3, height: 3, points: [
                        [0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.4, 0.6], [1, 0.5], [0, 1], [0.5, 1], [1, 1],
                    ], colors: [
                        a, a.mix(with: b, by: 0.3), b,
                        a.mix(with: .white, by: 0.4), .white, b.mix(with: .white, by: 0.4),
                        b, a.mix(with: b, by: 0.7), a,
                    ])
                    .clipShape(.rect(cornerRadius: 14, style: .continuous))
                }
            },
            Swatch("mesh.animated", "Animated", caption: "Move points over time with a TimelineView.", height: 130,
                   background: false,
                   code: { _ in .swiftUI("TimelineView(.animation) { context in\n    let t = context.date.timeIntervalSinceReferenceDate\n    MeshGradient(width: 3, height: 3, points: [\n        [0, 0], [0.5, 0], [1, 0],\n        [0, 0.5], [Float(0.5 + 0.25 * sin(t)), Float(0.5 + 0.25 * cos(t))], [1, 0.5],\n        [0, 1], [0.5, 1], [1, 1],\n    ], colors: colors)\n}") }) {
                WithModel { m in
                    AnimatedMesh(colors: [.indigo, m.tint, .pink, m.secondColor, .white, .orange, .teal, .mint, m.tint])
                        .clipShape(.rect(cornerRadius: 14, style: .continuous))
                }
            },
            Swatch("mesh.smooth", "Smooth vs Linear", caption: "smoothsColors: false blends in straight lines (right).",
                   height: 130, background: false,
                   code: { _ in .swiftUI("MeshGradient(width: 3, height: 3, points: points, colors: colors,\n             smoothsColors: false)") }) {
                WithModel { m in
                    let points: [SIMD2<Float>] = [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.5, 0.5], [1, 0.5], [0, 1], [0.5, 1], [1, 1]]
                    let colors: [Color] = [m.tint, .white, m.secondColor, .white, m.tint, .white, m.secondColor, .white, m.tint]
                    HStack(spacing: 8) {
                        MeshGradient(width: 3, height: 3, points: points, colors: colors, smoothsColors: true)
                        MeshGradient(width: 3, height: 3, points: points, colors: colors, smoothsColors: false)
                    }
                    .clipShape(.rect(cornerRadius: 14, style: .continuous))
                }
            },
        ]
    }

    // MARK: Mixing and palettes

    static var palettes: [Swatch] {
        [
            Swatch("palette.mix", "Mix", caption: "Tint mixed toward the second colour in steps.", height: 90,
                   background: false, badge: "macOS 15+",
                   code: { m in .swiftUI("\(m.tint.swiftLiteral).mix(with: \(m.secondColor.swiftLiteral), by: 0.5)") }) {
                WithModel { m in
                    HStack(spacing: 4) {
                        ForEach([0.0, 0.17, 0.33, 0.5, 0.67, 0.83, 1.0], id: \.self) { f in
                            let c = m.tint.mix(with: m.secondColor, by: f)
                            ColorChip(color: c, label: "\(Int(f * 100))%", detail: c.hex)
                        }
                    }
                }
            },
            Swatch("palette.tints", "Tints & Shades", caption: "Mixed with white for tints, black for shades.", height: 90,
                   background: false, badge: "macOS 15+",
                   code: { m in .swiftUI("let tint = \(m.tint.swiftLiteral)\ntint.mix(with: .white, by: 0.6)   // lighter\ntint.mix(with: .black, by: 0.4)   // darker") }) {
                WithModel { m in
                    HStack(spacing: 4) {
                        ForEach([0.8, 0.6, 0.4, 0.2], id: \.self) { f in
                            ColorChip(color: m.tint.mix(with: .white, by: f), label: "\(Int(f * 100))")
                        }
                        ColorChip(color: m.tint, label: "Tint")
                        ForEach([0.2, 0.4, 0.6, 0.8], id: \.self) { f in
                            ColorChip(color: m.tint.mix(with: .black, by: f), label: "\(Int(f * 100))")
                        }
                    }
                }
            },
            Swatch("palette.opacity", "Opacity Steps", caption: "Over the background in the toolbar.", height: 90,
                   code: { m in .swiftUI("\(m.tint.swiftLiteral).opacity(0.4)") }) {
                WithModel { m in
                    HStack(spacing: 4) {
                        ForEach([1.0, 0.8, 0.6, 0.4, 0.2, 0.1], id: \.self) { f in
                            ColorChip(color: m.tint.opacity(f), label: "\(Int(f * 100))%")
                        }
                    }
                    .padding(8)
                    .background(.thinMaterial, in: .rect(cornerRadius: 10))
                }
            },
            Swatch("palette.harmonies", "Harmonies", caption: "Colours that sit together on the colour wheel.",
                   height: 150, background: false,
                   code: { m in
                       return .swiftUI(harmonies.map { name, turns in
                           "// \(name)\n" + turns.map { m.tint.rotated(by: $0).hsbLiteral }.joined(separator: "\n")
                       }.joined(separator: "\n\n"))
                   }) {
                WithModel { m in
                    Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 6) {
                        ForEach(harmonies, id: \.0) { name, turns in
                            GridRow {
                                Text(name).font(.caption).foregroundStyle(.secondary)
                                HStack(spacing: 4) {
                                    ForEach(turns, id: \.self) { ColorChip(color: m.tint.rotated(by: $0), height: 22) }
                                }
                            }
                        }
                    }
                }
            },
            Swatch("palette.adjust", "Adjustments", caption: "Hue, saturation, brightness, contrast and grayscale on any view.",
                   height: 120, background: false,
                   code: { _ in .swiftUI(".hueRotation(.degrees(60))\n.saturation(0.3)\n.brightness(0.2)\n.contrast(1.6)\n.grayscale(1)") }) {
                HStack(spacing: 6) {
                    ForEach(Array(["Hue", "Saturation", "Brightness", "Contrast", "Gray"].enumerated()), id: \.offset) { i, name in
                        VStack(spacing: 3) {
                            adjusted(MeshBackground(), i)
                                .clipShape(.rect(cornerRadius: 8, style: .continuous))
                                .frame(height: 60)
                            Text(name).font(.system(size: 9, weight: .medium)).foregroundStyle(.secondary)
                        }
                    }
                }
            },
        ]
    }

    /// Colour-wheel turns for each harmony.
    static let harmonies: [(String, [Double])] = [
        ("Complementary", [0, 0.5]), ("Analogous", [-1.0 / 12, 0, 1.0 / 12]),
        ("Triadic", [0, 1.0 / 3, 2.0 / 3]), ("Split", [0, 5.0 / 12, 7.0 / 12]),
    ]

    @ViewBuilder
    private static func adjusted<V: View>(_ v: V, _ i: Int) -> some View {
        switch i {
        case 0: v.hueRotation(.degrees(60))
        case 1: v.saturation(0.3)
        case 2: v.brightness(0.2)
        case 3: v.contrast(1.6)
        default: v.grayscale(1)
        }
    }

    // MARK: Colour spaces and values

    static var spaces: [Swatch] {
        [
            Swatch("space.p3", "sRGB vs Display P3", caption: "The same numbers. On a P3 display, the right side is more vivid.",
                   height: 110, background: false,
                   code: { _ in SwatchCode(swiftUI: "Color(.sRGB, red: 1, green: 0, blue: 0)\nColor(.displayP3, red: 1, green: 0, blue: 0)",
                                           appKit: "NSColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)\nNSColor(displayP3Red: 1, green: 0, blue: 0, alpha: 1)",
                                           uiKit: "UIColor(red: 1, green: 0, blue: 0, alpha: 1)\nUIColor(displayP3Red: 1, green: 0, blue: 0, alpha: 1)") }) {
                VStack(spacing: 6) {
                    ForEach([("Red", (1.0, 0.0, 0.0)), ("Green", (0.0, 1.0, 0.0))], id: \.0) { name, rgb in
                        HStack(spacing: 0) {
                            Color(.sRGB, red: rgb.0, green: rgb.1, blue: rgb.2)
                            Color(.displayP3, red: rgb.0, green: rgb.1, blue: rgb.2)
                        }
                        .frame(height: 30)
                        .clipShape(.rect(cornerRadius: 7))
                        .overlay(alignment: .leading) { Text("sRGB").font(.caption2.bold()).padding(6).foregroundStyle(.white) }
                        .overlay(alignment: .trailing) { Text("P3").font(.caption2.bold()).padding(6).foregroundStyle(.white) }
                    }
                }
            },
            Swatch("space.values", "Your Tint's Values", caption: "Pick the tint in the toolbar. Click a value to select it.",
                   height: 110, background: false,
                   code: { m in SwatchCode(swiftUI: "\(m.tint.swiftLiteral)\n\(m.tint.hsbLiteral)", appKit: m.tint.nsLiteral, uiKit: m.tint.uiLiteral) }) {
                WithModel { m in
                    let ns = NSColor(m.tint).usingColorSpace(.sRGB)
                    let p3 = NSColor(m.tint).usingColorSpace(.displayP3)
                    let (h, s, b) = m.tint.hsb
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 10, style: .continuous).fill(m.tint).frame(width: 56)
                        Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 3) {
                            row("Hex", m.tint.hex)
                            row("RGB", ns.map { "\(Int($0.redComponent * 255)), \(Int($0.greenComponent * 255)), \(Int($0.blueComponent * 255))" } ?? "—")
                            row("HSB", "\(Int(h * 360))°, \(Int(s * 100))%, \(Int(b * 100))%")
                            row("P3", p3.map { String(format: "%.3f, %.3f, %.3f", $0.redComponent, $0.greenComponent, $0.blueComponent) } ?? "—")
                        }
                    }
                }
            },
            Swatch("space.grays", "Grays", caption: "Fixed whites and blacks. Prefer semantic colours for UI.", height: 90,
                   background: false,
                   code: { _ in SwatchCode(swiftUI: "Color(white: 0.5)", appKit: "NSColor(white: 0.5, alpha: 1)", uiKit: "UIColor(white: 0.5, alpha: 1)") }) {
                HStack(spacing: 4) {
                    ForEach([1.0, 0.9, 0.75, 0.6, 0.45, 0.3, 0.15, 0.0], id: \.self) { w in
                        ColorChip(color: Color(white: w), label: String(format: "%.2g", w))
                    }
                }
            },
        ]
    }

    private static func row(_ name: String, _ value: String) -> some View {
        GridRow {
            Text(name).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.caption.monospaced()).textSelection(.enabled)
        }
    }
}

/// A chip filled with any shape style (fills, backgrounds, .tint).
struct ColorChipStyle: View {
    let style: AnyShapeStyle
    let label: String

    var body: some View {
        VStack(spacing: 3) {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(style)
                .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(.separator))
                .frame(height: 44)
            Text(label).font(.system(size: 9, weight: .medium).monospaced()).foregroundStyle(.secondary).lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}
