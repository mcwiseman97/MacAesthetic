import AppKit
import QuartzCore
import SwiftUI

// MARK: - Loop driver

/// Flips a value on a timer, inside `withAnimation`, at the page's playback speed. Stops under Reduce Motion.
struct Looping<Content: View>: View {
    var interval: Double = 1.6
    var animation: Animation? = .smooth
    @ViewBuilder let content: (Bool) -> Content
    @Environment(LabModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var on = false

    var body: some View {
        content(on)
            .task(id: model.motionSpeed) {
                guard !reduceMotion else { return }
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(interval / model.motionSpeed))
                    if Task.isCancelled { break }
                    withAnimation(animation?.speed(model.motionSpeed)) { on.toggle() }
                }
            }
    }
}

// MARK: - Curves

struct CurveGraph: View {
    let sample: (Double) -> Double

    var body: some View {
        Canvas { ctx, size in
            let lo = -0.45, hi = 1.45
            func point(_ t: Double, _ v: Double) -> CGPoint {
                CGPoint(x: t * size.width, y: size.height * (1 - (v - lo) / (hi - lo)))
            }
            var guides = Path()
            for v in [0.0, 1.0] {
                guides.move(to: point(0, v))
                guides.addLine(to: point(1, v))
            }
            ctx.stroke(guides, with: .color(.secondary.opacity(0.4)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            var curve = Path()
            for i in 0...90 {
                let t = Double(i) / 90
                let p = point(t, sample(t))
                if i == 0 { curve.move(to: p) } else { curve.addLine(to: p) }
            }
            ctx.stroke(curve, with: .color(.accentColor), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 170, height: 84)
    }
}

struct BallTrack: View {
    let at: Bool
    var body: some View {
        ZStack(alignment: .leading) {
            Capsule().fill(.quaternary).frame(height: 4)
            Circle().fill(.tint).frame(width: 16, height: 16).shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                .offset(x: at ? 154 : 0)
        }
        .frame(width: 170)
    }
}

struct CurveDemo: View {
    let animation: Animation
    let sample: (Double) -> Double
    var body: some View {
        Looping(animation: animation) { on in
            VStack(spacing: 10) {
                CurveGraph(sample: sample)
                BallTrack(at: on)
            }
        }
    }
}

// MARK: - Techniques

nonisolated struct BounceValues: Sendable {
    var y = 0.0
    var scaleY = 1.0
    var rotation = 0.0
}

nonisolated struct PolygonShape: Shape {
    var sides: Double
    var animatableData: Double {
        get { sides }
        set { sides = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let n = max(sides, 3)
        let centre = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        var path = Path()
        for i in 0..<Int(n.rounded(.up)) {
            let a = Double(i) / n * 2 * .pi - .pi / 2
            let p = CGPoint(x: centre.x + r * cos(a), y: centre.y + r * sin(a))
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }
}

struct CounterDemo: View {
    var body: some View {
        Ticking(interval: 1.2) { tick in
            let value = 1200 + tick * 137 % 900
            Text(value, format: .currency(code: "USD").precision(.fractionLength(0)))
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .contentTransition(.numericText(value: Double(value)))
                .animation(.snappy, value: value)
        }
    }
}

struct MatchedTabs: View {
    @Namespace private var ns
    var body: some View {
        Ticking(interval: 1.3) { tick in
            let selected = tick % 3
            HStack(spacing: 0) {
                ForEach(Array(["Day", "Week", "Month"].enumerated()), id: \.offset) { i, title in
                    Text(title).font(.callout.weight(.medium))
                        .foregroundStyle(i == selected ? AnyShapeStyle(.white) : AnyShapeStyle(.primary))
                        .padding(.horizontal, 14).padding(.vertical, 6)
                        .background {
                            if i == selected {
                                Capsule().fill(.tint).matchedGeometryEffect(id: "pill", in: ns)
                            }
                        }
                }
            }
            .padding(4)
            .background(.fill.tertiary, in: .capsule)
            .animation(.bouncy, value: selected)
        }
    }
}

struct LoadingRing: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Circle()
                .trim(from: 0, to: 0.72)
                .stroke(AngularGradient(colors: [.accentColor.opacity(0), .accentColor], center: .center),
                        style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(t.truncatingRemainder(dividingBy: 1) * 360))
                .frame(width: 52, height: 52)
        }
    }
}

struct ShimmerDemo: View {
    private var skeleton: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle().frame(width: 36, height: 36)
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4).frame(width: 150, height: 10)
                RoundedRectangle(cornerRadius: 4).frame(width: 110, height: 10)
                RoundedRectangle(cornerRadius: 4).frame(width: 130, height: 10)
            }
        }
    }

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.5) / 1.5
            skeleton.foregroundStyle(.quaternary)
                .overlay {
                    LinearGradient(colors: [.clear, .white.opacity(0.55), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(width: 70)
                        .offset(x: -130 + t * 260)
                        .mask(skeleton)
                }
        }
    }
}

struct ScrollTransitionDemo: View {
    private let colours: [Color] = [.red, .orange, .yellow, .green, .teal, .blue, .indigo, .purple, .pink]
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(colours.indices, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 12).fill(colours[i].gradient).frame(width: 70, height: 80)
                        .scrollTransition { content, phase in
                            content
                                .scaleEffect(phase.isIdentity ? 1 : 0.75)
                                .opacity(phase.isIdentity ? 1 : 0.45)
                                .rotation3DEffect(.degrees(phase.value * -35), axis: (x: 0, y: 1, z: 0))
                        }
                }
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
        .frame(width: 280)
    }
}

/// A layer spinning, or springing back and forth, with Core Animation.
func coreAnimationView(spring: Bool) -> NSView {
    let view = NSView(frame: NSRect(x: 0, y: 0, width: spring ? 160 : 60, height: 60))
    view.wantsLayer = true
    let layer = CALayer()
    layer.frame = CGRect(x: 10, y: 10, width: 40, height: 40)
    layer.cornerRadius = spring ? 20 : 10
    layer.backgroundColor = NSColor.controlAccentColor.cgColor
    view.layer?.addSublayer(layer)
    if spring {
        let move = CASpringAnimation(perceptualDuration: 0.7, bounce: 0.45)
        move.keyPath = "position.x"
        move.fromValue = 30
        move.toValue = 130
        let group = CAAnimationGroup()
        group.animations = [move]
        group.duration = 1.6
        group.repeatCount = .infinity
        group.autoreverses = true
        layer.position.x = 30
        layer.add(group, forKey: "spring")
    } else {
        let spin = CABasicAnimation(keyPath: "transform.rotation.z")
        spin.fromValue = 0
        spin.toValue = -CGFloat.pi * 2
        spin.duration = 2
        spin.repeatCount = .infinity
        layer.add(spin, forKey: "spin")
    }
    return view
}

// MARK: - Transitions

nonisolated struct BlurFade: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content.blur(radius: phase.isIdentity ? 0 : 12).opacity(phase.isIdentity ? 1 : 0)
    }
}

nonisolated struct Swing: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .rotation3DEffect(.degrees(phase.isIdentity ? 0 : phase == .willAppear ? -80 : 80), axis: (x: 1, y: 0, z: 0),
                              anchor: .top)
            .opacity(phase.isIdentity ? 1 : 0)
    }
}

struct TransitionDemo: View {
    let transition: AnyTransition
    var body: some View {
        Looping(interval: 1.4) { on in
            ZStack {
                if on {
                    RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.accentColor.gradient)
                        .frame(width: 72, height: 72)
                        .overlay(Image(systemName: "sparkles").font(.title).foregroundStyle(.white))
                        .transition(transition)
                }
            }
            .frame(width: 180, height: 100)
            .clipped()
        }
    }
}

struct HeroDemo: View {
    @Namespace private var ns
    var body: some View {
        Looping(interval: 1.8, animation: .spring(duration: 0.55, bounce: 0.2)) { open in
            ZStack(alignment: .topLeading) {
                if open {
                    VStack(alignment: .leading, spacing: 6) {
                        RoundedRectangle(cornerRadius: 12).fill(Color.accentColor.gradient)
                            .matchedGeometryEffect(id: "art", in: ns)
                            .frame(height: 70)
                        Text("Sunset Palette").font(.headline).matchedGeometryEffect(id: "title", in: ns)
                        Text("Five warm colours for evening scenes.").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(10)
                    .frame(width: 220)
                    .background(.background, in: .rect(cornerRadius: 16))
                } else {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 8).fill(Color.accentColor.gradient)
                            .matchedGeometryEffect(id: "art", in: ns)
                            .frame(width: 36, height: 36)
                        Text("Sunset Palette").font(.headline).matchedGeometryEffect(id: "title", in: ns)
                    }
                    .padding(8)
                    .background(.background, in: .rect(cornerRadius: 12))
                }
            }
            .frame(width: 240, height: 150, alignment: .topLeading)
        }
    }
}

// MARK: - Swatches

enum MotionSwatches {
    private static let duration = "0.8"

    static var curves: [Swatch] {
        let back = UnitCurve.bezier(startControlPoint: UnitPoint(x: 0.68, y: -0.6), endControlPoint: UnitPoint(x: 0.32, y: 1.6))
        let curves: [(String, String, UnitCurve, String, String, String)] = [
            ("linear", "Linear", .linear, ".linear(duration: 0.8)", "CAMediaTimingFunction(name: .linear)", "options: .curveLinear"),
            ("easeIn", "Ease In", .easeIn, ".easeIn(duration: 0.8)", "CAMediaTimingFunction(name: .easeIn)", "options: .curveEaseIn"),
            ("easeOut", "Ease Out", .easeOut, ".easeOut(duration: 0.8)", "CAMediaTimingFunction(name: .easeOut)", "options: .curveEaseOut"),
            ("easeInOut", "Ease In Out", .easeInOut, ".easeInOut(duration: 0.8)", "CAMediaTimingFunction(name: .easeInEaseOut)", "options: .curveEaseInOut"),
            ("circularEaseIn", "Circular Ease In", .circularEaseIn, ".timingCurve(.circularEaseIn, duration: 0.8)",
             "CAMediaTimingFunction(controlPoints: 0.6, 0.04, 0.98, 0.34)", "UIViewPropertyAnimator(duration: 0.8, controlPoint1: CGPoint(x: 0.6, y: 0.04), controlPoint2: CGPoint(x: 0.98, y: 0.34))"),
            ("circularEaseOut", "Circular Ease Out", .circularEaseOut, ".timingCurve(.circularEaseOut, duration: 0.8)",
             "CAMediaTimingFunction(controlPoints: 0.08, 0.82, 0.17, 1)", "UIViewPropertyAnimator(duration: 0.8, controlPoint1: CGPoint(x: 0.08, y: 0.82), controlPoint2: CGPoint(x: 0.17, y: 1))"),
            ("circularEaseInOut", "Circular Ease In Out", .circularEaseInOut, ".timingCurve(.circularEaseInOut, duration: 0.8)",
             "CAMediaTimingFunction(controlPoints: 0.78, 0.14, 0.15, 0.86)", "UIViewPropertyAnimator(duration: 0.8, controlPoint1: CGPoint(x: 0.78, y: 0.14), controlPoint2: CGPoint(x: 0.15, y: 0.86))"),
            ("back", "Anticipate and Overshoot", back, ".timingCurve(0.68, -0.6, 0.32, 1.6, duration: 0.8)",
             "CAMediaTimingFunction(controlPoints: 0.68, -0.6, 0.32, 1.6)", "UIViewPropertyAnimator(duration: 0.8, controlPoint1: CGPoint(x: 0.68, y: -0.6), controlPoint2: CGPoint(x: 0.32, y: 1.6))"),
        ]
        return curves.map { key, title, curve, swift, appKit, uiKit in
            Swatch("motion.curve.\(key)", title, height: 130, background: false,
                   code: { _ in SwatchCode(swiftUI: "withAnimation(\(swift)) {\n    isOn.toggle()\n}",
                                           appKit: "NSAnimationContext.runAnimationGroup { context in\n    context.duration = 0.8\n    context.timingFunction = \(appKit)\n    view.animator().frame.origin.x = 200\n}",
                                           uiKit: uiKit.hasPrefix("options") ? "UIView.animate(withDuration: 0.8, delay: 0, \(uiKit)) {\n    view.center.x = 200\n}" : "let animator = \(uiKit) {\n    view.center.x = 200\n}\nanimator.startAnimation()") }) {
                CurveDemo(animation: .timingCurve(curve, duration: 0.8)) { curve.value(at: $0) }
            }
        }
    }

    static var springs: [Swatch] {
        let springs: [(String, String, Spring, String, String, String)] = [
            ("smooth", "Smooth", .smooth, ".smooth", "No bounce. The default for most UI.", "0.5, bounce: 0"),
            ("snappy", "Snappy", .snappy, ".snappy", "Quick, with a hint of bounce.", "0.5, bounce: 0.15"),
            ("bouncy", "Bouncy", .bouncy, ".bouncy", "A playful overshoot.", "0.5, bounce: 0.3"),
            ("extra", "Extra Bouncy", Spring(duration: 0.7, bounce: 0.6), ".spring(duration: 0.7, bounce: 0.6)", "Wobbles before it settles.", "0.7, bounce: 0.6"),
            ("gentle", "Gentle", Spring(duration: 1.0, bounce: 0.15), ".spring(duration: 1.0, bounce: 0.15)", "Slow and soft.", "1.0, bounce: 0.15"),
            ("physical", "Mass and Stiffness", Spring(mass: 1, stiffness: 170, damping: 8), ".spring(Spring(mass: 1, stiffness: 170, damping: 8))",
             "Physics terms, for matching another tool.", "0.5, bounce: 0.4"),
        ]
        return springs.map { key, title, spring, swift, caption, params in
            Swatch("motion.spring.\(key)", title, caption: caption, height: 130, background: false,
                   code: { _ in SwatchCode(swiftUI: "withAnimation(\(swift)) {\n    isOn.toggle()\n}",
                                           appKit: "let spring = CASpringAnimation(perceptualDuration: \(params.replacingOccurrences(of: ", bounce:", with: ", bounce:")))\nspring.keyPath = \"position.x\"\nlayer.add(spring, forKey: nil)",
                                           uiKit: "UIView.animate(springDuration: \(params)) {\n    view.center.x = 200\n}") }) {
                CurveDemo(animation: .spring(spring)) { spring.value(target: 1.0, time: $0 * spring.settlingDuration) }
            }
        }
    }

    static var modifiers: [Swatch] {
        [
            Swatch("motion.delay", "Delay", caption: "Waits 0.4 s before moving.", height: 60, background: false,
                   code: { _ in .swiftUI("withAnimation(.smooth.delay(0.4)) { isOn.toggle() }") }) {
                Looping(animation: .smooth.delay(0.4)) { BallTrack(at: $0) }
            },
            Swatch("motion.speed", "Speed", caption: "Runs at half speed.", height: 60, background: false,
                   code: { _ in .swiftUI("withAnimation(.smooth.speed(0.5)) { isOn.toggle() }") }) {
                Looping(interval: 2.2, animation: .smooth.speed(0.5)) { BallTrack(at: $0) }
            },
            Swatch("motion.repeat", "Repeat Count", caption: "Three times, reversing each time.", height: 60, background: false,
                   code: { _ in .swiftUI("withAnimation(.easeInOut(duration: 0.3).repeatCount(3, autoreverses: true)) {\n    isOn.toggle()\n}") }) {
                Looping(interval: 2, animation: .easeInOut(duration: 0.3).repeatCount(3, autoreverses: true)) { BallTrack(at: $0) }
            },
            Swatch("motion.scoped", "Scoped Animation", caption: "Animates only the modifiers inside the closure.", height: 80,
                   background: false, badge: "macOS 15+",
                   code: { _ in .swiftUI("Circle()\n    .frame(width: 30, height: 30)\n    .animation(.bouncy) { content in\n        content.scaleEffect(isOn ? 1.6 : 1)   // animated\n    }\n    .offset(x: isOn ? 40 : -40)              // jumps") }) {
                Looping(animation: nil) { on in
                    Circle().fill(.tint).frame(width: 30, height: 30)
                        .animation(.bouncy) { $0.scaleEffect(on ? 1.6 : 1) }
                        .offset(x: on ? 40 : -40)
                }
            },
        ]
    }

    static var techniques: [Swatch] {
        [
            Swatch("motion.phase", "Phase Animator", caption: "Steps through phases on its own.", height: 100, background: false,
                   code: { _ in .swiftUI("Image(systemName: \"heart.fill\")\n    .phaseAnimator([1.0, 1.3, 0.9, 1.0]) { content, scale in\n        content.scaleEffect(scale)\n    } animation: { _ in .bouncy(duration: 0.3) }") }) {
                Image(systemName: "heart.fill").font(.system(size: 40)).foregroundStyle(.pink)
                    .phaseAnimator([1.0, 1.3, 0.9, 1.0]) { content, scale in content.scaleEffect(scale) } animation: { _ in .bouncy(duration: 0.3) }
            },
            Swatch("motion.keyframes", "Keyframe Animator", caption: "Separate tracks for height, squash and spin.", height: 120,
                   background: false,
                   code: { _ in .swiftUI("Circle()\n    .keyframeAnimator(initialValue: Values(), repeating: true) { content, v in\n        content\n            .scaleEffect(x: 1, y: v.scaleY, anchor: .bottom)\n            .offset(y: v.y)\n    } keyframes: { _ in\n        KeyframeTrack(\\.y) {\n            SpringKeyframe(-60, duration: 0.4)\n            CubicKeyframe(0, duration: 0.35)\n        }\n        KeyframeTrack(\\.scaleY) {\n            CubicKeyframe(1, duration: 0.7)\n            CubicKeyframe(0.7, duration: 0.08)\n            CubicKeyframe(1, duration: 0.15)\n        }\n    }") }) {
                Circle().fill(Color.accentColor.gradient).frame(width: 30, height: 30)
                    .keyframeAnimator(initialValue: BounceValues(), repeating: true) { content, v in
                        content
                            .rotationEffect(.degrees(v.rotation))
                            .scaleEffect(x: 2 - v.scaleY, y: v.scaleY, anchor: .bottom)
                            .offset(y: v.y)
                    } keyframes: { _ in
                        KeyframeTrack(\.y) {
                            SpringKeyframe(-60, duration: 0.4)
                            CubicKeyframe(0, duration: 0.35)
                            LinearKeyframe(0, duration: 0.25)
                        }
                        KeyframeTrack(\.scaleY) {
                            CubicKeyframe(1, duration: 0.75)
                            CubicKeyframe(0.7, duration: 0.08)
                            CubicKeyframe(1, duration: 0.17)
                        }
                        KeyframeTrack(\.rotation) {
                            CubicKeyframe(180, duration: 0.75)
                            LinearKeyframe(180, duration: 0.25)
                        }
                    }
                    .offset(y: 30)
            },
            Swatch("motion.numeric", "Rolling Numbers", caption: "Digits roll to their new value.", height: 80, background: false,
                   code: { _ in .swiftUI("Text(total, format: .currency(code: \"USD\"))\n    .contentTransition(.numericText(value: total))\n    .animation(.snappy, value: total)") }) {
                CounterDemo()
            },
            Swatch("motion.matched", "Matched Geometry", caption: "One shape glides between views.", height: 80, background: false,
                   code: { _ in .swiftUI("@Namespace private var ns\n\nif isSelected {\n    Capsule().fill(.tint)\n        .matchedGeometryEffect(id: \"pill\", in: ns)\n}") }) {
                MatchedTabs()
            },
            Swatch("motion.animatable", "Animatable Shape", caption: "animatableData lets a shape morph between values.", height: 100,
                   background: false,
                   code: { _ in .swiftUI("struct Polygon: Shape {\n    var sides: Double\n    var animatableData: Double {\n        get { sides }\n        set { sides = newValue }\n    }\n    func path(in rect: CGRect) -> Path { … }\n}\n\nPolygon(sides: isOn ? 8 : 3)\n    .animation(.smooth(duration: 1), value: isOn)") }) {
                Looping(interval: 1.6, animation: .smooth(duration: 1.2)) { on in
                    PolygonShape(sides: on ? 8 : 3).fill(Color.accentColor.gradient).frame(width: 70, height: 70)
                }
            },
            Swatch("motion.timeline", "Timeline View", caption: "Redraws every frame, for loaders and clocks.", height: 80,
                   background: false,
                   code: { _ in .swiftUI("TimelineView(.animation) { timeline in\n    let t = timeline.date.timeIntervalSinceReferenceDate\n    Circle().trim(from: 0, to: 0.72)\n        .stroke(AngularGradient(colors: [.clear, .accentColor], center: .center),\n                style: StrokeStyle(lineWidth: 6, lineCap: .round))\n        .rotationEffect(.degrees(t.truncatingRemainder(dividingBy: 1) * 360))\n}") }) {
                LoadingRing()
            },
            Swatch("motion.shimmer", "Shimmer", caption: "A skeleton placeholder while content loads.", height: 80,
                   background: false,
                   code: { _ in .swiftUI("skeleton.foregroundStyle(.quaternary)\n    .overlay {\n        LinearGradient(colors: [.clear, .white.opacity(0.55), .clear],\n                       startPoint: .leading, endPoint: .trailing)\n            .frame(width: 70)\n            .offset(x: -130 + progress * 260)   // progress from a TimelineView\n            .mask(skeleton)\n    }\n// or the built-in .redacted(reason: .placeholder)") }) {
                ShimmerDemo()
            },
            Swatch("motion.scrolltransition", "Scroll Transition", caption: "Scroll sideways: items scale and turn at the edges.",
                   height: 100, background: false,
                   code: { _ in .swiftUI("ForEach(items) { item in\n    Card(item)\n        .scrollTransition { content, phase in\n            content\n                .scaleEffect(phase.isIdentity ? 1 : 0.75)\n                .opacity(phase.isIdentity ? 1 : 0.45)\n                .rotation3DEffect(.degrees(phase.value * -35), axis: (x: 0, y: 1, z: 0))\n        }\n}") }) {
                ScrollTransitionDemo()
            },
            appKitSwatch("ca.spin", "Core Animation", caption: "A layer animation, running off the main thread.", height: 80,
                         size: CGSize(width: 60, height: 60),
                         code: "let spin = CABasicAnimation(keyPath: \"transform.rotation.z\")\nspin.toValue = CGFloat.pi * 2\nspin.duration = 2\nspin.repeatCount = .infinity\nlayer.add(spin, forKey: \"spin\")") { _ in
                coreAnimationView(spring: false)
            },
            appKitSwatch("ca.spring", "Core Animation Spring", height: 80, size: CGSize(width: 160, height: 60),
                         code: "let spring = CASpringAnimation(perceptualDuration: 0.7, bounce: 0.45)\nspring.keyPath = \"position.x\"\nspring.fromValue = 30\nspring.toValue = 130\nlayer.add(spring, forKey: \"spring\")") { _ in
                coreAnimationView(spring: true)
            },
        ]
    }

    static var transitions: [Swatch] {
        func item(_ key: String, _ title: String, _ code: String, caption: String = "", badge: String? = nil,
                  _ t: AnyTransition) -> Swatch {
            Swatch("transition.\(key)", title, caption: caption, height: 110, background: false, badge: badge,
                   code: { _ in .swiftUI("if isShown {\n    Card()\n        .transition(\(code))\n}") }) {
                TransitionDemo(transition: t)
            }
        }
        return [
            item("opacity", "Opacity", ".opacity", .opacity),
            item("scale", "Scale", ".scale", .scale),
            item("scaleAnchor", "Scale from Corner", ".scale(scale: 0.1, anchor: .bottomLeading)", .scale(scale: 0.1, anchor: .bottomLeading)),
            item("slide", "Slide", ".slide", caption: "In from the leading edge, out the trailing.", .slide),
            item("move", "Move", ".move(edge: .bottom)", .move(edge: .bottom)),
            item("push", "Push", ".push(from: .trailing)", caption: "Fades as it moves.", .push(from: .trailing)),
            item("offset", "Offset", ".offset(y: -40).combined(with: .opacity)", .offset(y: -40).combined(with: .opacity)),
            item("blurReplace", "Blur Replace", ".blurReplace", AnyTransition(BlurReplaceTransition(configuration: .downUp))),
            item("combined", "Combined", ".scale(scale: 0.6).combined(with: .opacity)", .scale(scale: 0.6).combined(with: .opacity)),
            item("asymmetric", "Asymmetric", ".asymmetric(insertion: .move(edge: .leading),\n                removal: .scale.combined(with: .opacity))",
                 caption: "Comes in one way, leaves another.",
                 .asymmetric(insertion: .move(edge: .leading), removal: .scale.combined(with: .opacity))),
            Swatch("transition.custom.blur", "Custom: Blur Fade", caption: "Your own Transition.", height: 110, background: false,
                   code: { _ in .swiftUI("struct BlurFade: Transition {\n    func body(content: Content, phase: TransitionPhase) -> some View {\n        content\n            .blur(radius: phase.isIdentity ? 0 : 12)\n            .opacity(phase.isIdentity ? 1 : 0)\n    }\n}\n\n.transition(BlurFade())") }) {
                TransitionDemo(transition: AnyTransition(BlurFade()))
            },
            Swatch("transition.custom.swing", "Custom: Swing", caption: "Phases tell appearing from disappearing.", height: 110,
                   background: false,
                   code: { _ in .swiftUI("struct Swing: Transition {\n    func body(content: Content, phase: TransitionPhase) -> some View {\n        content\n            .rotation3DEffect(.degrees(phase.isIdentity ? 0 : phase == .willAppear ? -80 : 80),\n                              axis: (x: 1, y: 0, z: 0), anchor: .top)\n            .opacity(phase.isIdentity ? 1 : 0)\n    }\n}") }) {
                TransitionDemo(transition: AnyTransition(Swing()))
            },
        ]
    }

    static var contentTransitions: [Swatch] {
        [
            Swatch("content.interpolate", "Interpolate", caption: "Text weight and colour blend between states.", height: 80,
                   background: false,
                   code: { _ in .swiftUI("Text(\"Aesthetic\")\n    .fontWeight(isOn ? .black : .ultraLight)\n    .foregroundStyle(isOn ? .pink : .primary)\n    .contentTransition(.interpolate)") }) {
                Looping(animation: .smooth(duration: 0.8)) { on in
                    Text("Aesthetic").font(.system(size: 30)).fontWeight(on ? .black : .ultraLight)
                        .foregroundStyle(on ? AnyShapeStyle(.pink) : AnyShapeStyle(.primary))
                        .contentTransition(.interpolate)
                }
            },
            Swatch("content.symbol", "Symbol Replace", caption: "One symbol becomes another.", height: 80, background: false,
                   code: { _ in .swiftUI("Image(systemName: isPlaying ? \"pause.fill\" : \"play.fill\")\n    .contentTransition(.symbolEffect(.replace))") }) {
                Looping { on in
                    Image(systemName: on ? "pause.fill" : "play.fill").font(.system(size: 36)).foregroundStyle(.tint)
                        .contentTransition(.symbolEffect(.replace))
                }
            },
            Swatch("content.hero", "Hero Expand", caption: "Matched geometry turns a row into a card.", height: 160,
                   code: { _ in .swiftUI("@Namespace private var ns\n\nif expanded {\n    VStack {\n        Artwork().matchedGeometryEffect(id: \"art\", in: ns)\n        Text(title).matchedGeometryEffect(id: \"title\", in: ns)\n    }\n} else {\n    HStack {\n        Artwork().matchedGeometryEffect(id: \"art\", in: ns)\n        Text(title).matchedGeometryEffect(id: \"title\", in: ns)\n    }\n}") }) {
                HeroDemo()
            },
        ]
    }

    static var iOSOnly: [Swatch] {
        [
            iOSOnlySwatch("transition.zoom", "Zoom Navigation", caption: "A tapped thumbnail zooms into the next screen.",
                          code: "NavigationLink {\n    DetailView()\n        .navigationTransition(.zoom(sourceID: item.id, in: ns))\n} label: {\n    Thumbnail()\n        .matchedTransitionSource(id: item.id, in: ns)\n}"),
            iOSOnlySwatch("haptics", "Haptic Feedback", caption: "A tap felt with an animation. On the Mac, trackpads give .alignment and .levelChange.",
                          code: "Button(\"Save\") { saved.toggle() }\n    .sensoryFeedback(.success, trigger: saved)"),
        ]
    }
}

/// Motion pages: a playback speed, then the page's groups.
struct MotionPage: View {
    @Environment(LabModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let section: LabSection

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Picker("Speed", selection: $model.motionSpeed) {
                    Text("1×").tag(1.0)
                    Text("½×").tag(0.5)
                    Text("¼×").tag(0.25)
                }
                .pickerStyle(.segmented)
                .fixedSize()
                Text(reduceMotion ? "Reduce Motion is on, so the loops are paused."
                                  : "Slow the loops down to study a curve. The code shows normal speed.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            CatalogSections(section: section)
        }
    }
}
