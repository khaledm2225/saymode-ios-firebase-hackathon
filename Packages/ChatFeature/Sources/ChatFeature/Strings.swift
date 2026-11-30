import Domain
import Foundation

extension LocalizedStringResource {
    /// A text from this package's string catalog, `Resources/Localizable.xcstrings`.
    /// Every text a screen shows comes from there by key, never from a literal in a view.
    static func catalog(_ key: String.LocalizationValue) -> LocalizedStringResource {
        LocalizedStringResource(key, bundle: .atURL(Bundle.module.bundleURL))
    }
}

extension LocalizedStringResource {
    /// The line above a beginner's phrase to try, for example "Say it in Spanish".
    /// The bubble shows it and Jody's voice reads it, so both take it from here.
    static func phraseLabel(languageName: String) -> LocalizedStringResource {
        .catalog("chat.phrase.label \(languageName)")
    }
}

extension Language {
    /// The language the app's own texts are written in, so their voice is the right one. The app is in English only for now.
    static let ofAppTexts = Language.english
}
