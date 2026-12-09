# Mac Aesthetic

See how macOS design looks before you build it. Mac Aesthetic is a palette of everything you can style with
SwiftUI, AppKit and UIKit, across 21 pages: colour, type, SF Symbols, shapes, layout, Liquid Glass, materials,
effects and Metal shaders, every control, lists and forms, windows and navigation, motion, themes and
accessibility. Every swatch is live and native, and gives you the code to make it.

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
- **Shapes**: built-in shapes, continuous and uneven corners, concentric nesting; strokes vs stroke borders,
  dashes, caps and joins, gradient and trimmed rings; custom paths (star, squircle, blob, wave, pie, speech
  bubble); union, intersection, subtracting and symmetric difference.
- **Layout**: stack alignments, overlays and alignment guides; filling, priority, fixed size, aspect ratio and
  container-relative paging; the spacing scale, padding order, safe area insets; ViewThatFits, AnyLayout, and
  custom radial and flow layouts.

**Surfaces**
- **Liquid Glass**: every variant, shapes, containers and glass buttons, with sliders for corner radius and spacing.
- **Materials**: SwiftUI materials and AppKit visual effect materials, with vibrant secondary and tertiary text.
- **Depth & Effects**: soft, layered, inner and coloured shadows and an elevation scale; blur, progressive blur
  and masks; nine blend modes; colour effects; hover tilt, card flip and perspective; and eight Metal shaders
  (plasma, duotone, vignette, grain, wave, ripple, pixelate, chromatic aberration) with their `.metal` source.

**Controls**
- **Buttons**: every style at every size; roles, border shapes, tints and flexible widths; control groups, menus,
  split buttons; links, share, paste and help buttons; six custom ButtonStyles showing pressed and hover; and
  every AppKit bezel style.
- **Text Input**: field styles, prompts, fields that grow, validation, focus, character limits; secure and
  formatted fields (number, currency, percent, date); text editors including rich text; suggestions, search,
  token fields and combo boxes.
- **Selection & Status**: toggles (on, off, mixed), every picker and segmented style, date pickers, sliders with
  steps and ticks, steppers, colour wells, progress, gauges and level indicators.

**Structure**
- **Lists & Tables**: every list style, badges, outlines, collapsible sections, reordering, swipe actions;
  sortable, bordered and outline tables; adaptive and aligned grids.
- **Forms**: grouped (System Settings) and column forms, labelled values, group boxes, disclosure groups and
  dialog footers.
- **Navigation**: split views, inspectors and stacks; tabs; every window style and toolbar style; sheets,
  popovers, alerts, confirmation dialogs and tooltips; toolbar groups and HUD panels.

**Motion**
- **Animation**: every timing curve and spring drawn as a graph with a ball that follows it; delay, speed, repeat
  and scoped animations; phase and keyframe animators, rolling numbers, matched geometry, animatable shapes,
  shimmer, scroll transitions and Core Animation. A speed control slows everything down.
- **Transitions**: every built-in transition, custom ones, content transitions and a hero expand.

**Design System**
- **Themes**: build a theme (accent, secondary colour, corner radius, spacing, font, surfaces, backdrop), see it
  in light and dark, start from nine presets, and export it as a Swift file, JSON or CSS.
- **Accessibility**: Increase Contrast, Bold Text, text sizes, Reduce Transparency, colour-blindness simulation
  (protanopia, deuteranopia, tritanopia, achromatopsia), Reduce Motion, VoiceOver labels, hit targets and focus.

**Reference**
- **Devices**: points, pixels, scale and corner radius for iPhone, iPad, Apple Watch, Apple TV and Vision Pro.
- **Compare**: pin swatches from any page and see them side by side on the same background.

**Everywhere**
- **Search everything** from the toolbar: titles, captions and code, so `glassEffect` or `.bordered` finds the
  swatches that use it. Symbol names match too.
- **Availability badges** on anything newer than macOS 14 and iOS 17 ("macOS 26+"), AppKit only, Metal, or
  iOS only (with the code, since the Mac can't draw it). Drawings of things a card can't host, such as window
  styles, say "Approximated".
- **Preview state**: show every swatch normal, disabled, or as it looks in a window that isn't in front.
- **Keyboard**: ⌘1–⌘9 and ⌥⌘1–⌥⌘9 switch pages (the Go menu lists them all), ⌘F searches everything.
- Change the background behind the previews (wallpaper, vivid gradient, photo, busy text, stripes or your own
  image), switch light or dark, and pick a tint from the toolbar to see how everything reacts.

| | |
|---|---|
| ![Custom button styles and AppKit bezels](docs/screenshots/buttons-light.png) | ![Text fields, formats and validation, dark](docs/screenshots/textinput-dark.png) |
| ![Timing curves drawn as graphs](docs/screenshots/animation-light.png) | ![Metal shaders, dark](docs/screenshots/shaders-dark.png) |
| ![Theme builder with light and dark previews](docs/screenshots/themes-light.png) | ![Colour-blindness simulation, dark](docs/screenshots/accessibility-dark.png) |
| ![Window styles](docs/screenshots/navigation-light.png) | ![List styles](docs/screenshots/lists-light.png) |
| ![SF Symbols browser and rendering modes](docs/screenshots/symbols-light.png) | ![Gradients built from your tint, dark](docs/screenshots/gradients-dark.png) |
| ![Materials over a vivid gradient, dark](docs/screenshots/materials-dark.png) | ![System colours in light and dark](docs/screenshots/colors-light.png) |
| ![Contrast checker, dark](docs/screenshots/contrast-dark.png) | ![Text styles at macOS and iOS sizes](docs/screenshots/typography-light.png) |
| ![Grouped and column forms, dark](docs/screenshots/forms-dark.png) | ![Device screen sizes](docs/screenshots/devices-light.png) |

## Download

Get `Mac-Aesthetic-1.1.dmg` from the [latest release](../../releases/latest), open it, and drag **Mac Aesthetic**
into Applications. Prefer a zip? `Mac-Aesthetic-1.1.zip` has the same app. Requires macOS 26 or later, on Apple
silicon or Intel.

<img src="docs/screenshots/installer.png" width="440" alt="The installer window: drag Mac Aesthetic into Applications">

The app is signed with Developer ID and notarized by Apple, so it opens without any warnings.

## Build from source

```bash
./build.sh --open               # build, install to ~/Applications, and open
./build.sh --share              # also write dist/Mac Aesthetic.zip with a read-me
./build.sh --dmg                # also write dist/Mac Aesthetic.dmg, a styled drag-to-Applications installer
./build.sh --notarize --share --dmg   # sign with Developer ID, notarize and staple both (see docs/Notarizing.md)
```

Needs Xcode 26 or later (for the Swift 6.2 toolchain, `actool` and the Metal compiler). There is no Xcode
project: it's a Swift package, and `build.sh` wraps the binary in an app bundle and compiles the Metal shaders.
The installer's background is drawn by `tools/make_dmg_background.swift`; its icon positions must match the
Finder layout in `build.sh`.

## License

Mac Aesthetic is released under the [MIT License](LICENSE).

The code snippets the app shows and copies, and the shaders in `Shaders/Effects.metal`, are yours to use in any
project, open or closed, free or paid, with no credit needed. The MIT notice applies when you copy the app's own
source.

SF Symbols, Liquid Glass and the system materials and colours belong to Apple. The app draws them from macOS at
runtime and includes none of them; using them in your own apps is covered by Apple's terms. Device sizes in
`Data/devices.json` come from the simulator profiles that Xcode installs.

Mac Aesthetic is not made or endorsed by Apple. Mac, macOS, SF Symbols and Liquid Glass are trademarks of Apple Inc.
