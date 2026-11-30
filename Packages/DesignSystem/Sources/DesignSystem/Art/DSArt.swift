import SwiftUI

/// Jody and Pip art from the kit. Every image has a white sticker border, so it reads clearly on the dark ground.
public enum DSCharacterPose: String, CaseIterable, Sendable {
    case hey
    case nailedIt
    case oops
    case thinking
    case welcomeHero
    case jodyFace

    var assetName: String {
        switch self {
        case .hey: "character-hey"
        case .nailedIt: "character-nailed-it"
        case .oops: "character-oops"
        case .thinking: "character-thinking"
        case .welcomeHero: "character-welcome-hero"
        case .jodyFace: "character-jody-face"
        }
    }

    /// What VoiceOver reads for the art.
    public var accessibilityLabel: LocalizedStringResource {
        switch self {
        case .hey: LocalizedStringResource("Jody and Pip waving", bundle: .atURL(Bundle.module.bundleURL))
        case .nailedIt: LocalizedStringResource("Jody cheering and Pip jumping", bundle: .atURL(Bundle.module.bundleURL))
        case .oops: LocalizedStringResource("Jody laughing and Pip covering its mouth", bundle: .atURL(Bundle.module.bundleURL))
        case .thinking: LocalizedStringResource("Jody thinking and Pip with a question mark", bundle: .atURL(Bundle.module.bundleURL))
        case .welcomeHero: LocalizedStringResource("Jody waving and Pip jumping, with greetings in four languages", bundle: .atURL(Bundle.module.bundleURL))
        case .jodyFace: LocalizedStringResource("Jody", bundle: .atURL(Bundle.module.bundleURL))
        }
    }
}

/// Textures for the ground.
public enum DSTexture: String, CaseIterable, Sendable {
    /// Seamless cream grain, tiled on the dark ground.
    case grain

    var assetName: String { "texture-grain" }

    var image: Image {
        Image(decorative: assetName, bundle: .module)
    }
}

/// Shows a character pose at a size set by its container. The art keeps its aspect ratio and never stretches.
public struct DSCharacterView: View {
    private let pose: DSCharacterPose

    public init(_ pose: DSCharacterPose) {
        self.pose = pose
    }

    public var body: some View {
        Image(pose.assetName, bundle: .module, label: Text(pose.accessibilityLabel))
            .resizable()
            .scaledToFit()
    }
}

/// The solid icons of the tab bar, made for saymode. They are templates, so the tab bar tints them.
public enum DSTabIcon: String, CaseIterable, Sendable {
    case home = "tab-home"
    case settings = "tab-settings"

    public var image: Image {
        Image(rawValue, bundle: .module)
    }
}
