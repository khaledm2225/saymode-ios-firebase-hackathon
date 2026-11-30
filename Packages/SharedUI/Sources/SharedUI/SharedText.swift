import Foundation

/// The texts that more than one feature shows. They live in this package's string catalog,
/// and a feature reads them by name, so a key never crosses a package as a plain string.
public enum SharedText {
    /// "Fix my sentence": the title of the feature, on its screen and on its Home card.
    public static var fixSentenceTitle: LocalizedStringResource { .catalog("fix.title") }

    /// "Explain a word": the title of the feature, on its screen and on its Home card.
    public static var explainWordTitle: LocalizedStringResource { .catalog("word.title") }

    /// "JODY FIXED IT": the label on top of a fix card.
    public static var fixCardLabel: LocalizedStringResource { .catalog("fix.card.label") }

    /// "You wrote": the words before the struck through mistake on a fix card.
    public static var fixCardYouWrote: LocalizedStringResource { .catalog("fix.card.youWrote") }
}
