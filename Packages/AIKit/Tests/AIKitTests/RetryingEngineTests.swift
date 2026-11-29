import XCTest
import Domain
import FoundationModels
@testable import AIKit

@MainActor
final class RetryingEngineTests: XCTestCase {
    private let engine = FlakyEngine()

    func test_generate_returnsTheAnswer_whenTheFirstTryWorks() async throws {
        let answer = try await generate()

        XCTAssertEqual(answer, .sample)
        XCTAssertEqual(engine.tries, 1)
    }

    func test_generate_triesAgain_whenATryFails() async throws {
        engine.failuresBeforeSuccess = 2

        let answer = try await generate()

        XCTAssertEqual(answer, .sample)
        XCTAssertEqual(engine.tries, 3)
    }

    func test_generate_givesUpAfterThreeTries() async {
        engine.failuresBeforeSuccess = 5

        do {
            _ = try await generate()
            XCTFail("Expected the engine's error")
        } catch {
            XCTAssertTrue(error is SampleError)
        }
        XCTAssertEqual(engine.tries, 3)
    }

    func test_generate_waitsLongerBeforeEachNewTry() async throws {
        engine.failuresBeforeSuccess = 2
        let waits = WaitRecorder()

        _ = try await RetryingEngine(engine: engine, wait: { await waits.record($0) })
            .generate(FixDraft.self, instructions: "", prompt: "")

        let recorded = await waits.durations
        XCTAssertEqual(recorded, [.seconds(1), .seconds(2)])
    }

    func test_generate_doesNotTryAgain_whenTheTaskIsCancelled() async {
        engine.error = CancellationError()
        engine.failuresBeforeSuccess = 1

        do {
            _ = try await generate()
            XCTFail("Expected a cancellation")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }
        XCTAssertEqual(engine.tries, 1)
    }

    private func generate() async throws -> FixDraft {
        try await RetryingEngine(engine: engine, wait: { _ in })
            .generate(FixDraft.self, instructions: "", prompt: "")
    }
}

@MainActor
private final class FlakyEngine: GenerationEngine {
    var failuresBeforeSuccess = 0
    var error: Error = SampleError()
    private(set) var tries = 0

    func generate<Content: Generable & Sendable>(
        _ type: Content.Type,
        instructions: String,
        prompt: String
    ) async throws -> Content {
        tries += 1
        if tries <= failuresBeforeSuccess { throw error }
        guard let answer = FixDraft.sample as? Content else { throw SampleError() }
        return answer
    }
}

private actor WaitRecorder {
    private(set) var durations: [Duration] = []

    func record(_ duration: Duration) {
        durations.append(duration)
    }
}
