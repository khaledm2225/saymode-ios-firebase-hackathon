import Domain
import FoundationModels

/// Fixes a sentence with whichever model the hybrid generator picks.
struct HybridSentenceFixer: SentenceFixing {
    let generator: HybridGenerator

    func fix(_ request: FixRequest) async throws -> SentenceFix {
        let answer = try await generator.generate(
            FixDraft.self,
            instructions: FixPrompt.instructions(for: request),
            prompt: FixPrompt.prompt(for: request),
            languages: [request.learningLanguage, request.ownLanguage],
            isUsable: { !$0.correctedSentence.isBlank && !$0.isRunaway }
        )
        return SentenceFix(
            correctedSentence: answer.content.correctedSentence,
            mistake: answer.content.mistake,
            reason: answer.content.reason,
            source: answer.source
        )
    }
}

/// A model's fix before the generator adds its source.
/// The model fills these fields itself, so there is no text to parse.
@Generable
struct FixDraft: Equatable, Sendable {
    @Guide(description: "The whole sentence, corrected, in the language the learner is learning. The same sentence when it had no mistake.")
    let correctedSentence: String

    @Guide(description: "The exact words from the learner's sentence that were wrong. Empty when the sentence had no mistake.")
    let mistake: String

    @Guide(description: "One short sentence, in the learner's own language, that explains the mistake. Empty when there was none.")
    let reason: String
}

extension FixDraft {
    /// The corrected sentence can be as long as what the user wrote, so it gets the same cap as their text.
    var isRunaway: Bool {
        correctedSentence.isRunaway(maxLength: FixSentenceUseCase.maxSentenceLength + 100)
            || reason.isRunaway(maxLength: 300)
    }
}
