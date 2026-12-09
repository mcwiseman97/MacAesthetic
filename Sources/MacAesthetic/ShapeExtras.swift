import SwiftUI

// MARK: - Custom shapes

nonisolated struct Star: Shape {
    var points = 5
    var innerRatio = 0.45

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        var path = Path()
        for i in 0..<(points * 2) {
            let r = i.isMultiple(of: 2) ? outer : outer * innerRatio
            let a = Double(i) * .pi / Double(points) - .pi / 2
            let p = CGPoint(x: centre.x + r * cos(a), y: centre.y + r * sin(a))
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }
}

nonisolated struct Wave: Shape {
    var phase: Double
    var amplitude = 8.0
    var animatableData: Double {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        for x in stride(from: rect.minX, through: rect.maxX, by: 2) {
            let y = rect.midY + sin(x / rect.width * 2 * .pi * 2 + phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// A superellipse: the squircle of app icons, with a tunable exponent.
nonisolated struct Squircle: Shape {
    var exponent = 4.0

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let a = rect.width / 2, b = rect.height / 2
        for i in 0...180 {
            let t = Double(i) / 180 * 2 * .pi
            let c = cos(t), s = sin(t)
            let x = a * copysign(pow(abs(c), 2 / exponent), c)
            let y = b * copysign(pow(abs(s), 2 / exponent), s)
            let p = CGPoint(x: rect.midX + x, y: rect.midY + y)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }
}

nonisolated struct Blob: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }
        var path = Path()
        path.move(to: p(0.5, 0.02))
        path.addCurve(to: p(0.98, 0.45), control1: p(0.82, 0.0), control2: p(1.02, 0.22))
        path.addCurve(to: p(0.55, 0.98), control1: p(0.94, 0.72), control2: p(0.8, 1.0))
        path.addCurve(to: p(0.04, 0.6), control1: p(0.28, 0.96), control2: p(0.0, 0.85))
        path.addCurve(to: p(0.5, 0.02), control1: p(0.08, 0.3), control2: p(0.22, 0.04))
        return path
    }
}

/// A ticket: a rounded rectangle with a notch cut from each side.
nonisolated struct Ticket: Shape {
    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 12
        var holes = Path()
        holes.addEllipse(in: CGRect(x: rect.minX - r, y: rect.midY - r, width: r * 2, height: r * 2))
        holes.addEllipse(in: CGRect(x: rect.maxX - r, y: rect.midY - r, width: r * 2, height: r * 2))
        return Path(roundedRect: rect, cornerRadius: 14, style: .continuous).subtracting(holes)
    }
}

nonisolated struct SpeechBubble: Shape {
    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - 14)
        var tail = Path()
        tail.move(to: CGPoint(x: body.minX + 28, y: body.maxY - 4))
        tail.addQuadCurve(to: CGPoint(x: body.minX + 14, y: rect.maxY), control: CGPoint(x: body.minX + 30, y: rect.maxY - 4))
        tail.addQuadCurve(to: CGPoint(x: body.minX + 52, y: body.maxY - 4), control: CGPoint(x: body.minX + 36, y: body.maxY + 6))
        tail.closeSubpath()
        return Path(roundedRect: body, cornerRadius: 18, style: .continuous).union(tail)
    }
}

nonisolated struct Pie: Shape {
    var start: Angle = .degrees(-90)
    var end: Angle = .degrees(200)

    func path(in rect: CGRect) -> Path {
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        var path = Path()
        path.move(to: centre)
        path.addArc(center: centre, radius: min(rect.width, rect.height) / 2, startAngle: start, endAngle: end, clockwise: false)
        path.closeSubpath()
        return path
    }
}

struct MarchingAnts: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let phase = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1) * 16
            RoundedRectangle(cornerRadius: 12)
                .stroke(.tint, style: StrokeStyle(lineWidth: 2, dash: [8, 8], dashPhase: -phase))
                .frame(width: 150, height: 80)
        }
    }
}

// MARK: - Swatches

extension ShapeSwatches {
    static var builtIn: [Swatch] {
        let shapes: [(String, String, String, AnyShape)] = [
            ("rectangle", "Rectangle", "Rectangle()", AnyShape(Rectangle())),
            ("circle", "Circle", "Circle()", AnyShape(Circle())),
            ("ellipse", "Ellipse", "Ellipse()", AnyShape(Ellipse())),
            ("rounded", "Rounded Rectangle", "RoundedRectangle(cornerRadius: 16)", AnyShape(RoundedRectangle(cornerRadius: 16))),
        ]
        return shapes.map { key, title, code, shape in
            Swatch("shape.\(key)", title, height: 110, background: false,
                   code: { _ in SwatchCode(swiftUI: "\(code)\n    .fill(.indigo.gradient)",
                                           appKit: key == "circle" || key == "ellipse" ? "NSBezierPath(ovalIn: rect)"
                                               : key == "rounded" ? "NSBezierPath(roundedRect: rect, xRadius: 16, yRadius: 16)" : "NSBezierPath(rect: rect)",
                                           uiKit: key == "circle" || key == "ellipse" ? "UIBezierPath(ovalIn: rect)"
                                               : key == "rounded" ? "UIBezierPath(roundedRect: rect, cornerRadius: 16)" : "UIBezierPath(rect: rect)") }) {
                shape.fill(Color.indigo.gradient).frame(width: key == "circle" ? 90 : 140, height: 90)
            }
        }
    }

    static var strokes: [Swatch] {
        [
            Swatch("stroke.vs.border", "Stroke vs Stroke Border", caption: "stroke centres the line on the edge; strokeBorder keeps it inside.",
                   height: 110, background: false,
                   code: { _ in .swiftUI("Circle().stroke(.blue, lineWidth: 12)        // half outside the frame\nCircle().strokeBorder(.blue, lineWidth: 12)  // all inside") }) {
                HStack(spacing: 24) {
                    Circle().stroke(.tint, lineWidth: 12).frame(width: 70, height: 70)
                        .overlay(Rectangle().stroke(.red.opacity(0.6), lineWidth: 1))
                    Circle().strokeBorder(.tint, lineWidth: 12).frame(width: 70, height: 70)
                        .overlay(Rectangle().stroke(.red.opacity(0.6), lineWidth: 1))
                }
            },
            Swatch("stroke.fillandstroke", "Fill and Stroke", caption: "Chain both on one shape.", height: 110, background: false,
                   code: { _ in .swiftUI("RoundedRectangle(cornerRadius: 18)\n    .fill(.yellow.opacity(0.3))\n    .stroke(.orange, lineWidth: 3)") }) {
                RoundedRectangle(cornerRadius: 18).fill(.yellow.opacity(0.3)).stroke(.orange, lineWidth: 3).frame(width: 140, height: 80)
            },
            Swatch("stroke.dash", "Marching Ants", caption: "A dash pattern with a moving phase.", height: 110, background: false,
                   code: { _ in SwatchCode(swiftUI: "RoundedRectangle(cornerRadius: 12)\n    .stroke(.tint, style: StrokeStyle(lineWidth: 2, dash: [8, 8], dashPhase: phase))",
                                           appKit: "shapeLayer.lineDashPattern = [8, 8]\nshapeLayer.lineDashPhase = phase",
                                           uiKit: "shapeLayer.lineDashPattern = [8, 8]") }) { MarchingAnts() },
            Swatch("stroke.caps", "Caps and Joins", caption: "Butt, round and square ends; miter, round and bevel corners.",
                   height: 110, background: false,
                   code: { _ in .swiftUI("path.stroke(.tint, style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))") }) {
                HStack(spacing: 14) {
                    ForEach(Array([(CGLineCap.butt, CGLineJoin.miter), (.round, .round), (.square, .bevel)].enumerated()), id: \.offset) { _, style in
                        Path { p in
                            p.move(to: CGPoint(x: 8, y: 50))
                            p.addLine(to: CGPoint(x: 30, y: 10))
                            p.addLine(to: CGPoint(x: 52, y: 50))
                        }
                        .stroke(.tint, style: StrokeStyle(lineWidth: 10, lineCap: style.0, lineJoin: style.1))
                        .frame(width: 60, height: 60)
                    }
                }
            },
            Swatch("stroke.gradient", "Gradient Ring", height: 110, background: false,
                   code: { _ in .swiftUI("Circle()\n    .stroke(AngularGradient(colors: [.pink, .orange, .yellow, .pink], center: .center),\n            lineWidth: 12)") }) {
                Circle().stroke(AngularGradient(colors: [.pink, .orange, .yellow, .green, .blue, .purple, .pink], center: .center), lineWidth: 12)
                    .frame(width: 80, height: 80)
            },
            Swatch("stroke.trim", "Trimmed Ring", caption: "trim(from:to:) draws part of a path, for progress.", height: 110,
                   background: false,
                   code: { _ in .swiftUI("Circle()\n    .trim(from: 0, to: 0.7)\n    .stroke(.tint, style: StrokeStyle(lineWidth: 12, lineCap: .round))\n    .rotationEffect(.degrees(-90))") }) {
                ZStack {
                    Circle().stroke(.quaternary, lineWidth: 12)
                    Circle().trim(from: 0, to: 0.7).stroke(.tint, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("70%").font(.headline.monospacedDigit())
                }
                .frame(width: 80, height: 80)
            },
        ]
    }

    static var custom: [Swatch] {
        let pathNote = "struct Star: Shape {\n    var points = 5\n    func path(in rect: CGRect) -> Path {\n        var path = Path()\n        for i in 0..<(points * 2) {\n            let r = i.isMultiple(of: 2) ? outer : outer * 0.45\n            let a = Double(i) * .pi / Double(points) - .pi / 2\n            let p = CGPoint(x: rect.midX + r * cos(a), y: rect.midY + r * sin(a))\n            i == 0 ? path.move(to: p) : path.addLine(to: p)\n        }\n        path.closeSubpath()\n        return path\n    }\n}"
        return [
            Swatch("path.star", "Star", caption: "A custom Shape from a Path.", height: 110, background: false,
                   code: { _ in SwatchCode(swiftUI: pathNote, appKit: "let path = NSBezierPath()\npath.move(to: p0)\npath.line(to: p1)  // …\npath.close()",
                                           uiKit: "let path = UIBezierPath()\npath.move(to: p0)\npath.addLine(to: p1)  // …\npath.close()") }) {
                Star().fill(Color.yellow.gradient).frame(width: 90, height: 90)
            },
            Swatch("path.squircle", "Squircle", caption: "A superellipse, the shape of app icons. The exponent sets how square.",
                   height: 110, background: false,
                   code: { _ in .swiftUI("// |x/a|^n + |y/b|^n = 1, here n = 4 and 2.5\nfor t in stride(from: 0, through: 2 * .pi, by: .pi / 90) {\n    let x = a * copysign(pow(abs(cos(t)), 2 / n), cos(t))\n    let y = b * copysign(pow(abs(sin(t)), 2 / n), sin(t))\n    …\n}") }) {
                HStack(spacing: 16) {
                    Squircle(exponent: 4).fill(Color.mint.gradient).frame(width: 80, height: 80)
                    Squircle(exponent: 2.5).fill(Color.teal.gradient).frame(width: 80, height: 80)
                }
            },
            Swatch("path.blob", "Blob", caption: "Four Bézier curves.", height: 110, background: false,
                   code: { _ in .swiftUI("path.move(to: p(0.5, 0.02))\npath.addCurve(to: p(0.98, 0.45), control1: p(0.82, 0), control2: p(1.02, 0.22))\n// …three more curves") }) {
                Blob().fill(LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 110, height: 90)
            },
            Swatch("path.wave", "Wave", caption: "animatableData moves the phase.", height: 110, background: false,
                   code: { _ in .swiftUI("struct Wave: Shape {\n    var phase: Double\n    var animatableData: Double {\n        get { phase }\n        set { phase = newValue }\n    }\n    // sin(x / width * 4π + phase) * amplitude\n}") }) {
                TimelineView(.animation) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2 * .pi)
                    ZStack {
                        Wave(phase: t * 2, amplitude: 10).fill(Color.blue.opacity(0.35))
                        Wave(phase: t * 2 + 1.5, amplitude: 8).fill(Color.blue.opacity(0.6))
                    }
                    .frame(width: 180, height: 80)
                    .clipShape(.rect(cornerRadius: 12))
                }
            },
            Swatch("path.pie", "Arc and Pie", height: 110, background: false,
                   code: { _ in .swiftUI("path.move(to: centre)\npath.addArc(center: centre, radius: r,\n            startAngle: .degrees(-90), endAngle: .degrees(200), clockwise: false)\npath.closeSubpath()") }) {
                ZStack {
                    Circle().fill(.quaternary)
                    Pie().fill(Color.orange.gradient)
                }
                .frame(width: 84, height: 84)
            },
            Swatch("path.bubble", "Speech Bubble", caption: "A rounded rectangle unioned with a tail.", height: 110, background: false,
                   code: { _ in .swiftUI("Path(roundedRect: body, cornerRadius: 18, style: .continuous)\n    .union(tail)") }) {
                SpeechBubble().fill(Color.green.gradient).frame(width: 150, height: 80)
                    .overlay(Text("Hello!").font(.headline).foregroundStyle(.white).offset(y: -7))
            },
        ]
    }

    static var booleans: [Swatch] {
        let a = Circle().offset(x: -18)
        let b = Circle().offset(x: 18)
        let ops: [(String, String, AnyShape)] = [
            ("union", "Union", AnyShape(a.union(b))),
            ("intersection", "Intersection", AnyShape(a.intersection(b))),
            ("subtracting", "Subtracting", AnyShape(a.subtracting(b))),
            ("symmetricDifference", "Symmetric Difference", AnyShape(a.symmetricDifference(b))),
        ]
        return ops.map { key, title, shape in
            Swatch("shape.boolean.\(key)", title, height: 100, background: false,
                   code: { _ in SwatchCode(swiftUI: "Circle().offset(x: -18)\n    .\(key)(Circle().offset(x: 18))", appKit: "let combined = pathA.\(key)(pathB)  // CGPath, macOS 14+",
                                           uiKit: "let combined = pathA.cgPath.\(key)(pathB.cgPath)") }) {
                ZStack {
                    a.stroke(.secondary.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    b.stroke(.secondary.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    shape.fill(Color.accentColor.gradient)
                }
                .frame(width: 70, height: 70)
            }
        } + [
            Swatch("shape.boolean.ticket", "Ticket", caption: "Notches subtracted from a rounded rectangle.", height: 100,
                   background: false,
                   code: { _ in .swiftUI("Path(roundedRect: rect, cornerRadius: 14, style: .continuous)\n    .subtracting(notches)") }) {
                Ticket().fill(Color.purple.gradient).frame(width: 170, height: 70)
                    .overlay(Text("ADMIT ONE").font(.caption.weight(.heavy)).tracking(2).foregroundStyle(.white))
            },
        ]
    }
}
