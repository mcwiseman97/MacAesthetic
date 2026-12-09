# Mac Aesthetic

See how macOS design looks before you build it. Mac Aesthetic shows live, native previews of Liquid Glass,
materials, system colours, contrast, typography, controls, shapes and device sizes, and gives you the SwiftUI,
AppKit or UIKit code for each one.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/glass-dark.png">
  <img alt="The Liquid Glass page: Regular, Clear, Identity, Tinted and Interactive glass over a vivid gradient" src="docs/screenshots/glass-light.png">
</picture>

## What's inside

- **Liquid Glass**: every variant (regular, clear, identity, tinted, interactive), shapes, containers and
  glass buttons, with sliders for corner radius and spacing.
- **Materials**: SwiftUI materials and AppKit visual effect materials, with vibrant secondary and tertiary text.
- **Colors**: system and semantic colours, each shown resolved in light, dark and high contrast, with hex values.
- **Contrast**: the WCAG contrast ratio between any two colours, with AA and AAA checks.
- **Typography**: every text style at its macOS and iOS size, in each design, width and weight.
- **Controls**: every button and control style at every control size.
- **Shapes & Spacing**: continuous corners, concentric nesting and the spacing scale.
- **Devices**: points, pixels, scale and corner radius for iPhone, iPad, Apple Watch, Apple TV and Vision Pro.
- **Compare**: pin swatches from any page and see them side by side on the same background.

Change the background behind the previews (wallpaper, vivid gradient, photo, busy text, stripes or your own
image), switch light or dark, and pick a tint from the toolbar to see how everything reacts.

| | |
|---|---|
| ![Materials over a vivid gradient, dark](docs/screenshots/materials-dark.png) | ![System colours in light and dark](docs/screenshots/colors-light.png) |
| ![Contrast checker, dark](docs/screenshots/contrast-dark.png) | ![Text styles at macOS and iOS sizes](docs/screenshots/typography-light.png) |
| ![Button styles at every control size, dark](docs/screenshots/controls-dark.png) | ![Device screen sizes](docs/screenshots/devices-light.png) |

## Download

Get `Mac-Aesthetic-1.0.zip` from [Releases](../../releases), unzip it, and drag **Mac Aesthetic** into
Applications. Requires macOS 26 or later, on Apple silicon or Intel.

Until a notarized build is published, macOS blocks the first launch: click Done, then open System Settings >
Privacy & Security and click **Open Anyway**. The read-me in the zip walks through it.

## Build from source

```bash
./build.sh --open               # build, install to ~/Applications, and open
./build.sh --share              # also write dist/Mac Aesthetic.zip with a read-me
./build.sh --notarize --share   # sign with Developer ID, notarize and staple (see docs/Notarizing.md)
```

Needs Xcode 26 or later (for the Swift 6.2 toolchain and `actool`). There is no Xcode project: it's a Swift
package, and `build.sh` wraps the binary in an app bundle.
