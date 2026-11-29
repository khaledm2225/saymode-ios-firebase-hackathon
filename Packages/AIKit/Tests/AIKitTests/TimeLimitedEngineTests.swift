import XCTest
import FoundationModels
@testable import AIKit

@MainActor
final class TimeLimitedEngineTests: XCTestCase {
    func test_generate_returnsTheAnswer_whenTheModelIsFastEnough() async throws {
        let engine = TimeLimitedEngine(engine: EngineSpy(), limit: .seconds(5))

        let answer = try await engine.generate(FixDraft.self, instructions: "", prompt: "")

        XCTAssertEqual(answer, .sample)
    }

    func test_generate_throwsTimedOut_whenTheModelTakesTooLong() async {
        let engine = TimeLimitedEngine(engine: StuckEngine(), limit: .milliseconds(20))

        do {
            _ = try await engine.generate(FixDraft.self, instructions: "", prompt: "")
            XCTFail("Expected the time limit to stop the model")
        } catch {
            XCTAssertTrue(error is GenerationTimedOut)
        }
    }
}

/// A model that never answers. It stops when its task is cancelled, like a real session does.
private struct StuckEngine: GenerationEngine {
    func generate<Content: Generable & Sendable>(_ type: Content.Type, instructions: String, prompt: String) async throws -> Content {
        try await Task.sleep(for: .seconds(60))
        throw SampleError()
    }
}
