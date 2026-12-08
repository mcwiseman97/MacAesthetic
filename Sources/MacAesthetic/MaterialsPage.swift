import AppKit
import SwiftUI

enum MaterialSwatches {
    static let swiftUI: [(String, Material, String)] = [
        ("ultraThin", .ultraThinMaterial, "Ultra Thin"), ("thin", .thinMaterial, "Thin"),
        ("regular", .regularMaterial, "Regular"), ("thick", .thickMaterial, "Thick"),
        ("ultraThick", .ultraThickMaterial, "Ultra Thick"), ("bar", .bar, "Bar"),
    ]

    static let appKit: [(String, NSVisualEffectView.Material, String)] = [
        ("titlebar", .titlebar, "Window title bars"), ("headerView", .headerView, "Table and list headers"),
        ("sidebar", .sidebar, "Sidebars"), ("menu", .menu, "Menus"), ("popover", .popover, "Popovers"),
        ("sheet", .sheet, "Sheets"), ("windowBackground", .windowBackground, "Window backgrounds"),
        ("contentBackground", .contentBackground, "Content areas"), ("hudWindow", .hudWindow, "HUD windows"),
        ("fullScreenUI", .fullScreenUI, "Full-screen controls"), ("toolTip", .toolTip, "Tool tips"),
        ("selection", .selection, "Selected rows"), ("underWindowBackground", .underWindowBackground, "Behind windows"),
        ("underPageBackground", .underPageBackground, "Behind document pages"),
    ]

    static var all: [Swatch] {
        swiftUI.map { key, material, title in
            Swatch("material.\(key)", title,
                   code: { _ in SwatchCode(
                       swiftUI: "content\n    .padding()\n    .background(.\(key == "bar" ? "bar" : key + "Material"), in: .rect(cornerRadius: 12))",
                       uiKit: key == "bar" ? nil : "let blur = UIVisualEffectView(effect: UIBlurEffect(style: .system\(uiKitName(key))Material))") }) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline)
                    Text("Secondary text").font(.caption).foregroundStyle(.secondary)
                    Text("Tertiary text").font(.caption).foregroundStyle(.tertiary)
                }
                .padding(14)
                .frame(width: 170, alignment: .leading)
                .background(material, in: .rect(cornerRadius: 12))
            }
        } + appKit.map { key, material, use in
            Swatch("vev.\(key)", ".\(key)", caption: use,
                   code: { _ in SwatchCode(appKit: """
                       let effectView = NSVisualEffectView()
                       effectView.material = .\(key)
                       effectView.blendingMode = .withinWindow
                       effectView.state = .followsWindowActiveState
                       """) }) {
                VisualEffect(material: material)
                    .overlay {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(".\(key)").font(.headline)
                            Text("Secondary text").font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .clipShape(.rect(cornerRadius: 10))
                    .frame(width: 180, height: 70)
            }
        }
    }

    static func uiKitName(_ key: String) -> String {
        switch key {
        case "ultraThin": "UltraThin"
        case "ultraThick": "UltraThick"
        case "regular": ""
        default: key.capitalized
        }
    }
}

struct VisualEffect: NSViewRepresentable {
    var material: NSVisualEffectView.Material

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = .withinWindow
        view.state = .active
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) { view.material = material }
}

struct MaterialsPage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            PageSection(title: "SwiftUI Materials", note: "Blur plus vibrancy: secondary and tertiary text stay readable.")
            SwatchGrid(swatches: Array(MaterialSwatches.all.prefix(MaterialSwatches.swiftUI.count)))
            PageSection(title: "AppKit Visual Effect Materials", note: "Named by purpose. Shown blending within the window.")
            SwatchGrid(swatches: Array(MaterialSwatches.all.dropFirst(MaterialSwatches.swiftUI.count)))
        }
    }
}
