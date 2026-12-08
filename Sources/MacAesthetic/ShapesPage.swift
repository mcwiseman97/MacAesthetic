import AppKit
import SwiftUI

enum ShapeSwatches {
    static var all: [Swatch] {
        [
            Swatch("shape.continuous", "Continuous vs Circular",
                   caption: "Apple's continuous corners (filled) against circular ones (outline).", background: false,
                   code: { m in .swiftUI("RoundedRectangle(cornerRadius: \(Int(m.cornerRadius)), style: .continuous)") }) {
                WithModel { m in
                    ZStack {
                        RoundedRectangle(cornerRadius: m.cornerRadius * 2, style: .continuous).fill(.blue.opacity(0.35))
                        RoundedRectangle(cornerRadius: m.cornerRadius * 2, style: .circular).stroke(.red, lineWidth: 1.5)
                    }
                    .frame(width: 120, height: 120)
                }
            },
            Swatch("shape.capsule", "Capsule", background: false, code: { _ in .swiftUI("Capsule()") }) {
                Capsule().fill(.indigo.gradient).frame(width: 160, height: 56)
            },
            Swatch("shape.uneven", "Uneven Corners", background: false,
                   code: { _ in .swiftUI("UnevenRoundedRectangle(topLeadingRadius: 24, bottomLeadingRadius: 4,\n                       bottomTrailingRadius: 24, topTrailingRadius: 4)") }) {
                UnevenRoundedRectangle(topLeadingRadius: 24, bottomLeadingRadius: 4, bottomTrailingRadius: 24,
                                       topTrailingRadius: 4)
                    .fill(.orange.gradient).frame(width: 150, height: 90)
            },
            Swatch("shape.concentric.nested", "Concentric Nesting", caption: "Inner radius = outer radius − padding, done for you.",
                   background: false,
                   code: { _ in .swiftUI("""
                       VStack { … }
                           .padding(12)
                           .containerShape(.rect(cornerRadius: 32))
                       // inside:
                       .background(.fill, in: ConcentricRectangle())
                       """) }) {
                VStack(spacing: 8) {
                    ConcentricRectangle().fill(.teal.opacity(0.6)).frame(height: 40)
                    ConcentricRectangle().fill(.teal.opacity(0.35)).frame(height: 40)
                }
                .padding(12)
                .frame(width: 170)
                .containerShape(.rect(cornerRadius: 32))
                .background(.teal.opacity(0.15), in: .rect(cornerRadius: 32))
            },
            Swatch("shape.spacing", "Spacing Scale", caption: "A 4 / 8 pt rhythm keeps layouts aligned.", height: 180,
                   background: false,
                   code: { _ in .swiftUI("VStack(spacing: 8) { … }\n    .padding(16)") }) {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach([4, 8, 12, 16, 20, 24, 32, 40], id: \.self) { v in
                        HStack(spacing: 8) {
                            Text("\(v)").font(.caption2.monospacedDigit()).foregroundStyle(.secondary).frame(width: 18, alignment: .trailing)
                            RoundedRectangle(cornerRadius: 2).fill(.blue.gradient).frame(width: CGFloat(v) * 3, height: 12)
                        }
                    }
                }
            },
        ]
    }
}

struct ShapesPage: View {
    @Environment(LabModel.self) private var model
    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            LabeledSlider(title: "Corner radius", value: $model.cornerRadius, range: 0...40).frame(maxWidth: 320)
            SwatchGrid(swatches: ShapeSwatches.all)
        }
    }
}

// MARK: - Devices

/// A simulator device type, read from the profiles Xcode installs.
struct Device: Identifiable, Hashable, Decodable {
    let id: String
    let name: String
    let family: String
    let pixelWidth: Int
    let pixelHeight: Int
    let scale: Int
    let cornerRadius: Double
    let ppi: Int
    var maskURL: URL? = nil
    /// "iPhone18,1" → (18, 1), for newest-first ordering.
    let model: [Int]
    /// Set when current runtimes no longer support the device.
    let legacy: Bool

    var pointWidth: Int { pixelWidth / max(scale, 1) }
    var pointHeight: Int { pixelHeight / max(scale, 1) }
    var points: String { "\(pointWidth) × \(pointHeight)" }
    var pixels: String { "\(pixelWidth) × \(pixelHeight)" }

    private enum CodingKeys: String, CodingKey {
        case id, name, family, pixelWidth, pixelHeight, scale, cornerRadius, ppi, model, legacy
    }

    /// Xcode's simulator device types when Xcode is installed; otherwise the list bundled with the app.
    static func available() -> (devices: [Device], live: Bool) {
        // `--args -bundledDevices YES` shows what Macs without Xcode see.
        let live = UserDefaults.standard.bool(forKey: "bundledDevices") ? [] : installed()
        if !live.isEmpty { return (live, true) }
        guard let url = Bundle.main.url(forResource: "devices", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Device].self, from: data) else { return ([], false) }
        return (list.sorted { $0.model != $1.model ? $1.model.lexicographicallyPrecedes($0.model) : $0.name < $1.name }, false)
    }

    static func installed() -> [Device] {
        let root = "/Library/Developer/CoreSimulator/Profiles/DeviceTypes"
        let names = (try? FileManager.default.contentsOfDirectory(atPath: root)) ?? []
        return names.compactMap { folder -> Device? in
            guard folder.hasSuffix(".simdevicetype") else { return nil }
            let resources = "\(root)/\(folder)/Contents/Resources/"
            guard let caps = NSDictionary(contentsOfFile: resources + "capabilities.plist")?["capabilities"] as? [String: Any],
                  let screen = caps["ScreenDimensionsCapability"] as? [String: Any],
                  var w = screen["main-screen-width"] as? Int, var h = screen["main-screen-height"] as? Int else { return nil }
            // Plus models render larger and downsample; the main display entry has the render size.
            if let main = (caps["displays"] as? [[String: Any]])?.first(where: { $0["screenID"] as? Int == 1 }),
               let rw = main["width"] as? Int, let rh = main["height"] as? Int, rw > 0, rh > 0 {
                w = rw; h = rh
            }
            let profile = NSDictionary(contentsOfFile: resources + "profile.plist")
            let modelID = profile?["modelIdentifier"] as? String ?? ""
            let numbers = modelID.drop { !$0.isNumber }.split(separator: ",").compactMap { Int($0) }
            let mask = (profile?["framebufferMask"] as? String).map { URL(fileURLWithPath: resources + $0 + ".pdf") }
            let name = String(folder.dropLast(".simdevicetype".count))
            let family = name.hasPrefix("iPhone") ? "iPhone" : name.hasPrefix("iPad") ? "iPad"
                : name.contains("Watch") ? "Apple Watch" : name.contains("TV") ? "Apple TV"
                : name.contains("Vision") ? "Vision" : "Other"
            return Device(id: folder, name: name, family: family, pixelWidth: w, pixelHeight: h,
                          scale: screen["main-screen-scale"] as? Int ?? 1,
                          cornerRadius: caps["DeviceCornerRadius"] as? Double ?? Double(caps["DeviceCornerRadius"] as? Int ?? 0),
                          ppi: screen["main-screen-pitch"] as? Int ?? 0,
                          maskURL: mask.flatMap { FileManager.default.fileExists(atPath: $0.path) ? $0 : nil },
                          model: numbers, legacy: profile?["maxRuntimeVersion"] != nil)
        }
        .sorted { $0.model != $1.model ? $1.model.lexicographicallyPrecedes($0.model) : $0.name < $1.name }
    }
}

struct DevicesPage: View {
    @Environment(LabModel.self) private var model
    @State private var source = Device.available()
    private var devices: [Device] { source.devices }
    @State private var selection: Device.ID?
    @State private var family = "iPhone"
    @State private var sortOrder: [KeyPathComparator<Device>] = []
    @AppStorage("showLegacyDevices") private var showLegacy = false

    var body: some View {
        let families = ["iPhone", "iPad", "Apple Watch", "Apple TV", "Vision", "Other"]
            .filter { f in devices.contains { $0.family == f } }
        let filtered = devices.filter {
            $0.family == family && (showLegacy || !$0.legacy)
                && (model.search.isEmpty || $0.name.localizedCaseInsensitiveContains(model.search))
        }
        let shown = sortOrder.isEmpty ? filtered : filtered.sorted(using: sortOrder)
        VStack(alignment: .leading, spacing: 14) {
            Picker("Family", selection: $family) {
                ForEach(families, id: \.self) { Text($0).tag($0) }
            }
            .pickerStyle(.segmented)
            .fixedSize()
            .labelsHidden()

            HStack(alignment: .top, spacing: 18) {
                Table(shown, selection: $selection, sortOrder: $sortOrder) {
                    TableColumn("Device", value: \.name)
                    TableColumn("Points", value: \.pointWidth) { Text($0.points).monospacedDigit() }.width(110)
                    TableColumn("Pixels", value: \.pixelWidth) { Text($0.pixels).monospacedDigit() }.width(110)
                    TableColumn("Scale", value: \.scale) { Text("@\($0.scale)x") }.width(50)
                    TableColumn("Corner", value: \.cornerRadius) { Text($0.cornerRadius > 0 ? "\(Int($0.cornerRadius)) pt" : "—") }.width(60)
                    TableColumn("PPI", value: \.ppi) { Text("\($0.ppi)") }.width(50)
                }
                .frame(minHeight: 460)
                .contextMenu(forSelectionType: Device.ID.self) { ids in
                    if let d = devices.first(where: { ids.contains($0.id) }) {
                        Button("Copy Size in Points") { model.copy("CGSize(width: \(d.pointWidth), height: \(d.pointHeight))", label: "size") }
                        Button("Copy Name") { model.copy(d.name, label: "name") }
                    }
                }

                if let d = devices.first(where: { $0.id == selection }) ?? shown.first {
                    DeviceOutline(device: d).frame(width: 260)
                }
            }
            HStack {
                Text(source.live ? "From the simulator device types installed with Xcode, newest first. Points are the logical screen size."
                     : "Built-in list of Apple devices, newest first. Install Xcode for the latest. Points are the logical screen size.")
                    .font(.callout).foregroundStyle(.secondary)
                Spacer()
                Toggle("Show Older Devices", isOn: $showLegacy).toggleStyle(.checkbox)
                    .help("Include devices that current simulator runtimes no longer support")
            }
        }
        .onAppear { if selection == nil { selection = shown.first?.id } }
    }
}

/// The screen drawn to scale with its real corner mask.
struct DeviceOutline: View {
    @Environment(LabModel.self) private var model
    let device: Device

    var body: some View {
        VStack(spacing: 12) {
            let aspect = CGFloat(device.pointWidth) / CGFloat(max(device.pointHeight, 1))
            ZStack {
                if let url = device.maskURL, let image = NSImage(contentsOf: url) {
                    Image(nsImage: image).resizable().renderingMode(.template).foregroundStyle(.tint.opacity(0.25))
                } else {
                    RoundedRectangle(cornerRadius: device.cornerRadius * 0.4, style: .continuous).fill(.tint.opacity(0.25))
                        .overlay(RoundedRectangle(cornerRadius: device.cornerRadius * 0.4, style: .continuous)
                            .strokeBorder(.tint.opacity(0.6)))
                }
                VStack(spacing: 2) {
                    Text(device.points).font(.title3.weight(.semibold).monospacedDigit())
                    Text("points").font(.caption).foregroundStyle(.secondary)
                }
            }
            .aspectRatio(aspect, contentMode: .fit)
            .frame(maxHeight: 380)
            Text(device.name).font(.headline)
            HStack {
                Button("Copy Size") { model.copy("CGSize(width: \(device.pointWidth), height: \(device.pointHeight))", label: "size") }
                Button("Copy Preview") { model.copy("#Preview(traits: .fixedLayout(width: \(device.pointWidth), height: \(device.pointHeight))) {\n    ContentView()\n}", label: "preview") }
            }
            .controlSize(.small)
        }
        .tint(model.tint)
    }
}

// MARK: - Compare

enum AllSwatches {
    @MainActor static var all: [Swatch] {
        GlassSwatches.all + MaterialSwatches.all + ColorSwatches.systemSwatches + ColorSwatches.semanticSwatches
            + ColorSwatches.hierarchical + ControlSwatches.all + ShapeSwatches.all
    }
}

struct ComparePage: View {
    @Environment(LabModel.self) private var model

    var body: some View {
        let byID = Dictionary(AllSwatches.all.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let pinned = model.pinned.compactMap { byID[$0] }
        VStack(alignment: .leading, spacing: 14) {
            if pinned.isEmpty {
                ContentUnavailableView("Nothing Pinned", systemImage: "pin",
                                       description: Text("Pin swatches on any page to compare them here, on the same background."))
                    .frame(maxWidth: .infinity, minHeight: 360)
            } else {
                HStack {
                    Text("Change the background, appearance or tint in the toolbar to compare them under the same conditions.")
                        .font(.callout).foregroundStyle(.secondary)
                    Spacer()
                    Button("Unpin All", role: .destructive) { model.pinned.removeAll() }
                }
                SwatchGrid(swatches: pinned, minWidth: 260)
            }
        }
    }
}
