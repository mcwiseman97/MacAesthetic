# Mac Aesthetic

See how macOS design looks before you build it. Mac Aesthetic is a palette of everything you can style with
SwiftUI, AppKit and UIKit: colour, gradients, type, SF Symbols, shapes, Liquid Glass, materials, controls and
device sizes. Every swatch is live and native, and gives you the code to make it.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/glass-dark.png">
  <img alt="The Liquid Glass page: Regular, Clear, Identity, Tinted and Interactive glass over a vivid gradient" src="docs/screenshots/glass-light.png">
</picture>

## What's inside

**Foundations**
- **Color**: system and semantic colours in light, dark and high contrast; shape styles (fill and background
  levels, tint, selection, link, separator); linear, radial, angular and elliptical gradients, hard stops,
  gradient text and borders, fade masks and scrims; mesh gradients, including animated ones; mixing, tints and
  shades, opacity steps, colour harmonies and adjustments; sRGB vs Display P3 and your tint's hex, RGB, HSB and P3 values.
- **Contrast**: the WCAG contrast ratio between any two colours, with AA and AAA checks.
- **Typography**: every text style at its macOS and iOS size, in each design, width and weight.
- **SF Symbols**: browse and search all 7,000+ symbols on your Mac by category, with each one's availability;
  see the one you pick in every rendering mode (monochrome, hierarchical, palette, multicolor, gradient), weight,
  scale and variant; variable values and variable draw; every symbol effect, looping (bounce, pulse, variable
  colour, scale, wiggle, breathe, rotate, appear, replace, magic replace, draw on and off); symbols in text.
- **Shapes & Spacing**: continuous corners, concentric nesting and the spacing scale.

**Surfaces**
- **Liquid Glass**: every variant, shapes, containers and glass buttons, with sliders for corner radius and spacing.
- **Materials**: SwiftUI materials and AppKit visual effect materials, with vibrant secondary and tertiary text.

**Controls and reference**
- **Controls**: every button and control style at every control size.
- **Devices**: points, pixels, scale and corner radius for iPhone, iPad, Apple Watch, Apple TV and Vision Pro.
- **Compare**: pin swatches from any page and see them side by side on the same background.

**Everywhere**
- **Search everything** from the toolbar: titles, captions and code, so `glassEffect` or `.bordered` finds the
  swatches that use it. Symbol names match too.
- **Availability badges** on anything newer than macOS 14 and iOS 17 ("macOS 26+"), or AppKit only.
- **Preview state**: show every swatch normal, disabled, or as it looks in a window that isn't in front.
- Change the background behind the previews (wallpaper, vivid gradient, photo, busy text, stripes or your own
  image), switch light or dark, and pick a tint from the toolbar to see how everything reacts.

| | |
|---|---|
| ![SF Symbols browser and rendering modes](docs/screenshots/symbols-light.png) | ![Gradients built from your tint, dark](docs/screenshots/gradients-dark.png) |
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
