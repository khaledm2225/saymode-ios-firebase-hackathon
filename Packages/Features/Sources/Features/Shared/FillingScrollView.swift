import DesignSystem
import SwiftUI

/// A screen that scrolls when its content is tall, and keeps its buttons at the bottom when it is short.
struct FillingScrollView<Content: View, Footer: View>: View {
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: DSMetrics.Spacing.lg) {
                    content
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Spacer(minLength: 0)
                    VStack(spacing: DSMetrics.Spacing.md) {
                        footer
                    }
                }
                .padding(DSMetrics.Spacing.lg)
                .frame(minHeight: proxy.size.height)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .dsGround()
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// A button label with the kit's arrow after the words.
struct ArrowLabel: View {
    let text: LocalizedStringResource
    @ScaledMetric(relativeTo: .headline) private var iconSize = 20

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.xs) {
            Text(text)
            DSIconView(.arrow, size: iconSize, relativeTo: .headline)
        }
    }
}
