import AppKit
import SwiftUI

struct TextStyleInfo: Identifiable {
    let id: String
    let style: Font.TextStyle
    let appKit: NSFont.TextStyle
    let uiKit: String
    /// iOS point size and weight at the default (Large) Dynamic Type size, from Apple's HIG.
    let iOS: (Int, String)

    static let all: [TextStyleInfo] = [
        .init(id: "largeTitle", style: .largeTitle, appKit: .largeTitle, uiKit: "largeTitle", iOS: (34, "Regular")),
        .init(id: "title", style: .title, appKit: .title1, uiKit: "title1", iOS: (28, "Regular")),
        .init(id: "title2", style: .title2, appKit: .title2, uiKit: "title2", iOS: (22, "Regular")),
        .init(id: "title3", style: .title3, appKit: .title3, uiKit: "title3", iOS: (20, "Regular")),
        .init(id: "headline", style: .headline, appKit: .headline, uiKit: "headline", iOS: (17, "Semibold")),
        .init(id: "body", style: .body, appKit: .body, uiKit: "body", iOS: (17, "Regular")),
        .init(id: "callout", style: .callout, appKit: .callout, uiKit: "callout", iOS: (16, "Regular")),
        .init(id: "subheadline", style: .subheadline, appKit: .subheadline, uiKit: "subheadline", iOS: (15, "Regular")),
        .init(id: "footnote", style: .footnote, appKit: .footnote, uiKit: "footnote", iOS: (13, "Regular")),
        .init(id: "caption", style: .caption, appKit: .caption1, uiKit: "caption1", iOS: (12, "Regular")),
        .init(id: "caption2", style: .caption2, appKit: .caption2, uiKit: "caption2", iOS: (11, "Regular")),
    ]

    /// The size and weight macOS gives this style right now.
    var macOS: (Double, String) {
        let font = NSFont.preferredFont(forTextStyle: appKit)
        let traits = font.fontDescriptor.object(forKey: .traits) as? [NSFontDescriptor.TraitKey: Any]
        let weight = (traits?[.weight] as? Double) ?? 0
        return (font.pointSize, weightName(weight))
    }

    private func weightName(_ w: Double) -> String {
        switch w {
        case ..<(-0.5): "Ultralight"
        case ..<(-0.3): "Thin"
        case ..<(-0.1): "Light"
        case ..<0.1: "Regular"
        case ..<0.27: "Medium"
        case ..<0.35: "Semibold"
        case ..<0.5: "Bold"
        case ..<0.6: "Heavy"
        default: "Black"
        }
    }
}

enum FontDesignChoice: String, CaseIterable, Identifiable {
    case `default`, rounded, serif, monospaced
    var id: String { rawValue }
    var design: Font.Design {
        switch self {
        case .default: .default
        case .rounded: .rounded
        case .serif: .serif
        case .monospaced: .monospaced
        }
    }
}

enum FontWidthChoice: String, CaseIterable, Identifiable {
    case compressed, condensed, standard, expanded
    var id: String { rawValue }
    var width: Font.Width {
        switch self {
        case .compressed: .compressed
        case .condensed: .condensed
        case .standard: .standard
        case .expanded: .expanded
        }
    }
}

let weightChoices: [(String, Font.Weight)] = [
    ("ultraLight", .ultraLight), ("thin", .thin), ("light", .light), ("regular", .regular), ("medium", .medium),
    ("semibold", .semibold), ("bold", .bold), ("heavy", .heavy), ("black", .black),
]

struct TypographyPage: View {
    @Environment(LabModel.self) private var model
    @State private var design: FontDesignChoice = .default
    @State private var width: FontWidthChoice = .standard
    @State private var weight = "style"

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 16) {
                TextField("Sample text", text: $model.sampleText).textFieldStyle(.roundedBorder)
                Picker("Design", selection: $design) {
                    ForEach(FontDesignChoice.allCases) { Text($0.rawValue.capitalized).tag($0) }
                }.fixedSize()
                Picker("Width", selection: $width) {
                    ForEach(FontWidthChoice.allCases) { Text($0.rawValue.capitalized).tag($0) }
                }.fixedSize()
                Picker("Weight", selection: $weight) {
                    Text("Style default").tag("style")
                    Divider()
                    ForEach(weightChoices, id: \.0) { Text($0.0.capitalized).tag($0.0) }
                }.fixedSize()
            }

            PageSection(title: "Text Styles",
                        note: "macOS sizes are what this Mac uses now. iOS sizes are at the default Dynamic Type size.")
            Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 10) {
                GridRow {
                    Text("Style"); Text("Sample"); Text("macOS"); Text("iOS"); Text("")
                }
                .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                Divider().gridCellUnsizedAxes(.horizontal)
                ForEach(TextStyleInfo.all) { info in
                    let mac = info.macOS
                    GridRow(alignment: .firstTextBaseline) {
                        Text(".\(info.id)").font(.callout.monospaced()).foregroundStyle(.secondary)
                        Text(model.sampleText)
                            .font(font(info.style))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(Int(mac.0)) pt \(mac.1)").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        Text("\(info.iOS.0) pt \(info.iOS.1)").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                        CodeButtons(swiftUI: code(info), appKit: "NSFont.preferredFont(forTextStyle: .\(info.uiKit))",
                                    uiKit: "UIFont.preferredFont(forTextStyle: .\(info.uiKit))")
                    }
                }
            }
            .padding(14)
            .background(.background.secondary, in: .rect(cornerRadius: 14))

            CatalogSections(section: .typography)
        }
    }

    private func font(_ style: Font.TextStyle) -> Font {
        var f = Font.system(style, design: design.design).width(width.width)
        if let w = weightChoices.first(where: { $0.0 == weight })?.1 { f = f.weight(w) }
        return f
    }

    private func code(_ info: TextStyleInfo) -> String {
        var parts = design == .default ? ".font(.\(info.id))" : ".font(.system(.\(info.id), design: .\(design.rawValue)))"
        if width != .standard { parts += "\n.fontWidth(.\(width.rawValue))" }
        if weight != "style" { parts += "\n.fontWeight(.\(weight))" }
        return parts
    }
}

/// Copy buttons for rows that aren't cards.
struct CodeButtons: View {
    @Environment(LabModel.self) private var model
    var swiftUI: String
    var appKit: String?
    var uiKit: String?

    var body: some View {
        Menu {
            if let appKit { Button("Copy AppKit") { model.copy(appKit, label: "AppKit") } }
            if let uiKit { Button("Copy UIKit") { model.copy(uiKit, label: "UIKit") } }
        } label: {
            Image(systemName: "doc.on.doc")
        } primaryAction: {
            model.copy(swiftUI, label: "SwiftUI")
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
        .help("Copy SwiftUI code")
    }
}

enum TypographySwatches {
    static var designs: [Swatch] {
        FontDesignChoice.allCases.map { d in
            Swatch("font.design.\(d.rawValue)", d.rawValue.capitalized, height: 90, background: false,
                   code: { _ in SwatchCode(swiftUI: ".font(.system(.title2, design: .\(d.rawValue)))",
                                           appKit: d == .default ? "NSFont.preferredFont(forTextStyle: .title2)"
                                               : "NSFont(descriptor: NSFont.preferredFont(forTextStyle: .title2).fontDescriptor.withDesign(.\(d.rawValue))!, size: 0)",
                                           uiKit: d == .default ? "UIFont.preferredFont(forTextStyle: .title2)"
                                               : "UIFont(descriptor: UIFont.preferredFont(forTextStyle: .title2).fontDescriptor.withDesign(.\(d.rawValue))!, size: 0)") }) {
                WithModel { m in Text(m.sampleText).font(.system(.title2, design: d.design)).lineLimit(2) }
            }
        }
    }

    static var weights: [Swatch] {
        weightChoices.map { name, w in
            Swatch("font.weight.\(name)", name.capitalized, height: 70, background: false,
                   code: { _ in SwatchCode(swiftUI: ".fontWeight(.\(name))", appKit: "NSFont.systemFont(ofSize: 17, weight: .\(name))",
                                           uiKit: "UIFont.systemFont(ofSize: 17, weight: .\(name))") }) {
                WithModel { m in Text(m.sampleText).font(.title3).fontWeight(w).lineLimit(1) }
            }
        }
    }

    static var widths: [Swatch] {
        FontWidthChoice.allCases.map { wd in
            Swatch("font.width.\(wd.rawValue)", wd.rawValue.capitalized, height: 70, background: false,
                   code: { _ in SwatchCode(swiftUI: ".fontWidth(.\(wd.rawValue))",
                                           appKit: "NSFont.systemFont(ofSize: 17, weight: .semibold, width: .\(wd.rawValue))",
                                           uiKit: "UIFont.systemFont(ofSize: 17, weight: .semibold, width: .\(wd.rawValue))") }) {
                WithModel { m in Text(m.sampleText).font(.title3.weight(.semibold)).fontWidth(wd.width).lineLimit(1) }
            }
        }
    }
}
