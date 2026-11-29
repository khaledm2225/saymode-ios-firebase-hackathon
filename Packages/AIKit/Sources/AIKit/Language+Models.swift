import Foundation
import Domain

extension Language {
    /// The name a model reads in a prompt.
    var englishName: String {
        rawValue.capitalized
    }

    /// The locale Apple's model is asked about.
    var locale: Locale {
        switch self {
        case .english: Locale(identifier: "en")
        case .spanish: Locale(identifier: "es")
        case .french: Locale(identifier: "fr")
        case .german: Locale(identifier: "de")
        }
    }
}
