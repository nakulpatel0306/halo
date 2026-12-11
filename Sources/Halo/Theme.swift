import HaloKit
import SwiftUI

extension ActionCategory {
    var color: Color {
        switch self {
        case .ai: Color(red: 0.85, green: 0.47, blue: 0.34)
        case .text: .blue
        case .convert: .teal
        case .image: .pink
        case .document: .red
        case .media: .indigo
        case .files: .brown
        case .capture: .green
        case .system: .gray
        case .app: .cyan
        case .custom: .mint
        }
    }

    var symbol: String {
        switch self {
        case .ai: "sparkles"
        case .text: "textformat"
        case .convert: "arrow.triangle.2.circlepath"
        case .image: "photo.fill"
        case .document: "doc.fill"
        case .media: "film.fill"
        case .files: "folder.fill"
        case .capture: "camera.viewfinder"
        case .system: "gearshape.fill"
        case .app: "app.badge.fill"
        case .custom: "wand.and.stars"
        }
    }
}

/// One entry in an open ring.
struct RingItem: Identifiable, Equatable {
    let id: String
    let title: String
    let symbol: String
    let category: ActionCategory
    let isFolder: Bool

    init(_ info: ActionInfo) {
        id = info.id
        title = info.title
        symbol = info.symbol
        category = info.category
        isFolder = info.isFolder
    }
}

/// Colours for an open ring: each slice takes the next hue around the wheel,
/// starting from blue at 12 o'clock, so a ring of one kind of action (the Text
/// ring is all Claude) still reads as a ring of different things.
enum RingPalette {
    static func tint(_ index: Int, of count: Int) -> Color {
        let hue = (0.58 + Double(index) / Double(max(count, 1))).truncatingRemainder(dividingBy: 1)
        // Yellows and limes are far lighter than blues at the same brightness, so they
        // dip toward 0.2 to keep a white icon readable on them
        let dip = max(0, 1 - abs(hue - 0.2) / 0.14)
        return Color(hue: hue, saturation: 0.62 + 0.15 * dip, brightness: 0.93 - 0.2 * dip)
    }

    /// The same wheel as a gradient, for the ring's rim.
    static func rim(count: Int) -> AngularGradient {
        let stops = max(count, 6)
        let colors = (0...stops).map { tint($0 % stops, of: stops) }
        // Angular gradients start at 3 o'clock; the slices start at 12.
        return AngularGradient(colors: colors, center: .center, angle: .degrees(-90))
    }
}

/// An action's icon on a small rounded tile, the way the Rings library shows it.
struct ActionChip: View {
    let symbol: String
    let tint: Color?
    let highlighted: Bool
    let size: Double

    var body: some View {
        Image(systemName: symbol)
            // Hierarchical layers fade to near nothing in white on a coloured tile
            .symbolRenderingMode(tint == nil ? .hierarchical : .monochrome)
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(glyph)
            .frame(width: size, height: size)
            .background(tile, in: RoundedRectangle(cornerRadius: size * 0.3, style: .continuous))
            .shadow(color: (tint ?? .black).opacity(highlighted || tint == nil ? 0 : 0.35), radius: 4, y: 2)
    }

    private var glyph: AnyShapeStyle {
        switch (tint, highlighted) {
        case let (tint?, true): AnyShapeStyle(tint)
        case (_?, false): AnyShapeStyle(.white)
        case (nil, true): AnyShapeStyle(.white)
        case (nil, false): AnyShapeStyle(.primary.opacity(0.85))
        }
    }

    private var tile: AnyShapeStyle {
        switch (tint, highlighted) {
        case (_?, true): AnyShapeStyle(.white)
        case let (tint?, false): AnyShapeStyle(tint.gradient)
        case (nil, true): AnyShapeStyle(.white.opacity(0.22))
        case (nil, false): AnyShapeStyle(.primary.opacity(0.08))
        }
    }
}

/// Icon and name for one slice, sized to the room the slice actually has so
/// names wrap or shrink instead of being cut off.
struct SliceLabel: View {
    let item: RingItem
    let highlighted: Bool
    let appearance: Appearance
    let width: Double
    /// The slice's colour, or nil when colourful icons are off.
    let tint: Color?

    var body: some View {
        let scale = appearance.labelScale
        VStack(spacing: 4 * scale) {
            ActionChip(symbol: item.symbol, tint: tint, highlighted: highlighted, size: 30 * scale)
                .overlay(alignment: .topTrailing) {
                    if item.isFolder {
                        Image(systemName: "ellipsis.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, .black.opacity(0.55))
                            .font(.system(size: 10 * scale, weight: .bold))
                            .offset(x: 4 * scale, y: -4 * scale)
                    }
                }
            if appearance.showLabels {
                Text(item.title)
                    .font(.system(size: 10.5 * scale, weight: .semibold))
                    .tracking(-0.2 * scale)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .allowsTightening(true)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(highlighted ? AnyShapeStyle(.white) : AnyShapeStyle(.primary.opacity(0.85)))
            }
        }
        .frame(width: max(width, 40))
        // Room for two lines, pinned to the top and nudged down so a one-line label
        // stays centred: a name that wraps then hangs lower instead of lifting its
        // icon off the circle the other icons sit on.
        .frame(height: appearance.showLabels ? 60 * scale : nil, alignment: .top)
        .offset(y: appearance.showLabels ? 6.5 * scale : 0)
        .scaleEffect(highlighted ? 1.07 : 1)
    }
}

/// A slice of the ring. Angles run clockwise from 12 o'clock; `gap` trims a
/// fixed distance off each straight edge so slices read as separate pills.
struct Sector: Shape {
    let inner: Double
    let outer: Double
    let start: Double
    let end: Double
    let gap: Double

    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        // SwiftUI angles start at 3 o'clock, so shift by a quarter turn.
        let toSwiftUI = { (a: Double) in Angle.radians(a - .pi / 2) }
        let full = end - start >= 2 * .pi - 0.001
        let outerTrim = full ? 0 : gap / 2 / outer
        let innerTrim = full ? 0 : gap / 2 / inner
        var path = Path()
        path.addArc(center: c, radius: outer, startAngle: toSwiftUI(start + outerTrim), endAngle: toSwiftUI(end - outerTrim), clockwise: false)
        path.addArc(center: c, radius: inner, startAngle: toSwiftUI(end - innerTrim), endAngle: toSwiftUI(start + innerTrim), clockwise: true)
        path.closeSubpath()
        return path
    }
}

/// A ring-shaped band, for the backdrop behind the slices.
struct Donut: Shape {
    let thickness: Double

    func path(in rect: CGRect) -> Path {
        var path = Path(ellipseIn: rect)
        path.addPath(Path(ellipseIn: rect.insetBy(dx: thickness, dy: thickness)))
        return path
    }
}

extension Appearance {
    var backdrop: AnyShapeStyle {
        style == .glass ? AnyShapeStyle(.regularMaterial.opacity(opacity)) : AnyShapeStyle(Color(nsColor: .windowBackgroundColor).opacity(opacity))
    }

    /// The ring's spring, or none when animations are turned all the way down.
    var spring: Animation? {
        motion < 0.05 ? nil : .spring(response: 0.12 + motion * 0.25, dampingFraction: 0.78)
    }
}
