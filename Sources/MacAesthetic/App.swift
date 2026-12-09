import AppKit
import SwiftUI

/// Mac Aesthetic: live, native previews of colour, type, symbols, shapes, Liquid Glass, materials, controls and devices,
/// each with the code to reproduce it. One window; the app quits when it closes.
@main
struct MacAestheticApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var model = LabModel.shared

    var body: some Scene {
        Window("Mac Aesthetic", id: "main") {
            LabWindow()
                .environment(model)
                .frame(minWidth: 900, minHeight: 600)
        }
        .defaultSize(width: 1180, height: 780)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandMenu("Go") {
                ForEach(Array(LabSection.allCases.enumerated()), id: \.element) { index, section in
                    Button(section.title) {
                        model.search = ""
                        model.section = section
                    }
                    // ⌘1–⌘9 for the first nine pages, ⌥⌘1–⌥⌘9 for the next nine.
                    .keyboardShortcut(KeyEquivalent(Character("\(index % 9 + 1)")),
                                      modifiers: index < 9 ? .command : [.command, .option])
                }
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Open on a page from the command line: `open -a "Mac Aesthetic" --args -section glass`.
        if let raw = UserDefaults.standard.string(forKey: "section") { LabModel.shared.open(raw) }
        // `--args -appearance dark` (or light) for screenshots.
        if let raw = UserDefaults.standard.string(forKey: "appearance"), let a = LabAppearance(rawValue: raw) {
            LabModel.shared.appearance = a
        }
        // `--args -search glass` and `-previewState disabled`, for checking those views.
        if let q = UserDefaults.standard.string(forKey: "search") { LabModel.shared.search = q }
        if let raw = UserDefaults.standard.string(forKey: "previewState"), let st = PreviewState(rawValue: raw) {
            LabModel.shared.previewState = st
        }
        if let name = UserDefaults.standard.string(forKey: "symbol") { LabModel.shared.symbolName = name }
        NSApp.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

struct LabWindow: View {
    @Environment(LabModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            List(selection: $model.section) {
                ForEach(LabSection.groups, id: \.self) { group in
                    Section(group) {
                        ForEach(LabSection.allCases.filter { $0.group == group }) { row($0) }
                    }
                }
                Section {
                    row(.compare).badge(model.pinned.count)
                }
            }
            .onChange(of: model.section) { model.search = "" }
            .navigationSplitViewColumnWidth(min: 200, ideal: 225)
        } detail: {
            let searching = !model.search.trimmingCharacters(in: .whitespaces).isEmpty
            ScrollViewReader { proxy in
                ScrollView {
                    Group {
                        if searching { SearchResults() } else { page(model.section ?? .glass) }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .task {
                    // `--args -scrollTo "symbols/Effects"` opens scrolled to a heading, for checking long pages.
                    if let target = UserDefaults.standard.string(forKey: "scrollTo") {
                        try? await Task.sleep(for: .seconds(0.6))
                        proxy.scrollTo(target, anchor: .top)
                    }
                }
            }
            .navigationTitle(searching ? "Search" : model.section?.title ?? "Mac Aesthetic")
            .navigationSubtitle(searching ? "Every page" : model.section?.subtitle ?? "")
            .toolbar { LabToolbar() }
            .searchable(text: $model.search, placement: .toolbar, prompt: "Search everything")
        }
        .preferredColorScheme(model.appearance.scheme)
        .overlay(alignment: .bottom) { CopyToast() }
    }

    private func row(_ section: LabSection) -> some View {
        Label(section.title, systemImage: section.symbol).tag(section)
    }

    @ViewBuilder
    private func page(_ section: LabSection) -> some View {
        switch section {
        case .glass: GlassPage()
        case .materials: MaterialsPage()
        case .colors: ColorsPage()
        case .contrast: ContrastPage()
        case .typography: TypographyPage()
        case .symbols: SymbolsPage()
        case .buttons, .textInput, .selection: ControlPage(section: section)
        case .lists, .forms, .navigation, .layout, .effects: CatalogSections(section: section)
        case .animation, .transitions: MotionPage(section: section)
        case .themes: ThemesPage()
        case .accessibility: CatalogSections(section: section)
        case .shapes: ShapesPage()
        case .devices: DevicesPage()
        case .compare: ComparePage()
        }
    }
}

/// Window-wide settings every preview reads: what sits behind it, light or dark, the tint.
struct LabToolbar: ToolbarContent {
    @Environment(LabModel.self) private var model

    var body: some ToolbarContent {
        @Bindable var model = model
        ToolbarItemGroup(placement: .primaryAction) {
            Menu {
                Picker("Background", selection: $model.background) {
                    ForEach(LabBackground.allCases) { bg in
                        Label(bg.title, systemImage: bg.symbol).tag(bg)
                    }
                }
                .pickerStyle(.inline)
            } label: {
                Label(model.background.title, systemImage: model.background.symbol).labelStyle(.titleAndIcon)
            }
            .help("What the previews sit on. Glass looks different on every background.")
            Menu {
                Picker("State", selection: $model.previewState) {
                    ForEach(PreviewState.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
                }
                .pickerStyle(.inline)
            } label: {
                Label(model.previewState.title, systemImage: model.previewState.symbol).labelStyle(.titleAndIcon)
            }
            .help("Show every preview normal, disabled, or as it looks in a window that isn't in front")
            if model.background == .custom {
                Button("Choose Image…", systemImage: "photo") { model.chooseImage() }
                Button("Capture Window…", systemImage: "macwindow.badge.plus") { model.captureWindow() }
                    .help("Click any window, such as your app, to use it as the background.")
            }
            Picker("Appearance", selection: $model.appearance) {
                ForEach(LabAppearance.allCases) { Image(systemName: $0.symbol).help($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            ColorPicker("Tint", selection: $model.tint, supportsOpacity: true)
                .labelsHidden()
                .frame(width: 34)
                .help("Tint used by tinted glass, prominent buttons and accents")
        }
    }
}

/// Brief confirmation after copying code.
struct CopyToast: View {
    @Environment(LabModel.self) private var model

    var body: some View {
        if let message = model.toast {
            Label(message, systemImage: "checkmark.circle.fill")
                .font(.callout.weight(.medium))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .glassEffect()
                .padding(.bottom, 18)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
