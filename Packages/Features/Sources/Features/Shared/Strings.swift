import Domain
import Foundation

extension LocalizedStringResource {
    /// A text from the Features string catalog, `Resources/Localizable.xcstrings`.
    /// Every text a screen shows comes from there by key, never from a literal in a view.
    static func features(_ key: String.LocalizationValue) -> LocalizedStringResource {
        LocalizedStringResource(key, bundle: .atURL(Bundle.module.bundleURL))
    }
}

extension Language {
    /// The language's name in the app's language, for example "Spanish".
    var name: LocalizedStringResource {
        switch self {
        case .english: .features("language.english")
        case .spanish: .features("language.spanish")
        case .french: .features("language.french")
        case .german: .features("language.german")
        }
    }
}

extension AnswerSource {
    /// The words on the "who answered" badge.
    var badgeText: LocalizedStringResource {
        switch self {
        case .onDevice: .features("badge.onDevice")
        case .cloud: .features("badge.cloud")
        }
    }
}
