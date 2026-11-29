import SwiftUI

public extension View {
    /// Caps a screen's content column at the readable width and centers it.
    /// A phone is narrower than the cap, so nothing changes there.
    func dsReadableWidth() -> some View {
        frame(maxWidth: DSMetrics.Layout.readableWidth)
            .frame(maxWidth: .infinity)
    }
}
