import XCTest
import Domain
@testable import AIKit

@MainActor
final class HybridSentenceFixerTests: XCTestCase {
    private let onDeviceEngine = EngineSpy()
    private let cloudEngine = EngineSpy()
    private let request = FixRequest(sentence: "voy a el gimnasio", learningLanguage: .spanish, ownLanguage: .english)

    func test_fix_returnsTheModelsAnswerWithItsSource() async throws {
        let fix = try await makeFixer().fix(request)

        XCTAssertEqual(fix, SentenceFix(
            correctedSentence: FixDraft.sample.correctedSentence,
            mistake: FixDraft.sample.mistake,
            reason: FixDraft.sample.reason,
            source: .onDevice
        ))
    }

    func test_fix_sendsTheUsersSentenceInThePrompt() async throws {
        _ = try await makeFixer().fix(request)

        XCTAssertEqual(onDeviceEngine.prompts, [FixPrompt.prompt(for: request)])
        XCTAssertEqual(onDeviceEngine.instructions, [FixPrompt.instructions(for: request)])
    }

    func test_fix_answersInCloud_whenTheOnDeviceModelDoesNotSupportTheUsersOwnLanguage() async throws {
        let fix = try await makeFixer(onDeviceLanguages: [.spanish]).fix(request)

        XCTAssertEqual(fix.source, .cloud)
    }

    func test_fix_retriesInCloud_whenTheOnDeviceAnswerHasNoCorrectedSentence() async throws {
        onDeviceEngine.result = .success(FixDraft(correctedSentence: "  ", mistake: "", reason: ""))

        let fix = try await makeFixer().fix(request)

        XCTAssertEqual(fix.source, .cloud)
    }

    func test_fix_retriesInCloud_whenTheOnDeviceReasonRepeatsItself() async throws {
        onDeviceEngine.result = .success(FixDraft(
            correctedSentence: "voy al gimnasio",
            mistake: "a el",
            reason: String(repeating: "Use al. ", count: 30)
        ))

        let fix = try await makeFixer().fix(request)

        XCTAssertEqual(fix.source, .cloud)
    }

    private func makeFixer(onDeviceLanguages: Set<Language> = Set(Language.allCases)) -> HybridSentenceFixer {
        HybridSentenceFixer(generator: .make(
            onDeviceEngine: onDeviceEngine, cloudEngine: cloudEngine, onDeviceLanguages: onDeviceLanguages
        ))
    }
}
