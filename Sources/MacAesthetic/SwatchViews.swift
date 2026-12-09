import AppKit
import SwiftUI

/// A grid of swatch cards, filtered by the toolbar search.
struct SwatchGrid: View {
    @Environment(LabModel.self) private var model
    let swatches: [Swatch]
    var minWidth: CGFloat = 230
    /// Off when the caller already filtered (search results).
    var filters = true

    var body: some View {
        let visible = filters ? swatches.filter(model.matches) : swatches
        if visible.isEmpty {
            ContentUnavailableView.search(text: model.search)
        } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: minWidth), spacing: 16)], alignment: .leading,
                      spacing: 16) {
                ForEach(visible) { SwatchCard(swatch: $0) }
            }
        }
    }
}

struct SwatchCard: View {
    @Environment(LabModel.self) private var model
    let swatch: Swatch
    @State private var hovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack {
                if swatch.showsBackground { LabBackgroundView() }
                swatch.preview()
                    .padding(12)
                    .modifier(PreviewStateModifier(state: model.previewState))
            }
            .frame(height: swatch.height)
            .frame(maxWidth: .infinity)
            .clipShape(.rect(cornerRadius: 12))
            .overlay(alignment: .topTrailing) {
                if let badge = swatch.badge { AvailabilityBadge(text: badge).padding(6) }
            }
            .padding(6)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(swatch.title).font(.callout.weight(.semibold))
                    if !swatch.caption.isEmpty {
                        Text(swatch.caption).font(.caption).foregroundStyle(.secondary).lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 4)
                CopyMenu(swatch: swatch)
                Button {
                    model.togglePin(swatch.id)
                } label: {
                    Image(systemName: model.isPinned(swatch.id) ? "pin.fill" : "pin")
                }
                .buttonStyle(.borderless)
                .help(model.isPinned(swatch.id) ? "Remove from Compare" : "Pin to Compare")
                .opacity(hovering || model.isPinned(swatch.id) ? 1 : 0.35)
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
            .padding(.bottom, 10)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(.background.secondary, in: .rect(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(.separator.opacity(0.6)))
        .onHover { hovering = $0 }
        .contextMenu {
            let code = swatch.code(model)
            if let s = code.swiftUI { Button("Copy SwiftUI") { model.copy(s, label: "SwiftUI") } }
            if let s = code.appKit { Button("Copy AppKit") { model.copy(s, label: "AppKit") } }
            if let s = code.uiKit { Button("Copy UIKit") { model.copy(s, label: "UIKit") } }
            Divider()
            Button(model.isPinned(swatch.id) ? "Unpin" : "Pin to Compare") { model.togglePin(swatch.id) }
        }
    }
}

/// Where an API is available, when that's newer than macOS 14 and iOS 17, or which framework it's from.
struct AvailabilityBadge: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(.regularMaterial, in: .capsule)
            .fixedSize()
            .help(text.hasPrefix("AppKit") ? "AppKit API, on the Mac only" : "Needs \(text.replacingOccurrences(of: "+", with: "")) or later, and the matching iOS release")
    }
}

/// The toolbar's state switch, applied to each preview.
struct PreviewStateModifier: ViewModifier {
    let state: PreviewState
    func body(content: Content) -> some View {
        switch state {
        case .normal: content
        case .disabled: content.disabled(true)
        case .inactive: content.environment(\.controlActiveState, .inactive)
        }
    }
}

/// Copies SwiftUI with a click; AppKit and UIKit versions are in its menu.
struct CopyMenu: View {
    @Environment(LabModel.self) private var model
    let swatch: Swatch

    var body: some View {
        let code = swatch.code(model)
        let others: [(String, String)] = [("AppKit", code.appKit), ("UIKit", code.uiKit)].compactMap { name, text in
            text.map { (name, $0) }
        }
        if let primary = code.swiftUI ?? code.appKit {
            Menu {
                ForEach(others, id: \.0) { name, text in
                    Button("Copy \(name)") { model.copy(text, label: name) }
                }
                Divider()
                Text(primary).font(.caption.monospaced())
            } label: {
                Image(systemName: "doc.on.doc")
            } primaryAction: {
                model.copy(primary, label: code.swiftUI != nil ? "SwiftUI" : "AppKit")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(others.isEmpty ? .hidden : .visible)
            .fixedSize()
            .help("Copy \(code.swiftUI != nil ? "SwiftUI" : "AppKit") code")
        }
    }
}

/// What the previews sit on. Glass and materials are only meaningful over real content.
struct LabBackgroundView: View {
    @Environment(LabModel.self) private var model

    var body: some View {
        switch model.background {
        case .wallpaper:
            if let image = WallpaperCache.image {
                Image(nsImage: image).resizable().aspectRatio(contentMode: .fill)
            } else {
                MeshBackground()
            }
        case .mesh: MeshBackground()
        case .photo: LandscapeBackground()
        case .text: BusyTextBackground()
        case .stripes: StripesBackground()
        case .light: Color.white
        case .dark: Color(white: 0.08)
        case .custom:
            if let image = model.customImage {
                Image(nsImage: image).resizable().aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    Color.gray.opacity(0.2)
                    Text("Choose an image or capture a window").font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}

@MainActor
enum WallpaperCache {
    static let image: NSImage? = {
        guard let screen = NSScreen.main, let url = NSWorkspace.shared.desktopImageURL(for: screen) else { return nil }
        var isDir: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir), isDir.boolValue { return nil }
        return NSImage(contentsOf: url)
    }()
}

struct MeshBackground: View {
    var body: some View {
        MeshGradient(width: 3, height: 3, points: [
            [0, 0], [0.5, 0], [1, 0],
            [0, 0.5], [0.6, 0.4], [1, 0.5],
            [0, 1], [0.5, 1], [1, 1],
        ], colors: [
            .indigo, .purple, .pink,
            .blue, .orange, .red,
            .teal, .mint, .yellow,
        ])
    }
}

struct LandscapeBackground: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [Color(red: 0.98, green: 0.62, blue: 0.38), Color(red: 0.36, green: 0.42, blue: 0.75)],
                           startPoint: .bottom, endPoint: .top)
            Circle().fill(Color(red: 1, green: 0.86, blue: 0.55)).frame(width: 70).offset(x: 50, y: -60)
            Mountains(peaks: [0.55, 0.3, 0.6, 0.2, 0.5]).fill(Color(red: 0.32, green: 0.28, blue: 0.48))
                .frame(height: 110)
            Mountains(peaks: [0.7, 0.45, 0.75, 0.5]).fill(Color(red: 0.14, green: 0.18, blue: 0.3))
                .frame(height: 70)
        }
    }

    nonisolated struct Mountains: Shape {
        let peaks: [Double]
        func path(in rect: CGRect) -> Path {
            var p = Path()
            p.move(to: CGPoint(x: 0, y: rect.maxY))
            for (i, h) in peaks.enumerated() {
                let x = rect.width * (Double(i) + 0.5) / Double(peaks.count)
                p.addLine(to: CGPoint(x: x, y: rect.maxY - rect.height * h))
                p.addLine(to: CGPoint(x: rect.width * Double(i + 1) / Double(peaks.count), y: rect.maxY - rect.height * h * 0.4))
            }
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            p.closeSubpath()
            return p
        }
    }
}

struct BusyTextBackground: View {
    private let words = "Liquid Glass reflects and refracts what sits behind it, so text under a control should stay readable. "
    var body: some View {
        ZStack {
            Color(nsColor: .textBackgroundColor)
            Text(String(repeating: words, count: 12))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.primary)
                .padding(6)
        }
    }
}

struct StripesBackground: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 14
            var x: CGFloat = -size.height
            var i = 0
            while x < size.width {
                var p = Path()
                p.move(to: CGPoint(x: x, y: size.height))
                p.addLine(to: CGPoint(x: x + size.height, y: 0))
                context.stroke(p, with: .color(i % 2 == 0 ? .black : .white), lineWidth: step)
                x += step
                i += 1
            }
        }
    }
}

/// A page heading with optional controls on the right.
struct PageSection<Controls: View>: View {
    let title: String
    var note: String = ""
    @ViewBuilder var controls: Controls

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.title3.weight(.semibold))
                if !note.isEmpty { Text(note).font(.callout).foregroundStyle(.secondary) }
            }
            Spacer()
            controls
        }
        .padding(.top, 8)
    }
}

extension PageSection where Controls == EmptyView {
    init(title: String, note: String = "") {
        self.init(title: title, note: note) { EmptyView() }
    }
}

/// Swift source for a colour picked in the Lab.
extension Color {
    var swiftLiteral: String {
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return ".accentColor" }
        let f = { (v: CGFloat) in String(format: "%.3g", v) }
        let base = "Color(red: \(f(c.redComponent)), green: \(f(c.greenComponent)), blue: \(f(c.blueComponent)))"
        return c.alphaComponent < 0.999 ? base + ".opacity(\(f(c.alphaComponent)))" : base
    }

    var nsLiteral: String {
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return ".controlAccentColor" }
        let f = { (v: CGFloat) in String(format: "%.3g", v) }
        return "NSColor(srgbRed: \(f(c.redComponent)), green: \(f(c.greenComponent)), blue: \(f(c.blueComponent)), alpha: \(f(c.alphaComponent)))"
    }

    var uiLiteral: String {
        guard let c = NSColor(self).usingColorSpace(.sRGB) else { return ".tintColor" }
        let f = { (v: CGFloat) in String(format: "%.3g", v) }
        return "UIColor(red: \(f(c.redComponent)), green: \(f(c.greenComponent)), blue: \(f(c.blueComponent)), alpha: \(f(c.alphaComponent)))"
    }
}
