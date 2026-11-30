/// One piece of text to read aloud, with the language whose voice reads it.
public struct SpokenPassage: Equatable, Sendable {
    public let text: String
    public let language: Language

    public init(text: String, language: Language) {
        self.text = text
        self.language = language
    }
}

/// Reads text aloud. The screen drives it, so it lives on the main actor and a stop takes effect at once.
@MainActor
public protocol MessageSpeaking: Sendable {
    /// False when there is no voice for the language.
    func canSpeak(_ language: Language) -> Bool
    /// Reads the passages in order, each with a voice of its own language.
    /// Returns when the last one was read or the reading was stopped.
    func speak(_ passages: [SpokenPassage]) async
    func stop()
}

extension ChatMessage {
    /// What is read aloud for one of Jody's messages, in the order the bubble shows it.
    /// A beginner gets Jody's message in their own language, everyone else in the language being learned.
    /// - Parameter phraseLabel: The line the bubble shows above the phrase to try.
    ///   It is a text of the screen, so the caller brings it and Domain holds no interface text.
    public func spokenPassages(for plan: LearnerPlan, phraseLabel: SpokenPassage) -> [SpokenPassage] {
        let messageLanguage = plan.level == .beginner ? plan.ownLanguage : plan.learningLanguage
        var passages = [SpokenPassage(text: text, language: messageLanguage)]
        if let phraseToTry {
            passages += [phraseLabel, SpokenPassage(text: phraseToTry, language: plan.learningLanguage)]
        }
        if let translation {
            passages.append(SpokenPassage(text: translation, language: plan.ownLanguage))
        }
        return passages
    }
}
