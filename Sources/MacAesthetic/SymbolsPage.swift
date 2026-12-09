import AppKit
import SwiftUI

// MARK: - The symbol list

/// Every SF Symbol on this Mac, read from the lists macOS ships in CoreGlyphs: names in Apple's order,
/// categories, search keywords, the release each appeared in, and usage restrictions.
@MainActor
final class SymbolCatalog {
    static let shared = SymbolCatalog()

    private(set) var names: [String] = []
    private(set) var categories: [(key: String, icon: String)] = []
    private var members: [String: Set<String>] = [:]
    private var keywords: [String: [String]] = [:]
    private var year: [String: String] = [:]
    private var releases: [String: [String: String]] = [:]
    private var restrictions: [String: String] = [:]
    private var newestYear = ""

    /// Localised copies (".ar", ".ja", ".rtl") would fill the grid with near-duplicates.
    private static let localeSuffixes: Set<String> = [
        "ar", "hi", "rtl", "he", "ja", "th", "zh", "bn", "gu", "kn", "ko", "ml", "mni", "mr", "or", "pa", "sat", "te",
        "si", "ta", "el", "ru", "uk", "km", "my", "lo", "bo", "sr", "ka", "hy", "ne", "ur", "fa", "kk", "mn", "ky", "tg",
        "uz", "am", "vi", "tr", "pl", "cs", "sk", "hr", "hu", "ro", "bg", "az", "ckb", "ps", "sd", "ug", "yi",
    ]

    private init() {
        let dir = "/System/Library/CoreServices/CoreGlyphs.bundle/Contents/Resources/"
        func plist(_ file: String) -> Any? {
            guard let data = FileManager.default.contents(atPath: dir + file) else { return nil }
            return try? PropertyListSerialization.propertyList(from: data, format: nil)
        }
        let order = plist("symbol_order.plist") as? [String] ?? []
        let kept = order.filter { name in
            guard let last = name.split(separator: ".").last, name.contains(".") else { return true }
            return !Self.localeSuffixes.contains(String(last))
        }
        // Numbers and letters in circles (0.circle, a.square…) go last, so the grid opens on everyday symbols.
        let isIndex = { (n: String) in n.first?.isNumber == true || (n.split(separator: ".").first?.count == 1) }
        names = kept.filter { !isIndex($0) } + kept.filter(isIndex)
        let byName = plist("symbol_categories.plist") as? [String: [String]] ?? [:]
        for (name, cats) in byName { for c in cats { members[c, default: []].insert(name) } }
        keywords = plist("symbol_search.plist") as? [String: [String]] ?? [:]
        if let availability = plist("name_availability.plist") as? [String: Any] {
            year = availability["symbols"] as? [String: String] ?? [:]
            releases = availability["year_to_release"] as? [String: [String: String]] ?? [:]
            newestYear = releases.keys.compactMap { $0.split(separator: ".").first.map(String.init) }.max() ?? ""
        }
        restrictions = (NSDictionary(contentsOfFile: dir + "symbol_restrictions.strings") as? [String: String]) ?? [:]
        let all = (plist("categories.plist") as? [[String: String]] ?? []).compactMap { c -> (String, String)? in
            guard let key = c["key"], let icon = c["icon"] else { return nil }
            return (key, icon)
        }
        // Keep categories with members, plus All and What's New, which are worked out here.
        categories = all.filter { $0.0 == "all" || $0.0 == "whatsnew" || !(members[$0.0]?.isEmpty ?? true) }
            .map { (key: $0.0, icon: $0.1) }
    }

    static func title(_ key: String) -> String {
        let known = ["all": "All", "whatsnew": "What's New", "objectsandtools": "Objects & Tools",
                     "cameraandphotos": "Camera & Photos", "privacyandsecurity": "Privacy & Security",
                     "textformatting": "Text Formatting", "multicolor": "Multicolor"]
        return known[key] ?? key.capitalized
    }

    func filter(_ query: String, category: String) -> [String] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        return names.filter { name in
            let inCategory: Bool = switch category {
            case "all": true
            case "whatsnew": year[name]?.hasPrefix(newestYear) ?? false
            default: members[category]?.contains(name) ?? false
            }
            return inCategory && matches(name, q)
        }
    }

    func count(matching query: String) -> Int {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard q.count >= 2 else { return 0 }
        return names.reduce(0) { $0 + (matches($1, q) ? 1 : 0) }
    }

    private func matches(_ name: String, _ q: String) -> Bool {
        q.isEmpty || name.contains(q) || (keywords[name]?.contains { $0.contains(q) } ?? false)
    }

    /// "macOS 15.0+ · iOS 18.0+"
    func availability(_ name: String) -> String? {
        guard let y = year[name], let r = releases[y], let mac = r["macOS"], let ios = r["iOS"] else { return nil }
        return "macOS \(mac)+ · iOS \(ios)+"
    }

    func restriction(_ name: String) -> String? { restrictions[name] }
}

// MARK: - Swatches

/// Ticks every `interval` seconds so looping effects keep playing.
struct Ticking<Content: View>: View {
    var interval: Double = 1.6
    @ViewBuilder let content: (Int) -> Content
    @State private var tick = 0

    var body: some View {
        content(tick)
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(interval))
                    tick += 1
                }
            }
    }
}

enum SymbolSwatches {
    static func weight(_ m: LabModel) -> Font.Weight { weightChoices.first { $0.0 == m.symbolWeight }?.1 ?? .regular }

    static func scaleName(_ s: Image.Scale) -> String {
        switch s {
        case .small: "small"
        case .large: "large"
        default: "medium"
        }
    }

    /// The selected symbol without variant suffixes, for the Variants swatch.
    static func base(_ name: String) -> String {
        var parts = name.split(separator: ".").map(String.init)
        let variants: Set<String> = ["fill", "circle", "square", "slash", "rectangle"]
        while parts.count > 1, let last = parts.last, variants.contains(last) { parts.removeLast() }
        return parts.joined(separator: ".")
    }

    static func symbol(_ m: LabModel) -> some View {
        Image(systemName: m.symbolName)
            .font(.system(size: m.symbolSize, weight: weight(m)))
            .imageScale(m.symbolScale)
    }

    private static func swiftUI(_ m: LabModel, _ modifiers: [String]) -> String {
        (["Image(systemName: \"\(m.symbolName)\")",
          "    .font(.system(size: \(Int(m.symbolSize)), weight: .\(m.symbolWeight)))",
          "    .imageScale(.\(scaleName(m.symbolScale)))"] + modifiers.map { "    " + $0 }).joined(separator: "\n")
    }

    private static func appKit(_ m: LabModel, applying: String?, tint: String? = nil) -> String {
        var lines = ["var config = NSImage.SymbolConfiguration(pointSize: \(Int(m.symbolSize)), weight: .\(m.symbolWeight), scale: .\(scaleName(m.symbolScale)))"]
        if let applying { lines.append("config = config.applying(\(applying))") }
        lines.append("imageView.image = NSImage(systemSymbolName: \"\(m.symbolName)\", accessibilityDescription: nil)?\n    .withSymbolConfiguration(config)")
        if let tint { lines.append("imageView.contentTintColor = \(tint)") }
        return lines.joined(separator: "\n")
    }

    private static func uiKit(_ m: LabModel, applying: String?, tint: String? = nil) -> String {
        var lines = ["var config = UIImage.SymbolConfiguration(pointSize: \(Int(m.symbolSize)), weight: .\(m.symbolWeight), scale: .\(scaleName(m.symbolScale)))"]
        if let applying { lines.append("config = config.applying(\(applying))") }
        lines.append("imageView.image = UIImage(systemName: \"\(m.symbolName)\", withConfiguration: config)")
        if let tint { lines.append("imageView.tintColor = \(tint)") }
        return lines.joined(separator: "\n")
    }

    // MARK: Rendering

    static var rendering: [Swatch] {
        [
            Swatch("symbol.mono", "Monochrome", caption: "One colour for every layer.", height: 120, background: false,
                   code: { m in SwatchCode(swiftUI: swiftUI(m, [".symbolRenderingMode(.monochrome)", ".foregroundStyle(\(m.tint.swiftLiteral))"]),
                                           appKit: appKit(m, applying: nil, tint: m.tint.nsLiteral),
                                           uiKit: uiKit(m, applying: nil, tint: m.tint.uiLiteral)) }) {
                WithModel { m in symbol(m).symbolRenderingMode(.monochrome).foregroundStyle(m.tint) }
            },
            Swatch("symbol.hierarchical", "Hierarchical", caption: "One colour at stepped opacities, by layer.", height: 120,
                   background: false,
                   code: { m in SwatchCode(swiftUI: swiftUI(m, [".symbolRenderingMode(.hierarchical)", ".foregroundStyle(\(m.tint.swiftLiteral))"]),
                                           appKit: appKit(m, applying: ".init(hierarchicalColor: \(m.tint.nsLiteral))"),
                                           uiKit: uiKit(m, applying: "UIImage.SymbolConfiguration(hierarchicalColor: \(m.tint.uiLiteral))")) }) {
                WithModel { m in symbol(m).symbolRenderingMode(.hierarchical).foregroundStyle(m.tint) }
            },
            Swatch("symbol.palette", "Palette", caption: "A colour per layer: tint, second colour, gray.", height: 120,
                   background: false,
                   code: { m in SwatchCode(swiftUI: swiftUI(m, [".symbolRenderingMode(.palette)", ".foregroundStyle(\(m.tint.swiftLiteral), \(m.secondColor.swiftLiteral), .gray)"]),
                                           appKit: appKit(m, applying: ".init(paletteColors: [\(m.tint.nsLiteral), \(m.secondColor.nsLiteral), .systemGray])"),
                                           uiKit: uiKit(m, applying: "UIImage.SymbolConfiguration(paletteColors: [\(m.tint.uiLiteral), \(m.secondColor.uiLiteral), .systemGray])")) }) {
                WithModel { m in symbol(m).symbolRenderingMode(.palette).foregroundStyle(m.tint, m.secondColor, .gray) }
            },
            Swatch("symbol.multicolor", "Multicolor", caption: "The symbol's own colours, where it has them.", height: 120,
                   background: false,
                   code: { m in SwatchCode(swiftUI: swiftUI(m, [".symbolRenderingMode(.multicolor)"]),
                                           appKit: appKit(m, applying: ".preferringMulticolor()"),
                                           uiKit: uiKit(m, applying: ".preferringMulticolor()")) }) {
                WithModel { m in symbol(m).symbolRenderingMode(.multicolor) }
            },
            Swatch("symbol.gradient", "Gradient", caption: "A subtle gradient from the fill colour.", height: 120,
                   background: false, badge: "macOS 26+",
                   code: { m in .swiftUI(swiftUI(m, [".symbolColorRenderingMode(.gradient)", ".foregroundStyle(\(m.tint.swiftLiteral))"])) }) {
                WithModel { m in symbol(m).symbolColorRenderingMode(.gradient).foregroundStyle(m.tint) }
            },
        ]
    }

    // MARK: Sizing

    static var sizing: [Swatch] {
        [
            Swatch("symbol.weights", "Weights", caption: "Match the weight of the text next to it.", height: 100,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "Image(systemName: \"\(m.symbolName)\")\n    .fontWeight(.\(m.symbolWeight))",
                                           appKit: "NSImage.SymbolConfiguration(pointSize: 24, weight: .\(m.symbolWeight))",
                                           uiKit: "UIImage.SymbolConfiguration(pointSize: 24, weight: .\(m.symbolWeight))") }) {
                WithModel { m in
                    HStack(spacing: 4) {
                        ForEach(weightChoices, id: \.0) { name, w in
                            VStack(spacing: 6) {
                                Image(systemName: m.symbolName).font(.system(size: 22, weight: w)).frame(height: 30)
                                Text(name == "ultraLight" ? "ultra" : name).font(.system(size: 9)).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            },
            Swatch("symbol.scales", "Scales", caption: "Relative to the text size, without changing the text.", height: 100,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "Label(\"Title\", systemImage: \"\(m.symbolName)\")\n    .imageScale(.\(scaleName(m.symbolScale)))",
                                           appKit: "NSImage.SymbolConfiguration(scale: .\(scaleName(m.symbolScale)))",
                                           uiKit: "UIImage.SymbolConfiguration(scale: .\(scaleName(m.symbolScale)))") }) {
                WithModel { m in
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach([(Image.Scale.small, "Small"), (.medium, "Medium"), (.large, "Large")], id: \.1) { scale, name in
                            Label(name, systemImage: m.symbolName).imageScale(scale)
                        }
                    }
                }
            },
            Swatch("symbol.textstyles", "Text Styles", caption: "Symbols size with the font they sit in.", height: 100,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "Image(systemName: \"\(m.symbolName)\")\n    .font(.title)",
                                           appKit: "NSImage.SymbolConfiguration(textStyle: .title1)",
                                           uiKit: "UIImage.SymbolConfiguration(textStyle: .title1)") }) {
                WithModel { m in
                    HStack(alignment: .lastTextBaseline, spacing: 14) {
                        ForEach([(Font.caption, "caption"), (.body, "body"), (.title2, "title2"), (.largeTitle, "largeTitle")], id: \.1) { font, name in
                            VStack(spacing: 6) {
                                Image(systemName: m.symbolName).font(font)
                                Text(name).font(.system(size: 9)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            },
        ]
    }

    // MARK: Variants

    static var variants: [Swatch] {
        let list: [(String, SymbolVariants)] = [("none", .none), ("fill", .fill), ("circle", .circle), ("circle.fill", .circle.fill),
                                                ("square", .square), ("square.fill", .square.fill), ("slash", .slash), ("rectangle", .rectangle)]
        return [
            Swatch("symbol.variants", "Variants", caption: "Where a variant doesn't exist, the base symbol shows.", height: 130,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "Image(systemName: \"\(base(m.symbolName))\")\n    .symbolVariant(.circle.fill)\n// same as Image(systemName: \"\(base(m.symbolName)).circle.fill\")",
                                           appKit: "NSImage(systemSymbolName: \"\(base(m.symbolName)).circle.fill\", accessibilityDescription: nil)",
                                           uiKit: "UIImage(systemName: \"\(base(m.symbolName)).circle.fill\")") }) {
                WithModel { m in
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 4), spacing: 8) {
                        ForEach(list, id: \.0) { name, variant in
                            VStack(spacing: 4) {
                                Image(systemName: base(m.symbolName)).symbolVariant(variant).font(.title2).foregroundStyle(.tint)
                                    .frame(height: 26)
                                Text(".\(name)").font(.system(size: 9).monospaced()).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            },
        ]
    }

    // MARK: Variable values

    static var variable: [Swatch] {
        [
            Swatch("symbol.variable", "Variable Value", caption: "Layers light up as the value rises.", height: 110,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "Image(systemName: \"\(m.variableSymbol)\", variableValue: \(String(format: "%.2g", m.variableValue)))",
                                           appKit: "NSImage(systemSymbolName: \"\(m.variableSymbol)\", variableValue: \(String(format: "%.2g", m.variableValue)), accessibilityDescription: nil)",
                                           uiKit: "UIImage(systemName: \"\(m.variableSymbol)\", variableValue: \(String(format: "%.2g", m.variableValue)))") }) {
                WithModel { m in
                    Image(systemName: m.variableSymbol, variableValue: m.variableValue).font(.system(size: 48)).foregroundStyle(.tint)
                }
            },
            Swatch("symbol.variable.draw", "Variable Draw", caption: "The value draws the path along, instead of colouring layers.",
                   height: 110, background: false, badge: "macOS 26+",
                   code: { m in .swiftUI("Image(systemName: \"\(m.variableSymbol)\", variableValue: \(String(format: "%.2g", m.variableValue)))\n    .symbolVariableValueMode(.draw)") }) {
                WithModel { m in
                    Image(systemName: m.variableSymbol, variableValue: m.variableValue).symbolVariableValueMode(.draw)
                        .font(.system(size: 48)).foregroundStyle(.tint)
                }
            },
            Swatch("symbol.variable.steps", "Steps", caption: "0, 0.25, 0.5, 0.75 and 1.", height: 110, background: false,
                   code: { m in .swiftUI("ForEach([0, 0.25, 0.5, 0.75, 1.0], id: \\.self) { value in\n    Image(systemName: \"\(m.variableSymbol)\", variableValue: value)\n}") }) {
                WithModel { m in
                    HStack(spacing: 12) {
                        ForEach([0, 0.25, 0.5, 0.75, 1.0], id: \.self) { v in
                            Image(systemName: m.variableSymbol, variableValue: v).font(.title).foregroundStyle(.tint)
                        }
                    }
                }
            },
        ]
    }

    // MARK: Effects

    private static func effect<V: View>(_ id: String, _ title: String, caption: String, badge: String? = nil,
                                        swiftUI: String, appKit: String?, uiKit: String?,
                                        @ViewBuilder _ preview: @escaping (Int) -> V) -> Swatch {
        Swatch("symbol.effect.\(id)", title, caption: caption, height: 100, background: false, badge: badge,
               code: { _ in SwatchCode(swiftUI: swiftUI, appKit: appKit, uiKit: uiKit) }) {
            Ticking { tick in preview(tick).font(.system(size: 44)).foregroundStyle(.tint) }
        }
    }

    static var effects: [Swatch] {
        [
            effect("bounce", "Bounce", caption: "A quick hop when something happens.",
                   swiftUI: "Image(systemName: \"bell.fill\")\n    .symbolEffect(.bounce, value: count)",
                   appKit: "imageView.addSymbolEffect(.bounce)", uiKit: "imageView.addSymbolEffect(.bounce)") { tick in
                Image(systemName: "bell.fill").symbolEffect(.bounce, value: tick)
            },
            effect("bylayer", "Bounce by Layer", caption: "Layers move one after another.",
                   swiftUI: "Image(systemName: \"cloud.sun.rain.fill\")\n    .symbolEffect(.bounce.byLayer, value: count)",
                   appKit: "imageView.addSymbolEffect(.bounce.byLayer)", uiKit: "imageView.addSymbolEffect(.bounce.byLayer)") { tick in
                Image(systemName: "cloud.sun.rain.fill").symbolRenderingMode(.multicolor).symbolEffect(.bounce.byLayer, value: tick)
            },
            effect("pulse", "Pulse", caption: "Fades in and out while something is in progress.",
                   swiftUI: "Image(systemName: \"heart.fill\")\n    .symbolEffect(.pulse)",
                   appKit: "imageView.addSymbolEffect(.pulse)", uiKit: "imageView.addSymbolEffect(.pulse)") { _ in
                Image(systemName: "heart.fill").symbolEffect(.pulse)
            },
            effect("variablecolor", "Variable Color", caption: "Steps through the layers, for searching or connecting.",
                   swiftUI: "Image(systemName: \"wifi\")\n    .symbolEffect(.variableColor.iterative.reversing)",
                   appKit: "imageView.addSymbolEffect(.variableColor.iterative.reversing)",
                   uiKit: "imageView.addSymbolEffect(.variableColor.iterative.reversing)") { _ in
                Image(systemName: "wifi").symbolEffect(.variableColor.iterative.reversing)
            },
            effect("scale", "Scale", caption: "Grows while active, such as when recording.",
                   swiftUI: "Image(systemName: \"mic.fill\")\n    .symbolEffect(.scale.up, isActive: isRecording)",
                   appKit: "imageView.addSymbolEffect(.scale.up)\nimageView.removeSymbolEffect(ofType: .scale.up)",
                   uiKit: "imageView.addSymbolEffect(.scale.up)\nimageView.removeSymbolEffect(ofType: .scale.up)") { tick in
                Image(systemName: "mic.fill").symbolEffect(.scale.up, isActive: tick % 2 == 1)
            },
            effect("wiggle", "Wiggle", caption: "Draws attention without moving away.", badge: "macOS 15+",
                   swiftUI: "Image(systemName: \"bell.fill\")\n    .symbolEffect(.wiggle, value: count)",
                   appKit: "imageView.addSymbolEffect(.wiggle)", uiKit: "imageView.addSymbolEffect(.wiggle)") { tick in
                Image(systemName: "bell.fill").symbolEffect(.wiggle, value: tick)
            },
            effect("breathe", "Breathe", caption: "A slow swell, for something that's live.", badge: "macOS 15+",
                   swiftUI: "Image(systemName: \"heart.fill\")\n    .symbolEffect(.breathe)",
                   appKit: "imageView.addSymbolEffect(.breathe)", uiKit: "imageView.addSymbolEffect(.breathe)") { _ in
                Image(systemName: "heart.fill").symbolEffect(.breathe)
            },
            effect("rotate", "Rotate", caption: "Spins the parts made to turn.", badge: "macOS 15+",
                   swiftUI: "Image(systemName: \"fan.fill\")\n    .symbolEffect(.rotate)",
                   appKit: "imageView.addSymbolEffect(.rotate)", uiKit: "imageView.addSymbolEffect(.rotate)") { _ in
                Image(systemName: "fan.fill").symbolEffect(.rotate)
            },
            effect("disappear", "Appear & Disappear", caption: "Shows and hides in place.",
                   swiftUI: "Image(systemName: \"star.fill\")\n    .symbolEffect(.disappear, isActive: isHidden)",
                   appKit: "imageView.addSymbolEffect(.disappear)\nimageView.addSymbolEffect(.appear)",
                   uiKit: "imageView.addSymbolEffect(.disappear)\nimageView.addSymbolEffect(.appear)") { tick in
                Image(systemName: "star.fill").symbolEffect(.disappear, isActive: tick % 2 == 1)
            },
            effect("replace", "Replace", caption: "Swaps one symbol for another.",
                   swiftUI: "Image(systemName: isPlaying ? \"pause.fill\" : \"play.fill\")\n    .contentTransition(.symbolEffect(.replace))",
                   appKit: "imageView.setSymbolImage(NSImage(systemSymbolName: \"pause.fill\", accessibilityDescription: nil)!,\n                         contentTransition: .replace)",
                   uiKit: "imageView.setSymbolImage(UIImage(systemName: \"pause.fill\")!, contentTransition: .replace)") { tick in
                Image(systemName: tick % 2 == 0 ? "play.fill" : "pause.fill").contentTransition(.symbolEffect(.replace))
            },
            effect("magic", "Magic Replace", caption: "Morphs shared parts, such as adding a slash.", badge: "macOS 15+",
                   swiftUI: "Image(systemName: isMuted ? \"bell.slash\" : \"bell\")\n    .contentTransition(.symbolEffect(.replace.magic(fallback: .downUp.byLayer)))",
                   appKit: "imageView.setSymbolImage(NSImage(systemSymbolName: \"bell.slash\", accessibilityDescription: nil)!,\n                         contentTransition: .replace.magic(fallback: .downUp.byLayer))",
                   uiKit: "imageView.setSymbolImage(UIImage(systemName: \"bell.slash\")!,\n                         contentTransition: .replace.magic(fallback: .downUp.byLayer))") { tick in
                Image(systemName: tick % 2 == 0 ? "bell" : "bell.slash")
                    .contentTransition(.symbolEffect(.replace.magic(fallback: .downUp.byLayer)))
            },
            effect("drawon", "Draw On", caption: "Draws the symbol stroke by stroke.", badge: "macOS 26+",
                   swiftUI: "Image(systemName: \"signature\")\n    .symbolEffect(.drawOn, isActive: isHidden)",
                   appKit: "imageView.addSymbolEffect(.drawOn)", uiKit: "imageView.addSymbolEffect(.drawOn)") { tick in
                Image(systemName: "signature").symbolEffect(.drawOn, isActive: tick % 2 == 1)
            },
            effect("drawoff", "Draw Off", caption: "Erases it the same way.", badge: "macOS 26+",
                   swiftUI: "Image(systemName: \"checkmark.circle\")\n    .symbolEffect(.drawOff, isActive: isHidden)",
                   appKit: "imageView.addSymbolEffect(.drawOff)", uiKit: "imageView.addSymbolEffect(.drawOff)") { tick in
                Image(systemName: "checkmark.circle").symbolEffect(.drawOff, isActive: tick % 2 == 1)
            },
        ]
    }

    // MARK: In text

    static var inText: [Swatch] {
        [
            Swatch("symbol.inline", "Inline in Text", caption: "Sits on the baseline and scales with the font.", height: 90,
                   background: false,
                   code: { _ in SwatchCode(
                       swiftUI: "Text(\"Saved to \\(Image(systemName: \"icloud.and.arrow.up\")) iCloud\")",
                       appKit: "let attachment = NSTextAttachment()\nattachment.image = NSImage(systemSymbolName: \"icloud.and.arrow.up\", accessibilityDescription: nil)\nlet text = NSMutableAttributedString(string: \"Saved to \")\ntext.append(NSAttributedString(attachment: attachment))\ntext.append(NSAttributedString(string: \" iCloud\"))",
                       uiKit: "let attachment = NSTextAttachment(image: UIImage(systemName: \"icloud.and.arrow.up\")!)\nlet text = NSMutableAttributedString(string: \"Saved to \")\ntext.append(NSAttributedString(attachment: attachment))\ntext.append(NSAttributedString(string: \" iCloud\"))") }) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Saved to \(Image(systemName: "icloud.and.arrow.up")) iCloud").font(.body)
                    Text("Saved to \(Image(systemName: "icloud.and.arrow.up")) iCloud").font(.title2.weight(.semibold))
                }
            },
            Swatch("symbol.labels", "Label Styles", caption: "One Label, shown three ways.", height: 90, background: false,
                   code: { _ in .swiftUI("Label(\"Share\", systemImage: \"square.and.arrow.up\")\n    .labelStyle(.titleAndIcon)   // .iconOnly, .titleOnly") }) {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Share", systemImage: "square.and.arrow.up").labelStyle(.titleAndIcon)
                    Label("Share", systemImage: "square.and.arrow.up").labelStyle(.iconOnly)
                    Label("Share", systemImage: "square.and.arrow.up").labelStyle(.titleOnly)
                }
            },
            Swatch("symbol.badge", "Badged Symbol", caption: "Palette colours the badge separately.", height: 90,
                   background: false,
                   code: { _ in SwatchCode(
                       swiftUI: "Image(systemName: \"bell.badge\")\n    .symbolRenderingMode(.palette)\n    .foregroundStyle(.red, .primary)",
                       appKit: "NSImage(systemSymbolName: \"bell.badge\", accessibilityDescription: nil)?\n    .withSymbolConfiguration(.init(paletteColors: [.systemRed, .labelColor]))",
                       uiKit: "UIImage(systemName: \"bell.badge\", withConfiguration:\n    UIImage.SymbolConfiguration(paletteColors: [.systemRed, .label]))") }) {
                Image(systemName: "bell.badge").symbolRenderingMode(.palette).foregroundStyle(.red, .primary).font(.system(size: 40))
            },
        ]
    }
}

// MARK: - Page

struct SymbolsPage: View {
    @Environment(LabModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            SymbolBrowser()

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 16) {
                    TextField("Symbol name", text: $model.symbolName)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 220)
                        .overlay(alignment: .trailing) {
                            if NSImage(systemSymbolName: model.symbolName, accessibilityDescription: nil) == nil {
                                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange).padding(.trailing, 6)
                                    .help("No symbol has this name")
                            }
                        }
                    Picker("Weight", selection: $model.symbolWeight) {
                        ForEach(weightChoices, id: \.0) { Text($0.0.capitalized).tag($0.0) }
                    }
                    .fixedSize()
                    Picker("Scale", selection: $model.symbolScale) {
                        Text("Small").tag(Image.Scale.small)
                        Text("Medium").tag(Image.Scale.medium)
                        Text("Large").tag(Image.Scale.large)
                    }
                    .pickerStyle(.segmented)
                    .fixedSize()
                    LabeledSlider(title: "Size", value: $model.symbolSize, range: 12...96)
                }
                HStack(spacing: 16) {
                    Picker("Variable symbol", selection: $model.variableSymbol) {
                        ForEach(["wifi", "speaker.wave.3.fill", "cellularbars", "chart.bar.fill", "waveform", "slowmo"], id: \.self) {
                            Label($0, systemImage: $0).tag($0)
                        }
                    }
                    .fixedSize()
                    Text("Value").font(.callout)
                    Slider(value: $model.variableValue, in: 0...1).frame(maxWidth: 220)
                    Text(String(format: "%.2f", model.variableValue)).font(.callout.monospacedDigit()).foregroundStyle(.secondary)
                    Spacer()
                }
            }
            .padding(12)
            .background(.background.secondary, in: .rect(cornerRadius: 12))

            CatalogSections(section: .symbols)
        }
    }
}

/// Every symbol on this Mac, by category, with search. Clicking one shows it in every swatch below.
struct SymbolBrowser: View {
    @Environment(LabModel.self) private var model
    @State private var category = "all"
    private let catalog = SymbolCatalog.shared

    var body: some View {
        @Bindable var model = model
        let list = catalog.filter(model.symbolQuery, category: category)
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Picker("Category", selection: $category) {
                    ForEach(catalog.categories, id: \.key) { c in
                        Label(SymbolCatalog.title(c.key), systemImage: c.icon).tag(c.key)
                    }
                }
                .fixedSize()
                TextField("Filter symbols", text: $model.symbolQuery)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 220)
                Text("\(list.count) symbols").font(.callout.monospacedDigit()).foregroundStyle(.secondary)
                Spacer()
                SymbolDetail(name: model.symbolName)
            }
            if catalog.names.isEmpty {
                ContentUnavailableView("Symbol List Unavailable", systemImage: "questionmark.square.dashed",
                                       description: Text("This Mac's list of symbols couldn't be read. Type a symbol name below."))
                    .frame(height: 200)
            } else if list.isEmpty {
                ContentUnavailableView.search(text: model.symbolQuery).frame(height: 200)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 6)], spacing: 6) {
                        ForEach(list, id: \.self) { name in
                            SymbolCell(name: name, selected: name == model.symbolName)
                        }
                    }
                    .padding(8)
                }
                .frame(height: 280)
                .background(.background.secondary, in: .rect(cornerRadius: 12))
            }
        }
    }
}

struct SymbolCell: View {
    @Environment(LabModel.self) private var model
    let name: String
    let selected: Bool

    var body: some View {
        Button {
            model.symbolName = name
        } label: {
            VStack(spacing: 6) {
                Image(systemName: name).font(.system(size: 22)).frame(height: 30)
                Text(name).font(.system(size: 9)).foregroundStyle(.secondary)
                    .lineLimit(2).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .padding(4)
            .background(selected ? AnyShapeStyle(.tint.opacity(0.22)) : AnyShapeStyle(.clear), in: .rect(cornerRadius: 8))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .help(name)
        .contextMenu {
            Button("Copy Name") { model.copy(name, label: "name") }
            Button("Copy SwiftUI") { model.copy("Image(systemName: \"\(name)\")", label: "SwiftUI") }
            Button("Copy AppKit") { model.copy("NSImage(systemSymbolName: \"\(name)\", accessibilityDescription: nil)", label: "AppKit") }
            Button("Copy UIKit") { model.copy("UIImage(systemName: \"\(name)\")", label: "UIKit") }
        }
    }
}

/// The selected symbol's name, availability and any usage restriction.
struct SymbolDetail: View {
    @Environment(LabModel.self) private var model
    let name: String

    var body: some View {
        let catalog = SymbolCatalog.shared
        HStack(spacing: 8) {
            Image(systemName: name).foregroundStyle(.tint)
            Text(name).font(.callout.monospaced()).lineLimit(1).truncationMode(.middle).textSelection(.enabled)
            if let a = catalog.availability(name) {
                Text(a).font(.caption).foregroundStyle(.secondary)
            }
            if let r = catalog.restriction(name) {
                Image(systemName: "exclamationmark.shield").foregroundStyle(.orange).help(r)
            }
            Button("Copy", systemImage: "doc.on.doc") { model.copy(name, label: "name") }
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("Copy the symbol name")
        }
    }
}
