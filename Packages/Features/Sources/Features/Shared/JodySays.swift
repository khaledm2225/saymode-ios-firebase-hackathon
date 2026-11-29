import DesignSystem
import SwiftUI

/// Jody's face with one line in a speech tag next to it.
struct JodySays: View {
    let line: LocalizedStringResource
    @ScaledMetric(relativeTo: .body) private var faceSize = 48

    var body: some View {
        HStack(spacing: DSMetrics.Spacing.sm) {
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
