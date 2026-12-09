import SwiftUI

/// One heading on a page and the swatches under it.
struct SwatchGroup: Identifiable {
    let section: LabSection
    let title: String
    var note = ""
    var minWidth: CGFloat = 230
    var swatches: [Swatch]

    var id: String { "\(section.rawValue)/\(title)" }

    /// Gives every swatch without its own badge this one.
    init(_ section: LabSection, _ title: String, note: String = "", minWidth: CGFloat = 230,
         badge: String? = nil, _ swatches: [Swatch]) {
        self.section = section
        self.title = title
        self.note = note
        self.minWidth = minWidth
        self.swatches = swatches.map { s in
            var s = s
            if s.badge == nil { s.badge = badge }
            return s
        }
    }
}

/// Every swatch in the app, grouped by page. Pages, search and Compare all read from here,
/// so a swatch added to a group shows up in all three.
enum Catalog {
    static var groups: [SwatchGroup] {
        [
            // Foundations
            SwatchGroup(.colors, "System Colors", note: "Each resolves differently in light, dark and high contrast.",
                        minWidth: 300, ColorSwatches.systemSwatches),
            SwatchGroup(.colors, "Semantic Colors", note: "Use these instead of fixed colours so your UI adapts.",
                        minWidth: 300, ColorSwatches.semanticSwatches),
            SwatchGroup(.colors, "Shape Styles", note: "Fills, backgrounds and accents that adapt to where they're drawn.",
                        minWidth: 300, ColorSwatches.shapeStyles),
            SwatchGroup(.colors, "Foreground Hierarchy", ColorSwatches.hierarchical),
            SwatchGroup(.colors, "Gradients", note: "Built from your tint and second colour.", minWidth: 250,
                        ColorSwatches.gradients),
            SwatchGroup(.colors, "Mesh Gradients", note: "A grid of colours that blend smoothly between points.",
                        minWidth: 250, badge: "macOS 15+", ColorSwatches.meshes),
            SwatchGroup(.colors, "Mixing & Palettes", note: "Steps, tints, shades and harmonies from your tint.",
                        minWidth: 320, ColorSwatches.palettes),
            SwatchGroup(.colors, "Color Spaces & Values", minWidth: 300, ColorSwatches.spaces),
            SwatchGroup(.typography, "Designs", TypographySwatches.designs),
            SwatchGroup(.typography, "Weights", minWidth: 200, TypographySwatches.weights),
            SwatchGroup(.typography, "Widths", TypographySwatches.widths),
            SwatchGroup(.symbols, "Rendering Modes", note: "How a symbol's layers are coloured.", SymbolSwatches.rendering),
            SwatchGroup(.symbols, "Weights, Scales & Sizes", minWidth: 300, SymbolSwatches.sizing),
            SwatchGroup(.symbols, "Variants", note: "One base name, many shapes.", minWidth: 300, SymbolSwatches.variants),
            SwatchGroup(.symbols, "Variable Values", note: "Symbols that fill in from 0 to 1, like signal strength.",
                        SymbolSwatches.variable),
            SwatchGroup(.symbols, "Effects", note: "Each one loops. Reduce Motion in System Settings tones them down.",
                        minWidth: 200, SymbolSwatches.effects),
            SwatchGroup(.symbols, "Symbols in Text", minWidth: 260, SymbolSwatches.inText),
            SwatchGroup(.shapes, "Shapes", ShapeSwatches.all),

            // Surfaces
            SwatchGroup(.glass, "Variants", badge: "macOS 26+", GlassSwatches.variants),
            SwatchGroup(.glass, "Shapes", badge: "macOS 26+", GlassSwatches.shapes),
            SwatchGroup(.glass, "Containers", note: "Group nearby glass so it blends, unites and morphs.",
                        minWidth: 300, badge: "macOS 26+", GlassSwatches.containers),
            SwatchGroup(.glass, "Buttons", badge: "macOS 26+", GlassSwatches.buttons),
            SwatchGroup(.glass, "AppKit", note: "NSGlassEffectView, for AppKit windows and toolbars.",
                        badge: "AppKit · macOS 26+", GlassSwatches.appKitViews),
            SwatchGroup(.materials, "SwiftUI Materials", note: "Blur plus vibrancy: secondary and tertiary text stay readable.",
                        Array(MaterialSwatches.all.prefix(MaterialSwatches.swiftUI.count))),
            SwatchGroup(.materials, "AppKit Visual Effect Materials", note: "Named by purpose. Shown blending within the window.",
                        badge: "AppKit", Array(MaterialSwatches.all.dropFirst(MaterialSwatches.swiftUI.count))),

            // Controls
            SwatchGroup(.controls, "Buttons", note: "Glass styles are shown on the background you pick in the toolbar.",
                        minWidth: 250, ControlSwatches.buttons.map { s in
                            var s = s
                            if s.id.hasPrefix("button.style.glass") { s.badge = "macOS 26+" }
                            return s
                        }),
            SwatchGroup(.controls, "Toggles", ControlSwatches.toggles),
            SwatchGroup(.controls, "Pickers", minWidth: 260, ControlSwatches.pickers),
            SwatchGroup(.controls, "Inputs", minWidth: 260, ControlSwatches.inputs),
            SwatchGroup(.controls, "Progress and Gauges", ControlSwatches.progress),
        ]
    }

    static func groups(in section: LabSection) -> [SwatchGroup] { groups.filter { $0.section == section } }

    static var all: [Swatch] { groups.flatMap(\.swatches) }
}

/// A page's headings and swatch grids, straight from the catalog.
struct CatalogSections: View {
    let section: LabSection

    var body: some View {
        ForEach(Catalog.groups(in: section)) { group in
            PageSection(title: group.title, note: group.note).id(group.id)
            SwatchGrid(swatches: group.swatches, minWidth: group.minWidth)
        }
    }
}

/// What the toolbar search shows: matches from every page, grouped by where they live.
struct SearchResults: View {
    @Environment(LabModel.self) private var model

    var body: some View {
        let query = model.search.trimmingCharacters(in: .whitespaces)
        let results: [(SwatchGroup, [Swatch])] = Catalog.groups.compactMap { group in
            // Searching a page or heading name ("glass", "gradients") shows the whole group.
            let whole = group.title.localizedCaseInsensitiveContains(query)
                || group.section.title.localizedCaseInsensitiveContains(query)
            let hits = whole ? group.swatches : group.swatches.filter(model.matches)
            return hits.isEmpty ? nil : (group, hits)
        }
        let symbolCount = SymbolCatalog.shared.count(matching: query)
        let total = results.reduce(0) { $0 + $1.1.count }

        VStack(alignment: .leading, spacing: 18) {
            if results.isEmpty && symbolCount == 0 {
                ContentUnavailableView.search(text: query)
                    .frame(maxWidth: .infinity, minHeight: 360)
            } else {
                Text(summary(total: total, sections: Set(results.map(\.0.section)).count))
                    .font(.callout).foregroundStyle(.secondary)
                if symbolCount > 0 {
                    HStack(spacing: 10) {
                        Image(systemName: LabSection.symbols.symbol).foregroundStyle(.tint)
                        Text("\(symbolCount) SF Symbol\(symbolCount == 1 ? "" : "s") match “\(query)”.")
                        Button("Show in SF Symbols") {
                            model.symbolQuery = query
                            model.search = ""
                            model.section = .symbols
                        }
                        .buttonStyle(.link)
                    }
                    .font(.callout)
                }
                ForEach(results, id: \.0.id) { group, hits in
                    PageSection(title: group.title, note: group.section.title) {
                        Button("Go to \(group.section.title)") {
                            model.search = ""
                            model.section = group.section
                        }
                        .buttonStyle(.link)
                    }
                    SwatchGrid(swatches: hits, minWidth: group.minWidth, filters: false)
                }
            }
        }
    }

    private func summary(total: Int, sections: Int) -> String {
        if total == 0 { return "No swatches match." }
        return "\(total) swatch\(total == 1 ? "" : "es") on \(sections) page\(sections == 1 ? "" : "s")"
    }
}
