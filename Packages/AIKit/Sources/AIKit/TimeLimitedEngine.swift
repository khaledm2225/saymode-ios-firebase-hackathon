import FoundationModels

struct GenerationTimedOut: Error {}

/// Stops a model that takes too long, so the user never waits on a stuck answer.
/// The hybrid generator treats the timeout like any other failure and asks the cloud.
struct TimeLimitedEngine: GenerationEngine {
    let engine: any GenerationEngine
    let limit: Duration

    func generate<Content: Generable & Sendable>(
        _ type: Content.Type,
        instructions: String,
        prompt: String
    ) async throws -> Content {
        try await withThrowingTaskGroup(of: Content.self) { group in
            group.addTask {
                try await engine.generate(type, instructions: instructions, prompt: prompt)
            }
            group.addTask {
                try await Task.sleep(for: limit)
                throw GenerationTimedOut()
            }
            defer { group.cancelAll() }
            guard let answer = try await group.next() else { throw GenerationTimedOut() }
            return answer
        }
    }
}
