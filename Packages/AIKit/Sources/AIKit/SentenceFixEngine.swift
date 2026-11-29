import Domain
import FoundationModels

/// One model that can fix a sentence. It does not know whether it runs on the iPhone or in the cloud.
protocol SentenceFixEngine: Sendable {
    func fix(_ request: FixRequest) async throws -> FixDraft
}

/// A model's answer before the router checks it and adds its source.
/// The model fills these fields itself, so there is no text to parse.
@Generable
struct FixDraft: Equatable, Sendable {
    @Guide(description: "The whole sentence, corrected, in the language the learner is learning.")
    let correctedSentence: String

    @Guide(description: "The exact words from the learner's sentence that were wrong.")
    let mistake: String

    @Guide(description: "One short sentence, in the learner's own language, that explains the mistake.")
    let reason: String
}
