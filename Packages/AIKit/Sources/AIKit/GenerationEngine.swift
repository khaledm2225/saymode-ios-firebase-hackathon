import FoundationModels

/// One model that can write a typed answer. It does not know whether it runs on the iPhone or in the cloud.
protocol GenerationEngine: Sendable {
    func generate<Content: Generable & Sendable>(
        _ type: Content.Type,
        instructions: String,
        prompt: String
    ) async throws -> Content
}

/// Writes an answer with one language model.
/// Apple's on-device model and Gemini both fit, because both run through `LanguageModelSession`.
struct ModelGenerationEngine<Model: LanguageModel>: GenerationEngine {
    /// Asked on every request, so a cloud model renamed in Remote Config is picked up without a restart.
    let model: @Sendable () async throws -> Model
    /// A cap on the answer's length, for a model that sometimes does not stop writing. Nil means no cap.
    var maxAnswerTokens: Int?

    func generate<Content: Generable & Sendable>(
        _ type: Content.Type,
        instructions: String,
        prompt: String
    ) async throws -> Content {
        // A new session for every request, so one answer never leaks into the next.
        let session = LanguageModelSession(model: try await model(), instructions: instructions)
        let options = GenerationOptions(maximumResponseTokens: maxAnswerTokens)
        return try await session.respond(to: prompt, generating: type, options: options).content
    }
}
