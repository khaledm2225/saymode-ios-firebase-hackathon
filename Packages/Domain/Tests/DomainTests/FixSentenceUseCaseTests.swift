import XCTest
import Domain

@MainActor
final class FixSentenceUseCaseTests: XCTestCase {
    private let fixer = SentenceFixerSpy()
    private var useCase: FixSentenceUseCase { FixSentenceUseCase(fixer: fixer) }

    func test_fix_returnsTheFixFromTheFixer() async throws {
        let fix = try await fix("voy a el gimnasio")

        XCTAssertEqual(fix, .sample)
    }

    func test_fix_sendsTheSentenceAndBothLanguagesToTheFixer() async throws {
        _ = try await fix("voy a el gimnasio")

        XCTAssertEqual(fixer.requests, [
            FixRequest(sentence: "voy a el gimnasio", learningLanguage: .spanish, ownLanguage: .english)
        ])
    }

    func test_fix_trimsSpacesAroundTheSentence() async throws {
        _ = try await fix("  voy a el gimnasio \n")

        XCTAssertEqual(fixer.requests.first?.sentence, "voy a el gimnasio")
    }

    func test_fix_throwsEmptySentence_whenTheSentenceIsOnlySpaces() async {
        await assertFix("   ", throws: .emptySentence)
    }

    func test_fix_doesNotCallTheFixer_whenTheSentenceIsEmpty() async {
        _ = try? await fix("")

        XCTAssertTrue(fixer.requests.isEmpty)
    }

    func test_fix_throwsSentenceTooLong_whenOverTheLimit() async throws {
        let longest = String(repeating: "a", count: FixSentenceUseCase.maxSentenceLength)

        _ = try await fix(longest)
        await assertFix(longest + "a", throws: .sentenceTooLong)
    }

    func test_fix_passesOnTheFixersError() async {
        fixer.result = .failure(URLError(.notConnectedToInternet))

        do {
            _ = try await fix("voy a el gimnasio")
            XCTFail("Expected the fixer's error")
        } catch {
            XCTAssertEqual(error as? URLError, URLError(.notConnectedToInternet))
        }
    }

    private func fix(_ sentence: String) async throws -> SentenceFix {
        try await useCase.fix(sentence, learningLanguage: .spanish, ownLanguage: .english)
    }

    private func assertFix(
        _ sentence: String,
        throws expected: FixSentenceError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            _ = try await fix(sentence)
            XCTFail("Expected \(expected)", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? FixSentenceError, expected, file: file, line: line)
        }
    }
}
