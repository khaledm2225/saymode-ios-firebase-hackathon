import Foundation

extension LocalizedStringResource {
    /// A text from this package's string catalog, `Resources/Localizable.xcstrings`.
    /// Every text a screen shows comes from there by key, never from a literal in a view.
    static func catalog(_ key: String.LocalizationValue) -> LocalizedStringResource {
        LocalizedStringResource(key, bundle: .atURL(Bundle.module.bundleURL))
    }
}
