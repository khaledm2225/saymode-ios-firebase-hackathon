import Foundation

public struct FixRequest: Equatable, Sendable {
    public let sentence: String
    public let learningLanguage: Language
    public let ownLanguage: Language

    public init(sentence: String, learningLanguage: Language, ownLanguage: Language) {
        self.sentence = sentence
        self.learningLanguage = learningLanguage
        self.ownLanguage = ownLanguage
    }
}

public struct SentenceFix: Equatable, Sendable {
    public let correctedSentence: String
    public let mistake: String
    /// Written in the user's own language.
    public let reason: String
    public let source: AnswerSource

    public init(correctedSentence: String, mistake: String, reason: String, source: AnswerSource) {
        self.correctedSentence = correctedSentence
        self.mistake = mistake
        self.reason = reason
        self.source = source
    }

    /// False when the model found nothing to fix, so the sentence was already right.
    public var foundMistake: Bool {
        !mistake.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
