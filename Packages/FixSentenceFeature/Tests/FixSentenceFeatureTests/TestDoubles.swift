import Domain

/// Stands in for the AI. It records each request and returns the fix it was given.
@MainActor
final class SentenceFixerSpy: SentenceFixing {
    var result: Result<SentenceFix, Error> = .success(.sample)
    private(set) var requests: [FixRequest] = []

    func fix(_ request: FixRequest) async throws -> SentenceFix {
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

extension SentenceFix {
    static let sample = SentenceFix(
        correctedSentence: "voy al gimnasio",
        mistake: "voy a el gimnasio",
        reason: "In Spanish, a + el (the) joins into al.",
        source: .onDevice
    )
}
