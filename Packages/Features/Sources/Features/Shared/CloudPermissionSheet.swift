import DesignSystem
import SwiftUI

/// Asks once before any text goes to the cloud model (Apple guideline 5.1.2(i)).
struct CloudPermissionSheet: View {
    let onAllow: () -> Void
    let onDecline: () -> Void
    @ScaledMetric(relativeTo: .body) private var artHeight = 140

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSMetrics.Spacing.md) {
                DSCharacterView(.thinking)
                    .frame(height: artHeight)
                    .frame(maxWidth: .infinity)
                Text(.features("cloud.title"))
                    .dsFont(.title)
                    .foregroundStyle(.ds(.text))
                    .accessibilityAddTraits(.isHeader)
                Text(.features("cloud.body"))
                    .dsFont(.body)
                    .foregroundStyle(.ds(.muted))
                Text(.features("cloud.privacy"))
                    .dsFont(.callout)
                    .foregroundStyle(.ds(.muted))
                Button(action: onAllow) { Text(.features("cloud.allow")) }
                    .buttonStyle(.sticker(.primary))
                    .padding(.top, DSMetrics.Spacing.xs)
                Button(action: onDecline) { Text(.features("cloud.decline")) }
                    .buttonStyle(.sticker(.secondary))
            }
            .padding(DSMetrics.Spacing.lg)
            .dsReadableWidth()
        }
        .dsGround()
        .presentationDetents([.large])
    }
}
