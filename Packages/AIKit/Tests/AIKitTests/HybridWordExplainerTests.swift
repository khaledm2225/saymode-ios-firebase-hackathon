import XCTest
import Domain
@testable import AIKit

@MainActor
final class HybridWordExplainerTests: XCTestCase {
    private let onDeviceEngine = EngineSpy(answering: WordDraft.sample)
    private let cloudEngine = EngineSpy(answering: WordDraft.sample)
    private let request = WordRequest(word: "madrugar", learningLanguage: .spanish, ownLanguage: .english)

    func test_explain_returnsTheModelsAnswerWithTheWordAndItsSource() async throws {
        let explanation = try await makeExplainer().explain(request)

        XCTAssertEqual(explanation, WordExplanation(
            word: "madrugar",
            pronunciation: WordDraft.sample.pronunciation,
            meaning: WordDraft.sample.meaning,
            example: WordDraft.sample.example,
            source: .onDevice
        ))
    }

    func test_explain_keepsTheRulesInTheInstructionsAndTheWordInThePrompt() async throws {
        _ = try await makeExplainer().explain(request)

        XCTAssertEqual(onDeviceEngine.prompts, ["The learner's word:\nmadrugar"])
        XCTAssertFalse(onDeviceEngine.instructions[0].contains("madrugar"))
        XCTAssertTrue(onDeviceEngine.instructions[0].contains("Spanish"))
        XCTAssertTrue(onDeviceEngine.instructions[0].contains("English"))
    }

    func test_explain_retriesInCloud_whenTheOnDeviceAnswerHasNoMeaning() async throws {
        onDeviceEngine.result = .success(WordDraft(pronunciation: "mah-droo-GAR", meaning: " ", example: "Mañana tengo que madrugar."))

        let explanation = try await makeExplainer().explain(request)

        XCTAssertEqual(explanation.source, .cloud)
    }

    private func makeExplainer() -> HybridWordExplainer {
        HybridWordExplainer(generator: .make(onDeviceEngine: onDeviceEngine, cloudEngine: cloudEngine))
    }
}

extension WordDraft {
    static let sample = WordDraft(
        pronunciation: "mah-droo-GAR",
        meaning: "to get up very early",
        example: "Mañana tengo que madrugar."
    )
}
