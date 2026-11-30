import Domain

/// Stands in for the AI. It records each request and returns the explanation it was given.
@MainActor
final class WordExplainerSpy: WordExplaining {
    var result: Result<WordExplanation, Error> = .success(.sample)
    private(set) var requests: [WordRequest] = []

    func explain(_ request: WordRequest) async throws -> WordExplanation {
        requests.append(request)
        return try result.get()
    }
}

/// Remembers whether the cloud was allowed. Tests only touch it from the main actor.
final class CloudConsentSpy: CloudConsent, @unchecked Sendable {
    private(set) var isCloudAllowed = false

    func allowCloud() {
        isCloudAllowed = true
    }

    func forgetChoice() {
        isCloudAllowed = false
    }
}

struct SampleError: Error, Equatable {}

extension WordExplanation {
    static let sample = WordExplanation(
        word: "madrugar",
        pronunciation: "mah-droo-GAR",
        meaning: "to get up very early",
        example: "Mañana tengo que madrugar.",
        source: .onDevice
    )
}
