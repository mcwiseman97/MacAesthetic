import AppKit
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Theme

struct Theme: Equatable {
    var name = "Custom"
    var accent: Color = .blue
    var secondary: Color = .indigo
    var radius = 12.0
    var spacing = 12.0
    var design = "default"     // default, rounded, serif, monospaced
    var surface = "material"   // solid, material, glass
    var backdrop = "gradient"  // plain, tinted, gradient

    var fontDesign: Font.Design {
        switch design {
        case "rounded": .rounded
        case "serif": .serif
        case "monospaced": .monospaced
        default: .default
        }
    }

    static let presets: [Theme] = [
        Theme(name: "System", accent: .blue, secondary: .indigo, radius: 10, spacing: 12, design: "default", surface: "solid", backdrop: "plain"),
        Theme(name: "Ocean", accent: Color(red: 0.0, green: 0.55, blue: 0.7), secondary: .blue, radius: 16, spacing: 14,
              design: "rounded", surface: "glass", backdrop: "gradient"),
        Theme(name: "Sunset", accent: .orange, secondary: .pink, radius: 18, spacing: 12, design: "rounded", surface: "material", backdrop: "gradient"),
        Theme(name: "Forest", accent: Color(red: 0.2, green: 0.55, blue: 0.3), secondary: .brown, radius: 8, spacing: 12,
              design: "serif", surface: "solid", backdrop: "tinted"),
        Theme(name: "Graphite", accent: .gray, secondary: Color(white: 0.3), radius: 6, spacing: 10, design: "default", surface: "solid", backdrop: "plain"),
        Theme(name: "Candy", accent: .pink, secondary: .purple, radius: 22, spacing: 14, design: "rounded", surface: "glass", backdrop: "gradient"),
        Theme(name: "Midnight", accent: .indigo, secondary: .cyan, radius: 14, spacing: 12, design: "default", surface: "material", backdrop: "gradient"),
        Theme(name: "Paper", accent: Color(red: 0.6, green: 0.35, blue: 0.15), secondary: .orange, radius: 4, spacing: 12,
              design: "serif", surface: "solid", backdrop: "tinted"),
        Theme(name: "Terminal", accent: .green, secondary: .mint, radius: 2, spacing: 8, design: "monospaced", surface: "solid", backdrop: "plain"),
    ]

    private var typeName: String {
        let cleaned = name.filter { $0.isLetter || $0.isNumber }
        return cleaned.isEmpty ? "AppTheme" : cleaned + "Theme"
    }

    private var surfaceCode: String {
        switch surface {
        case "glass": ".glassEffect(.regular, in: .rect(cornerRadius: \(typeName).cornerRadius))"
        case "solid": ".background(Color(nsColor: .controlBackgroundColor),\n                        in: .rect(cornerRadius: \(typeName).cornerRadius, style: .continuous))"
        default: ".background(.regularMaterial, in: .rect(cornerRadius: \(typeName).cornerRadius, style: .continuous))"
        }
    }

    var swiftCode: String {
        """
        import SwiftUI

        /// \(name), made in Mac Aesthetic.
        enum \(typeName) {
            static let accent = \(accent.swiftLiteral)
            static let secondary = \(secondary.swiftLiteral)
            static let cornerRadius: CGFloat = \(Int(radius))
            static let spacing: CGFloat = \(Int(spacing))
            static let fontDesign: Font.Design = .\(design)
        }

        extension View {
            /// Put this on your root view to theme the whole window.
            func \(typeName.prefix(1).lowercased() + typeName.dropFirst())() -> some View {
                tint(\(typeName).accent)
                    .fontDesign(\(typeName).fontDesign)
            }
        }

        /// A card in the theme's surface style.
        struct ThemedCard<Content: View>: View {
            @ViewBuilder var content: Content
            var body: some View {
                content
                    .padding(\(typeName).spacing)
                    \(surfaceCode)
            }
        }
        """
    }

    var json: String {
        """
        {
          "name": "\(name)",
          "accent": "\(accent.hex)",
          "secondary": "\(secondary.hex)",
          "cornerRadius": \(Int(radius)),
          "spacing": \(Int(spacing)),
          "fontDesign": "\(design)",
          "surface": "\(surface)",
          "backdrop": "\(backdrop)"
        }
        """
    }

    /// The palette as CSS custom properties, for a matching website.
    var css: String {
        ":root {\n  --accent: \(accent.hex);\n  --secondary: \(secondary.hex);\n  --radius: \(Int(radius))px;\n  --spacing: \(Int(spacing))px;\n}"
    }
}

// MARK: - Preview

/// A small app screen drawn in a theme.
struct ThemePreview: View {
    let theme: Theme
    var compact = false
    @State private var sync = true

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: theme.radius, style: .continuous) }

    @ViewBuilder
    private func card<C: View>(@ViewBuilder _ content: () -> C) -> some View {
        let padded = content().padding(theme.spacing).frame(maxWidth: .infinity, alignment: .leading)
        switch theme.surface {
        case "glass": padded.glassEffect(.regular, in: shape)
        case "solid": padded.background(Color(nsColor: .controlBackgroundColor), in: shape)
            .overlay(shape.strokeBorder(.separator.opacity(0.6)))
        default: padded.background(.regularMaterial, in: shape)
        }
    }

    private func stat(_ title: String, _ value: String, _ symbol: String) -> some View {
        card {
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: symbol).foregroundStyle(.tint)
                Text(value).font(.title2.bold())
                Text(title).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder private var backdrop: some View {
        ZStack {
            Color(nsColor: .windowBackgroundColor)
            switch theme.backdrop {
            case "tinted": theme.accent.opacity(0.08)
            case "gradient":
                LinearGradient(colors: [theme.accent.opacity(0.45), theme.secondary.opacity(0.35)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            default: EmptyView()
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Good morning").font(.title3.bold())
                    Text("3 palettes updated").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Circle().fill(theme.secondary.gradient).frame(width: 28, height: 28)
                    .overlay(Text("A").font(.caption.bold()).foregroundStyle(.white))
            }
            HStack(spacing: theme.spacing) {
                stat("Saved", "128", "heart.fill")
                stat("Shared", "24", "paperplane.fill")
            }
            if !compact {
                card {
                    VStack(spacing: theme.spacing * 0.6) {
                        Toggle("Sync", isOn: $sync).toggleStyle(.switch)
                        Divider()
                        HStack { Text("Theme"); Spacer(); Text(theme.name).foregroundStyle(.secondary) }
                    }
                }
            }
            HStack(spacing: theme.spacing * 0.6) {
                Button("Later") {}.buttonStyle(.bordered)
                Button("Continue") {}.buttonStyle(.borderedProminent)
            }
            .buttonBorderShape(.roundedRectangle(radius: theme.radius * 0.6))
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(theme.spacing * 1.4)
        .fontDesign(theme.fontDesign)
        .tint(theme.accent)
        .background(backdrop)
        .clipShape(.rect(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.separator))
    }
}

// MARK: - Page

struct ThemesPage: View {
    @Environment(LabModel.self) private var model

    private func save(_ theme: Theme) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = theme.name.filter { $0.isLetter || $0.isNumber } + "Theme.swift"
        panel.allowedContentTypes = [.swiftSource]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? theme.swiftCode.write(to: url, atomically: true, encoding: .utf8)
        model.toast = "Saved \(url.lastPathComponent)"
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.smooth) { model.toast = nil }
        }
    }

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            // Presets
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(Theme.presets, id: \.name) { preset in
                        Button {
                            withAnimation(.smooth) { model.theme = preset }
                        } label: {
                            HStack(spacing: 6) {
                                HStack(spacing: -4) {
                                    Circle().fill(preset.accent).frame(width: 12, height: 12)
                                    Circle().fill(preset.secondary).frame(width: 12, height: 12)
                                }
                                Text(preset.name)
                            }
                        }
                        .buttonStyle(.bordered)
                        .buttonBorderShape(.capsule)
                        .tint(model.theme.name == preset.name ? preset.accent : nil)
                    }
                }
            }
            .scrollIndicators(.hidden)

            HStack(alignment: .top, spacing: 20) {
                Form {
                    TextField("Name", text: $model.theme.name)
                    ColorPicker("Accent", selection: $model.theme.accent, supportsOpacity: false)
                    ColorPicker("Secondary", selection: $model.theme.secondary, supportsOpacity: false)
                    LabeledContent("Corner radius") {
                        Slider(value: $model.theme.radius, in: 0...28, step: 1)
                        Text("\(Int(model.theme.radius))").monospacedDigit().frame(width: 22, alignment: .trailing)
                    }
                    LabeledContent("Spacing") {
                        Slider(value: $model.theme.spacing, in: 6...20, step: 1)
                        Text("\(Int(model.theme.spacing))").monospacedDigit().frame(width: 22, alignment: .trailing)
                    }
                    Picker("Font", selection: $model.theme.design) {
                        Text("Default").tag("default")
                        Text("Rounded").tag("rounded")
                        Text("Serif").tag("serif")
                        Text("Mono").tag("monospaced")
                    }
                    Picker("Surfaces", selection: $model.theme.surface) {
                        Text("Solid").tag("solid")
                        Text("Material").tag("material")
                        Text("Glass").tag("glass")
                    }
                    Picker("Backdrop", selection: $model.theme.backdrop) {
                        Text("Plain").tag("plain")
                        Text("Tinted").tag("tinted")
                        Text("Gradient").tag("gradient")
                    }
                    Section("Export") {
                        LabeledContent("Copy") {
                            HStack(spacing: 6) {
                                Button("Swift") { model.copy(model.theme.swiftCode, label: "Swift theme") }
                                Button("JSON") { model.copy(model.theme.json, label: "JSON") }
                                Button("CSS") { model.copy(model.theme.css, label: "CSS") }
                            }
                        }
                        LabeledContent("File") {
                            Button("Save Theme.swift…") { save(model.theme) }
                        }
                        LabeledContent("This app") {
                            Button("Use as App Tint") { model.tint = model.theme.accent }
                                .help("Tints every page in Mac Aesthetic with this accent.")
                        }
                    }
                }
                .formStyle(.grouped)
                .frame(width: 340)
                .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 6) {
                        ThemePreview(theme: model.theme).environment(\.colorScheme, .light).frame(width: 280)
                        Text("Light").font(.caption).foregroundStyle(.secondary)
                    }
                    VStack(spacing: 6) {
                        ThemePreview(theme: model.theme).environment(\.colorScheme, .dark).frame(width: 280)
                        Text("Dark").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            CatalogSections(section: .themes)
        }
    }
}

enum ThemeSwatches {
    static var presets: [Swatch] {
        Theme.presets.map { theme in
            Swatch("theme.\(theme.name.lowercased())", theme.name,
                   caption: "\(theme.design.capitalized) type, \(theme.surface) surfaces, \(Int(theme.radius)) pt corners.",
                   height: 250, background: false,
                   code: { _ in SwatchCode(swiftUI: theme.swiftCode, appKit: nil, uiKit: nil) }) {
                WithModel { m in
                    VStack(spacing: 8) {
                        ThemePreview(theme: theme, compact: true).frame(width: 250)
                        Button("Edit This Theme") { withAnimation(.smooth) { m.theme = theme } }
                            .controlSize(.small)
                    }
                }
            }
        }
    }
}
