import DesignSystem
import Domain
import SwiftUI

/// The "who answered" badge: On device or Cloud. A label, so it has no shadow.
struct SourceBadge: View {
    let source: AnswerSource
    @ScaledMetric(relativeTo: .caption) private var iconSize = 14

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.xxs) {
            DSIconView(source == .onDevice ? .phone : .cloud, size: iconSize, relativeTo: .caption)
            Text(source.badgeText)
        }
        .dsFont(.caption)
        .foregroundStyle(.ds(.muted))
        .accessibilityElement(children: .combine)
    }
}
