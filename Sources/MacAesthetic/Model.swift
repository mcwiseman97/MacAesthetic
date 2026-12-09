import AppKit
import Observation
import SwiftUI
import UniformTypeIdentifiers

enum LabSection: String, CaseIterable, Identifiable, Hashable {
    // Sidebar order; ⌘1–⌘9, then ⌥⌘1–⌥⌘9, follow it.
    case colors, contrast, typography, symbols, shapes, layout, glass, materials, effects, buttons, textInput, selection, lists, forms, navigation, animation, transitions, themes, accessibility, devices, compare

    var id: String { rawValue }

    /// Sidebar group headings, in order.
    static let groups = ["Foundations", "Surfaces", "Controls", "Structure", "Motion", "Design System", "Reference"]

    var group: String? {
        switch self {
        case .colors, .contrast, .typography, .symbols, .shapes, .layout: "Foundations"
        case .glass, .materials, .effects: "Surfaces"
        case .buttons, .textInput, .selection: "Controls"
        case .lists, .forms, .navigation: "Structure"
        case .animation, .transitions: "Motion"
        case .themes, .accessibility: "Design System"
        case .devices: "Reference"
        case .compare: nil
        }
    }

    var title: String {
        switch self {
        case .glass: "Liquid Glass"
        case .materials: "Materials"
        case .colors: "Color"
        case .contrast: "Contrast"
        case .typography: "Typography"
        case .symbols: "SF Symbols"
        case .buttons: "Buttons"
        case .textInput: "Text Input"
        case .selection: "Selection & Status"
        case .lists: "Lists & Tables"
        case .forms: "Forms"
        case .navigation: "Navigation"
        case .animation: "Animation"
        case .transitions: "Transitions"
        case .themes: "Themes"
        case .accessibility: "Accessibility"
        case .shapes: "Shapes"
        case .layout: "Layout"
        case .effects: "Depth & Effects"
        case .devices: "Devices"
        case .compare: "Compare"
        }
    }

    var subtitle: String {
        switch self {
        case .glass: "Variants, shapes, containers and glass buttons"
        case .materials: "SwiftUI materials and AppKit visual effect materials"
        case .colors: "System colours, shape styles, gradients, mesh gradients and palettes"
        case .contrast: "WCAG contrast between two colours"
        case .typography: "Text styles, designs, widths and weights"
        case .symbols: "Rendering modes, weights, variants, effects and every symbol"
        case .buttons: "Styles, roles, shapes, menus, custom styles and AppKit bezels"
        case .textInput: "Fields, formats, editors, search, tokens and suggestions"
        case .selection: "Toggles, pickers, dates, sliders, progress and level indicators"
        case .lists: "List styles, rows, outlines, tables and grids"
        case .forms: "Grouped and column forms, labelled values and containers"
        case .navigation: "Split views, tabs, window styles, toolbars and presentations"
        case .animation: "Curves, springs, phase and keyframe animators, Core Animation"
        case .transitions: "Insertion and removal, custom transitions, content transitions"
        case .themes: "Build a theme, preview it light and dark, export Swift, JSON or CSS"
        case .accessibility: "Contrast, text size, colour blindness, motion, VoiceOver and focus"
        case .shapes: "Built-in and custom shapes, strokes, corners and boolean operations"
        case .layout: "Stacks, alignment, sizing, spacing, adaptive and custom layouts"
        case .effects: "Shadows, blur, masks, blend modes, colour effects, 3D and Metal shaders"
        case .devices: "Screen sizes, scale and corner radius of Apple devices"
        case .compare: "Pinned swatches side by side"
        }
    }

    var symbol: String {
        switch self {
        case .glass: "drop.halffull"
        case .materials: "square.stack.3d.up"
        case .colors: "paintpalette"
        case .contrast: "circle.lefthalf.filled"
        case .typography: "textformat"
        case .symbols: "star.square.on.square"
        case .buttons: "hand.tap"
        case .textInput: "character.cursor.ibeam"
        case .selection: "switch.2"
        case .lists: "list.bullet.rectangle"
        case .forms: "list.bullet.clipboard"
        case .navigation: "macwindow"
        case .animation: "point.bottomleft.forward.to.point.topright.scurvepath"
        case .transitions: "square.stack.3d.forward.dottedline"
        case .themes: "paintbrush.pointed"
        case .accessibility: "accessibility"
        case .shapes: "square.on.circle"
        case .layout: "rectangle.3.group"
        case .effects: "camera.filters"
        case .devices: "iphone"
        case .compare: "pin"
        }
    }
}

/// A state applied to every preview, to check how designs look when they can't be used or the window is in the back.
enum PreviewState: String, CaseIterable, Identifiable {
    case normal, disabled, inactive

    var id: String { rawValue }
    var title: String {
        switch self {
        case .normal: "Normal"
        case .disabled: "Disabled"
        case .inactive: "Inactive Window"
        }
    }
    var symbol: String {
        switch self {
        case .normal: "cursorarrow"
        case .disabled: "nosign"
        case .inactive: "macwindow.on.rectangle"
        }
    }
}

enum LabBackground: String, CaseIterable, Identifiable {
    case wallpaper, mesh, photo, text, stripes, light, dark, custom

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wallpaper: "Desktop Wallpaper"
        case .mesh: "Vivid Gradient"
        case .photo: "Landscape"
        case .text: "Busy Text"
        case .stripes: "High-Contrast Stripes"
        case .light: "Plain Light"
        case .dark: "Plain Dark"
        case .custom: "Your Image or App"
        }
    }

    var symbol: String {
        switch self {
        case .wallpaper: "menubar.dock.rectangle"
        case .mesh: "circle.hexagongrid.fill"
        case .photo: "mountain.2.fill"
        case .text: "text.alignleft"
        case .stripes: "line.diagonal"
        case .light: "sun.max"
        case .dark: "moon"
        case .custom: "photo.badge.plus"
        }
    }
}

enum LabAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }
    var title: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .system: "circle.lefthalf.filled"
        case .light: "sun.max"
        case .dark: "moon"
        }
    }

    var scheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// One preview with the code that makes it. `id` is stable so pins survive relaunches.
struct Swatch: Identifiable {
    let id: String
    let title: String
    var caption: String = ""
    /// The preview's natural size; cards grow to fit.
    var height: CGFloat = 150
    var showsBackground = true
    /// Short availability note shown on the card, such as "macOS 26+" or "AppKit".
    var badge: String?
    let code: (LabModel) -> SwatchCode
    let preview: () -> AnyView

    init<V: View>(_ id: String, _ title: String, caption: String = "", height: CGFloat = 150,
                  background: Bool = true, badge: String? = nil, code: @escaping (LabModel) -> SwatchCode,
                  @ViewBuilder preview: @escaping () -> V) {
        self.id = id
        self.badge = badge
        self.title = title
        self.caption = caption
        self.height = height
        self.showsBackground = background
        self.code = code
        self.preview = { AnyView(preview()) }
    }
}

struct SwatchCode {
    var swiftUI: String?
    var appKit: String?
    var uiKit: String?

    static func swiftUI(_ s: String) -> SwatchCode { SwatchCode(swiftUI: s) }
}

@MainActor
@Observable
final class LabModel {
    static let shared = LabModel()

    var section: LabSection? = .glass
    var search = ""
    var background: LabBackground = LabModel.stored("background").flatMap(LabBackground.init) ?? .mesh {
        didSet { UserDefaults.standard.set(background.rawValue, forKey: "background") }
    }
    var appearance: LabAppearance = .system
    var tint: Color = .blue
    var customImage: NSImage?
    var pinned: [String] = UserDefaults.standard.stringArray(forKey: "pinned") ?? [] {
        didSet { UserDefaults.standard.set(pinned, forKey: "pinned") }
    }
    var toast: String?
    var previewState: PreviewState = .normal

    // Colour page: gradients, meshes and palettes are built from the tint and this.
    var secondColor: Color = .pink

    // SF Symbols page.
    var symbolName = "cloud.sun.rain.fill"
    var symbolWeight = "regular"
    var symbolScale: Image.Scale = .large
    var symbolSize: Double = 40
    var variableSymbol = "wifi"
    var variableValue: Double = 0.6
    var symbolQuery = ""

    // Page controls that change both the preview and its code.
    var cornerRadius: Double = 18
    var containerSpacing: Double = 24
    var itemGap: Double = 16
    var controlSize: ControlSize = .regular
    /// The theme being built on the Themes page.
    var theme = Theme.presets[1]
    /// Playback speed for the Motion pages' loops.
    var motionSpeed: Double = 1
    var sampleText = "The quick brown fox jumps over the lazy dog"

    private static func stored(_ key: String) -> String? { UserDefaults.standard.string(forKey: key) }

    func open(_ raw: String) {
        let key = raw == "controls" ? "buttons" : raw
        if let s = LabSection.allCases.first(where: { $0.rawValue.lowercased() == key.lowercased() }) { section = s }
    }

    func isPinned(_ id: String) -> Bool { pinned.contains(id) }

    func togglePin(_ id: String) {
        if let i = pinned.firstIndex(of: id) { pinned.remove(at: i) } else { pinned.append(id) }
    }

    func copy(_ text: String, label: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        withAnimation(.snappy) { toast = "Copied \(label)" }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.smooth) { self.toast = nil }
        }
    }

    /// Matches the title, caption, badge, or the code (so `glassEffect` or `.bordered` finds swatches).
    func matches(_ swatch: Swatch) -> Bool {
        let q = search.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return true }
        if swatch.title.localizedCaseInsensitiveContains(q) || swatch.caption.localizedCaseInsensitiveContains(q)
            || (swatch.badge?.localizedCaseInsensitiveContains(q) ?? false) { return true }
        let code = swatch.code(self)
        return [code.swiftUI, code.appKit, code.uiKit].contains { text in
            // Colour literals (red: 0.2, alpha: 1) would match "red" or "blue" everywhere; leave them out.
            guard let text else { return false }
            return text.replacingOccurrences(of: #"(red|green|blue|alpha|white|hue|saturation|brightness|opacity): ?[0-9.]+"#,
                                             with: "", options: .regularExpression)
                .localizedCaseInsensitiveContains(q)
        }
    }

    // MARK: Custom backgrounds

    func chooseImage() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.message = "Choose an image to put behind the previews"
        if panel.runModal() == .OK, let url = panel.url, let image = NSImage(contentsOf: url) {
            customImage = image
        }
    }

    /// Uses macOS's own window picker (`screencapture -w`), so the user clicks the window to capture.
    func captureWindow() {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("lab-capture.png")
        try? FileManager.default.removeItem(at: file)
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        process.arguments = ["-i", "-w", "-o", "-x", file.path]
        process.terminationHandler = { _ in
            Task { @MainActor in
                if let image = NSImage(contentsOf: file) { self.customImage = image }
                NSApp.activate()
            }
        }
        try? process.run()
    }

    /// Hex of a colour as it resolves in an appearance (system colours differ in each).
    nonisolated static func hex(_ color: NSColor, in appearance: NSAppearance) -> String {
        var out = "—"
        appearance.performAsCurrentDrawingAppearance {
            guard let c = color.usingColorSpace(.sRGB) else { return }
            let r = Int((c.redComponent * 255).rounded()), g = Int((c.greenComponent * 255).rounded())
            let b = Int((c.blueComponent * 255).rounded()), a = c.alphaComponent
            out = String(format: "#%02X%02X%02X", r, g, b) + (a < 0.999 ? String(format: " %.0f%%", a * 100) : "")
        }
        return out
    }
}
