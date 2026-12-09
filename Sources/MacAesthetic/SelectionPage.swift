import AppKit
import SwiftUI

struct ToggleStatesDemo: View {
    @State private var items = [true, false]
    @State private var on = true
    @State private var off = false
    var body: some View {
        HStack(alignment: .top, spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                Toggle("On", isOn: $on).toggleStyle(.checkbox)
                Toggle("Off", isOn: $off).toggleStyle(.checkbox)
                Toggle(sources: $items, isOn: \.self) { Text("Mixed") }.toggleStyle(.checkbox)
            }
            VStack(alignment: .leading, spacing: 6) {
                Toggle("On", isOn: $on).toggleStyle(.switch)
                Toggle("Off", isOn: $off).toggleStyle(.switch)
            }
        }
        .fixedSize()
    }
}

struct TintedSwitch: View {
    @State private var on = true
    var body: some View { Toggle("Notifications", isOn: $on).toggleStyle(.switch).tint(.green).fixedSize() }
}

struct IconSegments: View {
    @State private var align = "left"
    var body: some View {
        Picker("Alignment", selection: $align) {
            Image(systemName: "text.alignleft").tag("left")
            Image(systemName: "text.aligncenter").tag("center")
            Image(systemName: "text.alignright").tag("right")
            Image(systemName: "text.justify").tag("justify")
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
    }
}

struct DateDemo: View {
    let kind: String
    @State private var date = Date()
    var body: some View {
        switch kind {
        case "graphical": DatePicker("Date", selection: $date, displayedComponents: .date).datePickerStyle(.graphical).labelsHidden()
        case "date": DatePicker("Due", selection: $date, displayedComponents: .date).fixedSize()
        default: DatePicker("Alarm", selection: $date, displayedComponents: .hourAndMinute).fixedSize()
        }
    }
}

struct SteppedSlider: View {
    @State private var value = 50.0
    var body: some View {
        VStack(spacing: 4) {
            Slider(value: $value, in: 0...100, step: 25).frame(width: 200)
            Text("\(Int(value))").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
        }
    }
}

struct FormatStepper: View {
    @State private var value = 0.25
    var body: some View {
        Stepper(value: $value, in: 0...1, step: 0.05, format: .percent) { Text("Opacity") }.fixedSize()
    }
}

enum SelectionSwatches {
    private static func suffix(_ m: LabModel) -> String { ControlSwatches.sizeSuffix(m) }
    private static func sized<V: View>(_ v: V) -> some View { ControlSwatches.sized(v) }

    static var toggles: [Swatch] {
        ControlSwatches.toggles + [
            Swatch("toggle.states", "On, Off and Mixed", caption: "Mixed shows when some, not all, items are on.", height: 100,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "Toggle(sources: $items, isOn: \\.isOn) {\n    Text(\"All\")\n}\n.toggleStyle(.checkbox)" + suffix(m),
                                           appKit: "checkbox.allowsMixedState = true\ncheckbox.state = .mixed", uiKit: nil) }) {
                sized(ToggleStatesDemo())
            },
            Swatch("toggle.tinted", "Tinted Switch", caption: "A switch in a colour other than the accent.", height: 80,
                   background: false,
                   code: { m in SwatchCode(swiftUI: "Toggle(\"Notifications\", isOn: $on)\n    .toggleStyle(.switch)\n    .tint(.green)" + suffix(m),
                                           appKit: "// NSSwitch follows the accent colour", uiKit: "toggle.onTintColor = .systemGreen") }) {
                sized(TintedSwitch())
            },
            appKitSwatch("switch", "NSSwitch", height: 80,
                         code: "let toggle = NSSwitch()\ntoggle.state = .on") { size in
                let s = NSSwitch()
                s.state = .on
                s.controlSize = size
                return s
            },
        ]
    }

    static var pickers: [Swatch] {
        ControlSwatches.pickers + [
            Swatch("picker.icons", "Segmented Icons", caption: "Symbols instead of words, as in formatting bars.", height: 80,
                   background: false,
                   code: { m in .swiftUI("Picker(\"Alignment\", selection: $alignment) {\n    Image(systemName: \"text.alignleft\").tag(Align.left)\n    Image(systemName: \"text.aligncenter\").tag(Align.center)\n    Image(systemName: \"text.alignright\").tag(Align.right)\n}\n.pickerStyle(.segmented)" + suffix(m)) }) {
                sized(IconSegments())
            },
        ] + [("rounded", "Rounded", NSSegmentedControl.Style.rounded), ("capsule", "Capsule", .capsule),
             ("separated", "Separated", .separated), ("smallSquare", "Small Square", .smallSquare)].map { key, title, style in
            appKitSwatch("segmented.\(key)", "Segmented, \(title)", height: 80,
                         code: "let control = NSSegmentedControl(labels: [\"Day\", \"Week\", \"Month\"],\n                                 trackingMode: .selectOne, target: self, action: #selector(change))\ncontrol.segmentStyle = .\(key)") { size in
                let c = NSSegmentedControl(labels: ["Day", "Week", "Month"], trackingMode: .selectOne, target: nil, action: nil)
                c.segmentStyle = style
                c.selectedSegment = 1
                c.controlSize = size
                return c
            }
        }
    }

    static var dates: [Swatch] {
        Array(ControlSwatches.inputs.filter { $0.id.hasPrefix("datepicker") }) + [
            Swatch("datepicker.graphical", "Graphical", caption: "A calendar month to click through.", height: 210,
                   background: false,
                   code: { _ in SwatchCode(swiftUI: "DatePicker(\"Date\", selection: $date, displayedComponents: .date)\n    .datePickerStyle(.graphical)",
                                           appKit: "picker.datePickerStyle = .clockAndCalendar", uiKit: "picker.preferredDatePickerStyle = .inline") }) {
                DateDemo(kind: "graphical")
            },
            Swatch("datepicker.dateonly", "Date Only", height: 70, background: false,
                   code: { m in .swiftUI("DatePicker(\"Due\", selection: $date, displayedComponents: .date)" + suffix(m)) }) {
                sized(DateDemo(kind: "date"))
            },
            Swatch("datepicker.time", "Hour and Minute", height: 70, background: false,
                   code: { m in .swiftUI("DatePicker(\"Alarm\", selection: $date, displayedComponents: .hourAndMinute)" + suffix(m)) }) {
                sized(DateDemo(kind: "time"))
            },
        ]
    }

    static var slidersAndSteppers: [Swatch] {
        ControlSwatches.inputs.filter { $0.id == "slider" || $0.id == "stepper" } + [
            Swatch("slider.stepped", "Stepped Slider", caption: "Snaps to steps of 25.", height: 80, background: false,
                   code: { m in .swiftUI("Slider(value: $value, in: 0...100, step: 25)" + suffix(m)) }) {
                sized(SteppedSlider())
            },
            Swatch("stepper.format", "Formatted Stepper", caption: "Shows and edits the value with a format.", height: 70,
                   background: false,
                   code: { m in .swiftUI("Stepper(value: $opacity, in: 0...1, step: 0.05, format: .percent) {\n    Text(\"Opacity\")\n}" + suffix(m)) }) {
                sized(FormatStepper())
            },
            appKitSwatch("slider.ticks", "Tick Marks", caption: "Marks that the knob can snap to.", height: 80,
                         size: CGSize(width: 220, height: 30),
                         code: "slider.numberOfTickMarks = 5\nslider.allowsTickMarkValuesOnly = true") { size in
                let s = NSSlider(value: 0.5, minValue: 0, maxValue: 1, target: nil, action: nil)
                s.numberOfTickMarks = 5
                s.allowsTickMarkValuesOnly = true
                s.controlSize = size
                return s
            },
            appKitSwatch("slider.vertical", "Vertical", height: 120, size: CGSize(width: 30, height: 100),
                         code: "slider.isVertical = true") { size in
                let s = NSSlider(value: 0.6, minValue: 0, maxValue: 1, target: nil, action: nil)
                s.isVertical = true
                s.controlSize = size
                return s
            },
            appKitSwatch("slider.circular", "Circular", caption: "A dial, for angles and rotation.", height: 80,
                         code: "slider.sliderType = .circular") { size in
                let s = NSSlider(value: 0.3, minValue: 0, maxValue: 1, target: nil, action: nil)
                s.sliderType = .circular
                s.controlSize = size
                return s
            },
        ]
    }

    static var colorWells: [Swatch] {
        ControlSwatches.inputs.filter { $0.id == "colorpicker" } + [
            ("default", "Default", NSColorWell.Style.default), ("minimal", "Minimal", .minimal), ("expanded", "Expanded", .expanded),
        ].map { key, title, style in
            appKitSwatch("colorwell.\(key)", "Colour Well, \(title)", height: 80,
                         code: "let well = NSColorWell(style: .\(key))") { size in
                let w = NSColorWell(style: style)
                w.color = .systemPink
                w.controlSize = size
                return w
            }
        }
    }

    static var progress: [Swatch] {
        ControlSwatches.progress + [
            Swatch("progress.indeterminate", "Indeterminate Bar", caption: "Busy, with no way to tell how long.", height: 70,
                   background: false,
                   code: { m in .swiftUI("ProgressView()\n    .progressViewStyle(.linear)" + suffix(m)) }) {
                sized(ProgressView().progressViewStyle(.linear).frame(width: 180))
            },
            Swatch("progress.labelled", "With Labels", height: 90, background: false,
                   code: { m in .swiftUI("ProgressView(value: 0.4) {\n    Text(\"Downloading\")\n} currentValueLabel: {\n    Text(\"4 of 10 MB\")\n}" + suffix(m)) }) {
                sized(ProgressView(value: 0.4) { Text("Downloading") } currentValueLabel: { Text("4 of 10 MB") }.frame(width: 200))
            },
            Swatch("progress.timer", "Timer", caption: "Fills over a time range on its own.", height: 70, background: false,
                   code: { _ in .swiftUI("ProgressView(timerInterval: start...start.addingTimeInterval(60), countsDown: false)") }) {
                let start = Date.now
                ProgressView(timerInterval: start...start.addingTimeInterval(60), countsDown: false).frame(width: 200)
            },
            Swatch("gauge.accessoryLinear", "Gauge, Linear", height: 70, background: false,
                   code: { _ in .swiftUI("Gauge(value: 0.6) { Text(\"Volume\") }\n    .gaugeStyle(.accessoryLinear)") }) {
                Gauge(value: 0.6) { Text("Volume") }.gaugeStyle(.accessoryLinear).frame(width: 180)
            },
            Swatch("gauge.accessoryLinearCapacity", "Gauge, Linear Capacity Accessory", height: 70, background: false,
                   code: { _ in .swiftUI("Gauge(value: 0.6) { Text(\"Battery\") }\n    .gaugeStyle(.accessoryLinearCapacity)") }) {
                Gauge(value: 0.6) { Text("Battery") }.gaugeStyle(.accessoryLinearCapacity).frame(width: 180)
            },
        ]
    }

    static var levelIndicators: [Swatch] {
        [("continuousCapacity", "Continuous Capacity", NSLevelIndicator.Style.continuousCapacity, 7.0),
         ("discreteCapacity", "Discrete Capacity", .discreteCapacity, 7.0),
         ("relevancy", "Relevancy", .relevancy, 6.0), ("rating", "Rating", .rating, 4.0)].map { key, title, style, value in
            appKitSwatch("level.\(key)", title, height: 70, size: CGSize(width: style == .rating ? 90 : 180, height: 20),
                         code: "let level = NSLevelIndicator()\nlevel.levelIndicatorStyle = .\(key)\nlevel.maxValue = \(style == .rating ? 5 : 10)\nlevel.doubleValue = \(value)") { _ in
                let l = NSLevelIndicator()
                l.levelIndicatorStyle = style
                l.minValue = 0
                l.maxValue = style == .rating ? 5 : 10
                l.warningValue = style == .rating ? 0 : 8
                l.criticalValue = style == .rating ? 0 : 9
                l.doubleValue = value
                return l
            }
        }
    }

    static var iOSOnly: [Swatch] {
        [
            iOSOnlySwatch("picker.wheel", "Wheel Picker", caption: "The spinning wheel.",
                          code: "Picker(\"Size\", selection: $size) {\n    ForEach(sizes) { Text($0.name).tag($0) }\n}\n.pickerStyle(.wheel)"),
            iOSOnlySwatch("datepicker.wheel", "Wheel Date Picker", caption: "Date and time on wheels.",
                          code: "DatePicker(\"Time\", selection: $date)\n    .datePickerStyle(.wheel)"),
            iOSOnlySwatch("datepicker.compact", "Compact Date Picker", caption: "A button that opens a calendar.",
                          code: "DatePicker(\"Date\", selection: $date)\n    .datePickerStyle(.compact)"),
            iOSOnlySwatch("multidatepicker", "Multiple Dates", caption: "Select several days.",
                          code: "MultiDatePicker(\"Dates\", selection: $dates)"),
            iOSOnlySwatch("picker.navigationLink", "Navigation Link Picker", caption: "Opens the choices on a new screen.",
                          code: "Picker(\"Language\", selection: $language) { … }\n    .pickerStyle(.navigationLink)"),
        ]
    }
}
