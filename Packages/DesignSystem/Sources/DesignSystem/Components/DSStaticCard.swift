import SwiftUI

/// A static card: surface fill with an edge outline and no shadow, because it is not tappable.
public struct DSStaticCard<Content: View>: View {
    private let content: Content
    private let fill: DSColor
    private let line: DSColor

    /// - Parameters:
    ///   - fill: The card's fill. The "Jody fixed it" card uses `sunTint`.
    ///   - line: The card's outline. The "Jody fixed it" card uses `sun`.
    public init(fill: DSColor = .surface, line: DSColor = .edge, @ViewBuilder content: () -> Content) {
        self.fill = fill
        self.line = line
        self.content = content()
    }

    public var body: some View {
        content
            // The padding does not grow with the text, so large text keeps the card's width.
            .padding(DSMetrics.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: DSMetrics.Radius.card).fill(.ds(fill))
            }
            .overlay {
                RoundedRectangle(cornerRadius: DSMetrics.Radius.card)
                    .strokeBorder(.ds(line), lineWidth: DSMetrics.Stroke.interactive)
            }
    }
}

/// A rounded square tile in an accent color with an ink icon, used on goal and permission cards.
public struct DSIconTile: View {
    private let icon: DSIcon
    private let fill: DSColor
    private let castsShadow: Bool
    @ScaledMetric(relativeTo: .body) private var side = DSMetrics.Size.iconTile

    public init(_ icon: DSIcon, fill: DSColor, castsShadow: Bool = false) {
        self.icon = icon
        self.fill = fill
        self.castsShadow = castsShadow
    }

    public var body: some View {
        DSIconView(icon)
            .foregroundStyle(.ds(.ink))
            .frame(width: side, height: side)
            .modifier(StickerSurface(shape: RoundedRectangle(cornerRadius: DSMetrics.Radius.iconTile),
                                     fill: fill, line: .ink, castsShadow: castsShadow,
                                     shadowOffset: DSMetrics.Shadow.small, pressOffset: 0))
            .accessibilityHidden(true)
    }
}
