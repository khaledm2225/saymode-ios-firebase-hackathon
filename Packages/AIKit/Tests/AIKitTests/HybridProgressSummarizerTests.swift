import XCTest
import Domain
@testable import AIKit

@MainActor
final class HybridProgressSummarizerTests: XCTestCase {
    private let plan = try! LearnerPlan(name: "Sarah", learningLanguage: .spanish, ownLanguage: .english, level: .beginner, goals: [.travel])
    private let recap = ChatRecap(
        messages: [
            ChatMessage(author: .jody(.onDevice), text: "¿Qué tal tu mañana?"),
            ChatMessage(author: .user, text: "Hoy voy a el gimnasio.")
        ],
        fixes: [MistakeFix(wrote: "a el", better: "al", reason: "a + el joins into al.", source: .onDevice)]
    )

    func test_summary_isTheModelsTextWithItsSource() async throws {
        let engine = EngineSpy(answering: SummaryDraft(summary: "You talked about the gym. Jody fixed 1 mistake."))

        let summary = try await makeSummarizer(engine).summary(of: recap, for: plan)

        XCTAssertEqual(summary.text, "You talked about the gym. Jody fixed 1 mistake.")
        XCTAssertEqual(summary.source, .onDevice)
    }

    func test_summary_sendsTheLearnersMessagesAndTheFixesInThePrompt() async throws {
        let engine = EngineSpy(answering: SummaryDraft(summary: "You talked about the gym."))

        _ = try await makeSummarizer(engine).summary(of: recap, for: plan)

        XCTAssertEqual(engine.prompts, ["""
        What the learner wrote:
        Learner: Hoy voy a el gimnasio.
        Mistakes fixed (1):
        Wrong: a el. Right: al. Why: a + el joins into al.
        Write the progress note.
        """])
        XCTAssertFalse(engine.instructions[0].contains("gimnasio"))
    }

    private func makeSummarizer(_ engine: EngineSpy) -> HybridProgressSummarizer {
        HybridProgressSummarizer(generator: .make(onDeviceEngine: engine, cloudEngine: EngineSpy()))
    }
}
