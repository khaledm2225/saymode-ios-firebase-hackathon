import Foundation

extension String {
    /// True when the text has nothing but spaces and new lines.
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Nil when the text is blank, so an optional field a model left empty is never shown.
    var nilIfBlank: String? {
        isBlank ? nil : self
    }
}
