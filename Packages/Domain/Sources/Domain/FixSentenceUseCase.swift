import Foundation

public enum FixSentenceError: Error, Equatable {
    case emptySentence
    case sentenceTooLong
}

public struct FixSentenceUseCase: Sendable {
    /// What the user types is untrusted input, so it is capped before it reaches a model.
    public static let maxSentenceLength = 500

    private let fixer: any SentenceFixing

    public init(fixer: any SentenceFixing) {
        self.fixer = fixer
    }

    public func fix(_ sentence: String, learningLanguage: Language, ownLanguage: Language) async throws -> SentenceFix {
        let sentence = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !sentence.isEmpty else { throw FixSentenceError.emptySentence }
        guard sentence.count <= Self.maxSentenceLength else { throw FixSentenceError.sentenceTooLong }

        let request = FixRequest(sentence: sentence, learningLanguage: learningLanguage, ownLanguage: ownLanguage)
        return try await fixer.fix(request)
    }
}
