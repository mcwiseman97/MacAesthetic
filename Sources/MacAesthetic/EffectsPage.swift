import SwiftUI

/// The shaders build.sh compiles from Shaders/Effects.metal.
enum Shaders {
    static let library: ShaderLibrary = {
        if let url = Bundle.main.url(forResource: "Effects", withExtension: "metallib") { return ShaderLibrary(url: url) }
        return .default
    }()
}

/// A small scene for effects to work on.
struct EffectScene: View {
    var width: CGFloat = 180
    var height: CGFloat = 100
    var body: some View {
        LandscapeBackground()
            .overlay(alignment: .topLeading) {
                Text("Aesthetic").font(.system(size: 18, weight: .heavy, design: .rounded)).foregroundStyle(.white).padding(8)
            }
            .frame(width: width, height: height)
            .clipShape(.rect(cornerRadius: 12))
    }
}

struct ShaderDemo: View {
    let kind: String
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = Float(timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 600))
            let lib = Shaders.library
            let scene = EffectScene()
            switch kind {
            case "plasma":
                RoundedRectangle(cornerRadius: 18).frame(width: 180, height: 100)
                    .colorEffect(lib.plasma(.float2(180, 100), .float(t)))
            case "duotone":
                scene.colorEffect(lib.duotone(.color(Color(red: 0.1, green: 0.05, blue: 0.3)), .color(Color(red: 1, green: 0.75, blue: 0.4))))
            case "vignette":
                scene.colorEffect(lib.vignette(.float2(180, 100), .float(0.9)))
            case "grain":
                scene.colorEffect(lib.grain(.float(t), .float(0.22)))
            case "wave":
                scene.distortionEffect(lib.wave(.float(t), .float(5), .float(14)), maxSampleOffset: CGSize(width: 0, height: 5))
            case "ripple":
                scene.distortionEffect(lib.ripple(.float2(90, 50), .float(t)), maxSampleOffset: CGSize(width: 4, height: 4))
            case "pixelate":
                scene.layerEffect(lib.pixelate(.float(3 + 5 * (0.5 + 0.5 * sin(t * 1.5)))), maxSampleOffset: CGSize(width: 10, height: 10))
            default:
                scene.layerEffect(lib.chromatic(.float(2 + 3 * (0.5 + 0.5 * sin(t * 2)))), maxSampleOffset: CGSize(width: 6, height: 0))
            }
        }
    }
}

struct TiltCard: View {
    @State private var tilt = CGSize.zero
    var body: some View {
        EffectScene(width: 170, height: 110)
            .rotation3DEffect(.degrees(tilt.width * 18), axis: (x: 0, y: 1, z: 0), perspective: 0.6)
            .rotation3DEffect(.degrees(-tilt.height * 18), axis: (x: 1, y: 0, z: 0), perspective: 0.6)
            .shadow(color: .black.opacity(0.25), radius: 12, x: -tilt.width * 10, y: 8 - tilt.height * 6)
            .onContinuousHover { phase in
                withAnimation(.smooth(duration: 0.25)) {
                    if case .active(let p) = phase {
                        tilt = CGSize(width: (p.x / 170 - 0.5) * 2, height: (p.y / 110 - 0.5) * 2)
                    } else {
                        tilt = .zero
                    }
                }
            }
    }
}

struct FlipCard: View {
    var body: some View {
        Looping(interval: 1.8, animation: .spring(duration: 0.7, bounce: 0.2)) { flipped in
            ZStack {
                EffectScene(width: 150, height: 100).opacity(flipped ? 0 : 1)
                RoundedRectangle(cornerRadius: 12).fill(Color.indigo.gradient).frame(width: 150, height: 100)
                    .overlay(Text("Back").font(.headline).foregroundStyle(.white))
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                    .opacity(flipped ? 1 : 0)
            }
            .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
        }
    }
}

enum EffectSwatches {
    static var shadows: [Swatch] {
        [
            Swatch("shadow.soft", "Soft", caption: "Large radius, low opacity, a little below.", height: 110,
                   code: { _ in SwatchCode(swiftUI: ".shadow(color: .black.opacity(0.15), radius: 12, y: 6)",
                                           appKit: "layer.shadowColor = NSColor.black.cgColor\nlayer.shadowOpacity = 0.15\nlayer.shadowRadius = 12\nlayer.shadowOffset = CGSize(width: 0, height: -6)  // y is up in AppKit",
                                           uiKit: "layer.shadowOpacity = 0.15\nlayer.shadowRadius = 12\nlayer.shadowOffset = CGSize(width: 0, height: 6)") }) {
                RoundedRectangle(cornerRadius: 16).fill(.background).frame(width: 140, height: 70)
                    .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
            },
            Swatch("shadow.elevation", "Elevation Scale", caption: "Higher surfaces cast bigger, softer shadows.", height: 110,
                   background: false,
                   code: { _ in .swiftUI("// level 1…4\n.shadow(color: .black.opacity(0.06 + 0.03 * level), radius: 2 * level * level, y: level * level)") }) {
                HStack(spacing: 16) {
                    ForEach(1...4, id: \.self) { level in
                        let l = Double(level)
                        RoundedRectangle(cornerRadius: 10).fill(.background).frame(width: 44, height: 44)
                            .overlay(Text("\(level)").font(.caption.bold()).foregroundStyle(.secondary))
                            .shadow(color: .black.opacity(0.06 + 0.03 * l), radius: 2 * l * l, y: l * l)
                    }
                }
            },
            Swatch("shadow.layered", "Layered", caption: "A tight contact shadow plus a wide ambient one.", height: 110,
                   code: { _ in .swiftUI(".shadow(color: .black.opacity(0.2), radius: 1, y: 1)    // contact\n.shadow(color: .black.opacity(0.12), radius: 20, y: 12) // ambient") }) {
                RoundedRectangle(cornerRadius: 16).fill(.background).frame(width: 140, height: 70)
                    .shadow(color: .black.opacity(0.2), radius: 1, y: 1)
                    .shadow(color: .black.opacity(0.12), radius: 20, y: 12)
            },
            Swatch("shadow.glow", "Coloured Glow", height: 110, background: false,
                   code: { _ in .swiftUI("Capsule().fill(.pink)\n    .shadow(color: .pink.opacity(0.7), radius: 16)") }) {
                Capsule().fill(Color.pink.gradient).frame(width: 130, height: 44)
                    .overlay(Text("Glow").font(.headline).foregroundStyle(.white))
                    .shadow(color: .pink.opacity(0.7), radius: 16)
            },
            Swatch("shadow.inner", "Inner Shadow", caption: "A pressed-in well.", height: 110, background: false,
                   code: { _ in .swiftUI("RoundedRectangle(cornerRadius: 16)\n    .fill(.background.shadow(.inner(color: .black.opacity(0.3), radius: 4, y: 2)))") }) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.background.shadow(.inner(color: .black.opacity(0.3), radius: 4, y: 2)))
                    .frame(width: 140, height: 70)
            },
            Swatch("shadow.text", "Text Shadow", caption: "Lifts text off a busy photo.", height: 110, background: false,
                   code: { _ in .swiftUI("Text(\"Sunset\")\n    .foregroundStyle(.white)\n    .shadow(color: .black.opacity(0.5), radius: 3, y: 1)") }) {
                LandscapeBackground().frame(width: 180, height: 90).clipShape(.rect(cornerRadius: 12))
                    .overlay(Text("Sunset").font(.system(size: 28, weight: .bold)).foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 3, y: 1))
            },
        ]
    }

    static var blurAndMasks: [Swatch] {
        [
            Swatch("blur.gaussian", "Blur", height: 120, background: false,
                   code: { _ in SwatchCode(swiftUI: "Image(\"Photo\").blur(radius: 6)", appKit: "layer.filters = [CIFilter(name: \"CIGaussianBlur\", parameters: [kCIInputRadiusKey: 6])!]",
                                           uiKit: "let blur = UIVisualEffectView(effect: UIBlurEffect(style: .regular))") }) {
                EffectScene().blur(radius: 6).clipShape(.rect(cornerRadius: 12))
            },
            Swatch("blur.progressive", "Progressive Blur", caption: "A material faded in with a gradient mask.", height: 120,
                   background: false,
                   code: { _ in .swiftUI("Image(\"Photo\")\n    .overlay(alignment: .bottom) {\n        Rectangle().fill(.ultraThinMaterial)\n            .mask(LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom))\n            .frame(height: 60)\n    }") }) {
                EffectScene()
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(.ultraThinMaterial)
                            .mask(LinearGradient(colors: [.clear, .black, .black], startPoint: .top, endPoint: .bottom))
                            .frame(height: 60)
                            .overlay(alignment: .bottomLeading) { Text("Caption").font(.caption.bold()).padding(8) }
                    }
                    .clipShape(.rect(cornerRadius: 12))
            },
            Swatch("mask.fade", "Fade Mask", caption: "Content dissolves at the edge.", height: 120, background: false,
                   code: { _ in .swiftUI("content\n    .mask(LinearGradient(colors: [.black, .clear], startPoint: .leading, endPoint: .trailing))") }) {
                EffectScene().mask(LinearGradient(colors: [.black, .black, .clear], startPoint: .leading, endPoint: .trailing))
            },
            Swatch("mask.text", "Text Mask", caption: "A picture showing through letters.", height: 120, background: false,
                   code: { _ in .swiftUI("Image(\"Photo\")\n    .mask {\n        Text(\"SUNSET\").font(.system(size: 44, weight: .black))\n    }") }) {
                LandscapeBackground().frame(width: 200, height: 70)
                    .mask { Text("SUNSET").font(.system(size: 46, weight: .black)) }
            },
            Swatch("mask.clip", "Clip Shapes", height: 120, background: false,
                   code: { _ in .swiftUI("Image(\"Photo\").clipShape(.circle)\nImage(\"Photo\").clipShape(Star())") }) {
                HStack(spacing: 12) {
                    LandscapeBackground().frame(width: 80, height: 80).clipShape(.circle)
                    LandscapeBackground().frame(width: 80, height: 80).clipShape(Star())
                }
            },
        ]
    }

    static var blendModes: [Swatch] {
        let modes: [(String, String, BlendMode)] = [
            ("multiply", "Multiply", .multiply), ("screen", "Screen", .screen), ("overlay", "Overlay", .overlay),
            ("softLight", "Soft Light", .softLight), ("difference", "Difference", .difference), ("exclusion", "Exclusion", .exclusion),
            ("plusLighter", "Plus Lighter", .plusLighter), ("colorBurn", "Colour Burn", .colorBurn), ("hue", "Hue", .hue),
        ]
        return modes.map { key, title, mode in
            Swatch("blend.\(key)", title, height: 100, background: false,
                   code: { _ in SwatchCode(swiftUI: "ZStack {\n    Circle().fill(.red)\n    Circle().fill(.green).blendMode(.\(key))\n    Circle().fill(.blue).blendMode(.\(key))\n}\n.compositingGroup()",
                                           appKit: "layer.compositingFilter = \"\(key)BlendMode\"", uiKit: "layer.compositingFilter = \"\(key)BlendMode\"") }) {
                ZStack {
                    LandscapeBackground().frame(width: 160, height: 90).clipShape(.rect(cornerRadius: 10))
                    HStack(spacing: -22) {
                        Circle().fill(.red)
                        Circle().fill(.green)
                        Circle().fill(.blue)
                    }
                    .frame(width: 130, height: 50)
                    .blendMode(mode)
                }
                .compositingGroup()
            }
        }
    }

    static var colourEffects: [Swatch] {
        let effects: [(String, String, String, (EffectScene) -> AnyView)] = [
            ("hue", "Hue Rotation", ".hueRotation(.degrees(140))", { AnyView($0.hueRotation(.degrees(140))) }),
            ("saturation", "Saturation", ".saturation(2)", { AnyView($0.saturation(2)) }),
            ("grayscale", "Greyscale", ".grayscale(1)", { AnyView($0.grayscale(1)) }),
            ("contrast", "Contrast", ".contrast(1.8)", { AnyView($0.contrast(1.8)) }),
            ("brightness", "Brightness", ".brightness(0.25)", { AnyView($0.brightness(0.25)) }),
            ("invert", "Invert", ".colorInvert()", { AnyView($0.colorInvert()) }),
            ("multiply", "Colour Multiply", ".colorMultiply(.cyan)", { AnyView($0.colorMultiply(.cyan)) }),
            ("luminance", "Luminance to Alpha", ".luminanceToAlpha()", { AnyView($0.luminanceToAlpha()) }),
        ]
        return effects.map { key, title, code, apply in
            Swatch("coloreffect.\(key)", title, height: 110, background: key == "luminance",
                   code: { _ in SwatchCode(swiftUI: "Image(\"Photo\")\n    \(code)", appKit: "// Core Image: CIHueAdjust, CIColorControls, CIColorInvert, CIColorMatrix…", uiKit: nil) }) {
                apply(EffectScene())
            }
        }
    }

    static var depth: [Swatch] {
        [
            Swatch("depth.tilt", "Hover Tilt", caption: "Move the pointer over the card.", height: 130, background: false,
                   code: { _ in .swiftUI("Card()\n    .rotation3DEffect(.degrees(tilt.width * 18), axis: (x: 0, y: 1, z: 0), perspective: 0.6)\n    .rotation3DEffect(.degrees(-tilt.height * 18), axis: (x: 1, y: 0, z: 0), perspective: 0.6)\n    .onContinuousHover { phase in\n        if case .active(let p) = phase { tilt = … }  // -1…1 from the centre\n    }") }) {
                TiltCard()
            },
            Swatch("depth.flip", "Card Flip", caption: "Two faces and a 3D rotation.", height: 130, background: false,
                   code: { _ in .swiftUI("ZStack {\n    Front().opacity(flipped ? 0 : 1)\n    Back().rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))\n        .opacity(flipped ? 1 : 0)\n}\n.rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.5)") }) {
                FlipCard()
            },
            Swatch("depth.stack", "Stacked Cards", caption: "Offset, scale and shadow fake a deck.", height: 130, background: false,
                   code: { _ in .swiftUI("ForEach(0..<3) { i in\n    Card()\n        .scaleEffect(1 - Double(i) * 0.08)\n        .offset(y: Double(i) * -12)\n        .zIndex(-Double(i))\n}") }) {
                ZStack {
                    ForEach(0..<3, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 14).fill([Color.indigo, .purple, .pink][i].gradient)
                            .frame(width: 150, height: 80)
                            .scaleEffect(1 - Double(i) * 0.08)
                            .offset(y: Double(i) * -12)
                            .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
                            .zIndex(-Double(i))
                    }
                }
                .offset(y: 10)
            },
            Swatch("depth.perspective", "Perspective", caption: "A plane leaning back into the screen.", height: 130, background: false,
                   code: { _ in .swiftUI("Grid()\n    .rotation3DEffect(.degrees(55), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.8)") }) {
                LandscapeBackground().frame(width: 180, height: 100).clipShape(.rect(cornerRadius: 10))
                    .rotation3DEffect(.degrees(50), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.8)
            },
        ]
    }

    static var shaders: [Swatch] {
        let swiftCall: [String: String] = [
            "plasma": ".colorEffect(ShaderLibrary.plasma(.float2(size), .float(time)))",
            "duotone": ".colorEffect(ShaderLibrary.duotone(.color(.indigo), .color(.orange)))",
            "vignette": ".colorEffect(ShaderLibrary.vignette(.float2(size), .float(0.9)))",
            "grain": ".colorEffect(ShaderLibrary.grain(.float(time), .float(0.22)))",
            "wave": ".distortionEffect(ShaderLibrary.wave(.float(time), .float(5), .float(14)),\n                  maxSampleOffset: CGSize(width: 0, height: 5))",
            "ripple": ".distortionEffect(ShaderLibrary.ripple(.float2(centre), .float(time)),\n                  maxSampleOffset: CGSize(width: 4, height: 4))",
            "pixelate": ".layerEffect(ShaderLibrary.pixelate(.float(8)), maxSampleOffset: CGSize(width: 10, height: 10))",
            "chromatic": ".layerEffect(ShaderLibrary.chromatic(.float(4)), maxSampleOffset: CGSize(width: 6, height: 0))",
        ]
        let metal: [String: String] = [
            "plasma": "[[ stitchable ]] half4 plasma(float2 position, half4 color, float2 size, float time) {\n    float2 uv = position / size;\n    float v = sin(uv.x * 9.0 + time) + sin(uv.y * 7.0 + time * 1.3)\n            + sin((uv.x + uv.y) * 6.0 + time * 0.7);\n    half3 rgb = half3(0.5 + 0.5 * sin(v + float3(0.0, 2.1, 4.2)));\n    return half4(rgb * color.a, color.a);\n}",
            "duotone": "[[ stitchable ]] half4 duotone(float2 position, half4 color, half4 dark, half4 light) {\n    half3 rgb = color.a > 0.0h ? color.rgb / color.a : half3(0.0h);\n    half l = dot(rgb, half3(0.299h, 0.587h, 0.114h));\n    return half4(mix(dark.rgb, light.rgb, l) * color.a, color.a);\n}",
            "vignette": "[[ stitchable ]] half4 vignette(float2 position, half4 color, float2 size, float strength) {\n    float d = distance(position / size, float2(0.5));\n    half k = half(1.0 - smoothstep(0.2, 0.75, d) * strength);\n    return half4(color.rgb * k, color.a);\n}",
            "grain": "[[ stitchable ]] half4 grain(float2 position, half4 color, float time, float amount) {\n    float n = fract(sin(dot(position + fract(time) * 97.0, float2(12.9898, 78.233))) * 43758.5453);\n    return half4(color.rgb + half3((n - 0.5) * amount) * color.a, color.a);\n}",
            "wave": "[[ stitchable ]] float2 wave(float2 position, float time, float amplitude, float wavelength) {\n    return float2(position.x, position.y + sin(time * 4.0 + position.x / wavelength) * amplitude);\n}",
            "ripple": "[[ stitchable ]] float2 ripple(float2 position, float2 centre, float time) {\n    float2 d = position - centre;\n    float dist = length(d);\n    float offset = sin(dist / 6.0 - time * 6.0) * 3.0 * exp(-dist / 90.0);\n    return dist > 0.0 ? position + d / dist * offset : position;\n}",
            "pixelate": "[[ stitchable ]] half4 pixelate(float2 position, SwiftUI::Layer layer, float size) {\n    return layer.sample((floor(position / size) + 0.5) * size);\n}",
            "chromatic": "[[ stitchable ]] half4 chromatic(float2 position, SwiftUI::Layer layer, float amount) {\n    half4 c = layer.sample(position);\n    half r = layer.sample(position + float2(amount, 0.0)).r;\n    half b = layer.sample(position - float2(amount, 0.0)).b;\n    return half4(r, c.g, b, c.a);\n}",
        ]
        let items: [(String, String, String)] = [
            ("plasma", "Plasma", "Colour effect: a new colour for every pixel."),
            ("duotone", "Duotone", "Colour effect: brightness mapped to two colours."),
            ("vignette", "Vignette", "Colour effect: darker towards the edges."),
            ("grain", "Film Grain", "Colour effect: random noise each frame."),
            ("wave", "Wave", "Distortion effect: moves where each pixel is sampled."),
            ("ripple", "Ripple", "Distortion effect: rings from the centre."),
            ("pixelate", "Pixelate", "Layer effect: samples the rendered view."),
            ("chromatic", "Chromatic Aberration", "Layer effect: splits red and blue."),
        ]
        return items.map { key, title, caption in
            Swatch("shader.\(key)", title, caption: caption, height: 120, background: false, badge: "Metal",
                   code: { _ in .swiftUI("TimelineView(.animation) { timeline in\n    Image(\"Photo\")\n        \(swiftCall[key] ?? "")\n}\n\n// Shaders.metal (add to your target)\n#include <metal_stdlib>\n#include <SwiftUI/SwiftUI_Metal.h>\nusing namespace metal;\n\n\(metal[key] ?? "")") }) {
                ShaderDemo(kind: key)
            }
        }
    }
}
