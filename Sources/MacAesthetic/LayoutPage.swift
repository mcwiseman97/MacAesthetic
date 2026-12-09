import SwiftUI

// MARK: - Custom layouts

/// Places its subviews evenly around a circle.
struct RadialLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions(by: CGSize(width: 140, height: 140))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let radius = min(bounds.width, bounds.height) / 2 - 14
        for (i, view) in subviews.enumerated() {
            let a = Double(i) / Double(subviews.count) * 2 * .pi - .pi / 2
            view.place(at: CGPoint(x: bounds.midX + radius * cos(a), y: bounds.midY + radius * sin(a)),
                       anchor: .center, proposal: .unspecified)
        }
    }
}

/// Wraps subviews onto new lines, like tags.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? 300, subviews: subviews)
        return CGSize(width: proposal.width ?? 300, height: rows.last.map { $0.y + $0.height } ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for row in arrange(width: bounds.width, subviews: subviews) {
            for (index, x) in row.items {
                subviews[index].place(at: CGPoint(x: bounds.minX + x, y: bounds.minY + row.y), proposal: .unspecified)
            }
        }
    }

    private struct Row { var items: [(Int, CGFloat)] = []; var y: CGFloat = 0; var height: CGFloat = 0 }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows = [Row()]
        var x: CGFloat = 0
        for (i, view) in subviews.enumerated() {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > width, !rows[rows.count - 1].items.isEmpty {
                let last = rows[rows.count - 1]
                rows.append(Row(y: last.y + last.height + spacing))
                x = 0
            }
            rows[rows.count - 1].items.append((i, x))
            rows[rows.count - 1].height = max(rows[rows.count - 1].height, size.height)
            x += size.width + spacing
        }
        return rows
    }
}

// MARK: - Demos

struct Box: View {
    var colour: Color = .accentColor
    var width: CGFloat = 34
    var height: CGFloat = 34
    var body: some View {
        RoundedRectangle(cornerRadius: 6).fill(colour.gradient).frame(width: width, height: height)
    }
}

struct AdaptiveStackDemo: View {
    var body: some View {
        Looping(interval: 1.6, animation: .smooth) { vertical in
            let layout = vertical ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 6))
            layout {
                Box(colour: .pink)
                Box(colour: .orange)
                Box(colour: .yellow)
            }
            .frame(height: 120)
        }
    }
}

struct SafeAreaInsetDemo: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(1...12, id: \.self) { Text("Row \($0)").frame(maxWidth: .infinity, alignment: .leading) }
            }
            .padding(10)
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Text("3 selected").font(.caption)
                Spacer()
                Button("Share") {}.controlSize(.small)
            }
            .padding(8)
            .background(.bar)
        }
        .frame(width: 220, height: 140)
        .background(.background)
        .clipShape(.rect(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.separator))
    }
}

struct PagingDemo: View {
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(Array([Color.pink, .orange, .green, .blue, .purple].enumerated()), id: \.offset) { i, c in
                    RoundedRectangle(cornerRadius: 14).fill(c.gradient)
                        .overlay(Text("\(i + 1)").font(.title.bold()).foregroundStyle(.white))
                        .containerRelativeFrame(.horizontal, count: 5, span: 4, spacing: 10)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .scrollIndicators(.hidden)
        .frame(width: 260, height: 100)
    }
}

// MARK: - Swatches

enum LayoutSwatches {
    static var stacks: [Swatch] {
        let alignments: [(String, String, VerticalAlignment)] = [
            ("top", "Top", .top), ("center", "Centre", .center), ("bottom", "Bottom", .bottom),
            ("firstTextBaseline", "First Text Baseline", .firstTextBaseline),
        ]
        return alignments.map { key, title, alignment in
            Swatch("layout.hstack.\(key)", "HStack, \(title)", height: 90, background: false,
                   code: { _ in SwatchCode(swiftUI: "HStack(alignment: .\(key), spacing: 8) {\n    …\n}",
                                           appKit: "let stack = NSStackView(views: views)\nstack.alignment = .\(key == "center" ? "centerY" : key == "firstTextBaseline" ? "firstBaseline" : key)",
                                           uiKit: "stack.alignment = .\(key == "firstTextBaseline" ? "firstBaseline" : key == "top" ? "top" : key == "bottom" ? "bottom" : "center")") }) {
                HStack(alignment: alignment, spacing: 8) {
                    Text("Title").font(.title.bold())
                    Box(height: 24)
                    Box(colour: .orange, height: 54)
                    Text("caption").font(.caption)
                }
                .padding(6)
                .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 8))
            }
        } + [
            Swatch("layout.zstack", "Overlay Alignment", caption: "A badge pinned to a corner.", height: 90, background: false,
                   code: { _ in .swiftUI("Image(systemName: \"bell.fill\")\n    .overlay(alignment: .topTrailing) {\n        Text(\"3\").font(.caption2.bold())\n            .padding(4).background(.red, in: .circle)\n            .offset(x: 8, y: -8)\n    }") }) {
                Image(systemName: "bell.fill").font(.system(size: 36)).foregroundStyle(.secondary)
                    .overlay(alignment: .topTrailing) {
                        Text("3").font(.caption2.bold()).foregroundStyle(.white)
                            .frame(width: 18, height: 18).background(.red, in: .circle).offset(x: 8, y: -8)
                    }
            },
            Swatch("layout.alignmentguide", "Alignment Guide", caption: "Nudge one view against its stack's alignment.",
                   height: 110, background: false,
                   code: { _ in .swiftUI("VStack(alignment: .leading) {\n    Text(\"First\")\n    Text(\"Indented\")\n        .alignmentGuide(.leading) { d in d[.leading] - 24 }\n    Text(\"Third\")\n}") }) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("First")
                    Text("Indented").foregroundStyle(.tint).alignmentGuide(.leading) { d in d[.leading] - 24 }
                    Text("Third")
                }
                .padding(8)
                .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 8))
            },
        ]
    }

    static var sizing: [Swatch] {
        [
            Swatch("layout.frame.max", "Fill the Width", caption: "maxWidth: .infinity, then align inside it.", height: 110,
                   background: false,
                   code: { _ in .swiftUI("Text(\"Leading\")\n    .frame(maxWidth: .infinity, alignment: .leading)\nText(\"Trailing\")\n    .frame(maxWidth: .infinity, alignment: .trailing)") }) {
                VStack(spacing: 6) {
                    Text("Leading").frame(maxWidth: .infinity, alignment: .leading)
                    Text("Centre").frame(maxWidth: .infinity)
                    Text("Trailing").frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(8)
                .frame(width: 220)
                .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 8))
            },
            Swatch("layout.priority", "Layout Priority", caption: "The title keeps its width; the path truncates.", height: 90,
                   background: false,
                   code: { _ in .swiftUI("HStack {\n    Text(\"Quarterly Report.pdf\").layoutPriority(1)\n    Text(\"~/Documents/Work/Finance/2026\").foregroundStyle(.secondary)\n}") }) {
                HStack {
                    Text("Quarterly Report.pdf").layoutPriority(1)
                    Text("~/Documents/Work/Finance/2026").foregroundStyle(.secondary)
                }
                .lineLimit(1)
                .frame(width: 240)
            },
            Swatch("layout.fixedsize", "Fixed Size", caption: "Wraps to its ideal height instead of truncating.", height: 110,
                   background: false,
                   code: { _ in .swiftUI("Text(longText)\n    .fixedSize(horizontal: false, vertical: true)") }) {
                Text("Fixed size lets this text wrap onto as many lines as it needs.")
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(width: 200)
            },
            Swatch("layout.aspect", "Aspect Ratio", caption: "Fit leaves space; fill crops.", height: 100, background: false,
                   code: { _ in .swiftUI("Image(\"Photo\")\n    .resizable()\n    .aspectRatio(contentMode: .fit)   // or .fill, then .clipped()") }) {
                HStack(spacing: 14) {
                    LandscapeBackground().aspectRatio(16 / 9, contentMode: .fit).frame(width: 80, height: 80)
                        .background(.quaternary).clipShape(.rect(cornerRadius: 8))
                    LandscapeBackground().aspectRatio(16 / 9, contentMode: .fill).frame(width: 80, height: 80)
                        .clipShape(.rect(cornerRadius: 8))
                }
            },
            Swatch("layout.containerrelative", "Container-Relative Frame", caption: "Paging cards sized to the scroll view.",
                   height: 110, background: false,
                   code: { _ in .swiftUI("ScrollView(.horizontal) {\n    HStack {\n        ForEach(cards) { card in\n            CardView(card)\n                .containerRelativeFrame(.horizontal, count: 5, span: 4, spacing: 10)\n        }\n    }\n    .scrollTargetLayout()\n}\n.scrollTargetBehavior(.viewAligned)\n.contentMargins(.horizontal, 16, for: .scrollContent)") }) {
                PagingDemo()
            },
        ]
    }

    static var spacing: [Swatch] {
        ShapeSwatches.all.filter { $0.id == "shape.spacing" } + [
            Swatch("layout.padding.order", "Padding, then Background", caption: "Order matters: left pads first, right last.",
                   height: 90, background: false,
                   code: { _ in .swiftUI("Text(\"Padded\")\n    .padding(12)\n    .background(.yellow)   // fills the padding\n\nText(\"Padded\")\n    .background(.yellow)   // hugs the text\n    .padding(12)") }) {
                HStack(spacing: 20) {
                    Text("Padded").padding(12).background(.yellow.opacity(0.6))
                    Text("Padded").background(.yellow.opacity(0.6)).padding(12).border(.secondary.opacity(0.4))
                }
            },
            Swatch("layout.safeareainset", "Safe Area Inset", caption: "A bar the content scrolls under, not behind.", height: 150,
                   background: false,
                   code: { _ in .swiftUI("ScrollView { … }\n    .safeAreaInset(edge: .bottom) {\n        HStack { Text(\"3 selected\"); Spacer(); Button(\"Share\") { } }\n            .padding(8)\n            .background(.bar)\n    }") }) {
                SafeAreaInsetDemo()
            },
            Swatch("layout.spacer", "Spacer and Divider", height: 90, background: false,
                   code: { _ in .swiftUI("HStack {\n    Text(\"Left\")\n    Spacer()\n    Divider()\n    Text(\"Right\")\n}") }) {
                HStack {
                    Text("Left")
                    Spacer()
                    Divider()
                    Text("Right")
                }
                .padding(8)
                .frame(width: 220, height: 40)
                .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 8))
            },
        ]
    }

    static var adaptive: [Swatch] {
        [
            Swatch("layout.viewthatfits", "View That Fits", caption: "Picks the first option that fits: wide on the left, narrow on the right.",
                   height: 90, background: false,
                   code: { _ in .swiftUI("ViewThatFits {\n    HStack { Button(\"Download\") { }; Button(\"Open\") { } }\n    Button(\"Download\", systemImage: \"arrow.down\") { }.labelStyle(.iconOnly)\n}") }) {
                HStack(spacing: 18) {
                    ForEach([220.0, 60.0], id: \.self) { width in
                        ViewThatFits {
                            HStack { Button("Download") {}; Button("Open") {} }
                            Button("Download", systemImage: "arrow.down") {}.labelStyle(.iconOnly)
                        }
                        .frame(width: width)
                        .padding(6)
                        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 8))
                    }
                }
            },
            Swatch("layout.anylayout", "Any Layout", caption: "Switches stack direction and animates between them.", height: 130,
                   background: false,
                   code: { _ in .swiftUI("let layout = isNarrow ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())\nlayout {\n    Item1(); Item2(); Item3()\n}\n.animation(.smooth, value: isNarrow)") }) {
                AdaptiveStackDemo()
            },
            Swatch("layout.radial", "Custom Layout: Radial", caption: "The Layout protocol places each subview yourself.",
                   height: 150, background: false,
                   code: { _ in .swiftUI("struct RadialLayout: Layout {\n    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {\n        proposal.replacingUnspecifiedDimensions()\n    }\n    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {\n        for (i, view) in subviews.enumerated() {\n            let a = Double(i) / Double(subviews.count) * 2 * .pi\n            view.place(at: CGPoint(x: bounds.midX + r * cos(a), y: bounds.midY + r * sin(a)),\n                       anchor: .center, proposal: .unspecified)\n        }\n    }\n}") }) {
                RadialLayout {
                    ForEach(["sun.max.fill", "moon.fill", "cloud.fill", "bolt.fill", "snowflake", "drop.fill", "wind", "rainbow"], id: \.self) {
                        Image(systemName: $0).symbolRenderingMode(.multicolor).font(.title3)
                    }
                }
                .frame(width: 140, height: 140)
            },
            Swatch("layout.flow", "Custom Layout: Flow", caption: "Tags wrap onto new lines.", height: 120, background: false,
                   code: { _ in .swiftUI("struct FlowLayout: Layout {\n    // Walk the subviews, start a new row when the next one won't fit,\n    // then place each at its row's x and y.\n}\n\nFlowLayout {\n    ForEach(tags, id: \\.self) { Text($0).padding(…).background(.fill, in: .capsule) }\n}") }) {
                FlowLayout {
                    ForEach(["SwiftUI", "AppKit", "Liquid Glass", "Motion", "Color", "Type", "Layout", "Metal", "Symbols"], id: \.self) {
                        Text($0).font(.callout).padding(.horizontal, 10).padding(.vertical, 4).background(.tint.opacity(0.15), in: .capsule)
                    }
                }
                .frame(width: 250)
            },
        ]
    }
}
