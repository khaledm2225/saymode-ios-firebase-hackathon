import DesignSystem
import SharedUI
import SwiftUI

/// Shown for a moment at launch, while the app asks the server for the saved plan.
public struct LoadingView: View {
    @ScaledMetric(relativeTo: .body) private var artHeight = 190

    public init() {}

    public var body: some View {
        VStack(spacing: DSMetrics.Spacing.lg) {
            // A limit, not a fixed height: in a short window the art shrinks and the dots stay on screen.
            DSCharacterView(.hey)
                .frame(maxHeight: artHeight)
            TypingDots()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dsGround()
    }
}

/// Shown when the server did not answer at launch.
public struct CouldNotLoadView: View {
    private let onRetry: () -> Void
    @ScaledMetric(relativeTo: .body) private var artHeight = 190

    public init(onRetry: @escaping () -> Void) {
        self.onRetry = onRetry
    }

    public var body: some View {
        FillingScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                DSCharacterView(.oops)
                    .frame(height: artHeight)
                    .frame(maxWidth: .infinity)
                Text(.catalog("launch.error.title"))
                    .dsFont(.title)
                    .foregroundStyle(.ds(.text))
                    .accessibilityAddTraits(.isHeader)
                Text(.catalog("launch.error.body"))
                    .dsFont(.body)
                    .foregroundStyle(.ds(.muted))
            }
        } footer: {
            Button(action: onRetry) { Text(.catalog("launch.error.retry")) }
                .buttonStyle(.sticker(.primary))
        }
    }
}
