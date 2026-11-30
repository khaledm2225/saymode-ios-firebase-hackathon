import Domain
import Foundation

extension LocalizedStringResource {
    /// A text from this package's string catalog, `Resources/Localizable.xcstrings`.
    /// Every text a view shows comes from there by key, never from a literal in a view.
    static func catalog(_ key: String.LocalizationValue) -> LocalizedStringResource {
        LocalizedStringResource(key, bundle: .atURL(Bundle.module.bundleURL))
    }
}

extension Language {
    /// The language's name in the app's language, for example "Spanish".
    public var name: LocalizedStringResource {
        switch self {
        case .english: .catalog("language.english")
        case .spanish: .catalog("language.spanish")
        case .french: .catalog("language.french")
        case .german: .catalog("language.german")
        }
    }
}

extension AnswerSource {
    /// The words on the "who answered" badge.
    public var badgeText: LocalizedStringResource {
        switch self {
        case .onDevice: .catalog("badge.onDevice")
        case .cloud: .catalog("badge.cloud")
        }
    }
}
