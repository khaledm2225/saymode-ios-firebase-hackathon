import SwiftUI

/// The round back button with a small hard shadow. Never smaller than Apple's 44 point hit target.
public struct DSBackButton: View {
    private let action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            DSIconView(.back)
        }
        .buttonStyle(RoundStickerButtonStyle())
        .accessibilityLabel(Text("Back", bundle: .module, comment: "VoiceOver label for the back button."))
    }
}

/// A round button with one kit icon: the chat's Close, Send and speaker buttons.
/// A prominent one is filled with bubblegum, like a main action.
public struct DSRoundIconButton: View {
    private let icon: DSIcon
    private let label: Text
    private let isProminent: Bool
    private let iconRotation: Angle
    private let action: () -> Void

    /// - Parameter iconRotation: Turns the icon only, for example the kit's arrow turned up for Send.
    public init(_ icon: DSIcon, label: Text, isProminent: Bool = false, iconRotation: Angle = .zero,
                action: @escaping () -> Void) {
        self.icon = icon
        self.label = label
        self.isProminent = isProminent
        self.iconRotation = iconRotation
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            DSIconView(icon)
                .rotationEffect(iconRotation)
        }
        .buttonStyle(RoundStickerButtonStyle(isProminent: isProminent))
        .accessibilityLabel(label)
    }
}

/// The colors and shadow a round sticker button uses. Disabled: no shadow, so it does not look tappable.
struct RoundStickerAppearance: Equatable {
    let fill: DSColor
    let line: DSColor
    let label: DSColor
    let castsShadow: Bool

    init(isEnabled: Bool, isProminent: Bool = false) {
        let isFilled = isEnabled && isProminent
        fill = isFilled ? .bubblegum : .raised
        line = isFilled ? .ink : isEnabled ? .line : .edge
        label = isFilled ? .ink : isEnabled ? .text : .muted
        castsShadow = isEnabled
    }

    func pressOffset(isPressed: Bool) -> CGFloat {
        castsShadow && isPressed ? DSMetrics.Shadow.small : 0
    }
}

/// A circle with a raised fill, the cream line and a small shadow that the button presses into.
struct RoundStickerButtonStyle: ButtonStyle {
    var isProminent = false

    /// The circle grows with Dynamic Type but never drops below Apple's minimum hit target.
    nonisolated static func hitDiameter(scaled: CGFloat) -> CGFloat {
        max(scaled, DSMetrics.Size.minTouchTarget)
    }

    func makeBody(configuration: Configuration) -> some View {
        RoundStickerButtonBody(configuration: configuration, isProminent: isProminent)
    }
}

private struct RoundStickerButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let isProminent: Bool
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .body) private var scaledDiameter = DSMetrics.Size.minTouchTarget

    var body: some View {
        let look = RoundStickerAppearance(isEnabled: isEnabled, isProminent: isProminent)
        let diameter = RoundStickerButtonStyle.hitDiameter(scaled: scaledDiameter)
        configuration.label
            .foregroundStyle(.ds(look.label))
            .frame(width: diameter, height: diameter)
            .contentShape(Circle())
            .modifier(StickerSurface(shape: Circle(), fill: look.fill, line: look.line, castsShadow: look.castsShadow,
                                     shadowOffset: DSMetrics.Shadow.small,
                                     pressOffset: look.pressOffset(isPressed: configuration.isPressed)))
            .animation(.snappy(duration: 0.08), value: configuration.isPressed)
            .sensoryFeedback(.impact(weight: .light), trigger: configuration.isPressed) { _, isPressed in
                isPressed && look.castsShadow
            }
    }
}
