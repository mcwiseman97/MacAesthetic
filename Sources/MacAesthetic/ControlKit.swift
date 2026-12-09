import AppKit
import SwiftUI

/// Hosts an AppKit view in a swatch. Rebuilt when the control size changes.
struct AppKitControl: NSViewRepresentable {
    let make: () -> NSView

    func makeNSView(context: Context) -> NSView { make() }
    func updateNSView(_ nsView: NSView, context: Context) {}
}

func nsControlSize(_ size: ControlSize) -> NSControl.ControlSize {
    switch size {
    case .mini: .mini
    case .small: .small
    case .large: .large
    case .extraLarge: .extraLarge
    default: .regular
    }
}

/// A swatch for an AppKit-only control. `size` fixes its frame when it has no natural width (sliders, fields).
func appKitSwatch(_ id: String, _ title: String, caption: String = "", height: CGFloat = 80, badge: String = "AppKit",
                  size: CGSize? = nil, code: String, make: @escaping (NSControl.ControlSize) -> NSView) -> Swatch {
    Swatch("appkit.\(id)", title, caption: caption, height: height, background: false, badge: badge,
           code: { _ in SwatchCode(swiftUI: nil, appKit: code, uiKit: nil) }) {
        WithModel { m in
            let view = AppKitControl { make(nsControlSize(m.controlSize)) }.id(m.controlSize)
            if let size {
                view.frame(width: size.width, height: size.height)
            } else {
                view.fixedSize()
            }
        }
    }
}

/// A card for an iOS-only style: the Mac can't draw it, so the card says so and still gives the code.
func iOSOnlySwatch(_ id: String, _ title: String, caption: String, code: String) -> Swatch {
    Swatch("ios.\(id)", title, caption: caption, height: 90, background: false, badge: "iOS only",
           code: { _ in .swiftUI(code) }) {
        VStack(spacing: 6) {
            Image(systemName: "iphone").font(.title2).foregroundStyle(.secondary)
            Text("Draws on iPhone and iPad only. Copy the code to use it there.")
                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }
}

/// Control pages: the size picker, then the page's groups.
struct ControlPage: View {
    @Environment(LabModel.self) private var model
    let section: LabSection

    var body: some View {
        @Bindable var model = model
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Picker("Control Size", selection: $model.controlSize) {
                    Text("Mini").tag(ControlSize.mini)
                    Text("Small").tag(ControlSize.small)
                    Text("Regular").tag(ControlSize.regular)
                    Text("Large").tag(ControlSize.large)
                    Text("Extra Large").tag(ControlSize.extraLarge)
                }
                .pickerStyle(.segmented)
                .fixedSize()
                Text("Applies to every control on the page, SwiftUI and AppKit.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            CatalogSections(section: section)
        }
    }
}
