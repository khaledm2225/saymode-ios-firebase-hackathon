import DesignSystem
import SwiftUI

/// Jody is writing: a white bubble with 3 dots. The dots stay still when Reduce Motion is on.
public struct TypingDots: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var dotSize = 8
    @State private var isLifted = false

    public init() {}

    public var body: some View {
        HStack(spacing: DSMetrics.Spacing.xxs + 2) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(.ds(.ink))
                    .frame(width: dotSize, height: dotSize)
                    .offset(y: isLifted ? -dotSize / 2 : 0)
                    .animation(
                        reduceMotion ? nil : .easeInOut(duration: 0.45).repeatForever().delay(Double(index) * 0.15),
                        value: isLifted
                    )
            }
        }
        .padding(.horizontal, DSMetrics.Spacing.md)
        .padding(.vertical, DSMetrics.Spacing.sm + 2)
        .background(.ds(.bubble), in: Capsule())
        .overlay { Capsule().strokeBorder(.ds(.ink), lineWidth: DSMetrics.Stroke.interactive) }
        .onAppear { isLifted = true }
        .accessibilityElement()
        .accessibilityLabel(Text(.catalog("typing.accessibility")))
    }
}
