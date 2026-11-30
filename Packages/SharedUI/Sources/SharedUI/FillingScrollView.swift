import DesignSystem
import SwiftUI

/// A screen that scrolls when its content is tall, and keeps its buttons at the bottom when it is short.
public struct FillingScrollView<Content: View, Footer: View>: View {
    private let content: Content
    private let footer: Footer

    public init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer) {
        self.content = content()
        self.footer = footer()
    }

    public var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: DSMetrics.Spacing.lg) {
                    content
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .environment(\.visibleScrollHeight, proxy.size.height)
                    Spacer(minLength: 0)
                    VStack(spacing: DSMetrics.Spacing.md) {
                        footer
                    }
                }
                .padding(DSMetrics.Spacing.lg)
                .dsReadableWidth()
                .frame(minHeight: proxy.size.height)
            }
            // A screen that fits does not move under the finger. It scrolls only when its content is taller.
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        .dsGround()
        .toolbar(.hidden, for: .navigationBar)
    }
}

extension EnvironmentValues {
    /// The height of the scroll view a screen sits in. A scroll view offers its content no height,
    /// so art that must stay inside one screen reads it from here.
    @Entry public var visibleScrollHeight: CGFloat = .infinity
}

/// A button label with the kit's arrow after the words.
/// When the words and the arrow do not fit on one line, the arrow goes and the words keep the room.
public struct ArrowLabel: View {
    private let text: LocalizedStringResource

    public init(text: LocalizedStringResource) {
        self.text = text
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: DSMetrics.Spacing.xs) {
                Text(text)
                DSIconView(.arrow, size: DSMetrics.Size.arrowIcon, relativeTo: .headline)
            }
            Text(text)
        }
    }
}
