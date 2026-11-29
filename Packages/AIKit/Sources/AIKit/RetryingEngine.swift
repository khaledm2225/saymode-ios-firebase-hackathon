import FoundationModels

/// Tries an engine again when it fails. Cloud models sometimes answer "busy, try later",
/// and a short wait is usually enough.
struct RetryingEngine: GenerationEngine {
    static let maxTries = 3

    let engine: any GenerationEngine
    var wait: @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }

    func generate<Content: Generable & Sendable>(
        _ type: Content.Type,
        instructions: String,
        prompt: String
    ) async throws -> Content {
        var tryNumber = 1
        while true {
            do {
                return try await engine.generate(type, instructions: instructions, prompt: prompt)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                guard tryNumber < Self.maxTries else { throw error }
                // 1 second, then 2: each wait is longer than the one before.
                try await wait(.seconds(tryNumber))
                tryNumber += 1
            }
        }
    }
}
