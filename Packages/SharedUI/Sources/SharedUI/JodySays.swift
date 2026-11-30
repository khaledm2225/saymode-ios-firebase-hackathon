import DesignSystem
import SwiftUI

/// Jody's face with one line in a speech tag next to it.
/// At accessibility text sizes the tag moves under the face, so the line gets the full width.
public struct JodySays: View {
    private let line: LocalizedStringResource
    @ScaledMetric(relativeTo: .body) private var faceSize = 48
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(line: LocalizedStringResource) {
        self.line = line
    }

    public var body: some View {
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
public struct JodyFace: View {
    private let size: CGFloat

    public init(size: CGFloat) {
        self.size = size
    }

    public var body: some View {
        DSCharacterView(.jodyFace)
            .frame(width: size, height: size)
            .background(.ds(.sun), in: Circle())
            .clipShape(Circle())
            .overlay { Circle().strokeBorder(.ds(.line), lineWidth: DSMetrics.Stroke.interactive) }
    }
}
