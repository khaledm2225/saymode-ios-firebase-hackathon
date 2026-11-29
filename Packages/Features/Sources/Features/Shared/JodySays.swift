import DesignSystem
import SwiftUI

/// Jody's face with one line in a speech tag next to it.
/// At accessibility text sizes the tag moves under the face, so the line gets the full width.
struct JodySays: View {
    let line: LocalizedStringResource
    @ScaledMetric(relativeTo: .body) private var faceSize = 48
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: DSMetrics.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: DSMetrics.Spacing.sm))
        layout {
            JodyFace(size: faceSize)
            DSSpeechTag(Text(line))
        }
    }
}

/// Jody's face in a sun circle.
struct JodyFace: View {
    let size: CGFloat

    var body: some View {
        DSCharacterView(.jodyFace)
            .frame(width: size, height: size)
            .background(.ds(.sun), in: Circle())
            .clipShape(Circle())
            .overlay { Circle().strokeBorder(.ds(.line), lineWidth: DSMetrics.Stroke.interactive) }
    }
}
