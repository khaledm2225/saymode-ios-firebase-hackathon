import Domain

@MainActor
final class SentenceFixerSpy: SentenceFixing {
    var result: Result<SentenceFix, Error> = .success(.gym)
    private(set) var requests: [FixRequest] = []

    func fix(_ request: FixRequest) async throws -> SentenceFix {
        requests.append(request)
        return try result.get()
    }
}

extension SentenceFix {
    static let gym = SentenceFix(
        corrected: "voy al gimnasio",
        mistake: "voy a el gimnasio",
        reason: "In Spanish, a + el (the) joins into al.",
        source: .onDevice
    )
}
