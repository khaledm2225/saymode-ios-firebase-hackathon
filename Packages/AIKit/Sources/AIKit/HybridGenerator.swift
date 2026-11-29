import Domain
import FoundationModels

/// An answer and the model that wrote it.
struct HybridAnswer<Content: Sendable>: Sendable {
    let content: Content
    let source: AnswerSource
}

/// Picks who answers: the on-device model when it can, the cloud model when it can't.
struct HybridGenerator: Sendable {
    let onDeviceEngine: any GenerationEngine
    let cloudEngine: any GenerationEngine
    let availability: any OnDeviceAvailability
    let consent: any CloudConsent

    /// - Parameters:
    ///   - languages: Every language the answer works in. The on-device model must support all of them.
    ///   - isUsable: Whether an answer is good enough to show. An unusable on-device answer sends the request to the cloud.
    func generate<Content: Generable & Sendable>(
        _ type: Content.Type,
        instructions: String,
        prompt: String,
        languages: Set<Language>,
        isUsable: @Sendable (Content) -> Bool
    ) async throws -> HybridAnswer<Content> {
        if availability.isAvailable(for: languages) {
            do {
                return try await answer(type, instructions, prompt, using: onDeviceEngine, source: .onDevice, isUsable)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                // The on-device model could not answer this one, so the cloud gets one try.
            }
        }

        guard consent.isCloudAllowed else { throw AnswerError.cloudPermissionNeeded }
        return try await answer(type, instructions, prompt, using: cloudEngine, source: .cloud, isUsable)
    }

    /// The source is set here, never by a model, so the "who answered" badge cannot be wrong.
    private func answer<Content: Generable & Sendable>(
        _ type: Content.Type,
        _ instructions: String,
        _ prompt: String,
        using engine: any GenerationEngine,
        source: AnswerSource,
        _ isUsable: @Sendable (Content) -> Bool
    ) async throws -> HybridAnswer<Content> {
        let content = try await engine.generate(type, instructions: instructions, prompt: prompt)
        guard isUsable(content) else { throw AnswerError.emptyAnswer }
        return HybridAnswer(content: content, source: source)
    }
}
