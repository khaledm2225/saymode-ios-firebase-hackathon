import DesignSystem
import SwiftUI

/// One line that says what went wrong.
public struct FailureLine: View {
    private let text: LocalizedStringResource

    public init(text: LocalizedStringResource) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .dsFont(.bodyStrong)
            .foregroundStyle(.ds(.bubblegum))
    }
}
