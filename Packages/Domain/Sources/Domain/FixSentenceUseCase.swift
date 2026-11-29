import Foundation

public enum FixSentenceError: Error, Equatable {
    case emptySentence
    case sentenceTooLong
}

public struct FixSentenceUseCase: Sendable {
    /// What the user types is untrusted input, so it is capped before it reaches a model.
    public static let maxLength = 500

    private let fixer: any SentenceFixing

    public init(fixer: any SentenceFixing) {
        self.fixer = fixer
    }

    public func fix(_ sentence: String, learning: Language, explainingIn: Language) async throws -> SentenceFix {
        let sentence = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !sentence.isEmpty else { throw FixSentenceError.emptySentence }
        guard sentence.count <= Self.maxLength else { throw FixSentenceError.sentenceTooLong }

        return try await fixer.fix(FixRequest(sentence: sentence, learning: learning, explainingIn: explainingIn))
    }
}
