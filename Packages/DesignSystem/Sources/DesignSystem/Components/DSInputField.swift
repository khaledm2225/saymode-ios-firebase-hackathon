import SwiftUI

public extension View {
    /// The look of a text input: raised fill, field outline, input radius. Put it on a `TextField`.
    func dsInputField() -> some View {
        modifier(DSInputFieldModifier())
    }
}

private struct DSInputFieldModifier: ViewModifier {
    @ScaledMetric(relativeTo: .body) private var horizontalPadding = DSMetrics.Spacing.md
    @ScaledMetric(relativeTo: .body) private var verticalPadding = DSMetrics.Spacing.md
    @ScaledMetric(relativeTo: .body) private var minHeight = DSMetrics.Size.primaryButtonHeight

    func body(content: Content) -> some View {
        content
            .dsFont(.bodyStrong)
            .foregroundStyle(.ds(.text))
            .tint(.ds(.sun))
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: DSMetrics.Radius.input).fill(.ds(.raised))
            }
            .overlay {
                RoundedRectangle(cornerRadius: DSMetrics.Radius.input)
                    .strokeBorder(.ds(.field), lineWidth: DSMetrics.Stroke.interactive)
            }
    }
}
