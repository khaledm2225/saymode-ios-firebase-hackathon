import Foundation

extension String {
    /// True when the text has nothing but spaces and new lines.
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
