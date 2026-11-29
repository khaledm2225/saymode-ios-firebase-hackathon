import DesignSystem
import SwiftUI

/// The top of a pushed screen: the round back button and the screen's title.
struct ScreenHeader: View {
    let title: LocalizedStringResource
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.md) {
            DSBackButton(action: onBack)
            Text(title)
                .dsFont(.title)
                .foregroundStyle(.ds(.text))
                .accessibilityAddTraits(.isHeader)
        }
    }
}
