import DesignSystem
import Domain
import SwiftUI

/// Home's sun card: Jody's latest question, and a tap opens the chat.
struct ChatCard: View {
    let question: String
    let subtitle: LocalizedStringResource
    /// The model that wrote the question. Nil before the chat starts, when no model wrote it.
    let source: AnswerSource?
    let action: () -> Void
    @ScaledMetric(relativeTo: .caption) private var labelIconSize = 15
    @ScaledMetric(relativeTo: .body) private var artHeight = 104
    @ScaledMetric(relativeTo: .body) private var arrowDiameter = 40

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                HStack(spacing: DSMetrics.Spacing.xxs) {
                    DSIconView(.talk, size: labelIconSize, relativeTo: .caption)
                    Text(.features("home.chat.label"))
                        .dsFont(.label)
                }
                Text(verbatim: question)
                    .dsFont(.title)
                    .lineLimit(3)
                    .padding(.trailing, artHeight * 0.6)
                Text(subtitle)
                    .dsFont(.callout)
                    .padding(.trailing, artHeight * 0.6)
                HStack {
                    if let source {
                        BadgeChip(source: source)
                    }
                    Spacer()
                    DSIconView(.arrow)
                        .frame(width: arrowDiameter, height: arrowDiameter)
                        .background(.ds(.bubblegum), in: Circle())
                        .overlay { Circle().strokeBorder(.ds(.ink), lineWidth: DSMetrics.Stroke.interactive) }
                }
            }
            .foregroundStyle(.ds(.ink))
            .multilineTextAlignment(.leading)
            .overlay(alignment: .topTrailing) {
                DSCharacterView(.hey)
                    .frame(height: artHeight)
                    .offset(y: -DSMetrics.Spacing.xl)
                    .accessibilityHidden(true)
            }
        }
        .buttonStyle(.card(fill: .sun, line: .ink))
        .padding(.top, DSMetrics.Spacing.md)
    }
}

/// The "who answered" badge on an accent fill: a white chip with an ink outline.
private struct BadgeChip: View {
    let source: AnswerSource
    @ScaledMetric(relativeTo: .caption) private var iconSize = 14

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.xxs) {
            DSIconView(source == .onDevice ? .phone : .cloud, size: iconSize, relativeTo: .caption)
            Text(source.badgeText)
                .dsFont(.caption)
        }
        .foregroundStyle(.ds(.ink))
        .padding(.horizontal, DSMetrics.Spacing.sm)
        .padding(.vertical, DSMetrics.Spacing.xxs + 2)
        .background(.ds(.bubble), in: Capsule())
        .overlay { Capsule().strokeBorder(.ds(.ink), lineWidth: DSMetrics.Stroke.interactive) }
        .accessibilityElement(children: .combine)
    }
}
