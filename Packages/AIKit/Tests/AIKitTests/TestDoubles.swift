import Domain
import FoundationModels
@testable import AIKit

/// Stands in for one model. It records each prompt and returns the answer it was given.
@MainActor
final class EngineSpy: GenerationEngine {
    var result: Result<any Sendable, Error>
    /// More answers, for a feature that asks the model for two kinds of answer.
    var otherAnswers: [any Sendable] = []
    private(set) var prompts: [String] = []
    private(set) var instructions: [String] = []

    init(answering answer: any Sendable = FixDraft.sample) {
        result = .success(answer)
    }

    func generate<Content: Generable & Sendable>(
        _ type: Content.Type,
        instructions: String,
        prompt: String
    ) async throws -> Content {
        self.instructions.append(instructions)
        prompts.append(prompt)
        let answers = [try result.get()] + otherAnswers
        guard let answer = answers.lazy.compactMap({ $0 as? Content }).first else { throw SampleError() }
        return answer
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

    func allowCloud() {}
    func forgetChoice() {}
}

struct SampleError: Error, Equatable {}

extension FixDraft {
    static let sample = FixDraft(
        correctedSentence: "voy al gimnasio",
        mistake: "voy a el gimnasio",
        reason: "In Spanish, a + el (the) joins into al."
    )
}

extension HybridGenerator {
    @MainActor
    static func make(
        onDeviceEngine: EngineSpy,
        cloudEngine: EngineSpy,
        onDeviceLanguages: Set<Language> = Set(Language.allCases),
        cloudAllowed: Bool = true
    ) -> HybridGenerator {
        HybridGenerator(
            onDeviceEngine: onDeviceEngine,
            cloudEngine: cloudEngine,
            availability: AvailabilityStub(languages: onDeviceLanguages),
            consent: ConsentStub(isCloudAllowed: cloudAllowed)
        )
    }
}
