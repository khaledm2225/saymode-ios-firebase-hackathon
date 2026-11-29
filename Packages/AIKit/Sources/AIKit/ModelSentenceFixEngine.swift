import Domain
import FoundationModels

/// Fixes a sentence with one language model.
/// Apple's on-device model and Gemini both fit, because both run through `LanguageModelSession`.
struct ModelSentenceFixEngine<Model: LanguageModel>: SentenceFixEngine {
    /// Asked on every request, so a cloud model renamed in Remote Config is picked up without a restart.
    let model: @Sendable () async throws -> Model

    func fix(_ request: FixRequest) async throws -> FixDraft {
        // A new session for every request, so one sentence never leaks into the next.
        let session = LanguageModelSession(model: try await model(), instructions: FixPrompt.instructions(for: request))
        let response = try await session.respond(to: FixPrompt.prompt(for: request), generating: FixDraft.self)
        return response.content
    }
}
