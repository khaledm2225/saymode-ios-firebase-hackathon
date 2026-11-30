import DesignSystem
import Domain
import SharedUI
import SwiftUI

/// Home's sun card: Jody's latest question, and a tap opens the chat.
struct ChatCard: View {
    /// How many lines of Jody's latest message the card previews. The whole message is one tap away.
    static let replyPreviewLines = 3

    let question: String
    /// Nil shows the whole question.
    let questionLineLimit: Int?
    let subtitle: LocalizedStringResource
    /// The model that wrote the question. Nil before the chat starts, when no model wrote it.
    let source: AnswerSource?
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var artHeight = 104

    /// The art is decoration. At accessibility sizes the text needs the whole card, so the art steps aside.
    private var showsArt: Bool {
        !dynamicTypeSize.isAccessibilitySize
    }

    /// The room the text leaves on the trailing side so it does not run under the art.
    private var artInset: CGFloat {
        showsArt ? artHeight * DSMetrics.Layout.chatArtInsetShare : 0
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                HStack(spacing: DSMetrics.Spacing.xxs) {
                    DSIconView(.talk, size: DSMetrics.Size.labelIcon, relativeTo: .caption)
                    Text(.catalog("home.chat.label"))
                        .dsFont(.label)
                }
                Text(verbatim: question)
                    .dsFont(.title)
                    .lineLimit(questionLineLimit)
                    .padding(.trailing, artInset)
                Text(subtitle)
                    .dsFont(.callout)
                    .padding(.trailing, artInset)
                ChatCardFooter(source: source)
            }
            .foregroundStyle(.ds(.ink))
            .multilineTextAlignment(.leading)
            .overlay(alignment: .topTrailing) {
                if showsArt {
                    DSCharacterView(.hey)
                        .frame(height: artHeight)
                        .offset(y: -DSMetrics.Spacing.xl)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.card(fill: .sun, line: .ink))
        .padding(.top, DSMetrics.Spacing.md)
    }
}

/// The card's last row: the "who answered" badge and the arrow. They stack when one row is too narrow for both.
private struct ChatCardFooter: View {
    let source: AnswerSource?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                if let source {
                    BadgeChip(source: source)
                }
                Spacer()
                ArrowCircle()
            }
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.xs) {
                if let source {
                    BadgeChip(source: source)
                }
                ArrowCircle()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}

/// The bubblegum circle with an arrow that says the card opens something.
private struct ArrowCircle: View {
    @ScaledMetric(relativeTo: .body) private var diameter = 40

    var body: some View {
        DSIconView(.arrow)
            .frame(width: diameter, height: diameter)
            .background(.ds(.bubblegum), in: Circle())
            .overlay { Circle().strokeBorder(.ds(.ink), lineWidth: DSMetrics.Stroke.interactive) }
    }
}

/// The "who answered" badge on an accent fill: a white chip with an ink outline.
private struct BadgeChip: View {
    let source: AnswerSource
    /// A pill while the text is on one line. When large text wraps, the corners stop at the input radius,
    /// so the second line stays inside the outline.
    private var outline: RoundedRectangle {
        RoundedRectangle(cornerRadius: DSMetrics.Radius.input)
    }

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.xxs) {
            DSIconView(source == .onDevice ? .phone : .cloud, size: DSMetrics.Size.badgeIcon, relativeTo: .caption)
            Text(source.badgeText)
                .dsFont(.caption)
        }
        .foregroundStyle(.ds(.ink))
        .padding(.horizontal, DSMetrics.Spacing.sm)
        .padding(.vertical, DSMetrics.Spacing.xxs + 2)
        .background(.ds(.bubble), in: outline)
        .overlay { outline.strokeBorder(.ds(.ink), lineWidth: DSMetrics.Stroke.interactive) }
        .accessibilityElement(children: .combine)
    }
}
