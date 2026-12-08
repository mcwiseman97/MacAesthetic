import AppKit
import Observation
import SwiftUI
import UniformTypeIdentifiers

enum LabSection: String, CaseIterable, Identifiable, Hashable {
    case glass, materials, colors, contrast, typography, controls, shapes, devices, compare

    var id: String { rawValue }

    var title: String {
        switch self {
        case .glass: "Liquid Glass"
        case .materials: "Materials"
        case .colors: "Colors"
        case .contrast: "Contrast"
        case .typography: "Typography"
        case .controls: "Controls"
        case .shapes: "Shapes & Spacing"
        case .devices: "Devices"
        case .compare: "Compare"
        }
    }

    var subtitle: String {
        switch self {
        case .glass: "Variants, shapes, containers and glass buttons"
        case .materials: "SwiftUI materials and AppKit visual effect materials"
        case .colors: "System and semantic colours in every appearance"
        case .contrast: "WCAG contrast between two colours"
        case .typography: "Text styles, designs, widths and weights"
        case .controls: "Every control style at every size"
        case .shapes: "Corner styles, concentric shapes and spacing"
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
        case .controls: "slider.horizontal.3"
        case .shapes: "square.on.circle"
        case .devices: "iphone"
        case .compare: "pin"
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
    let code: (LabModel) -> SwatchCode
    let preview: () -> AnyView

    init<V: View>(_ id: String, _ title: String, caption: String = "", height: CGFloat = 150,
                  background: Bool = true, code: @escaping (LabModel) -> SwatchCode,
                  @ViewBuilder preview: @escaping () -> V) {
        self.id = id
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

    // Page controls that change both the preview and its code.
    var cornerRadius: Double = 18
    var containerSpacing: Double = 24
    var itemGap: Double = 16
    var controlSize: ControlSize = .regular
    var sampleText = "The quick brown fox jumps over the lazy dog"

    private static func stored(_ key: String) -> String? { UserDefaults.standard.string(forKey: key) }

    func open(_ raw: String) {
        if let s = LabSection(rawValue: raw.lowercased()) { section = s }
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

    func matches(_ swatch: Swatch) -> Bool {
        search.isEmpty || swatch.title.localizedCaseInsensitiveContains(search)
            || swatch.caption.localizedCaseInsensitiveContains(search)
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
