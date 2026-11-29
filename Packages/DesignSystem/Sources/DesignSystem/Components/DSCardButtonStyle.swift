import SwiftUI

/// A whole card that is one button: an outline and a hard shadow it presses into.
/// Home's feature cards and the Settings rows use it. With no shadow it does not look tappable.
public struct DSCardButtonStyle: ButtonStyle {
    private let fill: DSColor
    private let line: DSColor

    /// - Parameters:
    ///   - fill: The card's fill. Raised by default, sun for the chat card.
    ///   - line: The outline. It must contrast with the fill: the theme's line on raised, ink on sun.
    public init(fill: DSColor = .raised, line: DSColor = .line) {
        self.fill = fill
        self.line = line
    }

    public func makeBody(configuration: Configuration) -> some View {
        DSCardButtonBody(configuration: configuration, fill: fill, line: line)
    }
}

public extension ButtonStyle where Self == DSCardButtonStyle {
    /// A card that is one button, for example `.buttonStyle(.card())`.
    static func card(fill: DSColor = .raised, line: DSColor = .line) -> DSCardButtonStyle {
        DSCardButtonStyle(fill: fill, line: line)
    }
}

private struct DSCardButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let fill: DSColor
    let line: DSColor
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            // The padding does not grow with the text, so large text keeps the card's width.
            .padding(DSMetrics.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: DSMetrics.Radius.card))
            .modifier(StickerSurface(
                shape: RoundedRectangle(cornerRadius: DSMetrics.Radius.card),
                fill: isEnabled ? fill : .surface,
                line: isEnabled ? line : .edge,
                castsShadow: isEnabled,
                shadowOffset: DSMetrics.Shadow.interactive,
                pressOffset: isEnabled && configuration.isPressed ? DSMetrics.Shadow.interactive : 0
            ))
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed) { _, isPressed in isPressed }
    }
}
