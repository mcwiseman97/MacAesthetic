import AppKit
import SwiftUI

// MARK: - Custom button styles

/// The look of each custom style, drawn for any pressed and hover state so a card can show both.
struct CustomButtonLook<Label: View>: View {
    let kind: String
    let pressed: Bool
    var hovered = false
    @ViewBuilder let label: Label

    var body: some View {
        switch kind {
        case "scale":
            label.font(.body.weight(.semibold)).foregroundStyle(.white)
                .padding(.horizontal, 18).padding(.vertical, 9)
                .background(.tint, in: .capsule)
                .scaleEffect(pressed ? 0.93 : 1)
                .animation(.snappy(duration: 0.18), value: pressed)
        case "pill":
            label.font(.body.weight(.semibold)).foregroundStyle(.tint)
                .padding(.horizontal, 18).padding(.vertical, 9)
                .background(.tint.opacity(pressed ? 0.32 : hovered ? 0.22 : 0.14), in: .capsule)
        case "outline":
            label.font(.body.weight(.semibold)).foregroundStyle(.tint)
                .padding(.horizontal, 18).padding(.vertical, 8)
                .background(.tint.opacity(pressed ? 0.14 : 0), in: .capsule)
                .overlay(Capsule().strokeBorder(.tint, lineWidth: 1.5))
        case "gradient":
            label.font(.body.weight(.bold)).foregroundStyle(.white)
                .padding(.horizontal, 20).padding(.vertical, 10)
                .background(.tint, in: .rect(cornerRadius: 12, style: .continuous))
                .overlay(LinearGradient(colors: [.white.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom),
                         in: .rect(cornerRadius: 12, style: .continuous))
                .shadow(color: .black.opacity(pressed ? 0.12 : 0.3), radius: pressed ? 3 : 10, y: pressed ? 1 : 5)
                .brightness(pressed ? -0.08 : 0)
        case "raised":
            label.font(.body.weight(.bold)).foregroundStyle(.white)
                .padding(.horizontal, 20).padding(.vertical, 10)
                .background(.tint, in: .rect(cornerRadius: 12, style: .continuous))
                .offset(y: pressed ? 4 : 0)
                .background(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous).fill(.tint).brightness(-0.25)
                        .offset(y: 4)
                }
                .animation(.snappy(duration: 0.1), value: pressed)
        default: // hover
            label.font(.body.weight(.medium))
                .padding(.horizontal, 14).padding(.vertical, 7)
                .background(.fill.secondary.opacity(hovered || pressed ? 1 : 0), in: .rect(cornerRadius: 8))
                .foregroundStyle(hovered ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
                .animation(.easeOut(duration: 0.12), value: hovered)
        }
    }
}

struct LabButtonStyle: ButtonStyle {
    let kind: String
    func makeBody(configuration: Configuration) -> some View { LabButtonBody(kind: kind, configuration: configuration) }
}

private struct LabButtonBody: View {
    let kind: String
    let configuration: ButtonStyleConfiguration
    @State private var hovering = false

    var body: some View {
        CustomButtonLook(kind: kind, pressed: configuration.isPressed, hovered: hovering) { configuration.label }
            .onHover { hovering = $0 }
    }
}

// MARK: - Swatches

enum ButtonSwatches {
    private static func suffix(_ m: LabModel) -> String { ControlSwatches.sizeSuffix(m) }
    private static func sized<V: View>(_ v: V) -> some View { ControlSwatches.sized(v) }

    static var roles: [Swatch] {
        [
            Swatch("button.role.destructive", "Destructive", caption: "Red where the style allows it, and read out as destructive.",
                   height: 80, background: false,
                   code: { m in SwatchCode(swiftUI: "Button(\"Delete\", role: .destructive) { }\n    .buttonStyle(.borderedProminent)" + suffix(m),
                                           appKit: "button.hasDestructiveAction = true",
                                           uiKit: "UIAction(title: \"Delete\", attributes: .destructive) { _ in }") }) {
                sized(HStack(spacing: 10) {
                    Button("Delete", role: .destructive) {}.buttonStyle(.bordered)
                    Button("Delete", role: .destructive) {}.buttonStyle(.borderedProminent)
                }.fixedSize())
            },
            Swatch("button.role.default", "Default and Cancel", caption: "Return presses the default; Escape presses Cancel.",
                   height: 80, background: false,
                   code: { m in SwatchCode(swiftUI: "Button(\"Cancel\", role: .cancel) { }\n    .keyboardShortcut(.cancelAction)\nButton(\"Save\") { }\n    .keyboardShortcut(.defaultAction)" + suffix(m),
                                           appKit: "saveButton.keyEquivalent = \"\\r\"\ncancelButton.keyEquivalent = \"\\u{1b}\"",
                                           uiKit: nil) }) {
                sized(HStack(spacing: 10) {
                    Button("Cancel", role: .cancel) {}
                    Button("Save") {}.buttonStyle(.borderedProminent)
                }.fixedSize())
            },
            Swatch("button.role.closeconfirm", "Close and Confirm", caption: "Roles that draw their own symbol.", height: 80,
                   background: true, badge: "macOS 26+",
                   code: { _ in .swiftUI("Button(role: .close) { dismiss() }\nButton(role: .confirm) { save() }\n    .buttonStyle(.glassProminent)") }) {
                sized(HStack(spacing: 12) {
                    Button(role: .close) {}.buttonStyle(.glass)
                    Button(role: .confirm) {}.buttonStyle(.glassProminent)
                }.fixedSize())
            },
        ]
    }

    static var shapes: [Swatch] {
        let shapes: [(String, String, ButtonBorderShape)] = [
            ("automatic", "Automatic", .automatic), ("capsule", "Capsule", .capsule),
            ("roundedRectangle", "Rounded Rectangle", .roundedRectangle(radius: 4)), ("circle", "Circle", .circle),
        ]
        return shapes.map { key, title, shape in
            Swatch("button.shape.\(key)", title, height: 80, background: false,
                   code: { m in .swiftUI("Button(\"Action\") { }\n    .buttonStyle(.borderedProminent)\n    .buttonBorderShape(.\(key == "roundedRectangle" ? "roundedRectangle(radius: 4)" : key))" + suffix(m)) }) {
                sized(HStack(spacing: 10) {
                    if key == "circle" {
                        Button("Add", systemImage: "plus") {}.labelStyle(.iconOnly).buttonStyle(.bordered).buttonBorderShape(shape)
                        Button("Add", systemImage: "plus") {}.labelStyle(.iconOnly).buttonStyle(.borderedProminent).buttonBorderShape(shape)
                    } else {
                        Button("Action") {}.buttonStyle(.bordered).buttonBorderShape(shape)
                        Button("Action") {}.buttonStyle(.borderedProminent).buttonBorderShape(shape)
                    }
                }.fixedSize())
            }
        }
    }

    static var tintAndSizing: [Swatch] {
        [
            Swatch("button.tinted", "Tinted", caption: "The toolbar tint on prominent and bordered buttons.", height: 80,
                   background: false,
                   code: { m in .swiftUI("Button(\"Action\") { }\n    .buttonStyle(.borderedProminent)\n    .tint(\(m.tint.swiftLiteral))" + suffix(m)) }) {
                sized(HStack(spacing: 10) {
                    Button("Action") {}.buttonStyle(.bordered)
                    Button("Action") {}.buttonStyle(.borderedProminent)
                }.fixedSize())
            },
            Swatch("button.flexible", "Flexible Width", caption: "Buttons that share a row fill it evenly.", height: 80,
                   background: false, badge: "macOS 26+",
                   code: { m in .swiftUI("HStack {\n    Button(\"Decline\") { }\n    Button(\"Accept\") { }.buttonStyle(.borderedProminent)\n}\n.buttonSizing(.flexible)" + suffix(m)) }) {
                sized(HStack(spacing: 10) {
                    Button("Decline") {}
                    Button("Accept") {}.buttonStyle(.borderedProminent)
                }
                .buttonSizing(.flexible)
                .frame(maxWidth: 260))
            },
            Swatch("button.content", "Title, Icon or Both", caption: "One Label, three label styles.", height: 80,
                   background: false,
                   code: { m in .swiftUI("Button(\"Share\", systemImage: \"square.and.arrow.up\") { }\n    .labelStyle(.iconOnly)   // .titleAndIcon, .titleOnly" + suffix(m)) }) {
                sized(HStack(spacing: 10) {
                    Button("Share", systemImage: "square.and.arrow.up") {}.labelStyle(.titleAndIcon)
                    Button("Share", systemImage: "square.and.arrow.up") {}.labelStyle(.iconOnly)
                    Button("Share", systemImage: "square.and.arrow.up") {}.labelStyle(.titleOnly)
                }.fixedSize())
            },
        ]
    }

    static var groupsAndMenus: [Swatch] {
        [
            Swatch("controlgroup.automatic", "Control Group", caption: "Related actions joined together.", height: 80,
                   background: false,
                   code: { m in .swiftUI("ControlGroup {\n    Button(\"Bold\", systemImage: \"bold\") { }\n    Button(\"Italic\", systemImage: \"italic\") { }\n    Button(\"Underline\", systemImage: \"underline\") { }\n}" + suffix(m)) }) {
                sized(ControlGroup {
                    Button("Bold", systemImage: "bold") {}
                    Button("Italic", systemImage: "italic") {}
                    Button("Underline", systemImage: "underline") {}
                }.fixedSize())
            },
            Swatch("controlgroup.navigation", "Navigation Group", caption: "Back and forward, as in a toolbar.", height: 80,
                   background: false,
                   code: { m in .swiftUI("ControlGroup {\n    Button(\"Back\", systemImage: \"chevron.left\") { }\n    Button(\"Forward\", systemImage: \"chevron.right\") { }\n}\n.controlGroupStyle(.navigation)" + suffix(m)) }) {
                sized(ControlGroup {
                    Button("Back", systemImage: "chevron.left") {}
                    Button("Forward", systemImage: "chevron.right") {}
                }.controlGroupStyle(.navigation).fixedSize())
            },
            Swatch("menu.button", "Menu", caption: "A button that opens a menu.", height: 80, background: false,
                   code: { m in SwatchCode(swiftUI: "Menu(\"Sort\") {\n    Button(\"Name\") { }\n    Button(\"Date\") { }\n}" + suffix(m),
                                           appKit: "let popUp = NSPopUpButton(frame: .zero, pullsDown: true)\npopUp.addItems(withTitles: [\"Sort\", \"Name\", \"Date\"])",
                                           uiKit: "button.menu = UIMenu(children: [\n    UIAction(title: \"Name\") { _ in },\n    UIAction(title: \"Date\") { _ in },\n])\nbutton.showsMenuAsPrimaryAction = true") }) {
                sized(Menu("Sort") {
                    Button("Name") {}
                    Button("Date") {}
                }.fixedSize())
            },
            Swatch("menu.split", "Split Button", caption: "Click runs the main action; the arrow opens more.", height: 80,
                   background: false,
                   code: { m in .swiftUI("Menu(\"Export\") {\n    Button(\"Export as PDF\") { }\n    Button(\"Export as PNG\") { }\n} primaryAction: {\n    export()\n}" + suffix(m)) }) {
                sized(Menu("Export") {
                    Button("Export as PDF") {}
                    Button("Export as PNG") {}
                } primaryAction: {}.fixedSize())
            },
            Swatch("menu.borderless", "Borderless Menu", caption: "A menu that reads as text, for toolbars and footers.",
                   height: 80, background: false,
                   code: { m in .swiftUI("Menu(\"Newest First\") {\n    Button(\"Newest First\") { }\n    Button(\"Oldest First\") { }\n}\n.menuStyle(.borderlessButton)\n.menuIndicator(.visible)" + suffix(m)) }) {
                sized(Menu("Newest First") {
                    Button("Newest First") {}
                    Button("Oldest First") {}
                }.menuStyle(.borderlessButton).fixedSize())
            },
        ]
    }

    static var special: [Swatch] {
        [
            Swatch("button.link", "Link", caption: "Opens a URL in the browser.", height: 70, background: false,
                   code: { _ in SwatchCode(swiftUI: "Link(\"Human Interface Guidelines\",\n     destination: URL(string: \"https://developer.apple.com/design/\")!)",
                                           appKit: "NSWorkspace.shared.open(url)", uiKit: "UIApplication.shared.open(url)") }) {
                Link("Human Interface Guidelines", destination: URL(string: "https://developer.apple.com/design/")!)
            },
            Swatch("button.share", "Share Link", caption: "The system share menu.", height: 70, background: false,
                   code: { _ in SwatchCode(swiftUI: "ShareLink(item: URL(string: \"https://apple.com\")!)",
                                           appKit: "let picker = NSSharingServicePicker(items: [url])\npicker.show(relativeTo: .zero, of: button, preferredEdge: .minY)",
                                           uiKit: "present(UIActivityViewController(activityItems: [url], applicationActivities: nil), animated: true)") }) {
                ShareLink(item: URL(string: "https://apple.com")!).fixedSize()
            },
            Swatch("button.paste", "Paste Button", caption: "Pastes without asking for clipboard permission.", height: 70,
                   background: false,
                   code: { _ in .swiftUI("PasteButton(payloadType: String.self) { strings in\n    text = strings.first ?? \"\"\n}") }) {
                PasteButton(payloadType: String.self) { _ in }.fixedSize()
            },
            appKitSwatch("help", "Help Button", caption: "The round ? button for help.", height: 70,
                         code: "let help = NSButton(title: \"\", target: self, action: #selector(showHelp))\nhelp.bezelStyle = .helpButton") { size in
                let b = NSButton(title: "", target: nil, action: nil)
                b.bezelStyle = .helpButton
                b.controlSize = size
                return b
            },
        ]
    }

    static var custom: [Swatch] {
        let kinds: [(String, String, String, String)] = [
            ("scale", "Press Scale", "Shrinks a little while pressed.",
             "configuration.label\n    .padding(.horizontal, 18).padding(.vertical, 9)\n    .foregroundStyle(.white)\n    .background(.tint, in: .capsule)\n    .scaleEffect(configuration.isPressed ? 0.93 : 1)\n    .animation(.snappy(duration: 0.18), value: configuration.isPressed)"),
            ("pill", "Soft Pill", "A light tint fill that deepens on hover and press.",
             "configuration.label\n    .padding(.horizontal, 18).padding(.vertical, 9)\n    .foregroundStyle(.tint)\n    .background(.tint.opacity(configuration.isPressed ? 0.32 : 0.14), in: .capsule)"),
            ("outline", "Outline", "A stroke in the tint, filling faintly when pressed.",
             "configuration.label\n    .padding(.horizontal, 18).padding(.vertical, 8)\n    .foregroundStyle(.tint)\n    .background(.tint.opacity(configuration.isPressed ? 0.14 : 0), in: .capsule)\n    .overlay(Capsule().strokeBorder(.tint, lineWidth: 1.5))"),
            ("gradient", "Glossy", "A highlight over the tint and a shadow that settles on press.",
             "configuration.label\n    .padding(.horizontal, 20).padding(.vertical, 10)\n    .foregroundStyle(.white)\n    .background(.tint, in: .rect(cornerRadius: 12, style: .continuous))\n    .overlay(LinearGradient(colors: [.white.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom),\n             in: .rect(cornerRadius: 12, style: .continuous))\n    .shadow(color: .black.opacity(configuration.isPressed ? 0.12 : 0.3),\n            radius: configuration.isPressed ? 3 : 10, y: configuration.isPressed ? 1 : 5)"),
            ("raised", "Raised", "A 3D key that pushes down.",
             "configuration.label\n    .padding(.horizontal, 20).padding(.vertical, 10)\n    .foregroundStyle(.white)\n    .background(.tint, in: .rect(cornerRadius: 12, style: .continuous))\n    .offset(y: configuration.isPressed ? 4 : 0)\n    .background(alignment: .bottom) {\n        RoundedRectangle(cornerRadius: 12, style: .continuous)\n            .fill(.tint).brightness(-0.25).offset(y: 4)\n    }"),
            ("hover", "Hover Highlight", "Plain until the pointer is over it, as in sidebars and toolbars.",
             "// Hover needs state, so the style returns a view that tracks it.\nstruct HoverBody: View {\n    let configuration: ButtonStyleConfiguration\n    @State private var hovering = false\n    var body: some View {\n        configuration.label\n            .padding(.horizontal, 14).padding(.vertical, 7)\n            .background(.fill.secondary.opacity(hovering ? 1 : 0), in: .rect(cornerRadius: 8))\n            .onHover { hovering = $0 }\n    }\n}"),
        ]
        return kinds.map { kind, title, caption, body in
            Swatch("button.custom.\(kind)", title, caption: caption + " Left is live; right is frozen pressed.", height: 90,
                   background: false,
                   code: { _ in .swiftUI("struct \(title.replacingOccurrences(of: " ", with: ""))Style: ButtonStyle {\n    func makeBody(configuration: Configuration) -> some View {\n" + body.split(separator: "\n").map { "        " + $0 }.joined(separator: "\n") + "\n    }\n}\n\nButton(\"Continue\") { }\n    .buttonStyle(\(title.replacingOccurrences(of: " ", with: ""))Style())") }) {
                HStack(spacing: 18) {
                    Button("Continue") {}.buttonStyle(LabButtonStyle(kind: kind))
                    CustomButtonLook(kind: kind, pressed: kind != "hover", hovered: kind == "hover") { Text("Pressed") }
                        .allowsHitTesting(false)
                }
                .fixedSize()
            }
        }
    }

    static var appKitBezels: [Swatch] {
        let bezels: [(String, String, NSButton.BezelStyle, String)] = [
            ("push", "Push", .push, "The standard button."),
            ("flexiblePush", "Flexible Push", .flexiblePush, "Grows taller for two-line titles."),
            ("glass", "Glass", .glass, "Liquid Glass in AppKit."),
            ("toolbar", "Toolbar", .toolbar, "For buttons in a window toolbar."),
            ("accessoryBar", "Accessory Bar", .accessoryBar, "Scope and filter bars."),
            ("accessoryBarAction", "Accessory Bar Action", .accessoryBarAction, "Actions in an accessory bar."),
            ("smallSquare", "Small Square", .smallSquare, "+ and − under lists."),
            ("badge", "Badge", .badge, "A count or label in a list row."),
            ("circular", "Circular", .circular, "Round icon buttons."),
            ("pushDisclosure", "Push Disclosure", .pushDisclosure, "Shows or hides more options."),
            ("disclosure", "Disclosure", .disclosure, "The triangle that expands a section."),
        ]
        return bezels.map { key, title, style, caption in
            appKitSwatch("bezel.\(key)", title, caption: caption, height: 84, badge: key == "glass" ? "AppKit · macOS 26+" : "AppKit",
                         code: "let button = NSButton(title: \"Action\", target: self, action: #selector(run))\nbutton.bezelStyle = .\(key)") { size in
                let iconOnly = ["circular", "disclosure", "pushDisclosure", "smallSquare"].contains(key)
                let b: NSButton = iconOnly && key != "disclosure" && key != "pushDisclosure"
                    ? NSButton(image: NSImage(systemSymbolName: key == "smallSquare" ? "plus" : "star", accessibilityDescription: nil)!,
                               target: nil, action: nil)
                    : NSButton(title: iconOnly ? "" : (key == "badge" ? "12" : "Action"), target: nil, action: nil)
                b.bezelStyle = style
                if key == "pushDisclosure" || key == "disclosure" { b.setButtonType(.pushOnPushOff) }
                b.controlSize = size
                return b
            }
        }
        + [
            appKitSwatch("button.checkradio", "Checkbox and Radio", caption: "NSButton's other types.", height: 80,
                         code: "NSButton(checkboxWithTitle: \"Remember me\", target: self, action: #selector(toggle))\nNSButton(radioButtonWithTitle: \"Small\", target: self, action: #selector(pick))") { size in
                let check = NSButton(checkboxWithTitle: "Remember me", target: nil, action: nil)
                check.state = .on
                let radio = NSButton(radioButtonWithTitle: "Small", target: nil, action: nil)
                radio.state = .on
                for c in [check, radio] { c.controlSize = size }
                let stack = NSStackView(views: [check, radio])
                stack.orientation = .vertical
                stack.alignment = .leading
                return stack
            },
            appKitSwatch("button.shapecolor", "Border Shape and Bezel Colour", caption: "Capsule shape and a custom colour.",
                         height: 70, badge: "AppKit · macOS 26+",
                         code: "button.borderShape = .capsule\nbutton.bezelColor = .systemPink\nbutton.keyEquivalent = \"\\r\"") { size in
                let b = NSButton(title: "Continue", target: nil, action: nil)
                b.borderShape = .capsule
                b.bezelColor = .systemPink
                b.keyEquivalent = "\r"
                b.controlSize = size
                return b
            },
        ]
    }
}
