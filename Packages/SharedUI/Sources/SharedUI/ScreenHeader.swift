import DesignSystem
import SwiftUI

/// The top of a pushed screen: the round back button and the screen's title.
/// At accessibility text sizes the title moves under the button, so its words stay whole.
public struct ScreenHeader: View {
    private let title: LocalizedStringResource
    private let onBack: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(title: LocalizedStringResource, onBack: @escaping () -> Void) {
        self.title = title
        self.onBack = onBack
    }

    public var body: some View {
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
