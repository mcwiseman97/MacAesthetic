import AppKit
import SwiftUI

// MARK: - Sample data

nonisolated struct FileRow: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let kind: String
    let size: Int
    var children: [FileRow]?

    static let samples: [FileRow] = [
        FileRow(id: "a", name: "Brand Guide.pdf", kind: "PDF", size: 4_200_000),
        FileRow(id: "b", name: "Hero.png", kind: "Image", size: 1_850_000),
        FileRow(id: "c", name: "Notes.md", kind: "Text", size: 12_400),
        FileRow(id: "d", name: "Palette.json", kind: "JSON", size: 3_100),
        FileRow(id: "e", name: "Demo.mov", kind: "Movie", size: 88_000_000),
    ]

    static let tree: [FileRow] = [
        FileRow(id: "t1", name: "Design", kind: "Folder", size: 0, children: [
            FileRow(id: "t1a", name: "Icons", kind: "Folder", size: 0, children: [
                FileRow(id: "t1a1", name: "App.svg", kind: "SVG", size: 8_000),
            ]),
            FileRow(id: "t1b", name: "Colours.json", kind: "JSON", size: 2_000),
        ]),
        FileRow(id: "t2", name: "Source", kind: "Folder", size: 0, children: [
            FileRow(id: "t2a", name: "App.swift", kind: "Swift", size: 4_000),
        ]),
        FileRow(id: "t3", name: "README.md", kind: "Text", size: 1_000),
    ]
}

private let mailboxes: [(String, String, Int)] = [
    ("Inbox", "tray", 12), ("Drafts", "doc", 2), ("Sent", "paperplane", 0), ("Archive", "archivebox", 0), ("Trash", "trash", 0),
]

// MARK: - Lists

struct SampleList: View {
    let style: String
    @State private var selection: String? = "Inbox"

    var body: some View {
        let list = List(selection: $selection) {
            ForEach(mailboxes, id: \.0) { name, icon, _ in Label(name, systemImage: icon).tag(name) }
        }
        Group {
            switch style {
            case "plain": list.listStyle(.plain)
            case "inset": list.listStyle(.inset)
            case "insetAlternating": list.listStyle(.inset(alternatesRowBackgrounds: true))
            case "bordered": list.listStyle(.bordered)
            case "borderedAlternating": list.listStyle(.bordered(alternatesRowBackgrounds: true))
            case "sidebar": list.listStyle(.sidebar)
            default: list
            }
        }
        .frame(width: 220, height: 150)
    }
}

struct BadgeList: View {
    @State private var selection: String? = "Inbox"
    var body: some View {
        List(selection: $selection) {
            ForEach(mailboxes, id: \.0) { name, icon, count in
                Label(name, systemImage: icon).badge(count).tag(name)
            }
        }
        .listStyle(.sidebar)
        .frame(width: 220, height: 160)
    }
}

struct SubtitleList: View {
    var body: some View {
        List {
            ForEach(Array(FileRow.samples.prefix(3))) { f in
                HStack(spacing: 10) {
                    Image(systemName: "doc.fill").font(.title2).foregroundStyle(.tint)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(f.name)
                        Text("\(f.kind) · \(f.size.formatted(.byteCount(style: .file)))").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .listStyle(.inset)
        .frame(width: 240, height: 160)
    }
}

struct OutlineList: View {
    @State private var selection: String?
    var body: some View {
        List(FileRow.tree, children: \.children, selection: $selection) { f in
            Label(f.name, systemImage: f.children == nil ? "doc" : "folder")
        }
        .listStyle(.sidebar)
        .frame(width: 220, height: 160)
    }
}

struct CollapsibleSections: View {
    @State private var favourites = true
    @State private var tags = false
    var body: some View {
        List {
            Section("Favourites", isExpanded: $favourites) {
                Label("Desktop", systemImage: "menubar.dock.rectangle")
                Label("Downloads", systemImage: "arrow.down.circle")
            }
            Section("Tags", isExpanded: $tags) {
                Label("Red", systemImage: "circle.fill").foregroundStyle(.red)
            }
        }
        .listStyle(.sidebar)
        .frame(width: 220, height: 160)
    }
}

struct ReorderList: View {
    @State private var items = ["First", "Second", "Third", "Fourth"]
    var body: some View {
        List {
            ForEach(items, id: \.self) { Label($0, systemImage: "line.3.horizontal") }
                .onMove { items.move(fromOffsets: $0, toOffset: $1) }
        }
        .listStyle(.inset)
        .frame(width: 220, height: 150)
    }
}

struct SwipeList: View {
    @State private var items = ["Lunch with Sam", "Invoice #204", "Weekly report"]
    var body: some View {
        List {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .swipeActions(edge: .trailing) {
                        Button("Delete", systemImage: "trash", role: .destructive) { items.removeAll { $0 == item } }
                        Button("Flag", systemImage: "flag") {}.tint(.orange)
                    }
                    .swipeActions(edge: .leading) {
                        Button("Read", systemImage: "envelope.open") {}.tint(.blue)
                    }
                    .contextMenu {
                        Button("Flag", systemImage: "flag") {}
                        Button("Delete", systemImage: "trash", role: .destructive) { items.removeAll { $0 == item } }
                    }
            }
        }
        .listStyle(.inset)
        .frame(width: 220, height: 130)
    }
}

struct TintedRows: View {
    var body: some View {
        List {
            ForEach(["Today", "Tomorrow", "Later"], id: \.self) { day in
                Text(day)
                    .listRowBackground(RoundedRectangle(cornerRadius: 8).fill(.tint.opacity(day == "Today" ? 0.18 : 0.06))
                        .padding(.vertical, 2))
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .frame(width: 220, height: 120)
    }
}

// MARK: - Tables

struct SampleTable: View {
    let style: String
    @State private var rows = FileRow.samples
    @State private var order = [KeyPathComparator(\FileRow.name)]
    @State private var selection: Set<String> = ["b"]

    var body: some View {
        let table = Table(rows, selection: $selection, sortOrder: $order) {
            TableColumn("Name", value: \.name)
            TableColumn("Kind", value: \.kind).width(60)
            TableColumn("Size", value: \.size) { f in
                Text(f.size.formatted(.byteCount(style: .file))).monospacedDigit()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .width(70)
        }
        .onChange(of: order) { rows.sort(using: order) }
        Group {
            switch style {
            case "bordered": table.tableStyle(.bordered(alternatesRowBackgrounds: true))
            case "plainInset": table.tableStyle(.inset(alternatesRowBackgrounds: false))
            default: table.tableStyle(.inset)
            }
        }
        .frame(width: 320, height: 160)
    }
}

struct OutlineTable: View {
    var body: some View {
        Table(of: FileRow.self) {
            TableColumn("Name") { f in Label(f.name, systemImage: f.children == nil ? "doc" : "folder") }
            TableColumn("Kind", value: \.kind).width(60)
        } rows: {
            ForEach(FileRow.tree) { folder in
                if let children = folder.children {
                    DisclosureTableRow(folder) { ForEach(children) { TableRow($0) } }
                } else {
                    TableRow(folder)
                }
            }
        }
        .frame(width: 320, height: 160)
    }
}

// MARK: - Forms

struct GroupedForm: View {
    @State private var name = "Alex Appleseed"
    @State private var sync = true
    @State private var sounds = false
    @State private var theme = "System"
    var body: some View {
        Form {
            Section {
                TextField("Name", text: $name)
                Picker("Appearance", selection: $theme) { ForEach(["System", "Light", "Dark"], id: \.self) { Text($0) } }
            } header: {
                Text("Account")
            } footer: {
                Text("Shown to people you share with.").font(.caption).foregroundStyle(.secondary)
            }
            Section("Options") {
                Toggle(isOn: $sync) {
                    Text("iCloud Sync")
                    Text("Keep your palettes on every Mac.")
                }
                Toggle("Sounds", isOn: $sounds)
            }
        }
        .formStyle(.grouped)
        .frame(width: 340, height: 300)
    }
}

struct ColumnsForm: View {
    @State private var name = "Mac Aesthetic"
    @State private var launch = true
    @State private var size = "Medium"
    @State private var volume = 0.6
    var body: some View {
        Form {
            TextField("Name:", text: $name)
            Picker("Icon size:", selection: $size) { ForEach(["Small", "Medium", "Large"], id: \.self) { Text($0) } }
                .pickerStyle(.radioGroup)
            Toggle("Open at login", isOn: $launch)
            Slider(value: $volume) { Text("Volume:") }
        }
        .formStyle(.columns)
        .frame(width: 320)
        .fixedSize(horizontal: false, vertical: true)
    }
}

struct LabeledContentDemo: View {
    var body: some View {
        Form {
            LabeledContent("Version", value: "1.0 (42)")
            LabeledContent("Size", value: 48_200_000, format: .byteCount(style: .file))
            LabeledContent("Updated") { Text(Date.now, style: .date) }
            LabeledContent {
                Text("Ready").foregroundStyle(.green)
            } label: {
                Text("Status")
                Text("Checked a moment ago")
            }
        }
        .formStyle(.grouped)
        .frame(width: 320, height: 230)
    }
}

struct GroupBoxDemo: View {
    @State private var on = true
    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 6) {
                Toggle("Back up automatically", isOn: $on)
                Text("Last backup: today, 9:41").font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Label("Backup", systemImage: "externaldrive")
        }
        .frame(width: 260)
    }
}

struct DisclosureDemo: View {
    @State private var open = true
    @State private var a = true
    @State private var b = false
    var body: some View {
        DisclosureGroup("Advanced", isExpanded: $open) {
            VStack(alignment: .leading) {
                Toggle("Use hardware acceleration", isOn: $a)
                Toggle("Show debug overlay", isOn: $b)
            }
            .padding(.top, 4)
        }
        .frame(width: 260)
    }
}

struct SheetFooterDemo: View {
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Rename Palette").font(.headline)
                TextField("Name", text: .constant("Sunset")).textFieldStyle(.roundedBorder)
            }
            .padding(16)
            Divider()
            HStack {
                Button("Help", systemImage: "questionmark") {}.labelStyle(.iconOnly).buttonBorderShape(.circle)
                Spacer()
                Button("Cancel", role: .cancel) {}.keyboardShortcut(.cancelAction)
                Button("Rename") {}.keyboardShortcut(.defaultAction)
            }
            .padding(12)
        }
        .frame(width: 300)
        .background(.background, in: .rect(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.separator))
    }
}

// MARK: - Windows

enum WindowChrome: String { case titled, unified, compact, expanded, hidden, plain, sidebar }

/// A drawing of a Mac window, for window styles a card can't host for real.
struct MiniWindow<Content: View>: View {
    var chrome: WindowChrome = .unified
    var title = "Palettes"
    var width: CGFloat = 280
    var height: CGFloat = 170
    @ViewBuilder let content: Content

    private var lights: some View {
        HStack(spacing: 6) {
            Circle().fill(Color(red: 1, green: 0.37, blue: 0.34))
            Circle().fill(Color(red: 1, green: 0.74, blue: 0.18))
            Circle().fill(Color(red: 0.16, green: 0.79, blue: 0.25))
        }
        .frame(width: 42, height: 10)
    }

    private var tools: some View {
        HStack(spacing: 4) {
            ForEach(["square.and.arrow.up", "plus"], id: \.self) {
                Image(systemName: $0).font(.system(size: 10, weight: .medium)).frame(width: 22, height: 20)
            }
        }
        .padding(.horizontal, 2)
        .glassEffect(.regular, in: .capsule)
    }

    var body: some View {
        VStack(spacing: 0) {
            switch chrome {
            case .titled:
                ZStack { Text(title).font(.caption.weight(.semibold)); HStack { lights; Spacer() } }
                    .padding(.horizontal, 10).frame(height: 26)
                Divider()
            case .unified, .compact:
                HStack(spacing: 10) {
                    lights
                    Text(title).font(.caption.weight(.bold))
                    Spacer()
                    tools
                }
                .padding(.horizontal, 10).frame(height: chrome == .compact ? 28 : 40)
            case .expanded:
                ZStack { Text(title).font(.caption.weight(.semibold)); HStack { lights; Spacer() } }
                    .padding(.horizontal, 10).frame(height: 24)
                HStack { tools; Spacer() }.padding(.horizontal, 10).padding(.bottom, 6)
            case .hidden, .plain, .sidebar:
                EmptyView()
            }
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .overlay(alignment: .topLeading) {
            if chrome == .hidden || chrome == .sidebar { lights.padding(chrome == .sidebar ? 16 : 12) }
        }
        .frame(width: width, height: height)
        .background(.background)
        .clipShape(.rect(cornerRadius: chrome == .plain ? 18 : 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: chrome == .plain ? 18 : 14, style: .continuous).strokeBorder(.separator))
        .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
    }
}

/// Placeholder rows inside a drawn window.
struct SketchRows: View {
    var count = 4
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ForEach(0..<count, id: \.self) { i in
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 3).fill(.tint.opacity(0.7)).frame(width: 12, height: 12)
                    RoundedRectangle(cornerRadius: 3).fill(.quaternary).frame(width: CGFloat(60 + (i * 37) % 70), height: 8)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

/// Split views drawn with HSplitView: a real NavigationSplitView inside a card takes over the window's toolbar.
struct LiveSplitView: View {
    let columns: Int
    @State private var selection: String? = "Inbox"
    @State private var item: String? = "Hero.png"

    var body: some View {
        HSplitView {
            List(selection: $selection) {
                ForEach(mailboxes, id: \.0) { name, icon, _ in Label(name, systemImage: icon).tag(name) }
            }
            .listStyle(.sidebar)
            .frame(minWidth: 110, idealWidth: 120)
            if columns == 3 {
                List(FileRow.samples.map(\.name), id: \.self, selection: $item) { Text($0) }
                    .listStyle(.inset)
                    .frame(minWidth: 140)
                Text(item ?? "No Selection").foregroundStyle(.secondary).frame(minWidth: 120, maxWidth: .infinity, maxHeight: .infinity)
                    .background(.background)
            } else {
                Text(selection ?? "No Selection").font(.title2).foregroundStyle(.secondary)
                    .frame(minWidth: 160, maxWidth: .infinity, maxHeight: .infinity)
                    .background(.background)
            }
        }
        .frame(width: columns == 3 ? 440 : 340, height: 190)
        .clipShape(.rect(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.separator))
    }
}

struct InspectorDemo: View {
    @State private var shown = true
    var body: some View {
        HStack(spacing: 0) {
            VStack {
                Toggle("Inspector", systemImage: "sidebar.trailing", isOn: $shown).toggleStyle(.button)
                Spacer()
            }
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.background)
            if shown {
                Divider()
                Form {
                    LabeledContent("Width", value: "320")
                    LabeledContent("Height", value: "240")
                }
                .formStyle(.grouped)
                .frame(width: 160)
                .transition(.move(edge: .trailing))
            }
        }
        .animation(.snappy, value: shown)
        .frame(width: 340, height: 170)
        .clipShape(.rect(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.separator))
    }
}

/// A push and pop drawn with a transition: a NavigationStack inside a card sets the window's title.
struct LiveStack: View {
    @State private var opened: String?
    var body: some View {
        ZStack {
            if let opened {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 6) {
                        Button("Back", systemImage: "chevron.left") { self.opened = nil }
                            .labelStyle(.iconOnly).buttonBorderShape(.circle)
                        Text(opened).font(.headline)
                        Spacer()
                    }
                    .padding(8)
                    Divider()
                    Text("\(opened) opened.").foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .background(.background)
                .transition(.move(edge: .trailing))
            } else {
                List(mailboxes.map(\.0), id: \.self) { name in
                    Button { opened = name } label: {
                        HStack { Text(name); Spacer(); Image(systemName: "chevron.right").foregroundStyle(.tertiary) }
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.inset)
                .transition(.move(edge: .leading))
            }
        }
        .animation(.snappy, value: opened)
        .frame(width: 280, height: 170)
        .clipShape(.rect(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.separator))
    }
}

struct LiveTabs: View {
    let style: String
    var body: some View {
        let tabs = TabView {
            Tab("General", systemImage: "gearshape") { Text("General settings").foregroundStyle(.secondary) }
            Tab("Appearance", systemImage: "paintbrush") { Text("Appearance settings").foregroundStyle(.secondary) }
            Tab("Advanced", systemImage: "gearshape.2") { Text("Advanced settings").foregroundStyle(.secondary) }
        }
        Group {
            if style == "grouped" { tabs.tabViewStyle(.grouped) } else { tabs }
        }
        .padding(8)
        .frame(width: 320, height: 150)
    }
}

struct PresentationDemo: View {
    let kind: String
    @State private var shown = false
    var body: some View {
        switch kind {
        case "sheet":
            Button("Show Sheet") { shown = true }
                .sheet(isPresented: $shown) {
                    VStack(spacing: 12) {
                        Text("A sheet slides down from the title bar.").font(.headline)
                        Button("Done") { shown = false }.keyboardShortcut(.defaultAction)
                    }
                    .padding(24)
                }
        case "popover":
            Button("Show Popover") { shown = true }
                .popover(isPresented: $shown, arrowEdge: .bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Popover").font(.headline)
                        Text("Points at the control that opened it.").foregroundStyle(.secondary)
                    }
                    .padding(14)
                }
        case "alert":
            Button("Show Alert") { shown = true }
                .alert("Delete this palette?", isPresented: $shown) {
                    Button("Delete", role: .destructive) {}
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("You can't undo this.")
                }
        case "confirm":
            Button("Show Dialog") { shown = true }
                .confirmationDialog("Save changes before closing?", isPresented: $shown) {
                    Button("Save") {}
                    Button("Don't Save", role: .destructive) {}
                    Button("Cancel", role: .cancel) {}
                }
        default:
            Text("Hover me for help")
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(.fill.secondary, in: .capsule)
                .help("Tooltips come from .help(\"…\")")
        }
    }
}

// MARK: - Swatches

enum StructureSwatches {
    static var listStyles: [Swatch] {
        [("automatic", "Automatic", "List { … }"),
         ("inset", "Inset", ".listStyle(.inset)"),
         ("insetAlternating", "Inset, Alternating", ".listStyle(.inset(alternatesRowBackgrounds: true))"),
         ("bordered", "Bordered", ".listStyle(.bordered)"),
         ("borderedAlternating", "Bordered, Alternating", ".listStyle(.bordered(alternatesRowBackgrounds: true))"),
         ("sidebar", "Sidebar", ".listStyle(.sidebar)"),
         ("plain", "Plain", ".listStyle(.plain)")].map { key, title, modifier in
            Swatch("list.style.\(key)", title, height: 160, background: false,
                   code: { _ in SwatchCode(swiftUI: "List(mailboxes, selection: $selection) { box in\n    Label(box.name, systemImage: box.icon)\n}\n" + (key == "automatic" ? "" : modifier),
                                           appKit: key.hasPrefix("sidebar") ? "outlineView.style = .sourceList" : "tableView.usesAlternatingRowBackgroundColors = \(key.contains("Alternating"))\ntableView.style = .\(key.hasPrefix("bordered") ? "fullWidth" : "inset")",
                                           uiKit: nil) }) {
                SampleList(style: key)
            }
        }
    }

    static var listRows: [Swatch] {
        [
            Swatch("list.badges", "Badges", caption: "Counts on the trailing edge.", height: 170, background: false,
                   code: { _ in .swiftUI("Label(\"Inbox\", systemImage: \"tray\")\n    .badge(12)") }) { BadgeList() },
            Swatch("list.subtitle", "Icon, Title and Subtitle", height: 170, background: false,
                   code: { _ in .swiftUI("HStack(spacing: 10) {\n    Image(systemName: \"doc.fill\").font(.title2).foregroundStyle(.tint)\n    VStack(alignment: .leading) {\n        Text(file.name)\n        Text(file.detail).font(.caption).foregroundStyle(.secondary)\n    }\n}") }) { SubtitleList() },
            Swatch("list.outline", "Outline", caption: "Rows with children get a disclosure triangle.", height: 170,
                   background: false,
                   code: { _ in SwatchCode(swiftUI: "List(tree, children: \\.children, selection: $selection) { item in\n    Label(item.name, systemImage: item.children == nil ? \"doc\" : \"folder\")\n}",
                                           appKit: "let outline = NSOutlineView()  // with an NSOutlineViewDataSource", uiKit: nil) }) { OutlineList() },
            Swatch("list.collapsible", "Collapsible Sections", caption: "Click a header to fold it.", height: 170,
                   background: false,
                   code: { _ in .swiftUI("Section(\"Favourites\", isExpanded: $showFavourites) {\n    Label(\"Desktop\", systemImage: \"menubar.dock.rectangle\")\n}") }) { CollapsibleSections() },
            Swatch("list.reorder", "Drag to Reorder", height: 160, background: false,
                   code: { _ in .swiftUI("ForEach(items, id: \\.self) { Text($0) }\n    .onMove { items.move(fromOffsets: $0, toOffset: $1) }") }) { ReorderList() },
            Swatch("list.swipe", "Swipe Actions and Context Menu", caption: "Swipe with two fingers, or right-click.",
                   height: 140, background: false,
                   code: { _ in SwatchCode(swiftUI: "Text(item)\n    .swipeActions(edge: .trailing) {\n        Button(\"Delete\", systemImage: \"trash\", role: .destructive) { delete(item) }\n        Button(\"Flag\", systemImage: \"flag\") { }.tint(.orange)\n    }\n    .contextMenu {\n        Button(\"Flag\", systemImage: \"flag\") { }\n    }",
                                           appKit: "func tableView(_ tableView: NSTableView, rowActionsForRow row: Int,\n               edge: NSTableView.RowActionEdge) -> [NSTableViewRowAction]",
                                           uiKit: "UISwipeActionsConfiguration(actions: [delete, flag])") }) { SwipeList() },
            Swatch("list.tinted", "Custom Row Backgrounds", caption: "Hidden separators and your own row shapes.",
                   height: 130, background: false,
                   code: { _ in .swiftUI("Text(day)\n    .listRowBackground(RoundedRectangle(cornerRadius: 8)\n        .fill(.tint.opacity(0.18)).padding(.vertical, 2))\n    .listRowSeparator(.hidden)\n// on the List:\n.scrollContentBackground(.hidden)") }) { TintedRows() },
        ]
    }

    static var tables: [Swatch] {
        let code = "Table(files, selection: $selection, sortOrder: $sortOrder) {\n    TableColumn(\"Name\", value: \\.name)\n    TableColumn(\"Kind\", value: \\.kind).width(60)\n    TableColumn(\"Size\", value: \\.size) { Text($0.size.formatted(.byteCount(style: .file))) }\n}\n.onChange(of: sortOrder) { files.sort(using: sortOrder) }"
        return [
            Swatch("table.inset", "Sortable Table", caption: "Click a column header to sort.", height: 170, background: false,
                   code: { _ in SwatchCode(swiftUI: code + "\n.tableStyle(.inset)", appKit: "let table = NSTableView()\ntable.style = .inset\ncolumn.sortDescriptorPrototype = NSSortDescriptor(key: \"name\", ascending: true)",
                                           uiKit: nil) }) { SampleTable(style: "inset") },
            Swatch("table.bordered", "Bordered, Alternating", height: 170, background: false,
                   code: { _ in SwatchCode(swiftUI: code + "\n.tableStyle(.bordered(alternatesRowBackgrounds: true))",
                                           appKit: "table.style = .fullWidth\ntable.usesAlternatingRowBackgroundColors = true\ntable.gridStyleMask = [.solidVerticalGridLineMask]", uiKit: nil) }) { SampleTable(style: "bordered") },
            Swatch("table.plain", "Inset, Plain Rows", height: 170, background: false,
                   code: { _ in .swiftUI(code + "\n.tableStyle(.inset(alternatesRowBackgrounds: false))") }) { SampleTable(style: "plainInset") },
            Swatch("table.outline", "Outline Table", caption: "Disclosure rows in a table.", height: 170, background: false,
                   code: { _ in .swiftUI("Table(of: FileRow.self) {\n    TableColumn(\"Name\") { Label($0.name, systemImage: \"folder\") }\n} rows: {\n    ForEach(folders) { folder in\n        DisclosureTableRow(folder) {\n            ForEach(folder.children) { TableRow($0) }\n        }\n    }\n}") }) { OutlineTable() },
        ]
    }

    static var grids: [Swatch] {
        [
            Swatch("grid.lazy", "Adaptive Grid", caption: "As many columns as fit.", height: 150, background: false,
                   code: { _ in .swiftUI("LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 8)], spacing: 8) {\n    ForEach(colors, id: \\.self) { color in\n        RoundedRectangle(cornerRadius: 8).fill(color).aspectRatio(1, contentMode: .fit)\n    }\n}") }) {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 8)], spacing: 8) {
                    ForEach(Array([Color.red, .orange, .yellow, .green, .mint, .teal, .cyan, .blue, .indigo, .purple, .pink, .brown].enumerated()), id: \.offset) {
                        RoundedRectangle(cornerRadius: 8).fill($0.element.gradient).aspectRatio(1, contentMode: .fit)
                    }
                }
                .frame(width: 260)
            },
            Swatch("grid.aligned", "Aligned Grid", caption: "Grid lines columns up across rows.", height: 130,
                   background: false,
                   code: { _ in .swiftUI("Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {\n    GridRow {\n        Text(\"Name\").gridColumnAlignment(.trailing)\n        Text(\"Mac Aesthetic\")\n    }\n    Divider().gridCellUnsizedAxes(.horizontal)\n    GridRow { Text(\"Version\"); Text(\"1.0\") }\n}") }) {
                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                    GridRow { Text("Name").foregroundStyle(.secondary).gridColumnAlignment(.trailing); Text("Mac Aesthetic") }
                    Divider().gridCellUnsizedAxes(.horizontal)
                    GridRow { Text("Version").foregroundStyle(.secondary); Text("1.0") }
                    GridRow { Text("Minimum").foregroundStyle(.secondary); Text("macOS 26") }
                }
                .fixedSize()
            },
        ]
    }

    static var forms: [Swatch] {
        [
            Swatch("form.grouped", "Grouped", caption: "The System Settings look: rounded sections, labels left, controls right.",
                   height: 310, background: false,
                   code: { _ in .swiftUI("Form {\n    Section {\n        TextField(\"Name\", text: $name)\n        Picker(\"Appearance\", selection: $theme) { … }\n    } header: {\n        Text(\"Account\")\n    } footer: {\n        Text(\"Shown to people you share with.\")\n    }\n    Section(\"Options\") {\n        Toggle(isOn: $sync) {\n            Text(\"iCloud Sync\")\n            Text(\"Keep your palettes on every Mac.\")   // becomes the subtitle\n        }\n    }\n}\n.formStyle(.grouped)") }) { GroupedForm() },
            Swatch("form.columns", "Columns", caption: "Classic Mac settings: trailing-aligned labels.", height: 200,
                   background: false,
                   code: { _ in .swiftUI("Form {\n    TextField(\"Name:\", text: $name)\n    Picker(\"Icon size:\", selection: $size) { … }\n        .pickerStyle(.radioGroup)\n    Toggle(\"Open at login\", isOn: $launch)\n}\n.formStyle(.columns)") }) { ColumnsForm() },
            Swatch("form.labeledcontent", "Labelled Values", caption: "Read-only rows, formatted for you.", height: 240,
                   background: false,
                   code: { _ in .swiftUI("LabeledContent(\"Version\", value: \"1.0 (42)\")\nLabeledContent(\"Size\", value: bytes, format: .byteCount(style: .file))\nLabeledContent {\n    Text(\"Ready\").foregroundStyle(.green)\n} label: {\n    Text(\"Status\")\n    Text(\"Checked a moment ago\")\n}") }) { LabeledContentDemo() },
        ]
    }

    static var containers: [Swatch] {
        [
            Swatch("form.groupbox", "Group Box", height: 110, background: false,
                   code: { _ in SwatchCode(swiftUI: "GroupBox {\n    Toggle(\"Back up automatically\", isOn: $on)\n} label: {\n    Label(\"Backup\", systemImage: \"externaldrive\")\n}",
                                           appKit: "let box = NSBox()\nbox.title = \"Backup\"", uiKit: nil) }) { GroupBoxDemo() },
            Swatch("form.disclosure", "Disclosure Group", caption: "Hides advanced options until needed.", height: 110,
                   background: false,
                   code: { _ in .swiftUI("DisclosureGroup(\"Advanced\", isExpanded: $showAdvanced) {\n    Toggle(\"Use hardware acceleration\", isOn: $gpu)\n}") }) { DisclosureDemo() },
            Swatch("form.sheetfooter", "Dialog Footer", caption: "Help on the left; Cancel and the default button on the right.",
                   height: 150, background: true,
                   code: { _ in .swiftUI("HStack {\n    Button(\"Help\", systemImage: \"questionmark\") { }\n        .labelStyle(.iconOnly).buttonBorderShape(.circle)\n    Spacer()\n    Button(\"Cancel\", role: .cancel) { }.keyboardShortcut(.cancelAction)\n    Button(\"Rename\") { }.keyboardShortcut(.defaultAction)\n}") }) { SheetFooterDemo() },
        ]
    }

    static var splits: [Swatch] {
        [
            Swatch("nav.split2", "Sidebar and Detail", caption: "Live: pick a mailbox. Built from HSplitView so it fits a card.",
                   height: 200, background: false, badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: "NavigationSplitView {\n    List(mailboxes, selection: $selection) { Label($0.name, systemImage: $0.icon) }\n} detail: {\n    MailboxView(selection)\n}",
                                           appKit: "let split = NSSplitViewController()\nsplit.addSplitViewItem(NSSplitViewItem(sidebarWithViewController: sidebar))\nsplit.addSplitViewItem(NSSplitViewItem(viewController: detail))",
                                           uiKit: "UISplitViewController(style: .doubleColumn)") }) { LiveSplitView(columns: 2) },
            Swatch("nav.split3", "Three Columns", caption: "Sidebar, list and detail, like Mail.", height: 200, background: false,
                   badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: "NavigationSplitView {\n    Sidebar()\n} content: {\n    MessageList()\n} detail: {\n    MessageView()\n}",
                                           appKit: "split.addSplitViewItem(NSSplitViewItem(contentListWithViewController: list))",
                                           uiKit: "UISplitViewController(style: .tripleColumn)") }) { LiveSplitView(columns: 3) },
            Swatch("nav.inspector", "Inspector", caption: "A trailing panel for details of the selection.", height: 180,
                   background: false, badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: "ContentView()\n    .inspector(isPresented: $showInspector) {\n        InspectorView()\n            .inspectorColumnWidth(min: 200, ideal: 250, max: 400)\n    }",
                                           appKit: "split.addSplitViewItem(NSSplitViewItem(inspectorWithViewController: inspector))", uiKit: nil) }) { InspectorDemo() },
            Swatch("nav.stack", "Navigation Stack", caption: "Live: click a row, then go back.", height: 180, background: false,
                   badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: "NavigationStack {\n    List(mailboxes) { box in\n        NavigationLink(box.name) { MailboxView(box) }\n    }\n    .navigationTitle(\"Mailboxes\")\n}",
                                           appKit: nil, uiKit: "navigationController.pushViewController(detail, animated: true)") }) { LiveStack() },
            Swatch("nav.hsplit", "Split View", caption: "Drag the divider.", height: 140, background: false,
                   code: { _ in SwatchCode(swiftUI: "HSplitView {\n    Navigator()\n    Editor()\n}\n// VSplitView stacks them", appKit: "let split = NSSplitView()\nsplit.isVertical = true\nsplit.dividerStyle = .thin", uiKit: nil) }) {
                HSplitView {
                    Color.accentColor.opacity(0.15).frame(minWidth: 60).overlay(Text("Left").font(.caption))
                    Color.secondary.opacity(0.12).frame(minWidth: 60).overlay(Text("Right").font(.caption))
                }
                .frame(width: 260, height: 110)
                .clipShape(.rect(cornerRadius: 10))
            },
        ]
    }

    static var tabs: [Swatch] {
        [
            Swatch("nav.tabs.automatic", "Tabs", caption: "Live.", height: 160, background: false,
                   code: { _ in SwatchCode(swiftUI: "TabView {\n    Tab(\"General\", systemImage: \"gearshape\") { GeneralView() }\n    Tab(\"Appearance\", systemImage: \"paintbrush\") { AppearanceView() }\n}",
                                           appKit: "let tabs = NSTabView()\ntabs.addTabViewItem(NSTabViewItem(viewController: general))",
                                           uiKit: "UITabBarController()") }) { LiveTabs(style: "automatic") },
            Swatch("nav.tabs.grouped", "Grouped Tabs", caption: "Live.", height: 160, background: false, badge: "macOS 15+",
                   code: { _ in .swiftUI("TabView { … }\n    .tabViewStyle(.grouped)") }) { LiveTabs(style: "grouped") },
            Swatch("nav.tabbar.ios", "Floating Tab Bar", caption: "iPhone's Liquid Glass tab bar, drawn on the Mac.", height: 110,
                   badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: "TabView {\n    Tab(\"Home\", systemImage: \"house\") { HomeView() }\n    Tab(\"Search\", systemImage: \"magnifyingglass\", role: .search) { SearchView() }\n}\n.tabBarMinimizeBehavior(.onScrollDown)",
                                           appKit: nil, uiKit: "tabBarController.tabBarMinimizeBehavior = .onScrollDown") }) {
                HStack(spacing: 10) {
                    HStack(spacing: 22) {
                        ForEach(Array(["house.fill", "square.grid.2x2", "heart", "person"].enumerated()), id: \.offset) { i, s in
                            VStack(spacing: 2) {
                                Image(systemName: s).font(.system(size: 15))
                                Text(["Home", "Browse", "Saved", "Profile"][i]).font(.system(size: 8, weight: .medium))
                            }
                            .foregroundStyle(i == 0 ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
                        }
                    }
                    .padding(.horizontal, 18).padding(.vertical, 8)
                    .glassEffect(.regular, in: .capsule)
                    Image(systemName: "magnifyingglass").font(.system(size: 15)).frame(width: 44, height: 44)
                        .glassEffect(.regular, in: .circle)
                }
            },
        ]
    }

    static var windowStyles: [Swatch] {
        let styles: [(WindowChrome, String, String, String, String)] = [
            (.unified, "Unified Toolbar", "Title and toolbar share one bar. The default with a toolbar.",
             "WindowGroup { ContentView() }\n    .windowToolbarStyle(.unified)", "window.toolbarStyle = .unified"),
            (.compact, "Unified Compact", "A shorter bar for small or utility windows.",
             "WindowGroup { ContentView() }\n    .windowToolbarStyle(.unifiedCompact)", "window.toolbarStyle = .unifiedCompact"),
            (.expanded, "Expanded Toolbar", "Title above, toolbar below, as in Settings with tabs.",
             "WindowGroup { ContentView() }\n    .windowToolbarStyle(.expanded)", "window.toolbarStyle = .expanded"),
            (.titled, "Title Bar Only", "No toolbar; a plain title bar.",
             "WindowGroup { ContentView() }\n    .windowStyle(.titleBar)", "window.styleMask = [.titled, .closable, .miniaturizable, .resizable]"),
            (.hidden, "Hidden Title Bar", "Content runs to the top edge; only the window buttons remain.",
             "WindowGroup { ContentView() }\n    .windowStyle(.hiddenTitleBar)",
             "window.titlebarAppearsTransparent = true\nwindow.titleVisibility = .hidden\nwindow.styleMask.insert(.fullSizeContentView)"),
            (.plain, "Plain", "No chrome at all. For custom shapes and overlays.",
             "Window(\"Overlay\", id: \"overlay\") { ContentView() }\n    .windowStyle(.plain)",
             "let window = NSWindow(contentRect: rect, styleMask: [.borderless], backing: .buffered, defer: false)\nwindow.isOpaque = false\nwindow.backgroundColor = .clear"),
            (.sidebar, "Floating Sidebar", "macOS 26: the sidebar floats as glass inside the window.",
             "NavigationSplitView {\n    Sidebar()\n} detail: {\n    Detail()\n}\n// The glass sidebar is automatic on macOS 26.",
             "NSSplitViewItem(sidebarWithViewController: sidebar)"),
        ]
        return styles.map { chrome, title, caption, swift, appKit in
            Swatch("window.\(chrome.rawValue)", title, caption: caption, height: 200, badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: swift, appKit: appKit, uiKit: nil) }) {
                MiniWindow(chrome: chrome) {
                    switch chrome {
                    case .hidden:
                        LinearGradient(colors: [.accentColor.opacity(0.6), .purple.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            .overlay(Text("Full-bleed content").font(.caption.weight(.semibold)).foregroundStyle(.white))
                    case .plain:
                        ZStack {
                            Rectangle().fill(.ultraThinMaterial)
                            VStack(spacing: 4) {
                                Image(systemName: "waveform").font(.title)
                                Text("Now Playing").font(.caption.weight(.semibold))
                            }
                        }
                    case .sidebar:
                        HStack(spacing: 0) {
                            SketchRows(count: 5).padding(.top, 22)
                                .frame(width: 100)
                                .background(.regularMaterial, in: .rect(cornerRadius: 10, style: .continuous))
                                .padding(6)
                            SketchRows(count: 3)
                        }
                    default:
                        SketchRows()
                    }
                }
            }
        }
    }

    static var presentations: [Swatch] {
        [("sheet", "Sheet", "Live: attached to the window, for a focused task.",
          "Button(\"Rename…\") { showSheet = true }\n    .sheet(isPresented: $showSheet) {\n        RenameView()\n    }", "window.beginSheet(sheetWindow) { response in }"),
         ("popover", "Popover", "Live: points at the control that opened it.",
          "Button(\"Info\") { showPopover = true }\n    .popover(isPresented: $showPopover, arrowEdge: .bottom) {\n        InfoView().padding()\n    }",
          "let popover = NSPopover()\npopover.behavior = .transient\npopover.show(relativeTo: button.bounds, of: button, preferredEdge: .maxY)"),
         ("alert", "Alert", "Live: stops everything for one decision.",
          ".alert(\"Delete this palette?\", isPresented: $showAlert) {\n    Button(\"Delete\", role: .destructive) { delete() }\n    Button(\"Cancel\", role: .cancel) { }\n} message: {\n    Text(\"You can't undo this.\")\n}",
          "let alert = NSAlert()\nalert.messageText = \"Delete this palette?\"\nalert.alertStyle = .warning\nalert.addButton(withTitle: \"Delete\").hasDestructiveAction = true\nalert.addButton(withTitle: \"Cancel\")\nalert.beginSheetModal(for: window)"),
         ("confirm", "Confirmation Dialog", "Live: several choices for one action.",
          ".confirmationDialog(\"Save changes before closing?\", isPresented: $showDialog) {\n    Button(\"Save\") { save() }\n    Button(\"Don't Save\", role: .destructive) { close() }\n    Button(\"Cancel\", role: .cancel) { }\n}", "// An NSAlert with three buttons"),
         ("help", "Tooltip", "Hover to see it.", "Text(\"Hover me\")\n    .help(\"Tooltips come from .help(\\\"…\\\")\")",
          "view.toolTip = \"Tooltips come from toolTip\"")].map { key, title, caption, swift, appKit in
            Swatch("present.\(key)", title, caption: caption, height: 70, background: false,
                   code: { _ in SwatchCode(swiftUI: swift, appKit: appKit, uiKit: nil) }) { PresentationDemo(kind: key) }
        }
    }

    static var toolbars: [Swatch] {
        [
            Swatch("toolbar.groups", "Toolbar Groups", caption: "macOS 26 groups items in glass; spacers split the groups.",
                   height: 110, badge: "Approximated",
                   code: { _ in .swiftUI(".toolbar {\n    ToolbarItemGroup {\n        Button(\"Bold\", systemImage: \"bold\") { }\n        Button(\"Italic\", systemImage: \"italic\") { }\n    }\n    ToolbarSpacer(.fixed)\n    ToolbarItem {\n        Button(\"Share\", systemImage: \"square.and.arrow.up\") { }\n    }\n    ToolbarItem {\n        Button(\"Add\", systemImage: \"plus\") { }\n            .buttonStyle(.glassProminent)\n    }\n}") }) {
                HStack(spacing: 10) {
                    HStack(spacing: 2) {
                        ForEach(["bold", "italic", "underline"], id: \.self) { Image(systemName: $0).frame(width: 30, height: 28) }
                    }
                    .padding(.horizontal, 4)
                    .glassEffect(.regular, in: .capsule)
                    Image(systemName: "square.and.arrow.up").frame(width: 36, height: 28).glassEffect(.regular, in: .capsule)
                    Image(systemName: "plus").foregroundStyle(.white).frame(width: 36, height: 28)
                        .glassEffect(.regular.tint(.accentColor), in: .capsule)
                }
                .font(.system(size: 13, weight: .medium))
            },
            Swatch("toolbar.search", "Toolbar Search", caption: "The search field this window uses.", height: 90,
                   badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: ".searchable(text: $query, placement: .toolbar, prompt: \"Search\")",
                                           appKit: "let item = NSSearchToolbarItem(itemIdentifier: .init(\"search\"))", uiKit: nil) }) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    Text("Search").foregroundStyle(.tertiary)
                    Spacer()
                }
                .padding(.horizontal, 10)
                .frame(width: 200, height: 30)
                .glassEffect(.regular, in: .capsule)
            },
            Swatch("panel.hud", "HUD Panel", caption: "A dark floating panel for tools over media.", height: 150,
                   badge: "Approximated",
                   code: { _ in SwatchCode(swiftUI: "UtilityWindow(\"Adjust\", id: \"adjust\") {\n    AdjustView()\n}",
                                           appKit: "let panel = NSPanel(contentRect: rect,\n                    styleMask: [.hudWindow, .utilityWindow, .titled, .closable],\n                    backing: .buffered, defer: false)\npanel.isFloatingPanel = true",
                                           uiKit: nil) }) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Circle().fill(.white.opacity(0.5)).frame(width: 8, height: 8)
                        Spacer()
                        Text("Adjust").font(.caption.weight(.semibold))
                        Spacer()
                        Color.clear.frame(width: 8, height: 8)
                    }
                    ForEach(["Exposure", "Contrast", "Warmth"], id: \.self) { name in
                        HStack {
                            Text(name).font(.caption2).frame(width: 52, alignment: .leading)
                            Capsule().fill(.white.opacity(0.25)).frame(height: 4)
                                .overlay(alignment: .leading) { Capsule().fill(.white).frame(width: 50, height: 4) }
                        }
                    }
                }
                .foregroundStyle(.white)
                .padding(10)
                .frame(width: 200)
                .background(.black.opacity(0.72), in: .rect(cornerRadius: 10))
                .environment(\.colorScheme, .dark)
            },
        ]
    }

    static var iOSOnly: [Swatch] {
        [
            iOSOnlySwatch("nav.largetitle", "Large Titles", caption: "The big title that shrinks as you scroll.",
                          code: "NavigationStack {\n    List { … }\n        .navigationTitle(\"Library\")\n        .navigationBarTitleDisplayMode(.large)\n}"),
            iOSOnlySwatch("sheet.detents", "Sheet Detents", caption: "Half-height sheets you drag up.",
                          code: ".sheet(isPresented: $show) {\n    DetailView()\n        .presentationDetents([.medium, .large])\n        .presentationDragIndicator(.visible)\n}"),
            iOSOnlySwatch("fullscreencover", "Full Screen Cover", caption: "Covers the whole screen.",
                          code: ".fullScreenCover(isPresented: $show) { PlayerView() }"),
        ]
    }
}
