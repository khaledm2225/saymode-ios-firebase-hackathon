import Foundation

public struct WordRequest: Equatable, Sendable {
    public let word: String
    public let learningLanguage: Language
    public let ownLanguage: Language

    public init(word: String, learningLanguage: Language, ownLanguage: Language) {
        self.word = word
        self.learningLanguage = learningLanguage
        self.ownLanguage = ownLanguage
    }
}

public struct WordExplanation: Equatable, Sendable {
    public let word: String
    /// How to say the word, written with plain letters.
    public let pronunciation: String
    /// Written in the user's own language.
    public let meaning: String
    /// A sentence in the language being learned that uses the word.
    public let example: String
    public let source: AnswerSource

    public init(word: String, pronunciation: String, meaning: String, example: String, source: AnswerSource) {
        self.word = word
        self.pronunciation = pronunciation
        self.meaning = meaning
        self.example = example
        self.source = source
    }
}

public protocol WordExplaining: Sendable {
    func explain(_ request: WordRequest) async throws -> WordExplanation
}

public enum ExplainWordError: Error, Equatable {
    case emptyWord
    case wordTooLong
}

public struct ExplainWordUseCase: Sendable {
    /// What the user types is untrusted input, so it is capped before it reaches a model.
    public static let maxWordLength = 40

    private let explainer: any WordExplaining

    public init(explainer: any WordExplaining) {
        self.explainer = explainer
    }

    public func explain(_ word: String, learningLanguage: Language, ownLanguage: Language) async throws -> WordExplanation {
        let word = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !word.isEmpty else { throw ExplainWordError.emptyWord }
        guard word.count <= Self.maxWordLength else { throw ExplainWordError.wordTooLong }

        return try await explainer.explain(
            WordRequest(word: word, learningLanguage: learningLanguage, ownLanguage: ownLanguage)
        )
    }
}
