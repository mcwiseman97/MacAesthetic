import AppKit
import SwiftUI
import UniformTypeIdentifiers

/// The four appearances a system colour resolves in.
/// Light and Dark always. AppKit can't create the high-contrast appearances on demand, so when
/// Increase Contrast is on we add this Mac's own (high-contrast) appearance as a third column.
var colorAppearances: [(String, NSAppearance)] {
    var list: [(String, NSAppearance)] = [("Light", NSAppearance(named: .aqua)!), ("Dark", NSAppearance(named: .darkAqua)!)]
    if NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast {
        let current = NSApp.effectiveAppearance
        let dark = current.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        list.append((dark ? "Dark HC" : "Light HC", current))
    }
    return list
}

func resolved(_ color: NSColor, in appearance: NSAppearance) -> Color {
    var out = Color.clear
    appearance.performAsCurrentDrawingAppearance {
        if let c = color.usingColorSpace(.sRGB) { out = Color(nsColor: c) }
    }
    return out
}

/// A colour chip per appearance with its hex value.
struct AppearanceChips: View {
    let color: NSColor
    var body: some View {
        HStack(spacing: 6) {
            ForEach(colorAppearances, id: \.0) { title, name in
                VStack(spacing: 3) {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(resolved(color, in: name))
                        .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(.separator))
                        .frame(height: 40)
                    Text(title).font(.system(size: 9, weight: .medium)).foregroundStyle(.secondary)
                    Text(LabModel.hex(color, in: name)).font(.system(size: 9).monospaced()).foregroundStyle(.tertiary)
                        .textSelection(.enabled)
                }
            }
        }
    }
}

enum ColorSwatches {
    static let system: [(String, NSColor, String)] = [
        ("red", .systemRed, "systemRed"), ("orange", .systemOrange, "systemOrange"),
        ("yellow", .systemYellow, "systemYellow"), ("green", .systemGreen, "systemGreen"),
        ("mint", .systemMint, "systemMint"), ("teal", .systemTeal, "systemTeal"), ("cyan", .systemCyan, "systemCyan"),
        ("blue", .systemBlue, "systemBlue"), ("indigo", .systemIndigo, "systemIndigo"),
        ("purple", .systemPurple, "systemPurple"), ("pink", .systemPink, "systemPink"),
        ("brown", .systemBrown, "systemBrown"), ("gray", .systemGray, "systemGray"),
    ]

    /// AppKit semantic colours, with the UIKit name where one exists.
    static let semantic: [(String, NSColor, String?)] = [
        ("labelColor", .labelColor, "label"), ("secondaryLabelColor", .secondaryLabelColor, "secondaryLabel"),
        ("tertiaryLabelColor", .tertiaryLabelColor, "tertiaryLabel"),
        ("quaternaryLabelColor", .quaternaryLabelColor, "quaternaryLabel"),
        ("placeholderTextColor", .placeholderTextColor, "placeholderText"), ("linkColor", .linkColor, "link"),
        ("controlAccentColor", .controlAccentColor, "tintColor"), ("controlColor", .controlColor, nil),
        ("controlBackgroundColor", .controlBackgroundColor, "secondarySystemBackground"),
        ("windowBackgroundColor", .windowBackgroundColor, "systemBackground"),
        ("underPageBackgroundColor", .underPageBackgroundColor, nil),
        ("textBackgroundColor", .textBackgroundColor, "systemBackground"),
        ("selectedContentBackgroundColor", .selectedContentBackgroundColor, nil),
        ("unemphasizedSelectedContentBackgroundColor", .unemphasizedSelectedContentBackgroundColor, nil),
        ("separatorColor", .separatorColor, "separator"), ("gridColor", .gridColor, nil),
        ("findHighlightColor", .findHighlightColor, nil),
        ("systemFill", .systemFill, "systemFill"), ("secondarySystemFill", .secondarySystemFill, "secondarySystemFill"),
        ("tertiarySystemFill", .tertiarySystemFill, "tertiarySystemFill"),
        ("quaternarySystemFill", .quaternarySystemFill, "quaternarySystemFill"),
    ]

    static var systemSwatches: [Swatch] {
        system.map { name, ns, nsName in
            Swatch("color.\(name)", name.capitalized, caption: ".\(name)", height: 96, background: false,
                   code: { _ in SwatchCode(swiftUI: "Color.\(name)", appKit: "NSColor.\(nsName)", uiKit: "UIColor.\(nsName)") }) {
                AppearanceChips(color: ns)
            }
        }
    }

    static var semanticSwatches: [Swatch] {
        semantic.map { name, ns, ui in
            let short = name.replacingOccurrences(of: "Color", with: "")
            return Swatch("semantic.\(name)", short, caption: ui.map { "UIKit: .\($0)" } ?? "AppKit only",
                          height: 96, background: false,
                          code: { _ in SwatchCode(swiftUI: "Color(nsColor: .\(name))", appKit: "NSColor.\(name)",
                                                  uiKit: ui.map { "UIColor.\($0)" }) }) {
                AppearanceChips(color: ns)
            }
        }
    }

    static var hierarchical: [Swatch] {
        [Swatch("style.hierarchy", "Hierarchical Styles", caption: "Foreground levels that adapt to any background.",
                height: 150, code: { _ in .swiftUI("Text(\"Title\").foregroundStyle(.primary)\nText(\"Detail\").foregroundStyle(.secondary)\nText(\"Note\").foregroundStyle(.tertiary)") }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(".primary").foregroundStyle(.primary)
                Text(".secondary").foregroundStyle(.secondary)
                Text(".tertiary").foregroundStyle(.tertiary)
                Text(".quaternary").foregroundStyle(.quaternary)
                Text(".quinary").foregroundStyle(.quinary)
            }
            .font(.callout.weight(.semibold))
            .padding(12)
            .background(.regularMaterial, in: .rect(cornerRadius: 10))
        }]
    }
}

struct ColorsPage: View {
    @Environment(LabModel.self) private var model
    @State private var assets: [AssetColor] = []
    @State private var assetSource = ""

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Text("Gradients, meshes and palettes use the toolbar tint and a second colour.")
                    .font(.callout).foregroundStyle(.secondary)
                Spacer()
                ColorPicker("Second Colour", selection: $model.secondColor, supportsOpacity: false)
                Button("Swap", systemImage: "arrow.left.arrow.right") {
                    (model.tint, model.secondColor) = (model.secondColor, model.tint)
                }
                .help("Swap the tint and the second colour")
            }
            .padding(12)
            .background(.background.secondary, in: .rect(cornerRadius: 12))
            CatalogSections(section: .colors)
            PageSection(title: "Your Asset Catalog", note: assetSource.isEmpty ? "Colours from a project's .xcassets." : assetSource) {
                Button("Open Asset Catalog…", systemImage: "folder") { openCatalog() }
            }
            if assets.isEmpty {
                Text("Choose an Assets.xcassets folder to see its colour sets in light and dark.")
                    .font(.callout).foregroundStyle(.secondary)
            } else {
                SwatchGrid(swatches: assets.map(\.swatch), minWidth: 260)
            }
        }
    }

    private func openCatalog() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.treatsFilePackagesAsDirectories = true
        panel.message = "Choose an .xcassets folder"
        panel.directoryURL = URL(fileURLWithPath: NSHomeDirectory() + "/Developer")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        assets = AssetColor.load(from: url)
        assetSource = "\(assets.count) colours in \(url.deletingLastPathComponent().lastPathComponent)/\(url.lastPathComponent)"
    }
}

/// A colour set from an asset catalog: one value per appearance.
struct AssetColor {
    let name: String
    let light: Color
    let dark: Color?

    var swatch: Swatch {
        let name = name, light = light, dark = dark
        return Swatch("asset.\(name)", name, height: 80, background: false,
                      code: { _ in SwatchCode(swiftUI: "Color(\"\(name)\")", appKit: "NSColor(named: \"\(name)\")",
                                              uiKit: "UIColor(named: \"\(name)\")") }) {
            HStack(spacing: 6) {
                chip(light, "Any")
                if let dark { chip(dark, "Dark") }
            }
        }
    }

    private func chip(_ c: Color, _ title: String) -> some View {
        VStack(spacing: 3) {
            RoundedRectangle(cornerRadius: 7).fill(c).overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(.separator))
                .frame(height: 44)
            Text(title).font(.system(size: 9, weight: .medium)).foregroundStyle(.secondary)
        }
    }

    static func load(from catalog: URL) -> [AssetColor] {
        guard let walker = FileManager.default.enumerator(at: catalog, includingPropertiesForKeys: nil) else { return [] }
        var out: [AssetColor] = []
        for case let url as URL in walker where url.pathExtension == "colorset" {
            guard let data = try? Data(contentsOf: url.appendingPathComponent("Contents.json")),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let colors = json["colors"] as? [[String: Any]] else { continue }
            var light: Color?, dark: Color?
            for entry in colors {
                guard let c = entry["color"] as? [String: Any], let color = parse(c) else { continue }
                let appearances = entry["appearances"] as? [[String: String]] ?? []
                if appearances.contains(where: { $0["value"] == "dark" }) { dark = color }
                else if appearances.isEmpty { light = color }
            }
            if let light { out.append(AssetColor(name: url.deletingPathExtension().lastPathComponent, light: light, dark: dark)) }
        }
        return out.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// Components may be "0.5", "128" or "0x80"; colour spaces sRGB, Display P3 or grey.
    static func parse(_ c: [String: Any]) -> Color? {
        if let platform = c["platform"] as? String, let reference = c["reference"] as? String {
            _ = platform
            return Color(nsColor: NSColor(named: reference) ?? .gray)
        }
        guard let comps = c["components"] as? [String: String] else { return nil }
        func value(_ key: String) -> Double? {
            guard let s = comps[key] else { return nil }
            if s.hasPrefix("0x"), let v = Int(s.dropFirst(2), radix: 16) { return Double(v) / 255 }
            if let v = Double(s) { return s.contains(".") ? v : (v > 1 ? v / 255 : v) }
            return nil
        }
        let alpha = value("alpha") ?? 1
        if let white = value("white") { return Color(white: white, opacity: alpha) }
        guard let r = value("red"), let g = value("green"), let b = value("blue") else { return nil }
        let space: Color.RGBColorSpace = (c["color-space"] as? String) == "display-p3" ? .displayP3 : .sRGB
        return Color(space, red: r, green: g, blue: b, opacity: alpha)
    }
}

// MARK: - Contrast

struct ContrastPage: View {
    @State private var foreground = Color(nsColor: .labelColor)
    @State private var background = Color(nsColor: .windowBackgroundColor)

    var body: some View {
        let ratio = Self.ratio(foreground, background)
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 20) {
                ColorPicker("Text", selection: $foreground, supportsOpacity: false)
                ColorPicker("Background", selection: $background, supportsOpacity: false)
                Button("Swap", systemImage: "arrow.left.arrow.right") { swap(&foreground, &background) }
                Spacer()
            }
            HStack(alignment: .top, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Large Title").font(.largeTitle.bold())
                    Text("Headline text for a section").font(.headline)
                    Text("Body text people read for a while needs the most contrast of anything in your interface.")
                        .font(.body)
                    Text("Caption · 11 pt").font(.caption)
                    HStack {
                        Image(systemName: "star.fill"); Image(systemName: "bell.fill"); Image(systemName: "gearshape.fill")
                    }
                    .font(.title2)
                }
                .foregroundStyle(foreground)
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(background, in: .rect(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.separator))

                VStack(alignment: .leading, spacing: 10) {
                    Text(String(format: "%.2f : 1", ratio)).font(.system(size: 40, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    Text("Contrast ratio (WCAG 2)").font(.callout).foregroundStyle(.secondary)
                    Divider()
                    grade("Body text, AA", ratio >= 4.5, "4.5 : 1")
                    grade("Large text, AA", ratio >= 3, "3 : 1  (18 pt, or 14 pt bold)")
                    grade("Body text, AAA", ratio >= 7, "7 : 1")
                    grade("Large text, AAA", ratio >= 4.5, "4.5 : 1")
                    grade("Icons and controls", ratio >= 3, "3 : 1")
                }
                .frame(width: 280)
            }
            Text("Apple recommends at least 4.5 : 1 for text, and checking with Increase Contrast turned on.")
                .font(.callout).foregroundStyle(.secondary)
        }
    }

    private func grade(_ title: String, _ pass: Bool, _ need: String) -> some View {
        HStack {
            Image(systemName: pass ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(pass ? .green : .red)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.callout.weight(.medium))
                Text(need).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    static func luminance(_ color: Color) -> Double {
        guard let c = NSColor(color).usingColorSpace(.sRGB) else { return 0 }
        func channel(_ v: CGFloat) -> Double {
            let v = Double(v)
            return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel(c.redComponent) + 0.7152 * channel(c.greenComponent) + 0.0722 * channel(c.blueComponent)
    }

    static func ratio(_ a: Color, _ b: Color) -> Double {
        let l1 = luminance(a), l2 = luminance(b)
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }
}
