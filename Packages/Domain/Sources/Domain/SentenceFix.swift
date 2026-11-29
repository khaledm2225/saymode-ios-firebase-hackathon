public struct FixRequest: Equatable, Sendable {
    public let sentence: String
    public let learning: Language
    public let explainingIn: Language

    public init(sentence: String, learning: Language, explainingIn: Language) {
        self.sentence = sentence
        self.learning = learning
        self.explainingIn = explainingIn
    }
}

public struct SentenceFix: Equatable, Sendable {
    public let corrected: String
    public let mistake: String
    /// Written in the language the user asked to have things explained in.
    public let reason: String
    public let source: AnswerSource

    public init(corrected: String, mistake: String, reason: String, source: AnswerSource) {
        self.corrected = corrected
        self.mistake = mistake
        self.reason = reason
        self.source = source
    }
}
