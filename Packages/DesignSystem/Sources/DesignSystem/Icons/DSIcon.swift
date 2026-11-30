import CoreGraphics
import SwiftUI

/// The kit icons the app uses, drawn in code from their SVG source on a 24 point canvas with a 2.2 point stroke.
/// The app never uses SF Symbols.
public enum DSIcon: String, CaseIterable, Sendable {
    case arrow, back, check, cloud, everyday, fix, goal, home, interview
    case lock, phone, progress, talk, travel, word, work, x

    /// The icon's file name in the kit's assets/icons folder.
    public var kitName: String { rawValue }

    /// The icons are drawn on a square canvas of this size.
    public static let canvasSize: CGFloat = 24

    /// The stroke width at a given icon size, keeping the kit's 2.2 point stroke proportional.
    public static func strokeWidth(forSize size: CGFloat) -> CGFloat {
        DSMetrics.Stroke.icon * size / canvasSize
    }

    /// The icon's outline on its 24 point canvas.
    func cgPath() throws -> CGPath {
        let path = CGMutablePath()
        for element in elements {
            switch element {
            case .path(let data):
                path.addPath(try SVGPathParser.parse(data))
            case .circle(let centerX, let centerY, let radius):
                path.addEllipse(in: CGRect(x: centerX - radius, y: centerY - radius, width: radius * 2, height: radius * 2))
            case .roundedRect(let x, let y, let width, let height, let radius):
                path.addRoundedRect(in: CGRect(x: x, y: y, width: width, height: height), cornerWidth: radius, cornerHeight: radius)
            }
        }
        return path
    }

    private enum Element {
        case path(String)
        case circle(CGFloat, CGFloat, CGFloat)
        case roundedRect(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)
    }

    /// Copied from the kit's SVG files.
    private var elements: [Element] {
        switch self {
        case .arrow: [.path("M5 12h14M13 6l6 6-6 6")]
        case .back: [.path("M19 12H5M11 6l-6 6 6 6")]
        case .check: [.path("M5 12.5l4.5 4.5L19 7.5")]
        case .cloud: [.path("M7 18h11a4 4 0 0 0 0-8 6 6 0 0 0-11.5-1.5A4.5 4.5 0 0 0 7 18z")]
        case .everyday: [.path("M4 4h10a1 1 0 0 1 1 1v6a1 1 0 0 1-1 1H8.5L5 15v-3H4a1 1 0 0 1-1-1V5a1 1 0 0 1 1-1z"),
                         .path("M18 9h2a1 1 0 0 1 1 1v6a1 1 0 0 1-1 1h-1v3l-4-3h-4a1 1 0 0 1-1-1v-1")]
        case .fix: [.path("M4 20l4-1L19 8l-3-3L5 16z"), .path("M14 7l3 3")]
        case .goal: [.circle(12, 12, 9), .circle(12, 12, 5), .circle(12, 12, 1.2)]
        case .home: [.path("M4 11.5 12 5l8 6.5V20a1 1 0 0 1-1 1h-4v-6h-6v6H5a1 1 0 0 1-1-1z")]
        case .interview: [.circle(9, 9, 3.5), .path("M3 20c1-3.5 3.5-5 6-5s5 1.5 6 5"), .path("M15 3h6v4.5h-3.5L15 10z")]
        case .lock: [.roundedRect(5, 11, 14, 10, 2.5), .path("M8 11V8a4 4 0 0 1 8 0v3")]
        case .phone: [.roundedRect(6, 2, 12, 20, 3), .path("M11 18h2")]
        case .progress: [.path("M5 20v-6M12 20V6M19 20v-10")]
        case .talk: [.path("M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-7l-5 4v-4H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2z")]
        case .travel: [.path("M21 3 3 10.5l7 2.5 2.5 7z"), .path("M10 13 21 3")]
        case .word: [.circle(10.5, 10.5, 6.5), .path("M15.5 15.5 20 20M8 12.5l2.5-5 2.5 5M8.8 11h3.4")]
        case .work: [.roundedRect(3, 7, 18, 13, 2.5), .path("M9 7V5h6v2M3 12.5h18")]
        case .x: [.path("M6 6l12 12M18 6 6 18")]
        }
    }
}

/// The icon's outline as a SwiftUI shape, scaled from its 24 point canvas to any rectangle.
struct DSIconShape: Shape {
    let icon: DSIcon

    func path(in rect: CGRect) -> Path {
        guard let outline = try? icon.cgPath() else { return Path() }
        let scale = min(rect.width, rect.height) / DSIcon.canvasSize
        let transform = CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: scale, y: scale)
        return Path(outline).applying(transform)
    }
}

/// Draws a design system icon. Its size scales with Dynamic Type, and the stroke scales with it.
/// It takes the current foreground style, so color it with `.foregroundStyle(.ds(.ink))`.
public struct DSIconView: View {
    private let icon: DSIcon
    private let label: LocalizedStringResource?
    @ScaledMetric private var size: CGFloat

    /// - Parameters:
    ///   - icon: The icon to draw.
    ///   - size: The size at the default text setting. Defaults to the icon token size.
    ///   - textStyle: The text style the size scales with.
    ///   - label: A VoiceOver label. Leave it nil when the icon sits next to text that says the same thing.
    public init(_ icon: DSIcon, size: CGFloat = DSMetrics.Size.icon, relativeTo textStyle: Font.TextStyle = .body,
                label: LocalizedStringResource? = nil) {
        self.icon = icon
        self.label = label
        _size = ScaledMetric(wrappedValue: size, relativeTo: textStyle)
    }

    public var body: some View {
        DSIconShape(icon: icon)
            .stroke(style: StrokeStyle(lineWidth: DSIcon.strokeWidth(forSize: size), lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(label == nil)
            .accessibilityLabel(label.map { Text($0) } ?? Text(verbatim: ""))
    }
}
