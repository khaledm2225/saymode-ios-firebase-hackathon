import XCTest
import Domain
@testable import AIKit

final class FixPromptTests: XCTestCase {
    private let request = FixRequest(sentence: "voy a el gimnasio", learningLanguage: .spanish, ownLanguage: .english)

    func test_instructions_nameTheLanguageBeingLearnedAndTheUsersOwnLanguage() {
        let instructions = FixPrompt.instructions(for: request)

        XCTAssertTrue(instructions.contains("Spanish"))
        XCTAssertTrue(instructions.contains("English"))
    }

    func test_instructions_neverContainTheUsersSentence() {
        XCTAssertFalse(FixPrompt.instructions(for: request).contains(request.sentence))
    }

    func test_prompt_containsTheUsersSentence() {
        XCTAssertTrue(FixPrompt.prompt(for: request).contains(request.sentence))
    }
}
