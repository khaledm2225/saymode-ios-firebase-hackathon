import XCTest
import Domain
@testable import AIKit

@MainActor
final class HybridGeneratorTests: XCTestCase {
    private let onDeviceEngine = EngineSpy()
    private let cloudEngine = EngineSpy()

    func test_generate_answersOnDevice_whenTheModelSupportsEveryLanguage() async throws {
        let answer = try await generate(with: makeGenerator())

        XCTAssertEqual(answer.source, .onDevice)
        XCTAssertEqual(answer.content, .sample)
        XCTAssertEqual(onDeviceEngine.prompts, ["the prompt"])
        XCTAssertTrue(cloudEngine.prompts.isEmpty)
    }

    func test_generate_sendsTheInstructionsToTheEngine() async throws {
        _ = try await generate(with: makeGenerator())

        XCTAssertEqual(onDeviceEngine.instructions, ["the instructions"])
    }

    func test_generate_answersInCloud_whenTheModelDoesNotSupportOneLanguage() async throws {
        let answer = try await generate(with: makeGenerator(onDeviceLanguages: [.spanish]))

        XCTAssertEqual(answer.source, .cloud)
        XCTAssertTrue(onDeviceEngine.prompts.isEmpty)
        XCTAssertEqual(cloudEngine.prompts, ["the prompt"])
    }

    func test_generate_answersInCloud_whenTheOnDeviceModelIsNotAvailable() async throws {
        let answer = try await generate(with: makeGenerator(onDeviceLanguages: []))

        XCTAssertEqual(answer.source, .cloud)
        XCTAssertTrue(onDeviceEngine.prompts.isEmpty)
    }

    func test_generate_throwsCloudPermissionNeeded_whenOnlyTheCloudCanAnswerAndItIsNotAllowed() async {
        await assertGenerate(with: makeGenerator(onDeviceLanguages: [], cloudAllowed: false), throws: .cloudPermissionNeeded)

        XCTAssertTrue(cloudEngine.prompts.isEmpty)
    }

    func test_generate_retriesInCloud_whenTheOnDeviceModelFails() async throws {
        onDeviceEngine.result = .failure(SampleError())

        let answer = try await generate(with: makeGenerator())

        XCTAssertEqual(answer.source, .cloud)
        XCTAssertEqual(cloudEngine.prompts, ["the prompt"])
    }

    func test_generate_retriesInCloud_whenTheOnDeviceAnswerIsNotUsable() async throws {
        let answer = try await makeGenerator().generate(
            FixDraft.self, instructions: "the instructions", prompt: "the prompt", languages: [.spanish, .english],
            isUsable: { [onDeviceAnswers = OnDeviceAnswerCounter()] _ in onDeviceAnswers.isFirstAnswer() == false }
        )

        XCTAssertEqual(answer.source, .cloud)
    }

    func test_generate_throwsCloudPermissionNeeded_whenOnDeviceFailsAndTheCloudIsNotAllowed() async {
        onDeviceEngine.result = .failure(SampleError())

        await assertGenerate(with: makeGenerator(cloudAllowed: false), throws: .cloudPermissionNeeded)
    }

    func test_generate_doesNotRetryInCloud_whenTheTaskIsCancelled() async {
        onDeviceEngine.result = .failure(CancellationError())

        do {
            _ = try await generate(with: makeGenerator())
            XCTFail("Expected a cancellation")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }
        XCTAssertTrue(cloudEngine.prompts.isEmpty)
    }

    func test_generate_throwsEmptyAnswer_whenTheCloudAnswerIsNotUsable() async {
        do {
            _ = try await makeGenerator(onDeviceLanguages: []).generate(
                FixDraft.self, instructions: "the instructions", prompt: "the prompt", languages: [.spanish, .english],
                isUsable: { _ in false }
            )
            XCTFail("Expected emptyAnswer")
        } catch {
            XCTAssertEqual(error as? AnswerError, .emptyAnswer)
        }
    }

    func test_generate_passesOnTheCloudError() async {
        cloudEngine.result = .failure(SampleError())

        do {
            _ = try await generate(with: makeGenerator(onDeviceLanguages: []))
            XCTFail("Expected the cloud's error")
        } catch {
            XCTAssertTrue(error is SampleError)
        }
    }

    private func makeGenerator(
        onDeviceLanguages: Set<Language> = Set(Language.allCases),
        cloudAllowed: Bool = true
    ) -> HybridGenerator {
        .make(onDeviceEngine: onDeviceEngine, cloudEngine: cloudEngine,
              onDeviceLanguages: onDeviceLanguages, cloudAllowed: cloudAllowed)
    }

    private func generate(with generator: HybridGenerator) async throws -> HybridAnswer<FixDraft> {
        try await generator.generate(
            FixDraft.self, instructions: "the instructions", prompt: "the prompt", languages: [.spanish, .english],
            isUsable: { _ in true }
        )
    }

    private func assertGenerate(
        with generator: HybridGenerator,
        throws expected: AnswerError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            _ = try await generate(with: generator)
            XCTFail("Expected \(expected)", file: file, line: line)
        } catch {
            XCTAssertEqual(error as? AnswerError, expected, file: file, line: line)
        }
    }
}

/// Lets a test call the first answer unusable and every later one usable.
private final class OnDeviceAnswerCounter: @unchecked Sendable {
    private var answers = 0

    func isFirstAnswer() -> Bool {
        answers += 1
        return answers == 1
    }
}
