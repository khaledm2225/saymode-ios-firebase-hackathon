import DesignSystem
import SwiftUI

/// A full width card that opens one feature: an icon tile, a title, one line about it and an arrow.
/// At accessibility text sizes the tile and the arrow move above the text, so the text gets the card's full width.
public struct FeatureCard: View {
    private let icon: DSIcon
    private let tileFill: DSColor
    private let title: LocalizedStringResource
    private let subtitle: LocalizedStringResource
    private let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(icon: DSIcon, tileFill: DSColor, title: LocalizedStringResource, subtitle: LocalizedStringResource,
                action: @escaping () -> Void) {
        self.icon = icon
        self.tileFill = tileFill
        self.title = title
        self.subtitle = subtitle
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: DSMetrics.Spacing.sm) {
                    HStack(alignment: .top, spacing: DSMetrics.Spacing.sm) {
                        DSIconTile(icon, fill: tileFill)
                        Spacer(minLength: 0)
                        arrow
                    }
                    FeatureCardText(title: title, subtitle: subtitle)
                }
            } else {
                HStack(spacing: DSMetrics.Spacing.sm) {
                    DSIconTile(icon, fill: tileFill)
                    FeatureCardText(title: title, subtitle: subtitle)
                    Spacer(minLength: DSMetrics.Spacing.xs)
                    arrow
                }
            }
        }
        .buttonStyle(.card())
    }

    private var arrow: some View {
        DSIconView(.arrow, size: DSMetrics.Size.arrowIcon)
            .foregroundStyle(.ds(.text))
    }
}

private struct FeatureCardText: View {
    let title: LocalizedStringResource
    let subtitle: LocalizedStringResource

    var body: some View {
        VStack(alignment: .leading, spacing: DSMetrics.Spacing.xxs) {
            Text(title)
                .dsFont(.heading)
                .foregroundStyle(.ds(.text))
            Text(subtitle)
                .dsFont(.callout)
                .foregroundStyle(.ds(.muted))
        }
        .multilineTextAlignment(.leading)
    }
}
