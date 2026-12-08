import SwiftUI

/// Live controls in every style. The page's size picker applies `.controlSize` to all of them.
enum ControlSwatches {
    static func sized<V: View>(_ view: V) -> some View {
        WithModel { m in view.controlSize(m.controlSize) }
    }

    static func sizeSuffix(_ m: LabModel) -> String {
        m.controlSize == .regular ? "" : "\n    .controlSize(.\(name(m.controlSize)))"
    }

    static func name(_ s: ControlSize) -> String {
        switch s {
        case .mini: "mini"
        case .small: "small"
        case .large: "large"
        case .extraLarge: "extraLarge"
        default: "regular"
        }
    }

    static var buttons: [Swatch] {
        let styles: [(String, String)] = [
            ("automatic", "Automatic"), ("bordered", "Bordered"), ("borderedProminent", "Bordered Prominent"),
            ("borderless", "Borderless"), ("plain", "Plain"), ("link", "Link"), ("glass", "Glass"),
            ("glassProminent", "Glass Prominent"), ("accessoryBar", "Accessory Bar"),
            ("accessoryBarAction", "Accessory Bar Action"),
        ]
        return styles.map { key, title in
            Swatch("button.style.\(key)", title, height: 90, background: key.hasPrefix("glass"),
                   code: { m in .swiftUI("Button(\"Action\") { }\n    .buttonStyle(.\(key))" + sizeSuffix(m)) }) {
                sized(HStack(spacing: 10) {
                    styled(Button("Action") {}, key)
                    styled(Button("Share", systemImage: "square.and.arrow.up") {}, key)
                }
                .fixedSize())
            }
        }
    }

    @ViewBuilder
    static func styled<V: View>(_ v: V, _ key: String) -> some View {
        switch key {
        case "bordered": v.buttonStyle(.bordered)
        case "borderedProminent": v.buttonStyle(.borderedProminent)
        case "borderless": v.buttonStyle(.borderless)
        case "plain": v.buttonStyle(.plain)
        case "link": v.buttonStyle(.link)
        case "glass": v.buttonStyle(.glass)
        case "glassProminent": v.buttonStyle(.glassProminent)
        case "accessoryBar": v.buttonStyle(.accessoryBar)
        case "accessoryBarAction": v.buttonStyle(.accessoryBarAction)
        default: v.buttonStyle(.automatic)
        }
    }

    static var toggles: [Swatch] {
        [
            Swatch("toggle.switch", "Switch", height: 80, background: false,
                   code: { m in .swiftUI("Toggle(\"Wi-Fi\", isOn: $isOn)\n    .toggleStyle(.switch)" + sizeSuffix(m)) }) {
                sized(StatefulToggle(style: "switch"))
            },
            Swatch("toggle.checkbox", "Checkbox", height: 80, background: false,
                   code: { m in .swiftUI("Toggle(\"Show hidden files\", isOn: $isOn)\n    .toggleStyle(.checkbox)" + sizeSuffix(m)) }) {
                sized(StatefulToggle(style: "checkbox"))
            },
            Swatch("toggle.button", "Button Toggle", height: 80, background: false,
                   code: { m in .swiftUI("Toggle(\"Bold\", systemImage: \"bold\", isOn: $isOn)\n    .toggleStyle(.button)" + sizeSuffix(m)) }) {
                sized(StatefulToggle(style: "button"))
            },
        ]
    }

    static var pickers: [Swatch] {
        [("menu", "Menu"), ("segmented", "Segmented"), ("radioGroup", "Radio Group"), ("palette", "Palette"), ("inline", "Inline")]
            .map { key, title in
                Swatch("picker.\(key)", title, height: key == "radioGroup" || key == "inline" ? 120 : 80, background: false,
                       code: { m in .swiftUI("Picker(\"View\", selection: $mode) {\n    Text(\"List\").tag(Mode.list)\n    Text(\"Grid\").tag(Mode.grid)\n}\n.pickerStyle(.\(key))" + sizeSuffix(m)) }) {
                    sized(StatefulPicker(style: key))
                }
            }
    }

    static var inputs: [Swatch] {
        [
            Swatch("textfield.roundedBorder", "Text Field, Rounded", height: 70, background: false,
                   code: { m in .swiftUI("TextField(\"Name\", text: $name)\n    .textFieldStyle(.roundedBorder)" + sizeSuffix(m)) }) {
                sized(StatefulField(style: "roundedBorder"))
            },
            Swatch("textfield.squareBorder", "Text Field, Square", height: 70, background: false,
                   code: { m in .swiftUI("TextField(\"Name\", text: $name)\n    .textFieldStyle(.squareBorder)" + sizeSuffix(m)) }) {
                sized(StatefulField(style: "squareBorder"))
            },
            Swatch("textfield.plain", "Text Field, Plain", height: 70, background: false,
                   code: { m in .swiftUI("TextField(\"Name\", text: $name)\n    .textFieldStyle(.plain)" + sizeSuffix(m)) }) {
                sized(StatefulField(style: "plain"))
            },
            Swatch("slider", "Slider", height: 70, background: false,
                   code: { m in .swiftUI("Slider(value: $volume, in: 0...1) {\n    Text(\"Volume\")\n} minimumValueLabel: {\n    Image(systemName: \"speaker\")\n} maximumValueLabel: {\n    Image(systemName: \"speaker.wave.3\")\n}" + sizeSuffix(m)) }) {
                sized(StatefulSlider())
            },
            Swatch("stepper", "Stepper", height: 70, background: false,
                   code: { m in .swiftUI("Stepper(\"Copies: \\(copies)\", value: $copies, in: 1...10)" + sizeSuffix(m)) }) {
                sized(StatefulStepper())
            },
            Swatch("datepicker.field", "Date Picker, Field", height: 70, background: false,
                   code: { m in .swiftUI("DatePicker(\"Due\", selection: $date)\n    .datePickerStyle(.field)" + sizeSuffix(m)) }) {
                sized(StatefulDate(style: "field"))
            },
            Swatch("datepicker.stepperField", "Date Picker, Stepper Field", height: 70, background: false,
                   code: { m in .swiftUI("DatePicker(\"Due\", selection: $date)\n    .datePickerStyle(.stepperField)" + sizeSuffix(m)) }) {
                sized(StatefulDate(style: "stepperField"))
            },
            Swatch("colorpicker", "Color Picker", height: 70, background: false,
                   code: { _ in .swiftUI("ColorPicker(\"Accent\", selection: $color)") }) {
                StatefulColor()
            },
        ]
    }

    static var progress: [Swatch] {
        [
            Swatch("progress.linear", "Progress, Linear", height: 70, background: false,
                   code: { m in .swiftUI("ProgressView(value: 0.6)" + sizeSuffix(m)) }) {
                sized(ProgressView(value: 0.6).frame(width: 180))
            },
            Swatch("progress.circular", "Progress, Spinner", height: 70, background: false,
                   code: { m in .swiftUI("ProgressView()" + sizeSuffix(m)) }) {
                sized(ProgressView())
            },
            Swatch("gauge.linearCapacity", "Gauge, Linear Capacity", height: 70, background: false,
                   code: { _ in .swiftUI("Gauge(value: 0.7) { Text(\"Storage\") }\n    .gaugeStyle(.linearCapacity)") }) {
                Gauge(value: 0.7) { Text("Storage") }.gaugeStyle(.linearCapacity).frame(width: 180)
            },
            Swatch("gauge.accessoryCircular", "Gauge, Circular", height: 90, background: false,
                   code: { _ in .swiftUI("Gauge(value: 0.7) { Text(\"CPU\") } currentValueLabel: { Text(\"70\") }\n    .gaugeStyle(.accessoryCircular)") }) {
                Gauge(value: 0.7) { Text("CPU") } currentValueLabel: { Text("70") }.gaugeStyle(.accessoryCircular)
            },
            Swatch("gauge.accessoryCircularCapacity", "Gauge, Circular Capacity", height: 90, background: false,
                   code: { _ in .swiftUI("Gauge(value: 0.4) { Image(systemName: \"battery.50\") }\n    .gaugeStyle(.accessoryCircularCapacity)") }) {
                Gauge(value: 0.4) { Image(systemName: "battery.50") }.gaugeStyle(.accessoryCircularCapacity)
            },
        ]
    }

    static var all: [Swatch] { buttons + toggles + pickers + inputs + progress }
}

// Small stateful wrappers so controls respond when clicked.
struct StatefulToggle: View {
    let style: String
    @State private var on = true
    var body: some View {
        switch style {
        case "checkbox": Toggle("Show hidden files", isOn: $on).toggleStyle(.checkbox)
        case "button": Toggle("Bold", systemImage: "bold", isOn: $on).toggleStyle(.button)
        default: Toggle("Wi-Fi", isOn: $on).toggleStyle(.switch)
        }
    }
}

struct StatefulPicker: View {
    let style: String
    @State private var mode = "list"
    var body: some View {
        let picker = Picker("View", selection: $mode) {
            Label("List", systemImage: "list.bullet").tag("list")
            Label("Grid", systemImage: "square.grid.2x2").tag("grid")
            Label("Gallery", systemImage: "photo.on.rectangle").tag("gallery")
        }
        switch style {
        case "segmented": picker.pickerStyle(.segmented).frame(width: 220)
        case "radioGroup": picker.pickerStyle(.radioGroup)
        case "palette": picker.pickerStyle(.palette).labelStyle(.iconOnly)
        case "inline": picker.pickerStyle(.inline)
        default: picker.pickerStyle(.menu).frame(width: 180)
        }
    }
}

struct StatefulField: View {
    let style: String
    @State private var text = ""
    var body: some View {
        let field = TextField("Name", text: $text).frame(width: 200)
        switch style {
        case "squareBorder": field.textFieldStyle(.squareBorder)
        case "plain": field.textFieldStyle(.plain)
        default: field.textFieldStyle(.roundedBorder)
        }
    }
}

struct StatefulSlider: View {
    @State private var value = 0.5
    var body: some View {
        Slider(value: $value, in: 0...1) { Text("Volume") } minimumValueLabel: {
            Image(systemName: "speaker")
        } maximumValueLabel: {
            Image(systemName: "speaker.wave.3")
        }
        .labelsHidden()
        .frame(width: 200)
    }
}

struct StatefulStepper: View {
    @State private var copies = 1
    var body: some View { Stepper("Copies: \(copies)", value: $copies, in: 1...10).fixedSize() }
}

struct StatefulDate: View {
    let style: String
    @State private var date = Date()
    var body: some View {
        if style == "stepperField" {
            DatePicker("Due", selection: $date).datePickerStyle(.stepperField).fixedSize()
        } else {
            DatePicker("Due", selection: $date).datePickerStyle(.field).fixedSize()
        }
    }
}

struct StatefulColor: View {
    @State private var color = Color.blue
    var body: some View { ColorPicker("Accent", selection: $color).fixedSize() }
}

struct ControlsPage: View {
    @Environment(LabModel.self) private var model

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            Picker("Control Size", selection: $model.controlSize) {
                Text("Mini").tag(ControlSize.mini)
                Text("Small").tag(ControlSize.small)
                Text("Regular").tag(ControlSize.regular)
                Text("Large").tag(ControlSize.large)
                Text("Extra Large").tag(ControlSize.extraLarge)
            }
            .pickerStyle(.segmented)
            .fixedSize()

            PageSection(title: "Buttons", note: "Glass styles are shown on the background you pick in the toolbar.")
            SwatchGrid(swatches: ControlSwatches.buttons, minWidth: 250)
            PageSection(title: "Toggles")
            SwatchGrid(swatches: ControlSwatches.toggles)
            PageSection(title: "Pickers")
            SwatchGrid(swatches: ControlSwatches.pickers, minWidth: 260)
            PageSection(title: "Inputs")
            SwatchGrid(swatches: ControlSwatches.inputs, minWidth: 260)
            PageSection(title: "Progress and Gauges")
            SwatchGrid(swatches: ControlSwatches.progress)
        }
    }
}
