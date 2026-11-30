import DesignSystem
import SwiftUI

/// Asks once before any text goes to the cloud model (Apple guideline 5.1.2(i)).
public struct CloudPermissionSheet: View {
    private let onAllow: () -> Void
    private let onDecline: () -> Void
    @ScaledMetric(relativeTo: .body) private var artHeight = 140

    public init(onAllow: @escaping () -> Void, onDecline: @escaping () -> Void) {
        self.onAllow = onAllow
        self.onDecline = onDecline
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                DSCharacterView(.thinking)
                    .frame(height: artHeight)
                    .frame(maxWidth: .infinity)
                Text(.catalog("cloud.title"))
                    .dsFont(.title)
                    .foregroundStyle(.ds(.text))
                    .accessibilityAddTraits(.isHeader)
                Text(.catalog("cloud.body"))
                    .dsFont(.body)
                    .foregroundStyle(.ds(.muted))
                Text(.catalog("cloud.privacy"))
                    .dsFont(.callout)
                    .foregroundStyle(.ds(.muted))
                Button(action: onAllow) { Text(.catalog("cloud.allow")) }
                    .buttonStyle(.sticker(.primary))
                    .padding(.top, DSMetrics.Spacing.xs)
                Button(action: onDecline) { Text(.catalog("cloud.decline")) }
                    .buttonStyle(.sticker(.secondary))
            }
            .padding(DSMetrics.Spacing.lg)
            .dsReadableWidth()
        }
        .dsGround()
        .presentationDetents([.large])
    }
}
