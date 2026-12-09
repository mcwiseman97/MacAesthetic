# Mac Aesthetic

A native macOS app in SwiftUI, made to be shared: a catalog of everything you can style with SwiftUI, AppKit and
UIKit (21 pages, from colour and type to controls, motion, effects, themes and accessibility), each swatch live
with the SwiftUI, AppKit or UIKit code for it.
No server, no data store; the toolbar settings (background, appearance, tint) and pinned swatches live in
UserDefaults. It started as Design Lab in the Xcode Companion Alfred workflow; this copy has no Alfred pieces
and the two are now separate.

## Layout

- `Sources/MacAesthetic/` the app. `App.swift` has the window, menus and toolbar; `Model.swift` the pages,
  backgrounds and shared state; `Catalog.swift` every swatch group by page, which pages (`CatalogSections`),
  search (`SearchResults`) and Compare all read; one file per page (`GlassPage.swift`, `ColorsPage.swift`,
  `ColorExtras.swift`, `SymbolsPage.swift`, …); `SwatchViews.swift` the swatch card, badges, backgrounds and code menu.
- Adding swatches: build them in the page's `…Swatches` enum, then list the group in `Catalog.groups`. A group's
  `badge` marks APIs newer than macOS 14 / iOS 17 ("macOS 26+") or framework-only ones ("AppKit").
  Helpers: `appKitSwatch` hosts an AppKit control (follows the page's control size), `iOSOnlySwatch` gives code for
  styles the Mac can't draw, `MiniWindow` draws a window, `Looping` drives a repeating animation at the Motion
  speed. Badge drawings "Approximated". Never host a real NavigationSplitView or NavigationStack in a card: it takes
  over the window's toolbar and title.
- `Shaders/Effects.metal` the Metal shaders; `build.sh` compiles them to `Effects.metallib` in Resources and
  `Shaders.library` loads it.
- `SymbolCatalog` reads the symbol list macOS ships in CoreGlyphs.bundle (names, categories, keywords, availability).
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
  Sections: colors, contrast, typography, symbols, shapes, layout, glass, materials, effects, buttons, textInput,
  selection, lists, forms, navigation, animation, transitions, themes, accessibility, devices, compare.
  Also `-scrollTo "colors/Gradients"` (page/heading), `-search bordered`, `-previewState disabled|inactive`, `-symbol bell.fill`.
  `-bundledDevices YES` shows the device list a Mac without Xcode gets.
- After a UI change, look at every page in light and dark before calling it done.

## Sharing

Signed with your Apple Development certificate, not notarized: the person opening it confirms once in
System Settings > Privacy & Security > Open Anyway (the read-me says how). With a Developer ID Application
certificate, sign with `SIGN_IDENTITY="Developer ID Application: …" ./build.sh --share`, then notarize and
staple the app before zipping, and nobody has to confirm anything.

## Design rules

- Apple's controls and system styles; window chrome stays system. SF Symbols for icons, `Label` for icon and text.
- Every page and action is reachable from the menu bar with a shortcut (Go menu: ⌘1–⌘9, then ⌥⌘1–⌥⌘9).
- Liquid Glass on floating controls and in the swatches being demonstrated, never as page decoration.

## Git

- Commit after each working change, with a message that says what the user can now do.
