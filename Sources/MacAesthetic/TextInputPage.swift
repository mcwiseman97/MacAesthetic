import AppKit
import SwiftUI

// Small stateful views so fields can be typed in.

struct PromptField: View {
    @State private var text = ""
    var body: some View {
        TextField("Email", text: $text, prompt: Text("name@example.com")).textFieldStyle(.roundedBorder).frame(width: 220)
    }
}

struct GrowingField: View {
    @State private var text = "Type more than one line and the field grows, up to four lines."
    var body: some View {
        TextField("Note", text: $text, axis: .vertical).lineLimit(1...4).textFieldStyle(.roundedBorder).frame(width: 240)
    }
}

/// Checks as you type: a red border and a message until the address looks right.
struct ValidatedField: View {
    @State private var text = "not-an-email"
    var body: some View {
        let valid = text.contains("@") && text.contains(".")
        VStack(alignment: .leading, spacing: 4) {
            TextField("Email", text: $text).textFieldStyle(.roundedBorder).frame(width: 220)
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(.red, lineWidth: valid ? 0 : 1.5))
            Label(valid ? "Looks good" : "Enter a valid email address.",
                  systemImage: valid ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.caption).foregroundStyle(valid ? .green : .red)
        }
    }
}

struct FocusDemo: View {
    @FocusState private var focused: Bool
    @State private var text = ""
    var body: some View {
        HStack(spacing: 10) {
            TextField("Name", text: $text).textFieldStyle(.roundedBorder).frame(width: 170).focused($focused)
            Button(focused ? "Unfocus" : "Focus") { focused.toggle() }
        }
    }
}

struct CountedField: View {
    @State private var text = "Mac Aesthetic"
    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            TextField("Title", text: $text).textFieldStyle(.roundedBorder).frame(width: 220)
                .onChange(of: text) { if text.count > 30 { text = String(text.prefix(30)) } }
            Text("\(text.count)/30").font(.caption.monospacedDigit()).foregroundStyle(text.count > 25 ? .orange : .secondary)
        }
    }
}

struct SecureDemo: View {
    @State private var text = "hunter2"
    var body: some View { SecureField("Password", text: $text).textFieldStyle(.roundedBorder).frame(width: 200) }
}

struct FormattedField: View {
    let kind: String
    @State private var number = 1234.5
    @State private var percent = 0.25
    @State private var date = Date()
    var body: some View {
        Group {
            switch kind {
            case "currency": TextField("Amount", value: $number, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
            case "percent": TextField("Discount", value: $percent, format: .percent)
            case "date": TextField("Date", value: $date, format: .dateTime.day().month().year())
            default: TextField("Count", value: $number, format: .number)
            }
        }
        .textFieldStyle(.roundedBorder)
        .frame(width: 180)
    }
}

struct EditorDemo: View {
    let plain: Bool
    @State private var text = "TextEditor scrolls and wraps.\nUse it for notes, comments and anything longer than a line."
    var body: some View {
        if plain {
            TextEditor(text: $text)
                .textEditorStyle(.plain)
                .font(.body)
                .padding(8)
                .background(.tint.opacity(0.08), in: .rect(cornerRadius: 10))
        } else {
            TextEditor(text: $text).font(.body)
        }
    }
}

struct RichEditorDemo: View {
    @State private var text: AttributedString = {
        var s = AttributedString("Rich text keeps ")
        var bold = AttributedString("bold")
        bold.font = .body.bold()
        var tinted = AttributedString(" and coloured")
        tinted.foregroundColor = .pink
        s.append(bold)
        s.append(tinted)
        s.append(AttributedString(" runs as you edit."))
        return s
    }()
    var body: some View { TextEditor(text: $text).font(.body) }
}

struct SuggestionsDemo: View {
    @State private var text = ""
    var body: some View {
        TextField("Fruit", text: $text, prompt: Text("Type a, b or c"))
            .textFieldStyle(.roundedBorder)
            .frame(width: 200)
            .textInputSuggestions {
                ForEach(["Apple", "Apricot", "Banana", "Blueberry", "Cherry", "Coconut"].filter {
                    text.isEmpty || $0.localizedCaseInsensitiveContains(text)
                }, id: \.self) { Text($0).textInputCompletion($0) }
            }
    }
}

enum TextInputSwatches {
    private static func suffix(_ m: LabModel) -> String { ControlSwatches.sizeSuffix(m) }
    private static func sized<V: View>(_ v: V) -> some View { ControlSwatches.sized(v) }

    static var fields: [Swatch] {
        Array(ControlSwatches.inputs.prefix(3)) + [
            Swatch("textfield.prompt", "With Prompt", caption: "A hint shown until something is typed.", height: 70,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "TextField(\"Email\", text: $email, prompt: Text(\"name@example.com\"))" + suffix(m),
                                           appKit: "field.placeholderString = \"name@example.com\"",
                                           uiKit: "field.placeholder = \"name@example.com\"") }) {
                sized(PromptField())
            },
            Swatch("textfield.vertical", "Grows with Text", caption: "A vertical axis makes the field taller as you type.",
                   height: 110, background: false,
                   code: { m in .swiftUI("TextField(\"Note\", text: $note, axis: .vertical)\n    .lineLimit(1...4)" + suffix(m)) }) {
                sized(GrowingField())
            },
            Swatch("textfield.validation", "Validation", caption: "Error state: red border and a message. Type an address.",
                   height: 90, background: false,
                   code: { _ in .swiftUI("TextField(\"Email\", text: $email)\n    .overlay(RoundedRectangle(cornerRadius: 6)\n        .strokeBorder(.red, lineWidth: isValid ? 0 : 1.5))\nif !isValid {\n    Label(\"Enter a valid email address.\", systemImage: \"exclamationmark.circle.fill\")\n        .font(.caption).foregroundStyle(.red)\n}") }) {
                ValidatedField()
            },
            Swatch("textfield.focus", "Focus Ring", caption: "Click Focus to see the focused state.", height: 70,
                   background: false,
                   code: { _ in SwatchCode(swiftUI: "@FocusState private var focused: Bool\n\nTextField(\"Name\", text: $name)\n    .focused($focused)\n// focused = true moves focus to it",
                                           appKit: "window.makeFirstResponder(field)", uiKit: "field.becomeFirstResponder()") }) {
                FocusDemo()
            },
            Swatch("textfield.counted", "Character Limit", caption: "A live count, capped at 30.", height: 90, background: false,
                   code: { _ in .swiftUI("TextField(\"Title\", text: $title)\n    .onChange(of: title) {\n        if title.count > 30 { title = String(title.prefix(30)) }\n    }\nText(\"\\(title.count)/30\").font(.caption.monospacedDigit())") }) {
                CountedField()
            },
        ]
    }

    static var formatted: [Swatch] {
        [
            Swatch("textfield.secure", "Secure Field", caption: "Hides what's typed.", height: 70, background: false,
                   code: { m in SwatchCode(swiftUI: "SecureField(\"Password\", text: $password)" + suffix(m),
                                           appKit: "let field = NSSecureTextField()", uiKit: "field.isSecureTextEntry = true") }) {
                sized(SecureDemo())
            },
        ] + [("number", "Number", ".number"), ("currency", "Currency", ".currency(code: \"USD\")"),
             ("percent", "Percent", ".percent"), ("date", "Date", ".dateTime.day().month().year()")].map { key, title, format in
            Swatch("textfield.format.\(key)", title, caption: "Formats when you press Return or leave the field.", height: 70,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "TextField(\"\(title)\", value: $value, format: \(format))" + suffix(m),
                                           appKit: "field.formatter = NumberFormatter()  // or DateFormatter",
                                           uiKit: nil) }) {
                sized(FormattedField(kind: key))
            }
        }
    }

    static var multiline: [Swatch] {
        [
            Swatch("texteditor", "Text Editor", caption: "Scrolling, wrapping text.", height: 110, background: false,
                   code: { _ in SwatchCode(swiftUI: "TextEditor(text: $notes)", appKit: "let scroll = NSTextView.scrollableTextView()",
                                           uiKit: "let textView = UITextView()") }) {
                EditorDemo(plain: false)
            },
            Swatch("texteditor.plain", "Plain Editor", caption: "No border; style the background yourself.", height: 110,
                   background: false,
                   code: { _ in .swiftUI("TextEditor(text: $notes)\n    .textEditorStyle(.plain)\n    .padding(8)\n    .background(.tint.opacity(0.08), in: .rect(cornerRadius: 10))") }) {
                EditorDemo(plain: true)
            },
            Swatch("texteditor.rich", "Rich Text", caption: "Edit an AttributedString; bold and colour stay.", height: 110,
                   background: false, badge: "macOS 26+",
                   code: { _ in .swiftUI("@State private var text = AttributedString(\"Hello\")\n\nTextEditor(text: $text)") }) {
                RichEditorDemo()
            },
        ]
    }

    static var searchAndTokens: [Swatch] {
        [
            Swatch("textfield.suggestions", "Suggestions", caption: "Completions under the field as you type.", height: 70,
                   background: false, badge: "macOS 15+",
                   code: { _ in .swiftUI("TextField(\"Fruit\", text: $text)\n    .textInputSuggestions {\n        ForEach(matches, id: \\.self) { Text($0).textInputCompletion($0) }\n    }") }) {
                SuggestionsDemo()
            },
            appKitSwatch("searchfield", "Search Field", caption: "In SwiftUI, .searchable puts one in the toolbar, like this window's.",
                         height: 70, size: CGSize(width: 220, height: 28),
                         code: "let search = NSSearchField()\nsearch.placeholderString = \"Search\"\n\n// SwiftUI:\n// .searchable(text: $query, placement: .toolbar)") { size in
                let f = NSSearchField()
                f.placeholderString = "Search"
                f.controlSize = size
                return f
            },
            appKitSwatch("tokenfield", "Token Field", caption: "Typed text becomes tokens, like Mail's address fields.",
                         height: 70, size: CGSize(width: 240, height: 26),
                         code: "let tokens = NSTokenField()\ntokens.objectValue = [\"Design\", \"Swift\", \"Glass\"]") { size in
                let f = NSTokenField()
                f.objectValue = ["Design", "Swift", "Glass"]
                f.controlSize = size
                return f
            },
            appKitSwatch("combobox", "Combo Box", caption: "Type, or pick from the list.", height: 70,
                         size: CGSize(width: 180, height: 26),
                         code: "let combo = NSComboBox()\ncombo.addItems(withObjectValues: [\"Small\", \"Medium\", \"Large\"])") { size in
                let c = NSComboBox()
                c.addItems(withObjectValues: ["Small", "Medium", "Large"])
                c.stringValue = "Medium"
                c.controlSize = size
                return c
            },
        ]
    }

    static var appKitFields: [Swatch] {
        [
            appKitSwatch("textfield.square", "Square Bezel", height: 70, size: CGSize(width: 200, height: 24),
                         code: "field.bezelStyle = .squareBezel") { size in
                let f = NSTextField(string: "")
                f.placeholderString = "Name"
                f.bezelStyle = .squareBezel
                f.controlSize = size
                return f
            },
            appKitSwatch("textfield.rounded", "Rounded Bezel", height: 70, size: CGSize(width: 200, height: 24),
                         code: "field.bezelStyle = .roundedBezel") { size in
                let f = NSTextField(string: "")
                f.placeholderString = "Name"
                f.bezelStyle = .roundedBezel
                f.controlSize = size
                return f
            },
            appKitSwatch("label", "Labels", caption: "Read-only text, one line or wrapping.", height: 90,
                         size: CGSize(width: 240, height: 60),
                         code: "NSTextField(labelWithString: \"One line\")\nNSTextField(wrappingLabelWithString: \"Wraps to fit its width\")") { _ in
                let a = NSTextField(labelWithString: "A single-line label")
                let b = NSTextField(wrappingLabelWithString: "A wrapping label breaks onto more lines to fit its width.")
                b.textColor = .secondaryLabelColor
                b.preferredMaxLayoutWidth = 240
                let stack = NSStackView(views: [a, b])
                stack.orientation = .vertical
                stack.alignment = .leading
                return stack
            },
        ]
    }
}
