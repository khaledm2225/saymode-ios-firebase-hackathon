import DesignSystem
import SwiftUI

/// The top of a pushed screen: the round back button and the screen's title.
/// At accessibility text sizes the title moves under the button, so its words stay whole.
struct ScreenHeader: View {
    let title: LocalizedStringResource
    let onBack: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DSMetrics.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: DSMetrics.Spacing.md))
        layout {
            DSBackButton(action: onBack)
            Text(title)
                .dsFont(.title)
                .foregroundStyle(.ds(.text))
                .accessibilityAddTraits(.isHeader)
        }
    }
}
