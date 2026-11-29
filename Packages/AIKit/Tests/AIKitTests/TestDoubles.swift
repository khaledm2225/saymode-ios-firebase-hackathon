import Domain
@testable import AIKit

@MainActor
final class EngineSpy: SentenceFixEngine {
    var result: Result<FixDraft, Error> = .success(.sample)
    private(set) var requests: [FixRequest] = []

    func fix(_ request: FixRequest) async throws -> FixDraft {
        requests.append(request)
        return try result.get()
    }
}

struct AvailabilityStub: OnDeviceAvailability {
    let languages: Set<Language>

    func isAvailable(for languages: Set<Language>) -> Bool {
        languages.isSubset(of: self.languages)
    }
}

struct ConsentStub: CloudConsent {
    let isCloudAllowed: Bool
}

struct SampleError: Error, Equatable {}

extension FixDraft {
    static let sample = FixDraft(
        correctedSentence: "voy al gimnasio",
        mistake: "voy a el gimnasio",
        reason: "In Spanish, a + el (the) joins into al."
    )

    static let blank = FixDraft(correctedSentence: "  ", mistake: "", reason: "")
}
