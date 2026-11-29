extension String {
    /// True when a model did not stop writing: the text is far too long, or it says one sentence again and again.
    /// A small on-device model does this now and then, and such an answer must never reach the screen.
    func isRunaway(maxLength: Int) -> Bool {
        guard count <= maxLength else { return true }
        let sentences = split(whereSeparator: { ".?!".contains($0) })
            .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
            .filter { !$0.isEmpty }
        return Dictionary(grouping: sentences, by: { $0 }).values.contains { $0.count >= 3 }
    }
}
