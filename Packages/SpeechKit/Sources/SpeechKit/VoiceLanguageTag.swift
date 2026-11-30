import Domain

extension Language {
    /// The BCP 47 tag of the voice that reads this language. One region for each, so a language always sounds the same.
    var voiceLanguageTag: String {
        switch self {
        case .english: "en-US"
        case .spanish: "es-ES"
        case .french: "fr-FR"
        case .german: "de-DE"
        }
    }
}
