# Mac Aesthetic

A native macOS app in SwiftUI, made to be shared: live previews of Liquid Glass, materials, system colours,
contrast, typography, controls, shapes and device sizes, each with the SwiftUI, AppKit or UIKit code for it.
No server, no data store; the toolbar settings (background, appearance, tint) and pinned swatches live in
UserDefaults. It started as Design Lab in the Xcode Companion Alfred workflow; this copy has no Alfred pieces
and the two are now separate.

## Layout

- `Sources/MacAesthetic/` the app. `App.swift` has the window, menus and toolbar; `Model.swift` the pages,
  backgrounds and shared state; one file per page (`GlassPage.swift`, `ColorsPage.swift`, …);
  `SwatchViews.swift` the swatch card, backgrounds and code menu.
- `Package.swift` a Swift package (Swift 6 language mode, main-actor default). There is no Xcode project.
- `build.sh` builds a universal binary, signs, and installs `~/Applications/Mac Aesthetic.app`.
- `Icon/AppIcon.icon` the app icon (Icon Composer: JSON plus SVG layers). `tools/make_icon.sh` compiles it,
  `tools/icon_review.sh` renders every look.
- `Data/devices.json` device sizes for Macs without Xcode, made by `tools/make_devices.py` from Xcode's
  simulator device types. With Xcode installed the app reads the live list instead.
- `docs/Read Me.txt` goes into the shared zip for the person receiving it.

## Build and check

- `./build.sh` builds and installs; `--open` restarts the app; `--share` also writes `dist/Mac Aesthetic.zip`.
- Launch options for checking pages: `open -a "Mac Aesthetic" --args -section glass -appearance dark`.
  Sections: glass, materials, colors, contrast, typography, controls, shapes, devices, compare.
  `-bundledDevices YES` shows the device list a Mac without Xcode gets.
- After a UI change, look at every page in light and dark before calling it done.

## Sharing

Signed with your Apple Development certificate, not notarized: the person opening it confirms once in
System Settings > Privacy & Security > Open Anyway (the read-me says how). With a Developer ID Application
certificate, sign with `SIGN_IDENTITY="Developer ID Application: …" ./build.sh --share`, then notarize and
staple the app before zipping, and nobody has to confirm anything.

## Design rules

- Apple's controls and system styles; window chrome stays system. SF Symbols for icons, `Label` for icon and text.
- Every page and action is reachable from the menu bar with a shortcut (Go menu: ⌘1–⌘9).
- Liquid Glass on floating controls and in the swatches being demonstrated, never as page decoration.

## Git

- Commit after each working change, with a message that says what the user can now do.
