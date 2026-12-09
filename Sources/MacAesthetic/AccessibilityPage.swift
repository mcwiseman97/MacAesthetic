import AppKit
import SwiftUI

/// Hosts SwiftUI under a fixed NSAppearance, so system colours resolve as they would with a setting turned on.
struct AppearanceHost<Content: View>: NSViewRepresentable {
    let appearance: NSAppearance.Name
    @ViewBuilder let content: Content

    func makeNSView(context: Context) -> NSHostingView<Content> {
        let view = NSHostingView(rootView: content)
        view.appearance = NSAppearance(named: appearance)
        return view
    }

    func updateNSView(_ view: NSHostingView<Content>, context: Context) { view.rootView = content }
}

/// A slice of interface that leans on system colours: separators, secondary text, fills, controls.
struct ContrastSample: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Settings").font(.headline)
                Spacer()
                Text("Edited").font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            HStack {
                Image(systemName: "bell.fill").foregroundStyle(.tint)
                Text("Notifications")
                Spacer()
                Text("On").foregroundStyle(.tertiary)
            }
            Text("A secondary line explains the setting.").font(.caption).foregroundStyle(.secondary)
            HStack {
                Button("Cancel") {}
                Button("Save") {}.buttonStyle(.borderedProminent)
            }
        }
        .padding(10)
        .frame(width: 180)
        .background(.background)
    }
}

/// System colours and a bar chart, for the colour-blindness simulations.
struct PaletteSample: View {
    private let colours: [Color] = [.red, .orange, .yellow, .green, .mint, .teal, .blue, .purple, .pink]
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 3) { ForEach(colours.indices, id: \.self) { Circle().fill(colours[$0]).frame(width: 14, height: 14) } }
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array([(Color.red, 40.0), (.green, 60), (.orange, 30), (.blue, 50)].enumerated()), id: \.offset) { _, bar in
                    RoundedRectangle(cornerRadius: 3).fill(bar.0).frame(width: 16, height: bar.1)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Label("Error", systemImage: "circle.fill").foregroundStyle(.red)
                    Label("Success", systemImage: "circle.fill").foregroundStyle(.green)
                }
                .font(.caption2)
                .labelStyle(.titleAndIcon)
            }
        }
        .padding(10)
        .background(.white, in: .rect(cornerRadius: 10))
    }
}

struct ColourBlindDemo: View {
    let kind: Float
    var body: some View {
        HStack(spacing: 10) {
            PaletteSample()
            Image(systemName: "arrow.right").foregroundStyle(.secondary)
            PaletteSample().colorEffect(Shaders.library.colorblind(.float(kind)))
        }
        .environment(\.colorScheme, .light)
    }
}

struct ReduceMotionDemo: View {
    var body: some View {
        Looping(interval: 1.6, animation: .smooth(duration: 0.6)) { on in
            HStack(spacing: 30) {
                VStack(spacing: 6) {
                    ZStack {
                        if on {
                            RoundedRectangle(cornerRadius: 10).fill(.tint).frame(width: 50, height: 50).transition(.move(edge: .trailing))
                        }
                    }
                    .frame(width: 90, height: 60).clipped()
                    Text("Slides").font(.caption).foregroundStyle(.secondary)
                }
                VStack(spacing: 6) {
                    ZStack {
                        if on {
                            RoundedRectangle(cornerRadius: 10).fill(.tint).frame(width: 50, height: 50).transition(.opacity)
                        }
                    }
                    .frame(width: 90, height: 60)
                    Text("Reduce Motion: fades").font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}

struct VoiceOverRow: View {
    let symbol: String
    let reads: String
    var body: some View {
        HStack(spacing: 10) {
            Button("", systemImage: symbol) {}.labelStyle(.iconOnly).buttonBorderShape(.circle)
            Image(systemName: "speaker.wave.2.fill").foregroundStyle(.secondary).font(.caption)
            Text("“\(reads)”").font(.callout.italic())
        }
    }
}

enum AccessibilitySwatches {
    static var vision: [Swatch] {
        [
            Swatch("a11y.contrast.light", "Increase Contrast", caption: "Left as usual; right with Increase Contrast on.", height: 180,
                   background: false,
                   code: { _ in SwatchCode(swiftUI: "@Environment(\\.colorSchemeContrast) private var contrast\n\n// System colours adapt by themselves. For your own:\n.foregroundStyle(contrast == .increased ? .primary : .secondary)\n.overlay(RoundedRectangle(cornerRadius: 8)\n    .strokeBorder(.separator, lineWidth: contrast == .increased ? 1 : 0))",
                                           appKit: "NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast",
                                           uiKit: "UIAccessibility.isDarkerSystemColorsEnabled") }) {
                HStack(spacing: 12) {
                    AppearanceHost(appearance: .aqua) { ContrastSample() }.frame(width: 180, height: 160)
                    AppearanceHost(appearance: .accessibilityHighContrastAqua) { ContrastSample() }.frame(width: 180, height: 160)
                }
            },
            Swatch("a11y.contrast.dark", "Increase Contrast, Dark", height: 180, background: false,
                   code: { _ in .swiftUI("// Asset catalog colours can carry a High Contrast variant\n// for light and dark: tick High Contrast in the Attributes inspector.") }) {
                HStack(spacing: 12) {
                    AppearanceHost(appearance: .darkAqua) { ContrastSample() }.frame(width: 180, height: 160)
                    AppearanceHost(appearance: .accessibilityHighContrastDarkAqua) { ContrastSample() }.frame(width: 180, height: 160)
                }
            },
            Swatch("a11y.boldtext", "Bold Text", caption: "Regular, then with Bold Text on.", height: 90, background: false,
                   code: { _ in SwatchCode(swiftUI: "@Environment(\\.legibilityWeight) private var weight\n// .bold when Bold Text is on. System fonts follow it already.",
                                           appKit: nil, uiKit: "UIAccessibility.isBoldTextEnabled") }) {
                HStack(spacing: 24) {
                    Text("Readable text").font(.title3)
                    Text("Readable text").font(.title3).environment(\.legibilityWeight, .bold)
                }
            },
            Swatch("a11y.dynamictype", "Larger Text", caption: "Body text across the Dynamic Type sizes on iPhone.", height: 210,
                   background: false, badge: "iOS sizes",
                   code: { _ in SwatchCode(swiftUI: "Text(\"Body\").font(.body)          // scales on its own\n@ScaledMetric(relativeTo: .body) private var iconSize = 24.0\n\n// Preview a size:\n.dynamicTypeSize(.accessibility3)\n// Cap it where a layout can't grow:\n.dynamicTypeSize(...DynamicTypeSize.xxxLarge)",
                                           appKit: "// macOS: System Settings › Accessibility › Display › Text Size, per app",
                                           uiKit: "label.font = UIFont.preferredFont(forTextStyle: .body)\nlabel.adjustsFontForContentSizeCategory = true") }) {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach([("xSmall", 14.0), ("Large (default)", 17), ("xxxLarge", 23), ("AX1", 28), ("AX3", 40), ("AX5", 53)], id: \.0) { name, size in
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(name).font(.caption2).foregroundStyle(.secondary).frame(width: 86, alignment: .trailing)
                            Text("Body").font(.system(size: size))
                        }
                    }
                }
            },
            Swatch("a11y.transparency", "Reduce Transparency", caption: "Materials turn solid. Check yours still read well.",
                   height: 130, background: false,
                   code: { _ in SwatchCode(swiftUI: "@Environment(\\.accessibilityReduceTransparency) private var reduceTransparency\n\n.background(reduceTransparency ? AnyShapeStyle(.background) : AnyShapeStyle(.regularMaterial))",
                                           appKit: "NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency",
                                           uiKit: "UIAccessibility.isReduceTransparencyEnabled") }) {
                HStack(spacing: 12) {
                    ForEach([false, true], id: \.self) { solid in
                        LandscapeBackground().frame(width: 130, height: 100).clipShape(.rect(cornerRadius: 12))
                            .overlay(alignment: .bottom) {
                                Text(solid ? "Solid" : "Material").font(.caption.bold())
                                    .frame(maxWidth: .infinity).padding(8)
                                    .background(solid ? AnyShapeStyle(Color(nsColor: .windowBackgroundColor)) : AnyShapeStyle(.regularMaterial))
                            }
                            .clipShape(.rect(cornerRadius: 12))
                    }
                }
            },
            Swatch("a11y.withoutcolour", "Differentiate Without Colour", caption: "Colour alone fails some people; add a shape.",
                   height: 110, background: false,
                   code: { _ in SwatchCode(swiftUI: "@Environment(\\.accessibilityDifferentiateWithoutColor) private var withoutColour\n\nLabel(\"Failed\", systemImage: \"xmark.octagon.fill\")   // a shape as well as red",
                                           appKit: "NSWorkspace.shared.accessibilityDisplayShouldDifferentiateWithoutColor",
                                           uiKit: "UIAccessibility.shouldDifferentiateWithoutColor") }) {
                HStack(spacing: 30) {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach([("Passed", Color.green), ("Warning", .orange), ("Failed", .red)], id: \.0) { title, colour in
                            HStack { Circle().fill(colour).frame(width: 10, height: 10); Text(title) }
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Passed", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
                        Label("Warning", systemImage: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                        Label("Failed", systemImage: "xmark.octagon.fill").foregroundStyle(.red)
                    }
                }
                .fixedSize()
            },
        ]
    }

    static var colourBlindness: [Swatch] {
        [(0, "protanopia", "Protanopia", "No red cones. About 1% of men."),
         (1, "deuteranopia", "Deuteranopia", "No green cones. The most common, about 1% of men; milder forms affect 5%."),
         (2, "tritanopia", "Tritanopia", "No blue cones. Rare."),
         (3, "achromatopsia", "Achromatopsia", "No colour at all. Very rare, but the same as a greyscale printout.")].map { kind, key, title, caption in
            Swatch("a11y.cvd.\(key)", title, caption: caption, height: 120, background: false, badge: "Metal",
                   code: { _ in .swiftUI("// Simulate it on any view while you design:\nContentView()\n    .colorEffect(ShaderLibrary.colorblind(.float(\(kind))))\n\n// The .metal function applies the Machado 2009 matrix for \(key).\n// See Shaders/Effects.metal in the Mac Aesthetic repository.") }) {
                ColourBlindDemo(kind: Float(kind))
            }
        }
    }

    static var interaction: [Swatch] {
        [
            Swatch("a11y.reducemotion", "Reduce Motion", caption: "Swap movement for a fade when it's on.", height: 100,
                   background: false,
                   code: { _ in SwatchCode(swiftUI: "@Environment(\\.accessibilityReduceMotion) private var reduceMotion\n\n.transition(reduceMotion ? .opacity : .move(edge: .trailing))",
                                           appKit: "NSWorkspace.shared.accessibilityDisplayShouldReduceMotion",
                                           uiKit: "UIAccessibility.isReduceMotionEnabled") }) {
                ReduceMotionDemo()
            },
            Swatch("a11y.voiceover", "VoiceOver Labels", caption: "What VoiceOver says for icon-only buttons.", height: 110,
                   background: false,
                   code: { _ in SwatchCode(swiftUI: "Button(\"Add to Favourites\", systemImage: \"heart\") { }\n    .labelStyle(.iconOnly)   // the title is still read\n\nSlider(value: $volume)\n    .accessibilityLabel(\"Volume\")\n    .accessibilityValue(\"\\(Int(volume * 100)) percent\")\n    .accessibilityHint(\"Adjusts playback volume\")",
                                           appKit: "button.setAccessibilityLabel(\"Add to Favourites\")",
                                           uiKit: "button.accessibilityLabel = \"Add to Favourites\"") }) {
                VStack(alignment: .leading, spacing: 8) {
                    VoiceOverRow(symbol: "heart", reads: "Add to Favourites, button")
                    VoiceOverRow(symbol: "square.and.arrow.up", reads: "Share, button")
                    VoiceOverRow(symbol: "trash", reads: "Delete, button")
                }
            },
            Swatch("a11y.combine", "Combine Elements", caption: "One stop for VoiceOver instead of three.", height: 100,
                   background: false,
                   code: { _ in .swiftUI("HStack {\n    Image(systemName: \"person.crop.circle.fill\")\n    Text(\"Alex\")\n    Text(\"2 min ago\")\n}\n.accessibilityElement(children: .combine)\n// Reads: “Alex, 2 min ago”") }) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "person.crop.circle.fill").font(.title2).foregroundStyle(.tint)
                        Text("Alex").bold()
                        Text("2 min ago").foregroundStyle(.secondary)
                    }
                    .padding(6)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(.tint, lineWidth: 2))
                    Text("“Alex, 2 min ago”").font(.callout.italic()).foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
            },
            Swatch("a11y.targets", "Hit Targets", caption: "At least 28 pt on the Mac and 44 pt on iPhone, even if the icon is smaller.",
                   height: 110, background: false,
                   code: { _ in .swiftUI("Image(systemName: \"xmark\")\n    .frame(width: 28, height: 28)   // 44 on iOS\n    .contentShape(.rect)") }) {
                HStack(spacing: 24) {
                    ForEach([(28.0, "Mac"), (44.0, "iPhone")], id: \.1) { size, name in
                        VStack(spacing: 6) {
                            Image(systemName: "xmark").font(.system(size: 12, weight: .bold))
                                .frame(width: size, height: size)
                                .overlay(Rectangle().strokeBorder(.tint, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
                            Text("\(Int(size)) pt\n\(name)").font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center).fixedSize()
                        }
                    }
                }
            },
            Swatch("a11y.focus", "Keyboard Focus", caption: "Press Tab to move between the tiles.", height: 100,
                   background: false,
                   code: { _ in .swiftUI("Tile()\n    .focusable()\n    .focusEffectDisabled(false)   // keeps the system focus ring\n\n// Full Keyboard Access lets Tab reach every control.") }) {
                HStack(spacing: 10) {
                    ForEach(["One", "Two", "Three"], id: \.self) {
                        Text($0).padding(.horizontal, 14).padding(.vertical, 10)
                            .background(.fill.secondary, in: .rect(cornerRadius: 8))
                            .focusable()
                    }
                }
            },
        ]
    }
}
