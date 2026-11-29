import XCTest
import Domain

@MainActor
final class ExplainWordUseCaseTests: XCTestCase {
    private let explainer = WordExplainerSpy()

    func test_explain_asksForTheTrimmedWordInTheUsersLanguages() async throws {
        _ = try await makeUseCase().explain("  madrugar \n", learningLanguage: .spanish, ownLanguage: .english)

        XCTAssertEqual(explainer.requests, [
            WordRequest(word: "madrugar", learningLanguage: .spanish, ownLanguage: .english)
        ])
    }

    func test_explain_returnsTheExplanation() async throws {
        let explanation = try await makeUseCase().explain("madrugar", learningLanguage: .spanish, ownLanguage: .english)

        XCTAssertEqual(explanation, .sample)
    }

    func test_explain_throwsEmptyWord_whenTheWordIsBlank() async {
        await assertThrows(.emptyWord) {
            _ = try await self.makeUseCase().explain("   ", learningLanguage: .spanish, ownLanguage: .english)
        }
        XCTAssertTrue(explainer.requests.isEmpty)
    }

    func test_explain_throwsWordTooLong_whenTheWordIsOverTheLimit() async {
        let longWord = String(repeating: "a", count: ExplainWordUseCase.maxWordLength + 1)

        await assertThrows(.wordTooLong) {
            _ = try await self.makeUseCase().explain(longWord, learningLanguage: .spanish, ownLanguage: .english)
        }
        XCTAssertTrue(explainer.requests.isEmpty)
    }

    private func makeUseCase() -> ExplainWordUseCase {
        ExplainWordUseCase(explainer: explainer)
    }

    private func assertThrows(_ expected: ExplainWordError, _ work: () async throws -> Void) async {
        do {
            try await work()
            XCTFail("Expected \(expected)")
        } catch {
            XCTAssertEqual(error as? ExplainWordError, expected)
        }
    }
}

@MainActor
final class WordExplainerSpy: WordExplaining {
    private(set) var requests: [WordRequest] = []

    func explain(_ request: WordRequest) async throws -> WordExplanation {
        requests.append(request)
        return .sample
    }
}

extension WordExplanation {
    static let sample = WordExplanation(
        word: "madrugar",
        pronunciation: "mah-droo-GAR",
        meaning: "to get up very early",
        example: "Mañana tengo que madrugar.",
        source: .onDevice
    )
}
