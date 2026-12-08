import AppKit
import SwiftUI

/// Gives a swatch preview the model, so it follows the Lab's tint and sliders.
struct WithModel<Content: View>: View {
    @Environment(LabModel.self) private var model
    @ViewBuilder let content: (LabModel) -> Content
    var body: some View { content(model) }
}

/// The element every glass swatch puts glass on.
struct GlassChip: View {
    var title: String
    var symbol = "drop.fill"
    var body: some View {
        Label(title, systemImage: symbol)
            .font(.body.weight(.medium))
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
    }
}

enum GlassSwatches {
    static func uiKit(style: String, tint: String? = nil, interactive: Bool = false, radius: Double? = nil) -> String {
        var lines = ["let effect = UIGlassEffect(style: .\(style))"]
        if let tint { lines.append("effect.tintColor = \(tint)") }
        if interactive { lines.append("effect.isInteractive = true") }
        lines.append("let glassView = UIVisualEffectView(effect: effect)")
        if let radius { lines.append("glassView.cornerConfiguration = .uniformCorners(radius: \(Int(radius)))") }
        lines.append("glassView.contentView.addSubview(label)")
        return lines.joined(separator: "\n")
    }

    static func appKit(style: String, tint: String? = nil, interactive: Bool = false, radius: Double = 0) -> String {
        var lines = ["let glassView = NSGlassEffectView()", "glassView.style = .\(style)"]
        if radius > 0 { lines.append("glassView.cornerRadius = \(Int(radius))") }
        if let tint { lines.append("glassView.tintColor = \(tint)") }
        if interactive { lines.append("glassView.effectIsInteractive = true") }
        lines.append("glassView.contentView = label")
        return lines.joined(separator: "\n")
    }

    static var variants: [Swatch] {
        [
            Swatch("glass.regular", "Regular", caption: "The default. Adapts to what's behind it to stay legible.",
                   code: { m in SwatchCode(
                       swiftUI: "Label(\"Regular\", systemImage: \"drop.fill\")\n    .padding()\n    .glassEffect()",
                       appKit: appKit(style: "regular", radius: m.cornerRadius),
                       uiKit: uiKit(style: "regular")) }) {
                GlassChip(title: "Regular").glassEffect()
            },
            Swatch("glass.clear", "Clear", caption: "More transparent. For media-rich backgrounds; add dimming for bright ones.",
                   code: { m in SwatchCode(
                       swiftUI: "Label(\"Clear\", systemImage: \"drop\")\n    .padding()\n    .glassEffect(.clear)",
                       appKit: appKit(style: "clear", radius: m.cornerRadius), uiKit: uiKit(style: "clear")) }) {
                GlassChip(title: "Clear", symbol: "drop").glassEffect(.clear)
            },
            Swatch("glass.identity", "Identity", caption: "No glass. Switch to it to turn glass off without changing layout.",
                   code: { _ in .swiftUI("view.glassEffect(isOn ? .regular : .identity)") }) {
                GlassChip(title: "Identity", symbol: "circle.dashed").glassEffect(.identity)
            },
            Swatch("glass.tinted", "Tinted", caption: "Tint for meaning or emphasis, not decoration.",
                   code: { m in SwatchCode(
                       swiftUI: ".glassEffect(.regular.tint(\(m.tint.swiftLiteral)))",
                       appKit: appKit(style: "regular", tint: m.tint.nsLiteral, radius: m.cornerRadius),
                       uiKit: uiKit(style: "regular", tint: m.tint.uiLiteral)) }) {
                WithModel { m in GlassChip(title: "Tinted", symbol: "paintbrush.fill").glassEffect(.regular.tint(m.tint)) }
            },
            Swatch("glass.clear.tinted", "Clear, Tinted",
                   code: { m in SwatchCode(
                       swiftUI: ".glassEffect(.clear.tint(\(m.tint.swiftLiteral)))",
                       appKit: appKit(style: "clear", tint: m.tint.nsLiteral, radius: m.cornerRadius),
                       uiKit: uiKit(style: "clear", tint: m.tint.uiLiteral)) }) {
                WithModel { m in GlassChip(title: "Clear tint", symbol: "paintbrush").glassEffect(.clear.tint(m.tint)) }
            },
            Swatch("glass.interactive", "Interactive", caption: "Press and hold it: it scales, bounces and shimmers.",
                   code: { m in SwatchCode(
                       swiftUI: ".glassEffect(.regular.interactive())",
                       appKit: appKit(style: "regular", interactive: true, radius: m.cornerRadius),
                       uiKit: uiKit(style: "regular", interactive: true)) }) {
                GlassChip(title: "Press me", symbol: "hand.tap.fill").glassEffect(.regular.interactive())
            },
        ]
    }

    static var shapes: [Swatch] {
        [
            Swatch("glass.shape.capsule", "Capsule", caption: "The default shape.",
                   code: { _ in .swiftUI(".glassEffect(.regular, in: .capsule)") }) {
                GlassChip(title: "Capsule", symbol: "capsule").glassEffect(.regular, in: .capsule)
            },
            Swatch("glass.shape.circle", "Circle", caption: "For icon-only controls.",
                   code: { _ in .swiftUI("Image(systemName: \"plus\")\n    .frame(width: 44, height: 44)\n    .glassEffect(.regular, in: .circle)") }) {
                HStack(spacing: 14) {
                    ForEach(["plus", "heart.fill", "square.and.arrow.up"], id: \.self) { s in
                        Image(systemName: s).font(.title3).frame(width: 44, height: 44).glassEffect(.regular, in: .circle)
                    }
                }
            },
            Swatch("glass.shape.rect", "Rounded Rectangle", caption: "Radius follows the slider above.",
                   code: { m in SwatchCode(
                       swiftUI: ".glassEffect(.regular, in: .rect(cornerRadius: \(Int(m.cornerRadius))))",
                       appKit: appKit(style: "regular", radius: m.cornerRadius),
                       uiKit: uiKit(style: "regular", radius: m.cornerRadius)) }) {
                WithModel { m in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Now Playing").font(.headline)
                        Text("Radius \(Int(m.cornerRadius)) pt").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .frame(width: 180, alignment: .leading)
                    .glassEffect(.regular, in: .rect(cornerRadius: m.cornerRadius))
                }
            },
            Swatch("glass.shape.concentric", "Concentric", caption: "Inner corners follow the container's corners and padding.",
                   code: { _ in .swiftUI("""
                       VStack {
                           Text("Inner")
                               .padding()
                               .glassEffect(.regular, in: ConcentricRectangle())
                       }
                       .padding(10)
                       .containerShape(.rect(cornerRadius: 28))
                       .glassEffect(.regular, in: .rect(cornerRadius: 28))
                       """) }) {
                VStack(spacing: 8) {
                    Text("Inner").font(.callout.weight(.medium)).frame(maxWidth: .infinity).padding(10)
                        .glassEffect(.regular.tint(.white.opacity(0.08)), in: ConcentricRectangle())
                    Text("Inner").font(.callout.weight(.medium)).frame(maxWidth: .infinity).padding(10)
                        .glassEffect(.regular.tint(.white.opacity(0.08)), in: ConcentricRectangle())
                }
                .padding(10)
                .frame(width: 170)
                .containerShape(.rect(cornerRadius: 28))
                .glassEffect(.regular, in: .rect(cornerRadius: 28))
            },
        ]
    }

    static var containers: [Swatch] {
        [
            Swatch("glass.container", "Container Blending",
                   caption: "Shapes closer than the container's spacing melt together. Move the sliders.",
                   code: { m in SwatchCode(
                       swiftUI: """
                       GlassEffectContainer(spacing: \(Int(m.containerSpacing))) {
                           HStack(spacing: \(Int(m.itemGap))) {
                               Image(systemName: "pencil").frame(width: 44, height: 44).glassEffect()
                               Image(systemName: "eraser").frame(width: 44, height: 44).glassEffect()
                               Image(systemName: "lasso").frame(width: 44, height: 44).glassEffect()
                           }
                       }
                       """,
                       appKit: """
                       let container = NSGlassEffectContainerView()
                       container.spacing = \(Int(m.containerSpacing))
                       container.contentView = stackOfGlassViews
                       """,
                       uiKit: """
                       let containerEffect = UIGlassContainerEffect()
                       containerEffect.spacing = \(Int(m.containerSpacing))
                       let container = UIVisualEffectView(effect: containerEffect)
                       """) }) {
                WithModel { m in
                    GlassEffectContainer(spacing: m.containerSpacing) {
                        HStack(spacing: m.itemGap) {
                            ForEach(["pencil", "eraser", "lasso"], id: \.self) { s in
                                Image(systemName: s).font(.title3).frame(width: 44, height: 44).glassEffect()
                            }
                        }
                    }
                }
            },
            Swatch("glass.union", "Union", caption: "Separate views drawn as one glass shape.",
                   code: { _ in .swiftUI("""
                       @Namespace private var glass

                       GlassEffectContainer {
                           HStack(spacing: 0) {
                               Image(systemName: "bold").frame(width: 40, height: 40)
                                   .glassEffect().glassEffectUnion(id: "format", namespace: glass)
                               Image(systemName: "italic").frame(width: 40, height: 40)
                                   .glassEffect().glassEffectUnion(id: "format", namespace: glass)
                               Image(systemName: "underline").frame(width: 40, height: 40)
                                   .glassEffect().glassEffectUnion(id: "format", namespace: glass)
                           }
                       }
                       """) }) {
                UnionDemo()
            },
            Swatch("glass.morph", "Morphing", caption: "Click it: glass with matching IDs morphs between states.",
                   code: { _ in .swiftUI("""
                       @Namespace private var glass
                       @State private var expanded = false

                       GlassEffectContainer(spacing: 20) {
                           HStack(spacing: 12) {
                               if expanded {
                                   Image(systemName: "camera").frame(width: 44, height: 44)
                                       .glassEffect().glassEffectID("camera", in: glass)
                                   Image(systemName: "photo").frame(width: 44, height: 44)
                                       .glassEffect().glassEffectID("photo", in: glass)
                               }
                               Button { withAnimation(.bouncy) { expanded.toggle() } } label: {
                                   Image(systemName: expanded ? "xmark" : "plus").frame(width: 44, height: 44)
                               }
                               .glassEffect(.regular.interactive()).glassEffectID("toggle", in: glass)
                           }
                       }
                       """) }) {
                MorphDemo()
            },
        ]
    }

    static var buttons: [Swatch] {
        [
            Swatch("button.glass", "Glass Button",
                   code: { _ in SwatchCode(swiftUI: "Button(\"Action\") { }\n    .buttonStyle(.glass)",
                                           appKit: "let button = NSButton(title: \"Action\", target: self, action: #selector(act))\nbutton.bezelStyle = .glass") }) {
                Button("Action", systemImage: "sparkles") {}.buttonStyle(.glass)
            },
            Swatch("button.glassProminent", "Prominent Glass Button", caption: "For the one primary action.",
                   code: { m in .swiftUI("Button(\"Continue\") { }\n    .buttonStyle(.glassProminent)\n    .tint(\(m.tint.swiftLiteral))") }) {
                WithModel { m in Button("Continue") {}.buttonStyle(.glassProminent).tint(m.tint) }
            },
            Swatch("button.glass.clear", "Clear Glass Button",
                   code: { _ in .swiftUI("Button(\"Action\") { }\n    .buttonStyle(.glass(.clear))") }) {
                Button("Action", systemImage: "play.fill") {}.buttonStyle(.glass(.clear))
            },
            Swatch("button.glass.circle", "Circular Glass Buttons",
                   code: { _ in .swiftUI("Button(\"Add\", systemImage: \"plus\") { }\n    .labelStyle(.iconOnly)\n    .buttonStyle(.glass)\n    .buttonBorderShape(.circle)") }) {
                HStack(spacing: 10) {
                    ForEach(["plus", "minus", "ellipsis"], id: \.self) { s in
                        Button(s, systemImage: s) {}.labelStyle(.iconOnly).buttonStyle(.glass).buttonBorderShape(.circle)
                    }
                }
                .controlSize(.large)
            },
            Swatch("button.glass.sizes", "Glass Button Sizes", caption: "Small, regular, large, extra large.",
                   height: 170,
                   code: { _ in .swiftUI("Button(\"Action\") { }\n    .buttonStyle(.glass)\n    .controlSize(.large)") }) {
                VStack(spacing: 8) {
                    ForEach([ControlSize.small, .regular, .large, .extraLarge], id: \.self) { size in
                        Button("Action") {}.buttonStyle(.glass).controlSize(size)
                    }
                }
            },
        ]
    }

    static var appKitViews: [Swatch] {
        [
            Swatch("nsglass.regular", "NSGlassEffectView, Regular", caption: "The AppKit view, rendered by AppKit.",
                   code: { m in SwatchCode(appKit: appKit(style: "regular", radius: m.cornerRadius)) }) {
                WithModel { m in AppKitGlass(style: .regular, radius: m.cornerRadius, tint: nil).frame(width: 180, height: 60) }
            },
            Swatch("nsglass.clear", "NSGlassEffectView, Clear",
                   code: { m in SwatchCode(appKit: appKit(style: "clear", radius: m.cornerRadius)) }) {
                WithModel { m in AppKitGlass(style: .clear, radius: m.cornerRadius, tint: nil).frame(width: 180, height: 60) }
            },
            Swatch("nsglass.tinted", "NSGlassEffectView, Tinted",
                   code: { m in SwatchCode(appKit: appKit(style: "regular", tint: m.tint.nsLiteral, radius: m.cornerRadius)) }) {
                WithModel { m in
                    AppKitGlass(style: .regular, radius: m.cornerRadius, tint: NSColor(m.tint)).frame(width: 180, height: 60)
                }
            },
        ]
    }

    static var all: [Swatch] { variants + shapes + containers + buttons + appKitViews }
}

struct UnionDemo: View {
    @Namespace private var glass
    var body: some View {
        GlassEffectContainer {
            HStack(spacing: 0) {
                ForEach(["bold", "italic", "underline", "strikethrough"], id: \.self) { s in
                    Image(systemName: s).frame(width: 40, height: 40)
                        .glassEffect().glassEffectUnion(id: "format", namespace: glass)
                }
            }
        }
    }
}

struct MorphDemo: View {
    @Namespace private var glass
    @State private var expanded = false
    var body: some View {
        GlassEffectContainer(spacing: 20) {
            HStack(spacing: 12) {
                if expanded {
                    ForEach(["camera", "photo", "mic"], id: \.self) { s in
                        Image(systemName: s).font(.title3).frame(width: 44, height: 44)
                            .glassEffect().glassEffectID(s, in: glass)
                    }
                }
                Button {
                    withAnimation(.bouncy) { expanded.toggle() }
                } label: {
                    Image(systemName: expanded ? "xmark" : "plus").font(.title3.weight(.semibold))
                        .frame(width: 44, height: 44).contentShape(.circle)
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive()).glassEffectID("toggle", in: glass)
            }
        }
    }
}

/// AppKit's NSGlassEffectView, so AppKit apps see exactly what they'll get.
struct AppKitGlass: NSViewRepresentable {
    var style: NSGlassEffectView.Style
    var radius: Double
    var tint: NSColor?

    func makeNSView(context: Context) -> NSGlassEffectView {
        let view = NSGlassEffectView()
        let label = NSTextField(labelWithString: "AppKit Glass")
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.alignment = .center
        let wrapper = NSView()
        label.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: wrapper.centerYAnchor),
        ])
        view.contentView = wrapper
        return view
    }

    func updateNSView(_ view: NSGlassEffectView, context: Context) {
        view.style = style
        view.cornerRadius = radius
        view.tintColor = tint
    }
}

struct GlassPage: View {
    @Environment(LabModel.self) private var model
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 24) {
                LabeledSlider(title: "Corner radius", value: $model.cornerRadius, range: 0...40)
                LabeledSlider(title: "Container spacing", value: $model.containerSpacing, range: 0...60)
                LabeledSlider(title: "Gap between items", value: $model.itemGap, range: 0...60)
            }
            .padding(12)
            .background(.background.secondary, in: .rect(cornerRadius: 12))

            accessibilityNote

            PageSection(title: "Variants")
            SwatchGrid(swatches: GlassSwatches.variants)
            PageSection(title: "Shapes")
            SwatchGrid(swatches: GlassSwatches.shapes)
            PageSection(title: "Containers", note: "Group nearby glass so it blends, unites and morphs.")
            SwatchGrid(swatches: GlassSwatches.containers, minWidth: 300)
            PageSection(title: "Buttons")
            SwatchGrid(swatches: GlassSwatches.buttons)
            PageSection(title: "AppKit", note: "NSGlassEffectView, for AppKit windows and toolbars.")
            SwatchGrid(swatches: GlassSwatches.appKitViews)
        }
    }

    private var accessibilityNote: some View {
        HStack(spacing: 10) {
            Image(systemName: "accessibility").foregroundStyle(.blue)
            Text("Reduce Transparency is \(reduceTransparency ? "on" : "off") and Increase Contrast is \(contrast == .increased ? "on" : "off"). Glass changes with both; turn them on to check your design.")
                .font(.callout).foregroundStyle(.secondary)
            Spacer()
            Button("Display Settings…") {
                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?Display")!)
            }
        }
    }
}

struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.caption.weight(.medium))
                Spacer()
                Text("\(Int(value)) pt").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
            }
            Slider(value: $value, in: range, step: 1).controlSize(.small)
        }
        .frame(minWidth: 160)
    }
}
